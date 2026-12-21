#!/usr/bin/env bash
# Run from the RI-2 workspace. Requires Bash 3.2 or newer.
set -euo pipefail
mode=${1:-check}
case "$mode" in
  check|publish|retire) ;;
  *) echo "Usage: bash .github/process/cut_instance_7.sh [check|publish|retire]" >&2; exit 2 ;;
esac
repos=(pgc-ri2-transformation pgc-ri2-platforms pgc-ri2-conformance
       pgc-ri2-construction pgc-ri2-snapshot pgc-ri2-execution .github)
message="RI-2 instance 7: Unified conformance suite with four federated web domains, governed state workflows, incremental releases, and end-to-end verification"
fail() { echo "$repo: $*" >&2; exit 1; }
repo_git() { git -C "$repo" "$@"; }
oid() { repo_git rev-parse --verify "$1"; }
has_ref() { repo_git show-ref --verify --quiet "$1"; }
remote_oid() { awk -v ref="$1" 'NF == 2 && $2 == ref {print $1}' <<< "$remote"; }
read_remote() {
  remote=$(repo_git ls-remote --symref origin HEAD refs/heads/main refs/heads/dev/7 refs/heads/dev/8 \
    refs/tags/instance-7 'refs/tags/instance-7^{}')
}
verify_history() {
  local expected=7
  if test "$repo" = pgc-ri2-conformance; then expected=1; fi
  test "$(repo_git rev-list --count main)" = "$expected" || fail "unexpected main history length"
  test "$(repo_git rev-list --count --merges main)" = 0 || fail "merge in main history"
  test -z "$(repo_git log --format=%b main)" || fail "main contains a multiline message"
  test "$(oid 'main^{tree}')" = "$(oid 'dev/8^{tree}')" || fail "release trees differ"
  if has_ref refs/heads/dev/7; then
    test "$(oid dev/7)" = "$(oid dev/8)" || fail "dev/8 must preserve the exact dev/7 tip"
  fi
}
verify_release() {
  verify_history
  read_remote
  test "$(remote_oid refs/heads/main)" = "$(oid main)" || fail "remote main differs"
  test "$(remote_oid refs/tags/instance-7)" = "$(oid refs/tags/instance-7)" || fail "remote tag differs"
  test "$(remote_oid 'refs/tags/instance-7^{}')" = "$(oid main)" || fail "tag does not resolve to main"
  test "$(remote_oid refs/heads/dev/8)" = "$(oid dev/8)" || fail "remote dev/8 differs"
  echo "$repo verified main $(oid main) and dev/8 $(oid dev/8)"
}

# Check all repositories before preparing commits or publishing anything.
for repo in "${repos[@]}"; do
  echo "Checking $repo"
  dirty=$(repo_git status --porcelain)
  test -z "$dirty" || fail "commit or preserve outstanding changes first"
  branch=$(repo_git branch --show-current)
  case "$repo:$branch" in
    *:dev/7|*:dev/8|pgc-ri2-conformance:main) ;;
    *) fail "unexpected branch $branch" ;;
  esac
  repo_git fetch origin --tags
  read_remote
  if has_ref refs/heads/dev/7; then
    base=$(oid dev/7)
  else
    test "$mode" = retire || fail "missing local dev/7"
    base=$(oid dev/8)
  fi
  old=$(remote_oid refs/heads/dev/7)
  if test -n "$old"; then
    repo_git merge-base --is-ancestor "$old" "$base" || fail "remote dev/7 has additional work"
  elif test "$mode" != retire; then
    fail "missing remote dev/7"
  fi
  tree=$(oid "$base^{tree}")
  main=$(oid main)
  upstream=$(remote_oid refs/heads/main)
  if test "$repo" = pgc-ri2-conformance; then
    test "$main" = "$upstream" && test "$(oid 'main^{tree}')" = "$tree" || fail "check published conformance main"
  else
    previous=$(oid 'instance-6^{}')
    if test "$main" != "$previous"; then
      test "$(repo_git show -s --format=%P main)" = "$previous" &&
        test "$(repo_git show -s --format=%s main)" = "$message" &&
        test "$(oid 'main^{tree}')" = "$tree" || fail "unexpected local main"
    fi
    test "$upstream" = "$previous" || test "$upstream" = "$main" || fail "remote main changed"
  fi
  if has_ref refs/heads/dev/8; then
    test "$(oid dev/8)" = "$base" || fail "local dev/8 diverged"
  fi
  next=$(remote_oid refs/heads/dev/8)
  test -z "$next" || test "$next" = "$base" || fail "remote dev/8 diverged"
  if has_ref refs/tags/instance-7; then
    test "$(repo_git cat-file -t refs/tags/instance-7)" = tag &&
      test "$(oid 'instance-7^{}')" = "$main" &&
      test "$(oid 'main^{tree}')" = "$tree" || fail "unexpected instance-7 tag"
  fi
  if test "$mode" = retire; then
    verify_release
    test "$(awk '$1=="ref:" && $3=="HEAD" {print $2}' <<< "$remote")" = refs/heads/main ||
      fail "set the GitHub default branch to main before retirement"
    test "$(remote_oid refs/heads/dev/7)" = "$old" || fail "dev/7 changed"
    old_tips+=("$old")
  fi
done

if test "$mode" = check; then
  echo "Preflight passed for all seven repositories."
  exit 0
fi

if test "$mode" = retire; then
  index=0
  for repo in "${repos[@]}"; do
    old=${old_tips[$index]}
    index=$((index+1))
    repo_git switch dev/8
    if test -n "$old"; then
      repo_git push --force-with-lease="refs/heads/dev/7:$old" origin :refs/heads/dev/7
    fi
    if has_ref refs/heads/dev/7; then
      test "$(oid dev/7)" = "$(oid dev/8)" || fail "dev/7 changed"
      if repo_git config --get branch.dev/7.remote >/dev/null; then
        repo_git branch --unset-upstream dev/7
      fi
      repo_git branch -d dev/7
    fi
    repo_git remote set-head origin main
  done
  exit 0
fi

# Prepare all commits and tags locally without checking out the old main trees.
for repo in "${repos[@]}"; do
  echo "Preparing $repo"
  if test "$repo" != pgc-ri2-conformance && test "$(oid main)" = "$(oid 'instance-6^{}')"; then
    previous=$(oid 'instance-6^{}')
    release=$(repo_git commit-tree "$(oid 'dev/7^{tree}')" -p "$previous" -m "$message")
    repo_git update-ref refs/heads/main "$release" "$previous"
  fi
  test "$(oid 'main^{tree}')" = "$(oid 'dev/7^{tree}')" || fail "main tree differs"
  if ! has_ref refs/tags/instance-7; then
    repo_git tag -a instance-7 main -m "$message" -m "See .github/INSTANCES.md"
  fi
  if ! has_ref refs/heads/dev/8; then
    repo_git branch --no-track dev/8 dev/7
  fi
  verify_history
done

for repo in "${repos[@]}"; do
  echo "Publishing $repo"
  repo_git push --atomic origin refs/heads/main refs/tags/instance-7 refs/heads/dev/8
done
for repo in "${repos[@]}"; do
  verify_release
done
for repo in "${repos[@]}"; do
  repo_git branch --set-upstream-to=origin/dev/8 dev/8
  repo_git switch dev/8
done
echo "Instance 7 verified. Keep dev/7 until all GitHub default branches are main."
