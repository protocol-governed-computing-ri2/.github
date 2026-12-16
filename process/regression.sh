#!/usr/bin/env bash
# Rebuild everything and run every check.
#
#   bash .github/process/regression.sh            seal into a scratch folder; the live set stays as it is
#   bash .github/process/regression.sh --live     seal into the live snapshots/ and evidence/
#   bash .github/process/regression.sh --clean    delete every generated file, then rebuild it all from what people write
#
#   --domain <name>   run only what one domain needs, in scratch mode: platform, collatz_conjecture,
#                     address_book, book_library, web_wallet, web_mail or web_shop. The full run comes before a commit
#   --verbose         print one line per check, as well as each section's totals
#
# Every mode builds and tests the three machine workspaces. It then builds the platform and each
# domain with one command each (pgc-ri2-transformation/tools/build.py). The build regenerates
# every generated file in place, seals every proposal in order, checks each component and runs the
# run cases. The regression then runs every check the build leaves out: the defect suites, the
# planted components, the probes, the record shape checks and the web pages.
#
# - The default mode writes snapshots and records to a scratch folder. It changes no live snapshot
#   or record. A generated file it rewrites keeps its bytes, unless a ledger or a tool changed.
# - --live seals into the live snapshots/ and evidence/. A committed proposal seals to the identity
#   already there, so the live set gains only new records. The script fails when a seal makes a
#   snapshot that was not there before.
# - --clean starts from a clean slate. It moves the live snapshots/, evidence/, component_cache/ and data/
#   aside, deletes every build folder and reading view, and deletes every generated file: the seeds,
#   every proposal, the domain's registry, its run cases and its derivation record. It then
#   regenerates each one from the platform and domain ledgers, the authored platform registry and the
#   component source, and seals the live set fresh. Every regenerated file must equal its old bytes.
#   After a platform or domain change, the first run reports the files that change. Commit them, and
#   the next run passes.
#
# Derivation must reproduce the committed derivation record byte for byte. The web smoke test keeps
# its entries in a scratch data folder, never in the live data/. A check passes when its command
# exits 0 and prints what the check expects.
#
# The script prints each section as it starts, and its totals and time when it ends. A failed check
# prints in full: its command, what it wanted, and its output. The summary lists every failed check
# again. checks.log in the scratch folder holds one line per check, and out/ holds each check's
# output. The script exits 1 when any check fails.

set -u
MODE=scratch VERBOSE=0 ONLY=""
DOMAINS="platform collatz_conjecture address_book book_library web_wallet web_mail web_shop"
usage() { echo "usage: regression.sh [--live | --clean] [--domain <name>] [--verbose]"; exit 2; }
while [ $# -gt 0 ]; do
  case $1 in
    --live | --clean) MODE=$1 ;;
    --verbose) VERBOSE=1 ;;
    --domain) [ $# -ge 2 ] || usage; ONLY=$2; shift ;;
    *) usage ;;
  esac
  shift
done
if [ -n "$ONLY" ]; then
  case " $DOMAINS " in *" $ONLY "*) ;; *) echo "--domain takes one of: $DOMAINS"; exit 2 ;; esac
  [ "$MODE" = scratch ] || { echo "--domain runs in scratch mode only"; exit 2; }
fi

W=$(cd "$(dirname "$0")/../.." && pwd)
TMP=$(mktemp -d -t ri2-regression)
mkdir -p "$TMP/out"
. "$HOME/.cargo/env"
T=$W/pgc-ri2-transformation/tools
CB=$W/pgc-ri2-construction/target/release/construct
I=$W/pgc-ri2-snapshot/target/release/inspect
X=$W/pgc-ri2-execution/target/release
SPEC=~/protocol-governed-computing-standards/standards/spec
PL=$W/pgc-ri2-platforms/platforms/local_unsigned
D=$W/pgc-ri2-domains/collatz_conjecture
WM=$W/pgc-ri2-domains/address_book
WL="$T/../catalogs/DOMAIN_LEDGER_TEMPLATE.md $WM/dossier/CR_0_FULL_DOMAIN_LEDGER_ADDRESS_BOOK.md $WM/dossier/DOMAIN_DECISIONS_ADDRESS_BOOK.md"
K=$D/implementation/work_out_the_sequence
PR=$PL/implementation/store_records
WI=$WM/implementation
WRC=$WM/verification/RUN_CASES_ADDRESS_BOOK.json
WCR=$WM/verification/CASE_REQUESTS_ADDRESS_BOOK.md
WMC=$W/pgc-ri2-domains/web_mail
WML="$T/../catalogs/DOMAIN_LEDGER_TEMPLATE.md $WMC/dossier/CR_5_FULL_DOMAIN_LEDGER_WEB_MAIL.md $WMC/dossier/DOMAIN_DECISIONS_WEB_MAIL.md"
WMOPS="list_inbox open_message mark_message send_message"
SH=$W/pgc-ri2-domains/web_shop
SHL="$T/../catalogs/DOMAIN_LEDGER_TEMPLATE.md $SH/dossier/CR_2_FULL_DOMAIN_LEDGER_WEB_SHOP.md $SH/dossier/DOMAIN_DECISIONS_WEB_SHOP.md"
SHOPS="add_item add_unit place_order pay_order pick_order ship_order cancel_order view_unit record_customer"
BL=$W/pgc-ri2-domains/book_library
BLL="$T/../catalogs/DOMAIN_LEDGER_TEMPLATE.md $BL/dossier/CR_0_FULL_DOMAIN_LEDGER_BOOK_LIBRARY.md $BL/dossier/DOMAIN_DECISIONS_BOOK_LIBRARY.md"
BLOPS="register_book register_additional_edition register_physical_copy update_bibliographic_information retire_book_record reinstate_book_record retire_physical_copy reinstate_physical_copy retrieve_book_details search_catalog"
WW=$W/pgc-ri2-domains/web_wallet
WWL="$T/../catalogs/DOMAIN_LEDGER_TEMPLATE.md $WW/dossier/CR_4_FULL_DOMAIN_LEDGER_WEB_WALLET.md $WW/dossier/DOMAIN_DECISIONS_WEB_WALLET.md"
WWOPS="register_new_user accept_user reject_user list_users create_wallet forget_user"
WOPS="sign_in add_contact view_contact list_contacts change_contact remove_contact create_group remove_group add_contact_to_group remove_contact_from_group list_groups review_activity"
# A component's bytes must not depend on the machine. With the rust-src component installed, rustc
# writes the standard library's local paths into a component. Map them back to /rustc/<commit>, as rustc
# does without rust-src, so every machine builds the same component digest.
export CARGO_TARGET_WASM32_UNKNOWN_UNKNOWN_RUSTFLAGS="--remap-path-prefix=$(cd $K && rustc --print sysroot)/lib/rustlib/src/rust=/rustc/$(cd $K && rustc -vV | awk '/commit-hash/{print $2}')"
L="$T/../catalogs/DOMAIN_LEDGER_TEMPLATE.md dossier/CR_2_FULL_DOMAIN_LEDGER_COLLATZ_CONJECTURE.md dossier/DOMAIN_DECISIONS_COLLATZ_CONJECTURE.md"
RC=verification/RUN_CASES_COLLATZ_CONJECTURE.json
FUEL=1000000000
PASS=0
FAIL=0

if [ "$MODE" = scratch ]; then INTO=$TMP; else INTO=$W; fi
SNAP=$INTO/snapshots EVID=$INTO/evidence
mkdir -p $SNAP $EVID $TMP/serve_data

LOG=$TMP/checks.log
# the seconds since the last check ended, so a build before a check counts toward it
LAST=$SECONDS
SECTION=""
FAILED=()
# what the sections hand on; a section --domain leaves out leaves them empty
G="" B="" P="" S="" RUN="" R1="" R2="" WBB="" WCK="" WBRUN="" BLB="" WWB="" WWR0="" WWREL="" WMB="" SHB=""

check() {
  local name=$1 want=$2
  shift 2
  local out code n lines spent
  out=$("$@" 2>&1)
  code=$?
  n=$((PASS + FAIL + 1))
  spent=$((SECONDS - LAST))
  LAST=$SECONDS
  printf '%s\n' "$out" > "$TMP/out/$n.txt"
  if [ $code -eq 0 ] && printf '%s\n' "$out" | grep -Eq -- "$want"; then
    PASS=$((PASS + 1))
    printf 'ok    %4ds  %s\n' $spent "$name" >> "$LOG"
    if [ $VERBOSE = 1 ]; then printf 'ok    %s\n' "$name"; fi
  else
    FAIL=$((FAIL + 1))
    FAILED+=("[$SECTION] $name")
    lines=$(printf '%s\n' "$out" | wc -l | tr -d ' ')
    {
      printf 'FAIL  %4ds  %s\n' $spent "$name"
      printf '      exit %s, and wanted a line matching: %s\n' "$code" "$want"
      printf '      command: %s\n' "$(printf '%s ' "$@" | cut -c1-600)"
      printf '      output, %s lines (all of them in %s):\n' "$lines" "$TMP/out/$n.txt"
      if [ "$lines" -le 80 ]; then
        printf '%s\n' "$out"
      else
        printf '%s\n' "$out" | head -20
        printf '... %s lines left out ...\n' $((lines - 80))
        printf '%s\n' "$out" | tail -60
      fi | sed 's/^/      | /'
    } | tee -a "$LOG"
  fi
  return 0
}

took() { if [ $1 -ge 60 ]; then printf '%dm%02ds' $(($1 / 60)) $(($1 % 60)); else printf '%ds' $1; fi; }

# run <function> <title> <tag>...: run one section. Under --domain, a section runs only when one of
# its tags is that domain, or `always`
run() {
  local fn=$1 title=$2 tag ok=1 start=$SECONDS pass=$PASS fail=$FAIL
  shift 2
  if [ -n "$ONLY" ]; then
    ok=0
    for tag in "$@"; do if [ "$tag" = always ] || [ "$tag" = "$ONLY" ]; then ok=1; fi; done
  fi
  [ $ok = 1 ] || return 0
  SECTION=$title
  printf '== %s\n' "$title" | tee -a "$LOG"
  $fn
  printf '   %d ok, %d failed · %s\n' $((PASS - pass)) $((FAIL - fail)) "$(took $((SECONDS - start)))" | tee -a "$LOG"
}

# the domain a --domain run asks for, or every domain in a full run
want() { [ -z "$ONLY" ] || [ "$ONLY" = "$1" ]; }

record_of() {
  printf '%s\n' "$1" | awk '/^record /{print $2}' | tail -1
}
# the folder of the snapshot an identity names, through its store's names index (D42)
at() { python3 -I $T/lib/store.py at "$1" "$2"; }
# every snapshot folder a store's names index lists
folders() { python3 -I $T/lib/store.py folders "$1"; }
# a change's build output holds its from-scratch build too (D57); own() leaves those lines out
own() { printf '%s\n' "$OUT" | awk '/ from scratch, from /{skip=1} /^7\. from scratch: /{skip=0; next} !skip'; }
field() { own | awk -v k="$1" '$1 == k {print $2}'; }



GENERATED="pgc-ri2-platforms/platforms/local_unsigned/registry/platform-policy/PLATFORM_PROFILE/PPNP_LOCAL_UNSIGNED.yaml pgc-ri2-platforms/platforms/local_unsigned/registry/platform-policy/ENVIRONMENT_PROFILE/PPEP_LOCAL_UNSIGNED.yaml pgc-ri2-platforms/platforms/local_unsigned/registry/platform-behavior/PLACEMENT/PBPL_LOCAL_UNSIGNED.yaml pgc-ri2-platforms/platforms/local_unsigned/registry/platform-behavior/SCHEDULING/PBSC_LOCAL_UNSIGNED.yaml pgc-ri2-platforms/platforms/local_unsigned/registry/platform-behavior/STATE_AND_STORAGE/PBST_LOCAL_UNSIGNED.yaml pgc-ri2-platforms/platforms/local_unsigned/registry/platform-behavior/RECOVERY/PBRC_LOCAL_UNSIGNED.yaml pgc-ri2-platforms/platforms/local_unsigned/registry/platform-behavior/EXTERNAL_EFFECTS/PBEF_LOCAL_UNSIGNED.yaml pgc-ri2-platforms/platforms/local_unsigned/registry/platform-behavior/INTERACTION_BINDING/PBBD_LOCAL_UNSIGNED.yaml pgc-ri2-platforms/platforms/local_unsigned/registry/platform-behavior/PLATFORM_EVIDENCE/PBEV_LOCAL_UNSIGNED.yaml pgc-ri2-platforms/platforms/local_unsigned/registry/platform-behavior/BUDGET/PBBG_LOCAL_UNSIGNED.yaml pgc-ri2-platforms/platforms/local_unsigned/registry/platform-behavior/CHANGE_AND_VERSIONING/PBUP_LOCAL_UNSIGNED.yaml pgc-ri2-platforms/platforms/local_unsigned/registry/platform-behavior/DEBUG_LOG/PBDL_LOCAL_UNSIGNED.yaml pgc-ri2-platforms/platforms/local_unsigned/registry/platform-behavior/READ_OPERATION pgc-ri2-platforms/platforms/signed_federated/registry/platform-policy/PLATFORM_PROFILE/PPNP_SIGNED_FEDERATED.yaml pgc-ri2-platforms/platforms/signed_federated/registry/platform-policy/ENVIRONMENT_PROFILE/PPEP_SIGNED_FEDERATED.yaml pgc-ri2-platforms/platforms/signed_federated/registry/platform-behavior/PLACEMENT/PBPL_SIGNED_FEDERATED.yaml pgc-ri2-platforms/platforms/signed_federated/registry/platform-behavior/SCHEDULING/PBSC_SIGNED_FEDERATED.yaml pgc-ri2-platforms/platforms/signed_federated/registry/platform-behavior/STATE_AND_STORAGE/PBST_SIGNED_FEDERATED.yaml pgc-ri2-platforms/platforms/signed_federated/registry/platform-behavior/RECOVERY/PBRC_SIGNED_FEDERATED.yaml pgc-ri2-platforms/platforms/signed_federated/registry/platform-behavior/EXTERNAL_EFFECTS/PBEF_SIGNED_FEDERATED.yaml pgc-ri2-platforms/platforms/signed_federated/registry/platform-behavior/INTERACTION_BINDING/PBBD_SIGNED_FEDERATED.yaml pgc-ri2-platforms/platforms/signed_federated/registry/platform-behavior/PLATFORM_EVIDENCE/PBEV_SIGNED_FEDERATED.yaml pgc-ri2-platforms/platforms/signed_federated/registry/platform-behavior/BUDGET/PBBG_SIGNED_FEDERATED.yaml pgc-ri2-platforms/platforms/signed_federated/registry/platform-behavior/CHANGE_AND_VERSIONING/PBUP_SIGNED_FEDERATED.yaml pgc-ri2-platforms/platforms/signed_federated/registry/platform-behavior/DEBUG_LOG/PBDL_SIGNED_FEDERATED.yaml pgc-ri2-platforms/platforms/signed_federated/registry/platform-behavior/READ_OPERATION pgc-ri2-platforms/platforms/signed_federated/construction_proposals pgc-ri2-platforms/platforms/local_unsigned/dossier/seeds pgc-ri2-platforms/platforms/signed_federated/dossier/seeds pgc-ri2-platforms/platforms/local_unsigned/construction_proposals pgc-ri2-domains/collatz_conjecture/registry pgc-ri2-domains/collatz_conjecture/construction_proposals pgc-ri2-domains/collatz_conjecture/verification/RUN_CASES_COLLATZ_CONJECTURE.json pgc-ri2-domains/collatz_conjecture/verification/DERIVATION_COLLATZ_CONJECTURE.json pgc-ri2-domains/address_book/registry pgc-ri2-domains/address_book/construction_proposals pgc-ri2-domains/address_book/verification/RUN_CASES_ADDRESS_BOOK.json pgc-ri2-domains/address_book/verification/DERIVATION_ADDRESS_BOOK.json pgc-ri2-domains/book_library/registry pgc-ri2-domains/book_library/construction_proposals pgc-ri2-domains/book_library/verification/RUN_CASES_BOOK_LIBRARY.json pgc-ri2-domains/book_library/verification/DERIVATION_BOOK_LIBRARY.json pgc-ri2-domains/web_mail/registry pgc-ri2-domains/web_mail/construction_proposals pgc-ri2-domains/web_mail/verification/RUN_CASES_WEB_MAIL.json pgc-ri2-domains/web_mail/verification/DERIVATION_WEB_MAIL.json pgc-ri2-domains/web_wallet/registry pgc-ri2-domains/web_wallet/construction_proposals pgc-ri2-domains/web_wallet/verification/RUN_CASES_WEB_WALLET.json pgc-ri2-domains/web_wallet/verification/DERIVATION_WEB_WALLET.json pgc-ri2-domains/web_shop/registry pgc-ri2-domains/web_shop/construction_proposals pgc-ri2-domains/web_shop/verification/RUN_CASES_WEB_SHOP.json pgc-ri2-domains/web_shop/verification/DERIVATION_WEB_SHOP.json pgc-ri2-federations/regression_suite/registry pgc-ri2-federations/regression_suite/construction_proposals"



clean_slate() {
mkdir -p $TMP/retired/before
for f in snapshots evidence component_cache data; do
  [ -d $W/$f ] && mv $W/$f $TMP/retired/$f
  mkdir -p $W/$f
done
(cd $W && tar cf - $GENERATED) | (cd $TMP/retired/before && tar xf -)
for g in $GENERATED; do rm -rf "${W:?}/$g"; done
mkdir -p $W/pgc-ri2-platforms/platforms/local_unsigned/dossier/seeds $W/pgc-ri2-platforms/platforms/signed_federated/dossier/seeds $W/pgc-ri2-platforms/platforms/local_unsigned/construction_proposals $W/pgc-ri2-platforms/platforms/signed_federated/construction_proposals $D/registry $D/construction_proposals $WM/registry $WM/construction_proposals $WMC/registry $WMC/construction_proposals $BL/registry $BL/construction_proposals $WW/registry $WW/construction_proposals
find $W/pgc-ri2-* -type d \( -name target -o -name views \) -prune -exec rm -rf {} +
check "nothing generated is left" "^none$" bash -c "cd $W && ls $GENERATED 2>/dev/null | grep -v ':$' | grep -c . | sed 's/^0$/none/'"
}

s_machines() {
  if [ -n "$ONLY" ]; then
    check "the three machine workspaces build" "^built$" bash -c "for r in snapshot construction execution; do (cd $W/pgc-ri2-\$r && cargo build --release -q) || exit 1; done; echo built"
    return
  fi
check "snapshot crates build and test" "test result: ok" bash -c "cd $W/pgc-ri2-snapshot && cargo build --release -q && cargo test --release -q"
check "construction builds and tests" "test result: ok" bash -c "cd $W/pgc-ri2-construction && cargo build --release -q && cargo test --release -q"
check "execution builds and tests" "42 passed" bash -c "cd $W/pgc-ri2-execution && cargo build --release -q && cargo test --release -q"
check "the mail client passes its tests against the stand-in" "12 passed" bash -c "cd $W/pgc-ri2-execution && cargo test --release -q -p pgc-ri2-mail"
}

# each signed CR: its lines numbered, and its check clean, which also compares the committed
# ledger, decision log and case requests with a fresh projection. A later CR holds only its change,
# and its check composes it with the CRs before it and compares the committed diff too (D57)
s_change_requests() {
for c in web_wallet:0 web_wallet:1 web_wallet:3 collatz_conjecture:0 web_mail:0 web_mail:1 web_mail:3 web_mail:4 web_shop:0 web_shop:1; do
  d=${c%:*} n=${c#*:}
  want $d || continue
  CRF=$W/pgc-ri2-domains/$d/dossier/change_requests/cr_$n/CR_${n}_REQUEST_$(printf '%s' $d | tr a-z A-Z).md
  check "$d CR_$n: every line is numbered" "0 unnumbered, 0 other problems" python3 -I $T/change_request/number_lines.py $CRF --check
  check "$d CR_$n: checks clean, and the committed projection equals it" " 0 problems" python3 -I $T/change_request/check_cr.py $CRF $W $(dirname $CRF)/carry
done
}

s_platform() {
BEFORE=$(folders $SNAP 2>/dev/null | wc -l)
OUT=$(python3 -I $T/build.py platform $PL --workspace $W --into $INTO 2>&1)
check "one command builds local_unsigned" "^genesis " printf '%s\n' "$OUT"
G=$(printf '%s\n' "$OUT" | awk '/^genesis /{print $2}')
# The build writes the operator token. Every read through the inspector names it and the evidence
# folder (SM-13, AI-18), and tools/lib/baseline.py takes both from the environment.
TOKEN=$INTO/data/platform/operator.token
export RI2_READER_TOKEN=$TOKEN RI2_READER_EVIDENCE=$EVID
}

s_platform_lanes() {
check "one command builds signed_federated, a second profile on the same template" "^genesis " bash -c "python3 -I $T/build.py platform $W/pgc-ri2-platforms/platforms/signed_federated --workspace $W --into $TMP/build_federated"
check "the store commits whole or not at all, and replays the same" "7 of 7 store checks pass" $X/check-store $PR/target/wasm32-unknown-unknown/release/platform_store_records.wasm --fuel $FUEL
cd $PL
check "platform lanes regenerate unchanged" "^same$" bash -c "python3 -I $T/lanes/seeds_to_platform_lanes.py dossier/seeds/SEED_POLICY_LOCAL_UNSIGNED.yaml dossier/seeds/SEED_BEHAVIOR_LOCAL_UNSIGNED.yaml $T/../catalogs/PLATFORM_LANE_MAP.md $TMP/lanes $W/pgc-ri2-platforms/registry >/dev/null && cd $TMP/lanes && for f in */*/*.yaml; do cmp -s \$f $PL/registry/\$f || exit 1; done && echo same"
F=$W/pgc-ri2-platforms/platforms/signed_federated/dossier/seeds
check "signed_federated's lanes regenerate unchanged" "^same$" bash -c "python3 -I $T/lanes/seeds_to_platform_lanes.py $F/SEED_POLICY_SIGNED_FEDERATED.yaml $F/SEED_BEHAVIOR_SIGNED_FEDERATED.yaml $T/../catalogs/PLATFORM_LANE_MAP.md $TMP/federated_lanes $W/pgc-ri2-platforms/registry >/dev/null && cd $TMP/federated_lanes && for f in */*/*.yaml; do cmp -s \$f $W/pgc-ri2-platforms/platforms/signed_federated/registry/\$f || exit 1; done && echo same"
for sys in local_unsigned signed_federated; do
  S=$W/pgc-ri2-platforms/platforms/$sys/dossier/seeds; U=$(printf '%s' $sys | tr a-z A-Z)
  check "the lane map writes only what the kind contracts admit, for $sys" "^0 findings " python3 -I $T/lanes/check_lane_map.py $T/../catalogs/PLATFORM_LEDGER_TEMPLATE.md $T/../catalogs/PLATFORM_LANE_MAP.md $S/SEED_POLICY_$U.yaml $S/SEED_BEHAVIOR_$U.yaml $W/pgc-ri2-platforms/registry/platform-policy/*/*.md $(find $W/pgc-ri2-platforms/platforms/$sys/registry -name '*.md' | sort)
done
S=$W/pgc-ri2-platforms/platforms/local_unsigned/dossier/seeds
grep -v 'only_when: \[A-1' $T/../catalogs/PLATFORM_LANE_MAP.md > $TMP/PLANTED_LANE_MAP.md
check "the lane map check refuses a map that writes the interaction binding without a boundary" "the map refuses an answer the template allows: PBBD_LOCAL_UNSIGNED.actor_identity: C7-2 chose 'not applicable'" bash -c "python3 -I $T/lanes/check_lane_map.py $T/../catalogs/PLATFORM_LEDGER_TEMPLATE.md $TMP/PLANTED_LANE_MAP.md $S/SEED_POLICY_LOCAL_UNSIGNED.yaml $S/SEED_BEHAVIOR_LOCAL_UNSIGNED.yaml $W/pgc-ri2-platforms/registry/platform-policy/*/*.md; test \$? -eq 1"
}

s_collatz() {
# the first release builds from a copy whose registry and proposals start empty, and CR_1, which adds
# the event's meaning, builds on it in the domain folder
CZC=$TMP/first_release/collatz_conjecture
mkdir -p $CZC/registry $CZC/construction_proposals
rsync -a --exclude target $D/dossier $D/implementation $D/verification $CZC/
OUT=$(python3 -I $T/build.py domain $CZC --platform $PL --workspace $W --into $INTO --package $TMP/releases 2>&1)
check "one command builds Collatz's first release to an executable snapshot" "^executable snapshot " printf '%s\n' "$OUT"
check "the Collatz build seals on the same genesis" "^genesis $G$" printf '%s\n' "$OUT"
check "Collatz passes every run case end to end" "^24 of 24 cases pass their run" printf '%s\n' "$OUT"
check "Collatz is complete on all three measures" "^collatz_conjecture is complete$" printf '%s\n' "$OUT"
check "inspector cases: a reader needs standing, and every read leaves a record" "16 cases, 0 failed" python3 -I $T/tests/inspector_cases.py $I $(at $SNAP $G) $W/pgc-ri2-platforms/registry
P=$(field policy) CZR0=$(field release)
check "the Collatz package reruns every case from an empty folder, its planted component with it" "16 cases, 0 failed" python3 -I $T/tests/release_cases.py $I $X/run-cases $TMP/releases/$CZR0 --fuel $FUEL
# CR_1 changes no policy, so the proposal that sealed the policy is the first release's
mkdir -p $D/construction_proposals && cp $CZC/construction_proposals/COLLATZ_CONJECTURE_POLICY.yaml $D/construction_proposals/
OUT=$(python3 -I $T/build.py domain $D --platform $PL --workspace $W --into $INTO --package $TMP/releases --change $D/dossier/CR_1_DIFF_COLLATZ_CONJECTURE.md --predecessor $TMP/releases/$CZR0 2>&1)
check "Collatz CR_1 changes no policy and one behavior artifact, the event" "^4\. the behavior changes 1 artifacts$" bash -c "printf '%s\n' \"\$1\" | grep -q '^3\. the policy changes 0 artifacts$' && printf '%s\n' \"\$1\"" _ "$OUT"
check "Collatz CR_1 passes every run case" "^24 of 24 cases pass their run" printf '%s\n' "$OUT"
check "Collatz CR_1 is complete on all three measures" "^collatz_conjecture is complete$" printf '%s\n' "$OUT"
check "Collatz CR_1 equals its full ledger built from scratch, apart from the chain" "^7\. from scratch: the same executable snapshot, apart from the chain$" printf '%s\n' "$OUT"
check "the event states the fact it reports" "^  meaning: " cat $D/registry/domain-behavior/DOMAIN_EVENT/DBEV_SEQUENCE_COMPUTED.yaml
# CR_2 changes only policy, so CR_1 seals the behavior every later check judges against
CZR1=$(field release) S=$(field behavior)
# CR_2: the federation regression_suite may compose the domain (plan 3g)
OUT=$(python3 -I $T/build.py domain $D --platform $PL --workspace $W --into $INTO --package $TMP/releases --change $D/dossier/CR_2_DIFF_COLLATZ_CONJECTURE.md --predecessor $TMP/releases/$CZR1 2>&1)
check "Collatz CR_2 accepts regression_suite in its profile, and changes no behavior" "^4\. the behavior changes 0 artifacts$" bash -c "printf '%s\n' \"\$1\" | grep -q '^3\. the policy changes 1 artifacts$' && printf '%s\n' \"\$1\"" _ "$OUT"
check "Collatz CR_2 passes every run case" "^24 of 24 cases pass their run" printf '%s\n' "$OUT"
check "Collatz CR_2 equals its full ledger built from scratch, apart from the chain" "^7\. from scratch: the same executable snapshot, apart from the chain$" printf '%s\n' "$OUT"
check "the Collatz profile accepts the federation (F6)" "^  federations: \[regression_suite\]$" cat $D/registry/domain-policy/DOMAIN_PROFILE/DPNP_COLLATZ_CONJECTURE.yaml
B=$(field binding) RUN=$(field run)
R1=$(own | awk '$1 == "check" && $3 ~ /DBCT_WORK_OUT_THE_SEQUENCE/ {print $2}')
R2=$(own | awk '$1 == "check" && $3 ~ /DBCS_APPEND_THE_RUN/ {print $2}')
check "Collatz CR_2's release names CR_1's as its predecessor" "^$CZR1$" python3 -I -c "import json,sys; print(json.load(open(sys.argv[1]))['predecessor'])" $TMP/releases/$(field release)/release.json
check "the Collatz binding holds each component it binds as a component leaf" "^6$" python3 -I -c "import json,sys; r=json.load(open(sys.argv[1]+'/root.json')); print(sum(1 for m in r['members'] for p in m['parts'] for l in p['leaves'] if l['type']=='component'))" $(at $SNAP $B)
check "the runtime takes no component store: components come only from the snapshot" "is not a flag of run" bash -c "$X/run $(at $SNAP $B) collatz.sequence --caller x --components $W/component_cache --data $TMP/x --evidence $TMP/x --fuel 1 start=7 2>&1 || true"
}

s_address_book() {
OUT=$(python3 -I $T/build.py domain $WM --platform $PL --workspace $W --into $INTO 2>&1)
check "one command builds address_book to an executable snapshot" "^executable snapshot " printf '%s\n' "$OUT"
check "address_book passes every run case end to end" "^21 of 21 cases pass their run" printf '%s\n' "$OUT"
check "address_book is complete on all three measures" "^address_book is complete$" printf '%s\n' "$OUT"
WP=$(field policy) WB=$(field behavior) WBB=$(field binding) WBRUN=$(field run)
WCK=$(printf '%s\n' "$OUT" | awk -v e=$EVID '$1 == "check" {printf "%s/%s.json ", e, $2}')
check "the inspector names what writes a contact" '"operation":"remove_contact","to":"removed","workflow":"address_book::DBWF_REMOVE_CONTACT"' \
  $I $(at $SNAP $WBB) --evidence $EVID --token $TOKEN platform::PBRO_WRITERS_OF identity=address_book::DPOT_CONTACT
check "the inspector names what moves a contact between states" '"by":"remove_contact","from":"active","to":"removed","workflow":"address_book::DBWF_REMOVE_CONTACT"' \
  $I $(at $SNAP $WBB) --evidence $EVID --token $TOKEN platform::PBRO_TRANSITIONS_OF identity=address_book::DPOT_CONTACT
cd $WM
check "address_book components regenerate unchanged" "^same$" bash -c "python3 -I $T/lanes/ledger_to_components.py $WL $TMP/address_book_modules $I $(at $SNAP $G) >/dev/null && for o in $WOPS; do for f in Cargo.toml rust-toolchain.toml src/lib.rs; do cmp -s $WI/\$o/\$f $TMP/address_book_modules/\$o/\$f || exit 1; done; done && echo same"
check "address_book run cases regenerate unchanged" "^same$" bash -c "python3 -I $T/lanes/ledger_to_run_cases.py $WL registry $TMP/address_book_run_cases.json --requests $WCR >/dev/null && cmp -s $TMP/address_book_run_cases.json $WRC && echo same"
# the planted defects: each makes one edit to a generated component, which the runtime must catch
WPL=""
for f in $WM/verification/defects/PLANTED_*.json; do
  N=$(basename $f .json)
  M=$(python3 -I -c "import json,sys; print(json.load(open(sys.argv[1]))['edit']['crate'])" $f)
  check "planted $N builds" "^planted" bash -c "python3 -I $T/tests/plant_component.py $f $WI $TMP/$N && cd $TMP/$N/$M && cargo build -q --target wasm32-unknown-unknown --release"
  WPL="$WPL --planted $f $TMP/$N/$M/target/wasm32-unknown-unknown/release/address_book_$M.wasm"
done
WS=$TMP/address_book_state
wrun() { $X/run $(at $SNAP $WBB) "$@" --data $WS --evidence $TMP/address_book_evidence --fuel $FUEL; }
check "ann signs in, and her account is created" "address_book.sign_in: signed_in" wrun address_book.sign_in --caller ann
check "ann adds Carol" "contact_added .accepted" wrun address_book.add_contact --caller ann "contact_name=Carol" "email_address=carol@example.org"
check "bob, who never signed in, is refused" "refused by address_book::DBTI_LIST_CONTACTS#account" wrun address_book.list_contacts --caller bob
check "ann lists her contacts" "Carol" wrun address_book.list_contacts --caller ann
cp $WS/address_book/records.json $TMP/records.kept
sed -i '' 's/Carol/Mallory/' $WS/address_book/records.json
check "a store changed by hand stops the next run before any step" "differs from its last commit" wrun address_book.list_contacts --caller ann
cp $TMP/records.kept $WS/address_book/records.json
OUT=$($X/run-cases $(at $SNAP $WBB) $WRC --evidence $EVID --fuel $FUEL $WPL 2>&1)
check "address_book run cases pass: earlier requests, store changes, and records with no content" "21 of 21 cases pass" printf '%s\n' "$OUT"
WRUN=$(record_of "$OUT")
check "every address_book check record and run record fits the shape" " 0 misses" bash -c "cd $PL && python3 -I $T/evidence/check_records.py ../../registry $WCK --executions-of $EVID/$WRUN.json"
check "the runtime catches every planted defect" "^6$" bash -c "printf '%s\n' \"\$1\" | grep -c '^ok   the planted defect'" _ "$OUT"
check "no planted defect passes" "^0$" bash -c "printf '%s\n' \"\$1\" | grep -c '^FAIL the planted defect' || true" _ "$OUT"
check "bob signs in, and cannot see Carol" "refused by address_book::DBTI_VIEW_CONTACT#on_record" bash -c "$X/run $(at $SNAP $WBB) address_book.sign_in --caller bob --data $WS --evidence $TMP/address_book_evidence --fuel $FUEL >/dev/null && $X/run $(at $SNAP $WBB) address_book.view_contact --caller bob contact=1 --data $WS --evidence $TMP/address_book_evidence --fuel $FUEL"
check "address_book derivation record reproduces" "^same$" bash -c "cd $WM && python3 -I $T/evidence/registry_to_derivation.py $WL registry $I $(at $SNAP $G) $TMP/DERIVATION_ADDRESS_BOOK.json --cases $WRC --requests $WCR --checks $WCK --runs $EVID/$WBRUN.json >/dev/null && cmp -s $TMP/DERIVATION_ADDRESS_BOOK.json verification/DERIVATION_ADDRESS_BOOK.json && echo same"
}

s_book_library() {
OUT=$(python3 -I $T/build.py domain $BL --platform $PL --workspace $W --into $INTO --package $TMP/releases 2>&1)
check "one command builds book_library to an executable snapshot" "^executable snapshot " printf '%s\n' "$OUT"
check "book_library passes every run case: sameness, lookups, states, filters, links and events" "^40 of 40 cases pass their run" printf '%s\n' "$OUT"
check "book_library is complete on all three measures" "^book_library is complete$" printf '%s\n' "$OUT"
check "each book_library component passes its checks" "^10$" bash -c "printf '%s\n' \"\$1\" | grep -c '^check [0-9a-f]* book_library::DBCS_'" _ "$OUT"
BLB=$(field binding)
BLREL=$(field release)
BLP=$(field policy)
check "book_library behavior defects: an event names its subject (V1), carries typed records its workflow changes (V2), only fields its record types declare (V3), a workflow types its record inputs (I1) and names the record it changes (K10), each ingress path is one command or one event and fills its intent (T1), an event path takes only what its event carries (T2), and a row of its own constitution authorizes it (T3), an event finds its record through the key (C1), a join waits on a state the record can reach (W1), and a deadline waits in a state it can leave (D1)" "24 cases, 0 failed" bash -c "cd $BL && python3 -I $T/tests/change_cases.py $CB registry $SNAP $BLP verification/defects/BEHAVIOR_DEFECTS.json"
br() { op=$1; shift; $X/run $(at $SNAP $BLB) $op --caller ruth --data $TMP/corrected --evidence $TMP/corrected_evidence --fuel $FUEL "$@"; }
br book_library.register_book title=Dune author="Frank Herbert" publication_year=1965 subject="science fiction" barcode=B-9 >/dev/null 2>&1
br book_library.update_bibliographic_information book=1 title="Dune Messiah" author="Frank Herbert" publication_year=1969 subject="science fiction" >/dev/null 2>&1
check "an announced event copies the field its event carries, as it stands at commit" '"fields":\{"title":"Dune Messiah"\}' cat $TMP/corrected/book_library/records.json
check "the log's events carry the platform's event envelope" " 0 problems$" python3 -I $T/evidence/check_envelopes.py $TMP/corrected/book_library/records.json book_library $BLB $PL/registry/platform-behavior/PLATFORM_EVIDENCE/PBEV_LOCAL_UNSIGNED.yaml
BLCK=$(printf '%s\n' "$OUT" | awk -v e=$EVID '$1 == "check" {printf "%s/%s.json ", e, $2}')
check "the book_library release package verifies, runs from an empty folder, traces each artifact and refuses each altered member" "16 cases, 0 failed" python3 -I $T/tests/release_cases.py $I $X/run-cases $TMP/releases/$BLREL --fuel $FUEL
check "book_library ledger checks clean under its laws" "28 of 28 questions answered" python3 -I $T/ledger/check_ledger.py check $BLL --laws $W/pgc-ri2-platforms/registry/platform-policy/KIND_CONTRACT/PPKC_OBJECT_TYPE.md $W/pgc-ri2-platforms/registry/platform-policy/KIND_CONTRACT/PPKC_LINK_TYPE.md $W/pgc-ri2-platforms/registry/platform-policy/KIND_CONTRACT/PPKC_WORKFLOW.md $T/../catalogs/DOMAIN_LEDGER_LAWS.md
check "book_library ledger defects: lookups, filters, links, sameness, events and a masked refusal (K8), and their lookalikes" "20 cases, 0 failed" python3 -I $T/tests/ledger_cases.py $BLL $BL/verification/defects/LEDGER_DEFECTS.json --laws $T/../catalogs/DOMAIN_LEDGER_LAWS.md
check "book_library components regenerate unchanged" "^same$" bash -c "python3 -I $T/lanes/ledger_to_components.py $BLL $TMP/book_library_modules $I $(at $SNAP $G) >/dev/null && for o in $BLOPS; do for f in Cargo.toml rust-toolchain.toml src/lib.rs; do cmp -s $BL/implementation/\$o/\$f $TMP/book_library_modules/\$o/\$f || exit 1; done; done && echo same"
check "book_library run cases regenerate unchanged" "^same$" bash -c "cd $BL && python3 -I $T/lanes/ledger_to_run_cases.py $BLL registry $TMP/book_library_run_cases.json --requests verification/CASE_REQUESTS_BOOK_LIBRARY.md >/dev/null && cmp -s $TMP/book_library_run_cases.json verification/RUN_CASES_BOOK_LIBRARY.json && echo same"
# the planted defects: each makes one edit to a generated component, which a run case must catch
BPL=""
for f in $BL/verification/defects/PLANTED_*.json; do
  N=$(basename $f .json)
  M=$(python3 -I -c "import json,sys; print(json.load(open(sys.argv[1]))['edit']['crate'])" $f)
  check "planted $N builds" "^planted" bash -c "python3 -I $T/tests/plant_component.py $f $BL/implementation $TMP/bl_$N && cd $TMP/bl_$N/$M && cargo build -q --target wasm32-unknown-unknown --release"
  BPL="$BPL --planted $f $TMP/bl_$N/$M/target/wasm32-unknown-unknown/release/book_library_$M.wasm"
done
OUT=$(cd $BL && $X/run-cases $(at $SNAP $BLB) verification/RUN_CASES_BOOK_LIBRARY.json --evidence $EVID --fuel $FUEL $BPL 2>&1)
check "book_library run cases pass: earlier requests, store changes, events, and records with no content" "40 of 40 cases pass" printf '%s\n' "$OUT"
BLRUN=$(record_of "$OUT")
check "every book_library check record and run record fits the shape" " 0 misses" bash -c "cd $PL && python3 -I $T/evidence/check_records.py ../../registry $BLCK --executions-of $EVID/$BLRUN.json"
check "the runtime catches every book_library planted defect" "^3$" bash -c "printf '%s\n' \"\$1\" | grep -c '^ok   the planted defect'" _ "$OUT"
check "no book_library planted defect passes" "^0$" bash -c "printf '%s\n' \"\$1\" | grep -c '^FAIL the planted defect' || true" _ "$OUT"
check "a registration's record names one event, which carries the work, the book and the copy it created" "^book_library::DBEV_BOOK_REGISTERED carries 3 records$" python3 -I -c "import json,sys; from pathlib import Path; a=next(r['determinative']['announced'] for r in map(lambda f: json.loads(f.read_text()), sorted(Path(sys.argv[1]).glob('*.json'))) if 'BOOK_REGISTERED' in str(r.get('determinative', {}).get('announced'))); print(' '.join(e['event'] for e in a), 'carries', len({c['state'] for e in a for c in e['carries']}), 'records')" $EVID
}

# the domain folder holds the latest change request, so the first release builds as it stood: from a
# copy whose registry and proposals start empty. CR_1 then builds in the domain folder itself
s_web_wallet() {
WWC=$TMP/first_release/web_wallet
mkdir -p $WWC/registry $WWC/construction_proposals
rsync -a --exclude target $WW/dossier $WW/implementation $WW/verification $WWC/
OUT=$(python3 -I $T/build.py domain $WWC --platform $PL --workspace $W --into $INTO --package $TMP/releases 2>&1)
check "one command builds web_wallet's first release, the identity subdomain" "^27 of 27 cases pass their run" printf '%s\n' "$OUT"
check "web_wallet's first release is complete on all three measures" "^web_wallet is complete$" printf '%s\n' "$OUT"
WWR0=$(field release)
check "web_wallet's first release verifies, runs from an empty folder and refuses each altered member" "16 cases, 0 failed" python3 -I $T/tests/release_cases.py $I $X/run-cases $TMP/releases/$WWR0 --fuel $FUEL
check "web_wallet's first release carries only what its manifest lists for change request 0" "^CR_0_FULL_DOMAIN_LEDGER_WEB_WALLET.md DOMAIN_DECISIONS_WEB_WALLET.md DOMAIN_LEDGER_TEMPLATE.md MANIFEST_WEB_WALLET.yaml change_requests$" bash -c "LC_ALL=C ls $TMP/releases/$WWR0/requirements | tr '\n' ' ' | sed 's/ $//'"
OUT=$(python3 -I $T/build.py domain $WW --platform $PL --workspace $W --into $INTO --package $TMP/releases --change $WW/dossier/CR_1_DIFF_WEB_WALLET.md --predecessor $TMP/releases/$WWR0 2>&1)
check "web_wallet CR_1 builds the wallet subdomain on the first release" "^executable snapshot " printf '%s\n' "$OUT"
check "web_wallet CR_1 passes every run case, old and new" "^35 of 35 cases pass their run" printf '%s\n' "$OUT"
check "web_wallet CR_1 is complete on all three measures" "^web_wallet is complete$" printf '%s\n' "$OUT"
check "each of web_wallet CR_1's three proposals lists only what changed" "^3$" bash -c "printf '%s\n' \"\$1\" | grep -c '^[346]\. the [a-z]* changes [0-9]* artifacts'" _ "$OUT"
check "web_wallet CR_1 equals its full ledger built from scratch, apart from the chain" "^7\. from scratch: the same executable snapshot, apart from the chain$" printf '%s\n' "$OUT"
check "the address comes from a transform a developer wrote, checked against the run cases" "^check [0-9a-f]* web_wallet::DBCT_DERIVE_THE_ADDRESS$" printf '%s\n' "$OUT"
check "create_wallet reads the user across subdomains, and changes only its own" "^reads: \[web_wallet::DPOT_USER\]$" bash -c "grep -o 'reads: .*' $WW/registry/domain-behavior/WORKFLOW/DBWF_CREATE_WALLET.yaml"
WWB=$(field binding)
$I $(at $SNAP $WWB) --evidence $EVID --token $TOKEN platform::PBRO_OPERATIONS system=web_wallet > $TMP/ww_atoms.json 2>&1
check "the atom view puts each atom under its subdomain, and marks create_wallet's read of the user across subdomains" "^identity 4, wallet 1; across: DBWF_CREATE_WALLET reads DPOT_USER$" python3 -I -c "import json,sys; rows=json.load(open(sys.argv[1]))['operations']; n=lambda i: i.split('::')[1]; sd=sorted({n(r['subdomain']) for r in rows}); print(', '.join(s.removeprefix('DPSD_').lower() + ' ' + str(sum(n(r['subdomain']) == s for r in rows)) for s in sd) + '; across: ' + '; '.join(n(r['workflow']) + ' reads ' + ', '.join(map(n, r['reads_across'])) for r in rows if r['reads_across']))" $TMP/ww_atoms.json
WWREL=$(field release)
WWCK=$(own | awk -v e=$EVID '$1 == "check" {printf "%s/%s.json ", e, $2}')
check "web_wallet CR_1's release names the first as its predecessor" "^$WWR0$" python3 -I -c "import json,sys; print(json.load(open(sys.argv[1]))['predecessor'])" $TMP/releases/$WWREL/release.json
check "web_wallet's release chain verifies, and refuses a past release altered or left out" "18 cases, 0 failed" python3 -I $T/tests/release_cases.py $I $X/run-cases $TMP/releases/$WWREL --fuel $FUEL
check "the inspector renders each artifact's reading view from the release, as the authoring tool writes it, and the package holds none (D63)" "^[0-9]+ views, 0 failed$" python3 -I $T/tests/view_cases.py $I $TMP/releases/$WWREL
# CR_2: an accepted user who gave a public key gets a wallet at once, through an event path (plan 2b)
OUT=$(python3 -I $T/build.py domain $WW --platform $PL --workspace $W --into $INTO --package $TMP/releases --change $WW/dossier/CR_2_DIFF_WEB_WALLET.md --predecessor $TMP/releases/$WWREL 2>&1)
check "web_wallet CR_2 lets an accepted user's wallet open at once, and passes every run case, old and new" "^38 of 38 cases pass their run" printf '%s\n' "$OUT"
check "web_wallet CR_2 is complete on all three measures" "^web_wallet is complete$" printf '%s\n' "$OUT"
check "web_wallet CR_2 equals its full ledger built from scratch, apart from the chain" "^7\. from scratch: the same executable snapshot, apart from the chain$" printf '%s\n' "$OUT"
check "create_wallet starts on user accepted, under a standing policy of web_wallet's constitution (T3)" "^authorized_by: \{constitution: web_wallet::DPCN_WEB_WALLET, requirement: WW-[0-9]+\}$" bash -c "grep -o 'authorized_by: .*' $WW/registry/domain-behavior/TRANSPORT_INGRESS/DBTI_CREATE_WALLET.yaml"
WWB=$(field binding)
WWREL=$(field release)
WWCK=$(own | awk -v e=$EVID '$1 == "check" {printf "%s/%s.json ", e, $2}')
# CR_3: other members of the federation may hear that a user is accepted (plan 3c)
OUT=$(python3 -I $T/build.py domain $WW --platform $PL --workspace $W --into $INTO --package $TMP/releases --change $WW/dossier/CR_3_DIFF_WEB_WALLET.md --predecessor $TMP/releases/$WWREL 2>&1)
check "web_wallet CR_3 publishes user accepted, and passes every run case, old and new" "^38 of 38 cases pass their run" printf '%s\n' "$OUT"
check "web_wallet CR_3 is complete on all three measures" "^web_wallet is complete$" printf '%s\n' "$OUT"
check "web_wallet CR_3 equals its full ledger built from scratch, apart from the chain" "^7\. from scratch: the same executable snapshot, apart from the chain$" printf '%s\n' "$OUT"
check "user accepted is published to the federation" "^  published: true$" grep -x '  published: true' $WW/registry/domain-behavior/DOMAIN_EVENT/DBEV_USER_ACCEPTED.yaml
WWREL=$(field release)
# CR_4: the wallet claims authority, accepts regression_suite, and forgets a person (plan 3g)
OUT=$(python3 -I $T/build.py domain $WW --platform $PL --workspace $W --into $INTO --package $TMP/releases --change $WW/dossier/CR_4_DIFF_WEB_WALLET.md --predecessor $TMP/releases/$WWREL 2>&1)
check "web_wallet CR_4 forgets a user, and passes every run case, old and new" "^42 of 42 cases pass their run" printf '%s\n' "$OUT"
check "web_wallet CR_4 is complete on all three measures" "^web_wallet is complete$" printf '%s\n' "$OUT"
check "web_wallet CR_4 equals its full ledger built from scratch, apart from the chain" "^7\. from scratch: the same executable snapshot, apart from the chain$" printf '%s\n' "$OUT"
check "the wallet's own authority governs its artifacts, constituted by the domains authority" "^constituted_by: platform::PPAU_DOMAINS authority: web_wallet::DPAU_WEB_WALLET$" bash -c "echo \$(grep -o 'constituted_by: .*' $WW/registry/domain-policy/DOMAIN_AUTHORITY/DPAU_WEB_WALLET.yaml) \$(grep -m1 -o 'authority: .*' $WW/registry/domain-policy/DOMAIN_PROFILE/DPNP_WEB_WALLET.yaml)"
check "the user's names and email address are each erased by forget_user (P1)" "^4$" bash -c "grep -c 'erased_by: forget_user' $WW/registry/domain-policy/OBJECT_TYPE/DPOT_USER.yaml"
check "user forgotten carries the user's identifier and no erased field (V4)" "^  carries:$" bash -c "grep -q 'with:' $WW/registry/domain-behavior/DOMAIN_EVENT/DBEV_USER_FORGOTTEN.yaml || grep -x '  carries:' $WW/registry/domain-behavior/DOMAIN_EVENT/DBEV_USER_FORGOTTEN.yaml"
WWB=$(field binding)
WWREL=$(field release)
check "construction seals one successor in web_wallet's chain, and refuses a second head" "2 cases, 0 failed" python3 -I $T/tests/head_cases.py $CB $WW $SNAP $W/component_cache WEB_WALLET_POLICY registry/domain-policy/DOMAIN_CONSTITUTION/DPCN_WEB_WALLET.yaml "needs nothing more to hold a wallet" "may hold a wallet at once"
check "web_wallet's ledger checks clean under its laws" "28 of 28 questions answered" python3 -I $T/ledger/check_ledger.py check $WWL --laws $W/pgc-ri2-platforms/registry/platform-policy/KIND_CONTRACT/PPKC_OBJECT_TYPE.md $W/pgc-ri2-platforms/registry/platform-policy/KIND_CONTRACT/PPKC_LINK_TYPE.md $W/pgc-ri2-platforms/registry/platform-policy/KIND_CONTRACT/PPKC_WORKFLOW.md $T/../catalogs/DOMAIN_LEDGER_LAWS.md
check "web_wallet ledger defects: computations, finds across subdomains, links, unique fields, patterns, the event paths and joins of O-6, the key an event fills (C1), the deadlines of O-7, and their lookalikes" "35 cases, 0 failed" python3 -I $T/tests/ledger_cases.py $WWL $WW/verification/defects/LEDGER_DEFECTS.json
check "web_wallet components regenerate unchanged" "^same$" bash -c "python3 -I $T/lanes/ledger_to_components.py $WWL $TMP/web_wallet_modules $I $(at $SNAP $G) >/dev/null && for o in $WWOPS; do for f in Cargo.toml rust-toolchain.toml src/lib.rs; do cmp -s $WW/implementation/\$o/\$f $TMP/web_wallet_modules/\$o/\$f || exit 1; done; done && echo same"
check "web_wallet run cases regenerate unchanged" "^same$" bash -c "cd $WW && python3 -I $T/lanes/ledger_to_run_cases.py $WWL registry $TMP/web_wallet_run_cases.json --requests verification/CASE_REQUESTS_WEB_WALLET.md >/dev/null && cmp -s $TMP/web_wallet_run_cases.json verification/RUN_CASES_WEB_WALLET.json && echo same"
WPL2=""
for f in $WW/verification/defects/PLANTED_*.json; do
  N=$(basename $f .json)
  M=$(python3 -I -c "import json,sys; print(json.load(open(sys.argv[1]))['edit']['crate'])" $f)
  check "planted $N builds" "^planted" bash -c "python3 -I $T/tests/plant_component.py $f $WW/implementation $TMP/ww_$N && cd $TMP/ww_$N/$M && cargo build -q --target wasm32-unknown-unknown --release"
  WPL2="$WPL2 --planted $f $TMP/ww_$N/$M/target/wasm32-unknown-unknown/release/web_wallet_$M.wasm"
done
OUT=$(cd $WW && $X/run-cases $(at $SNAP $WWB) verification/RUN_CASES_WEB_WALLET.json --evidence $EVID --fuel $FUEL $WPL2 2>&1)
check "web_wallet run cases pass with its planted components beside them" "42 of 42 cases pass" printf '%s\n' "$OUT"
WWRUN=$(record_of "$OUT")
check "every web_wallet check record and run record fits the shape" " 0 misses" bash -c "cd $PL && python3 -I $T/evidence/check_records.py ../../registry $WWCK --executions-of $EVID/$WWRUN.json"
check "the runtime catches every web_wallet planted defect" "^3$" bash -c "printf '%s\n' \"\$1\" | grep -c '^ok   the planted defect'" _ "$OUT"
check "no web_wallet planted defect passes" "^0$" bash -c "printf '%s\n' \"\$1\" | grep -c '^FAIL the planted defect' || true" _ "$OUT"
}

# web_shop: a shop built to test waiting (plan 2c). Shipping listens for an order's payment and its
# pick, and its join takes only a picked unit. An order left unpaid for an hour cancels itself through
# a deadline path. Each standing policy is a row of the shop's own constitution
s_web_shop() {
SHC=$TMP/first_release/web_shop
mkdir -p $SHC/registry $SHC/construction_proposals
rsync -a --exclude target $SH/dossier $SH/implementation $SH/verification $SHC/
OUT=$(python3 -I $T/build.py domain $SHC --platform $PL --workspace $W --into $INTO --package $TMP/releases 2>&1)
check "one command builds web_shop from its signed CR_0, and every run case passes, the join's deliveries among them" "^28 of 28 cases pass their run" printf '%s\n' "$OUT"
check "web_shop is complete on all three measures" "^web_shop is complete$" printf '%s\n' "$OUT"
check "all eight web_shop components pass their checks" "^8$" bash -c "printf '%s\n' \"\$1\" | awk '\$1 == \"check\" && \$3 ~ /^web_shop::DBCS_/ {print \$3}' | sort -u | wc -l | tr -d ' '" _ "$OUT"
SHREL=$(field release)
check "web_shop's release verifies, runs from an empty folder and refuses each altered member" "16 cases, 0 failed" python3 -I $T/tests/release_cases.py $I $X/run-cases $TMP/releases/$SHREL --fuel $FUEL
# CR_1: the shop records each user the wallet accepts, and publishes order shipped (plan 3c, 3d)
OUT=$(python3 -I $T/build.py domain $SHC --platform $PL --workspace $W --into $INTO --package $TMP/releases --change $SHC/dossier/CR_1_DIFF_WEB_SHOP.md --predecessor $TMP/releases/$SHREL 2>&1)
check "web_shop CR_1 records a customer, and passes every run case, old and new" "^32 of 32 cases pass their run" printf '%s\n' "$OUT"
check "web_shop CR_1 is complete on all three measures" "^web_shop is complete$" printf '%s\n' "$OUT"
check "web_shop CR_1 equals its full ledger built from scratch, apart from the chain" "^7\. from scratch: the same executable snapshot, apart from the chain$" printf '%s\n' "$OUT"
check "record_customer's component passes its checks" "^check [0-9a-f]{64} web_shop::DBCS_RECORD_CUSTOMER$" printf '%s\n' "$OUT"
SHREL=$(field release)
# CR_2: the shop claims authority, and accepts regression_suite (plan 3g)
OUT=$(python3 -I $T/build.py domain $SHC --platform $PL --workspace $W --into $INTO --package $TMP/releases --change $SHC/dossier/CR_2_DIFF_WEB_SHOP.md --predecessor $TMP/releases/$SHREL 2>&1)
check "web_shop CR_2 claims authority and accepts the federation, and passes every run case" "^32 of 32 cases pass their run" printf '%s\n' "$OUT"
check "web_shop CR_2 equals its full ledger built from scratch, apart from the chain" "^7\. from scratch: the same executable snapshot, apart from the chain$" printf '%s\n' "$OUT"
SHB=$(field binding)
SHREL=$(field release)
rsync -a --delete $SHC/registry/ $SH/registry/
rsync -a --delete $SHC/construction_proposals/ $SH/construction_proposals/
cp $SHC/verification/RUN_CASES_WEB_SHOP.json $SHC/verification/DERIVATION_WEB_SHOP.json $SH/verification/
for o in $SHOPS; do mkdir -p $SH/implementation/$o/src; for f in Cargo.toml rust-toolchain.toml src/lib.rs; do cp $SHC/implementation/$o/$f $SH/implementation/$o/$f; done; done
check "user accepted starts record_customer through a member event path from web_wallet, under a row of web_shop's own constitution (T3)" "^authorizes: \{operation: record_customer, on_event: user_accepted, from: web_wallet\}$" bash -c "grep -q '^    - member_event:' $SH/registry/domain-behavior/TRANSPORT_INGRESS/DBTI_RECORD_CUSTOMER.yaml && grep -o 'authorizes: .*from: web_wallet}' $SH/registry/domain-policy/DOMAIN_CONSTITUTION/DPCN_WEB_SHOP.yaml"
check "shipping joins on the unit's stage: each of its two event paths takes only a picked unit (W1)" "^2$" bash -c "grep -c 'when: {carried: unit, in: \[picked\]}' $SH/registry/domain-behavior/TRANSPORT_INGRESS/DBTI_SHIP_ORDER.yaml"
check "an unpaid order waits an hour on cancel_order's deadline path, under a row of web_shop's constitution (D1, T3)" "^on_deadline: \{record: unit, state: ordered\}$" bash -c "grep -q '^        after: 3600$' $SH/registry/domain-behavior/TRANSPORT_INGRESS/DBTI_CANCEL_ORDER.yaml && grep -o 'on_deadline: .*' $SH/registry/domain-policy/DOMAIN_CONSTITUTION/DPCN_WEB_SHOP.yaml"
check "web_shop's ledger checks clean under its laws" "28 of 28 questions answered" python3 -I $T/ledger/check_ledger.py check $SHL --laws $W/pgc-ri2-platforms/registry/platform-policy/KIND_CONTRACT/PPKC_OBJECT_TYPE.md $W/pgc-ri2-platforms/registry/platform-policy/KIND_CONTRACT/PPKC_LINK_TYPE.md $W/pgc-ri2-platforms/registry/platform-policy/KIND_CONTRACT/PPKC_WORKFLOW.md $T/../catalogs/DOMAIN_LEDGER_LAWS.md
check "web_shop components regenerate unchanged" "^same$" bash -c "python3 -I $T/lanes/ledger_to_components.py $SHL $TMP/web_shop_modules $I $(at $SNAP $G) >/dev/null && for o in $SHOPS; do for f in Cargo.toml rust-toolchain.toml src/lib.rs; do cmp -s $SH/implementation/\$o/\$f $TMP/web_shop_modules/\$o/\$f || exit 1; done; done && echo same"
}

# The chain builds in a copy whose registry and proposals start empty, so the live folder's later
# artifacts never meet an earlier CR, in either mode. Each later CR holds only its change, and each
# change build proves it equals its full ledger built from scratch. The copy's generated folders and
# component sources then replace the live ones: --clean refills them, and the default mode writes the
# same bytes back
s_web_mail() {
WMC0=$TMP/first_release/web_mail
mkdir -p $WMC0/registry $WMC0/construction_proposals
rsync -a --exclude target $WMC/dossier $WMC/implementation $WMC/verification $WMC0/
OUT=$(python3 -I $T/build.py domain $WMC0 --platform $PL --workspace $W --into $INTO --package $TMP/releases 2>&1)
check "one command builds web_mail's first release, list inbox" "^9 of 9 cases pass their run" printf '%s\n' "$OUT"
check "web_mail's first release is complete on all three measures" "^web_mail is complete$" printf '%s\n' "$OUT"
WMREL=$(field release)
check "a second build reproduces the release identity" "^same$" bash -c "mkdir -p $TMP/again && python3 -I $T/build.py domain $WMC0 --platform $PL --workspace $W --into $TMP/again --package $TMP/releases_again 2>&1 | grep -qx 'release $WMREL' && echo same"
for c in "1:open, mark and send a message:34" "2:each event states its meaning:34" "3:a new contact in the address book gets an introduction:34" "4:each shipped order sends the shopkeeper a notice:34" "5:the federation regression_suite may compose the domain:34"; do
  n=${c%%:*} rest=${c#*:} what=${rest%:*} cases=${rest##*:}
  SCR=""
  [ $n = 5 ] && SCR="--scratch $TMP/web_mail_scratch"
  OUT=$(python3 -I $T/build.py domain $WMC0 --platform $PL --workspace $W --into $INTO --package $TMP/releases --change $WMC0/dossier/CR_${n}_DIFF_WEB_MAIL.md --predecessor $TMP/releases/$WMREL $SCR 2>&1)
  check "web_mail CR_$n, $what, passes every run case, old and new" "^$cases of $cases cases pass their run" printf '%s\n' "$OUT"
  check "web_mail CR_$n is complete on all three measures" "^web_mail is complete$" printf '%s\n' "$OUT"
  check "web_mail CR_$n equals its full ledger built from scratch, apart from the chain" "^7\. from scratch: the same executable snapshot, apart from the chain$" printf '%s\n' "$OUT"
  WMREL=$(field release)
done
rsync -a --delete $WMC0/registry/ $WMC/registry/
rsync -a --delete $WMC0/construction_proposals/ $WMC/construction_proposals/
cp $WMC0/verification/RUN_CASES_WEB_MAIL.json $WMC0/verification/DERIVATION_WEB_MAIL.json $WMC/verification/
for o in $WMOPS; do for f in Cargo.toml rust-toolchain.toml src/lib.rs; do cp $WMC0/implementation/$o/$f $WMC/implementation/$o/$f; done; done
check "all four web_mail components pass their checks" "^4$" bash -c "printf '%s\n' \"\$1\" | awk '\$1 == \"check\" && \$3 ~ /^web_mail::DBCS_/ {print \$3}' | sort -u | wc -l | tr -d ' '" _ "$OUT"
WMB=$(field binding)
check "web_mail's release chain verifies, and refuses a past release altered or left out" "18 cases, 0 failed" python3 -I $T/tests/release_cases.py $I $X/run-cases $TMP/releases/$WMREL --fuel $FUEL
# the behavior defects judge against the policy the from-scratch build sealed on the genesis
WMSP=$(printf '%s\n' "$OUT" | awk '/ from scratch, from /{on=1} on && $1 == "policy" {print $2; exit}')
check "web_mail behavior defects: each side effect asks what its door declares, reads the domain secret exactly when it imports keyed_hash, each name mirrors its reference (N1), each workflow owns its contracts, announces one event (E1), and runs at least one rule in each check step (K9)" "11 cases, 0 failed" bash -c "cd $WMC && python3 -I $T/tests/change_cases.py $CB registry $TMP/web_mail_scratch/store/snapshots $WMSP verification/defects/BEHAVIOR_DEFECTS.json"
check "web_mail ledger checks clean under its laws" "28 of 28 questions answered" python3 -I $T/ledger/check_ledger.py check $WML
check "web_mail components regenerate unchanged" "^same$" bash -c "python3 -I $T/lanes/ledger_to_components.py $WML $TMP/web_mail_modules $I $(at $SNAP $G) >/dev/null && for o in $WMOPS; do for f in Cargo.toml rust-toolchain.toml src/lib.rs; do cmp -s $WMC/implementation/\$o/\$f $TMP/web_mail_modules/\$o/\$f || exit 1; done; done && echo same"
check "web_mail run cases regenerate unchanged" "^same$" bash -c "cd $WMC && python3 -I $T/lanes/ledger_to_run_cases.py $WML registry $TMP/web_mail_run_cases.json >/dev/null && cmp -s $TMP/web_mail_run_cases.json verification/RUN_CASES_WEB_MAIL.json && echo same"
check "a web_mail list reads the inbox through the observing door" '"serves":"observe_external"' \
  $I $(at $SNAP $WMB) --evidence $EVID --token $TOKEN platform::PBRO_ARTIFACT_BY_IDENTITY identity=platform::PBCS_OBSERVE_EXTERNAL
# the web_mail page: first start, then the inbox, a message, a mark and a send, against a stand-in
PORT=7897
cat > $TMP/mailbox.json <<'JSON'
{"inbox": [{"from": "Ann <ann@example.org>", "to": "owner@example.org", "subject": "Lunch on Friday", "date": "Mon, 2 Mar 2026 10:00:00 +0000", "text": "Shall we meet at noon?"}]}
JSON
$X/serve $(at $SNAP $WMB) --data $TMP/mail_state --evidence $TMP/mail_evidence --fuel $FUEL --port $PORT >$TMP/serve_web_mail.log 2>&1 &
SERVER=$!
for _ in 1 2 3 4 5 6 7 8 9 10; do curl -s -o /dev/null http://127.0.0.1:$PORT/ && break; sleep 0.3; done
check "the web_mail page serves its own snapshot" "serving snapshot $WMB" cat $TMP/serve_web_mail.log
check "at first start the page asks for the mailbox" "App password" curl -s http://127.0.0.1:$PORT/
check "the setup page refuses a password that is no app password" "Gmail takes an app password" curl -s --data-urlencode name=Me --data-urlencode address=me@example.org --data-urlencode password=short1234 http://127.0.0.1:$PORT/setup
check "a refused setup writes no secrets file" "^none$" bash -c "[ -f $TMP/mail_state/web_mail/mailbox.secrets ] && echo written || echo none"
$X/stand-in $TMP/mailbox.json --secrets $TMP/mail_state/web_mail/mailbox.secrets >$TMP/stand_in.log 2>&1 &
STANDIN=$!
for _ in 1 2 3 4 5 6 7 8 9 10; do [ -f $TMP/mail_state/web_mail/mailbox.secrets ] && break; sleep 0.3; done
check "the inbox lists Ann's message as unread" '<tr class="unread"><td>Ann &lt;ann@example.org&gt;</td>' curl -s http://127.0.0.1:$PORT/
check "a message shows its text" "<pre>Shall we meet at noon" curl -s "http://127.0.0.1:$PORT/message?message=1"
mpost() { curl -s --data-urlencode "operation=$1" --data-urlencode "caller=mailbox owner" "${@:2}" http://127.0.0.1:$PORT/run; }
check "marking it read is accepted" "<strong>Message marked</strong>" mpost web_mail.mark_message --data-urlencode in.message=1 --data-urlencode in.mark=read
check "marking it read again changes nothing" "No change: the message already has that mark." mpost web_mail.mark_message --data-urlencode in.message=1 --data-urlencode in.mark=read
check "a message is sent" "<strong>Message sent</strong>" mpost web_mail.send_message --data-urlencode in.to=friend@example.org --data-urlencode in.subject=Hi --data-urlencode "in.text=Hello there"
check "no web_mail record holds message content" "^0$" bash -c "grep -l 'Shall we meet\|Lunch on Friday\|Hello there\|friend@example.org' $TMP/mail_evidence/*.json | wc -l | tr -d ' '"
kill $SERVER $STANDIN 2>/dev/null
wait $SERVER $STANDIN 2>/dev/null
}

s_collatz_event() {
# a copy of Collatz whose one operation announces an event
EV=$TMP/with_event/collatz_conjecture
mkdir -p $EV/registry $EV/construction_proposals
rsync -a --exclude target $D/dossier $D/implementation $D/verification $EV/
printf -- '- operation: compute sequence\n  event: sequence computed\n  carries: []\n' > $TMP/event.yaml
python3 -I $T/tests/answer.py set $EV/dossier/CR_0_FULL_DOMAIN_LEDGER_COLLATZ_CONJECTURE.md $EV/dossier/DOMAIN_DECISIONS_COLLATZ_CONJECTURE.md O-4 $TMP/event.yaml >/dev/null
OUT=$(python3 -I $T/build.py domain $EV --platform $PL --workspace $W --into $TMP/with_event_into 2>&1)
check "a domain with one operation announces an event, and passes every run case" "^24 of 24 cases pass their run" printf '%s\n' "$OUT"
check "its run records name the event" "^announced$" python3 -I -c "import json,sys; from pathlib import Path; print('announced' if any('DBEV_SEQUENCE_COMPUTED' in str(json.loads(f.read_text()).get('determinative', {}).get('announced')) for f in Path(sys.argv[1]).glob('*.json')) else 'none')" $TMP/with_event_into/evidence
}

s_web_wallet_changes() {
# web_wallet: a change request drafted before a platform change points at the release again
mkdir -p $TMP/ww_rebase
python3 -I -c "import re,sys; from pathlib import Path; t=Path(sys.argv[1]).read_text(); Path(sys.argv[2]).write_text(re.sub(r'(· baseline \x60)[0-9a-f]{64}', r'\g<1>' + '0'*64, t))" $WW/dossier/CR_1_DIFF_WEB_WALLET.md $TMP/ww_rebase/CR_1_DIFF_WEB_WALLET.md
check "rebase points web_wallet CR_1 at its predecessor release, and changes nothing else" "^same$" bash -c "python3 -I $T/ledger/check_ledger.py rebase $TMP/ww_rebase/CR_1_DIFF_WEB_WALLET.md $WW/dossier/CR_0_FULL_DOMAIN_LEDGER_WEB_WALLET.md $TMP/releases/$WWR0 >/dev/null && cmp -s $TMP/ww_rebase/CR_1_DIFF_WEB_WALLET.md $WW/dossier/CR_1_DIFF_WEB_WALLET.md && echo same"
# web_wallet: a change request that renames the user-rejected event, in a copy of the store
RW=$TMP/removal/web_wallet RWI=$TMP/ww_removal_into
mkdir -p $RW $RWI && cp -R $SNAP $EVID $RWI/
rsync -a --exclude target $WW/dossier $WW/implementation $WW/verification $WW/registry $WW/construction_proposals $RW/
python3 -I -c "import sys; sys.path.insert(0, sys.argv[1]); import ledger; from pathlib import Path; print(ledger.questions(Path(sys.argv[2]))['O-4']['raw'].replace('event: user rejected', 'event: user turned down').rstrip())" $T/lib $RW/dossier/CR_4_FULL_DOMAIN_LEDGER_WEB_WALLET.md > $TMP/ww_renamed.yaml
WWH1=$(python3 -I -c "import json,sys; print(json.load(open(sys.argv[1]))['head'])" $TMP/releases/$WWREL/release.json)
python3 -I $T/tests/answer.py diff $RW/dossier/CR_4_FULL_DOMAIN_LEDGER_WEB_WALLET.md $RW/dossier/DOMAIN_DECISIONS_WEB_WALLET.md O-4 $TMP/ww_renamed.yaml RENAMED_REJECTION $WWH1 >/dev/null
OUT=$(python3 -I $T/build.py domain $RW --platform $PL --workspace $W --into $RWI --package $TMP/releases --change $RW/dossier/CR_5_DIFF_RENAMED_REJECTION.md --predecessor $TMP/releases/$WWREL 2>&1)
check "a web_wallet change request renames an event: it adds the new event, points the workflow at it, and removes the old one" "^4. the behavior changes 2 artifacts and removes 1$" printf '%s\n' "$OUT"
check "web_wallet's release after the rename passes every run case" "^42 of 42 cases pass their run" printf '%s\n' "$OUT"
check "web_wallet's release after the rename is complete" "^web_wallet is complete$" printf '%s\n' "$OUT"
WWR2=$(field release)
check "web_wallet's release after the rename verifies down its chain, and lists the removed event as changed" "^verified web_wallet::DBEV_USER_REJECTED$" bash -c "$I --release $TMP/releases/$WWR2 >/dev/null && python3 -I -c \"import json,sys; r=json.load(open(sys.argv[1])); print('verified', next(c for c in r['changed'] if c.endswith('DBEV_USER_REJECTED')))\" $TMP/releases/$WWR2/release.json"
WWH2=$(python3 -I -c "import json,sys; print(json.load(open(sys.argv[1]))['head'])" $TMP/releases/$WWR2/release.json)
mkdir -p $TMP/ww_removes
for case in "an event a workflow still announces|web_wallet::DBEV_USER_ACCEPTED|matches no identity" "a platform artifact|platform::PPKC_WORKFLOW|may not remove" "an artifact the baseline lacks|web_wallet::DBEV_NEVER_THERE|does not hold"; do
  IFS='|' read -r what gone says <<< "$case"
  printf 'proposal: REMOVE\nname: web_wallet.5@local_unsigned.0\nbaseline: %s\nproposed_by: domain_designer\nclosure:\n  claimed_profile: platform::PPNP_LOCAL_UNSIGNED\n  policy: []\ncandidates: []\nremoves:\n  - %s\n' $WWH2 $gone > $TMP/ww_removes/P.yaml
  check "construction refuses to remove from web_wallet $what" "$says" bash -c "cd $TMP/ww_removes && $CB P.yaml --snapshots $RWI/snapshots --evidence $TMP/ww_removes/evidence; true"
done
check "web_wallet's release identity is published as a signed tag the owner makes" "tag -s release/web_wallet/cr-5 " python3 -I $T/release/package_to_tag.py $TMP/releases/$WWR2 $W/pgc-ri2-domains
}

s_signed() {
SF=$W/pgc-ri2-platforms/platforms/signed_federated
PM=$TMP/promoted/web_wallet
mkdir -p $PM/registry $PM/construction_proposals
rsync -a --exclude target $WW/dossier $WW/implementation $WW/verification $PM/
OUT=$(python3 -I $T/build.py domain $PM --platform $SF --workspace $W --into $TMP/signed 2>&1)
check "web_wallet's first release builds on the signed platform, and passes every run case" "^27 of 27 cases pass their run" printf '%s\n' "$OUT"
check "the promoted release is complete on all three measures" "^web_wallet is complete$" printf '%s\n' "$OUT"
PBN=$(field binding)
PB=$(at $TMP/signed/snapshots $PBN)
check "every snapshot on the signed platform carries the operator's signature" "^6$" bash -c "ls $TMP/signed/snapshots/signatures | grep -c '\.json$'"
check "promotion keeps every component, and every artifact but the profile it claims and the bindings' check records" "^DERB_ACCEPT_USER DERB_LIST_USERS DERB_REGISTER_NEW_USER DERB_REJECT_USER DERB_WORK_OUT_THE_HANDLE_AND_THE_FINGERPRINTS DPNP_WEB_WALLET$" bash -c "diff -rq -x target $WWC/implementation $PM/implementation >/dev/null && diff -rq $WWC/registry $PM/registry | awk '{print \$2}' | xargs -n1 basename | sed 's/\.yaml$//' | sort | tr '\n' ' ' | sed 's/ $//'"
check "a node with no trusted key runs nothing from a signed snapshot" "give --trust" bash -c "$X/run-cases $PB $PM/verification/RUN_CASES_WEB_WALLET.json --evidence $TMP/signed_runs --fuel $FUEL 2>&1; true"
$CB --keygen $TMP/other_operator >/dev/null
check "a node that trusts another key refuses the snapshot" "the verifier trusts" bash -c "$X/run-cases $PB $PM/verification/RUN_CASES_WEB_WALLET.json --evidence $TMP/signed_runs --fuel $FUEL --trust $TMP/other_operator.pub 2>&1; true"
check "acceptance verifies the signature against the trusted key" "^accepted snapshot" bash -c "$CB --accept $PB --trust $TMP/signed/data/keys/signed_federated.pub | tail -1"
check "acceptance refuses a signed snapshot without a trusted key" "give --trust" bash -c "$CB --accept $PB; true"
mkdir -p $TMP/forged/snapshots && cp -R $TMP/signed/snapshots/. $TMP/forged/snapshots/ && python3 -I -c "import json,sys; p=sys.argv[1]; s=json.load(open(p)); s['signature']=s['signature'][::-1]; open(sys.argv[2],'w').write(json.dumps(s, separators=(',',':'), sort_keys=True))" $TMP/signed/snapshots/signatures/$PBN.json $TMP/forged/snapshots/signatures/$PBN.json
check "acceptance refuses a signature that does not hold" "does not hold" bash -c "$CB --accept $(at $TMP/forged/snapshots $PBN) --trust $TMP/signed/data/keys/signed_federated.pub; true"
CZ=$TMP/promoted/collatz_conjecture
mkdir -p $CZ/registry $CZ/construction_proposals
rsync -a --exclude target $D/dossier $D/implementation $D/verification $CZ/
check "a domain that needs a capability the platform lacks is refused before anything runs" "imports mutate_external, and 0 platform capabilities serve it" bash -c "python3 -I $T/build.py domain $CZ --platform $SF --workspace $W --into $TMP/signed_collatz 2>&1; true"
}

# The listener (plan 2b, paper 04 sections 5 to 7). web_wallet's CR_2 lets accepting a user who
# gave a public key open the user's wallet at once: user accepted starts create_wallet through an
# event path, under a standing policy of web_wallet's constitution. The proving case runs the chain
# end to end, survives a replay and a repeat delivery, parks a delivery that stops and releases it,
# and names each authority in the run records.
s_listener() {
K1=79BE667EF9DCBBAC55A06295CE870B07029BFCDB2DCE28D959F2815B16F81798483ADA7726A3C4655DA4FBFC0E1108A8FD17B448A68554199C47D08FFB10D4B8
K2=C6047F9441ED7D6D3045406E95C07CD85C778E4B8CEF3CA7ABAC09B95C709EE51AE168FEA63DC339A3C58419466CEAEEF7F632653266D0E1236431A950CFE52A
LD=$TMP/listener_data LE=$TMP/listener_evidence
mkdir -p $LD/platform/secrets && cp $INTO/data/platform/secrets/web_wallet.secret $LD/platform/secrets/
lrun() { d=$1; shift; $X/run $(at $SNAP $WWB) "$@" --data $d --evidence $LE; }
reg() { lrun $1 web_wallet.register_new_user --caller visitor --fuel $FUEL first_name=$2 last_name=$3 email_address=$4 public_key=$5 | awk '$1 == "id:" {print $2}'; }
ADA=$(reg $LD Ada Lovelace ada@example.com $K2)
OUT=$(lrun $LD web_wallet.accept_user --caller "compliance officer" --fuel $FUEL user=$ADA "grounds=Documents checked" 2>&1)
check "accepting a user who gave a public key starts create_wallet, which opens the wallet" "^web_wallet.create_wallet: wallet_created \(accepted\)$" bash -c "printf '%s\n' \"\$1\" | grep -q '^delivered an event to web_wallet::DBWF_CREATE_WALLET$' && printf '%s\n' \"\$1\"" _ "$OUT"
DREC=$(printf '%s\n' "$OUT" | awk '$1 == "record" {r=$2} END {print r}')
check "the delivered run's record names its trigger, the event that caused it, and the standing policy that authorized it" "^event [0-9a-f]{64} web_wallet::DPCN_WEB_WALLET#WW-[0-9]+ holds$" python3 -I -c "import json,sys; r=json.load(open(sys.argv[1]))['determinative']; pol=[(x['rule'], x['result']) for x in r['results'] if '#WW-' in x['rule']]; print(r['trigger'], r['cause'], *pol[0])" $LE/$DREC.json
EVA=$(python3 -I -c "import json,sys; s=json.load(open(sys.argv[1])); print([e['event_id'] for x in s['log'] for e in x.get('announced', []) if e['event'].endswith('DBEV_USER_ACCEPTED')][0])" $LD/web_wallet/records.json)
check "the wallet's event names the acceptance as its cause, and keeps its correlation" "^caused by the acceptance$" python3 -I -c "import json,sys; s=json.load(open(sys.argv[1])); ev=[e for x in s['log'] for e in x.get('announced', [])]; a=[e for e in ev if e['event'].endswith('USER_ACCEPTED')][0]; w=[e for e in ev if e['event'].endswith('WALLET_CREATED')][0]; print('caused by the acceptance' if (w['trigger'], w['causation_id'], w['correlation_id']) == ('event', a['event_id'], a['correlation_id']) else w)" $LD/web_wallet/records.json
cp $LD/web_wallet/records.json $TMP/listener_after_ada.json
check "a repeat delivery of the acceptance is dropped by its delivery key, and a delivery record says so" "^dropped 1 repeats of $EVA$" $X/deliver $(at $SNAP $WWB) web_wallet --data $LD --evidence $LE --fuel $FUEL --again $EVA
check "the repeat changes no record" "^same records$" python3 -I -c "import json,sys; a, b = (json.load(open(f))['records'] for f in sys.argv[1:]); print('same records' if a == b else 'changed')" $TMP/listener_after_ada.json $LD/web_wallet/records.json
check "the listener owes nothing more" "^0 deliveries$" $X/deliver $(at $SNAP $WWB) web_wallet --data $LD --evidence $LE --fuel $FUEL
# a replay from an empty data folder gives the same records
LR=$TMP/listener_replay
mkdir -p $LR/platform/secrets && cp $INTO/data/platform/secrets/web_wallet.secret $LR/platform/secrets/
ADA2=$(reg $LR Ada Lovelace ada@example.com $K2)
lrun $LR web_wallet.accept_user --caller "compliance officer" --fuel $FUEL user=$ADA2 "grounds=Documents checked" >/dev/null 2>&1
check "a replay from an empty data folder gives the same records, the wallet among them" "^same records, 1 account$" python3 -I -c "import json,sys; a, b = (json.load(open(f))['records'] for f in sys.argv[1:]); print(f\"same records, {len(a.get('eth_account', {}))} account\" if a == b else 'changed')" $TMP/listener_after_ada.json $LR/web_wallet/records.json
# a delivery that stops parks on its first attempt (C15-2), and the operator's release delivers it
GRACE=$(reg $LD Grace Hopper grace@example.com $K1)
# a ceiling one below create_wallet's base runs the acceptance and stops the delivered run
CEIL=$(( $(grep -m1 '^  base:' $WW/registry/domain-binding/DOMAIN_EXECUTION_RUNTIME_BINDING/DERB_CREATE_WALLET.yaml | awk '{print $2}') - 1 ))
OUT=$(lrun $LD web_wallet.accept_user --caller "compliance officer" --fuel $CEIL user=$GRACE "grounds=Documents checked" 2>&1)
check "a delivery whose step needs more fuel than the node allows stops, and the acceptance stands" "^web_wallet.accept_user: user_accepted" bash -c "printf '%s\n' \"\$1\" | grep -q '^stopped, a closure failure' && printf '%s\n' \"\$1\"" _ "$OUT"
PARKED=$(python3 -I -c "import json,sys; print(' '.join(p['event_id'] for p in json.load(open(sys.argv[1]))['listener']['parked']))" $LD/web_wallet/records.json)
check "the stopped delivery parks, and the listener owes nothing until the operator acts" "^0 deliveries$" bash -c "[ -n '$PARKED' ] && $X/deliver $(at $SNAP $WWB) web_wallet --data $LD --evidence $LE --fuel $FUEL"
check "the operator's release delivers the parked event, and opens the wallet" "^delivered to web_wallet::DBWF_CREATE_WALLET: wallet_created" $X/deliver $(at $SNAP $WWB) web_wallet --data $LD --evidence $LE --fuel $FUEL --release $PARKED
# a user who gave no key: the standing policy refuses, and the refusal completes the delivery
LIN=$(reg $LD Linus Pauling linus@example.com "")
OUT=$(lrun $LD web_wallet.accept_user --caller "compliance officer" --fuel $FUEL user=$LIN "grounds=Documents checked" 2>&1)
check "the standing policy refuses to open a wallet for a user who gave no key" "^refused by web_wallet::DPCN_WEB_WALLET#WW-[0-9]+: The user gave no public key, so the wallet waits for the user\.$" printf '%s\n' "$OUT"
check "every delivery is settled: three completed, one parked then released, one repeat dropped" "^completed 3, parked 1, released 1, repeat_dropped 1; cursor at the end$" python3 -I -c "import json,sys; s=json.load(open(sys.argv[1])); l=s['listener']; c={}; [c.__setitem__(d['outcome'], c.get(d['outcome'], 0) + 1) for d in l['deliveries']]; print(', '.join(f'{k} {c[k]}' for k in sorted(c)) + ('; cursor at the end' if list(l['cursors'].values()) == [len(s['log'])] and not l['parked'] else '; ' + str(l)))" $LD/web_wallet/records.json
check "every event's envelope holds, each event's cause is the event before it, and the listener's part names only what the trail holds" " 0 problems$" python3 -I $T/evidence/check_envelopes.py $LD/web_wallet/records.json web_wallet $WWB $PL/registry/platform-behavior/PLATFORM_EVIDENCE/PBEV_LOCAL_UNSIGNED.yaml
}

s_platform_checks() {
cd $PL
GP=construction_proposals/GENESIS_LOCAL_UNSIGNED.yaml
C=verification/defects
check "check_lanes refuses nothing" " 0 refused" python3 -I $T/lanes/check_lanes.py $GP
check "parity" "84 cases, 0 failed" python3 -I $T/evidence/check_parity.py $CB registry:../../registry $GP $C/PARITY_CASES.json
check "baseline cases" "15 cases, 0 failed" python3 -I $T/tests/baseline_cases.py $CB registry:../../registry $GP $C/BASELINE_CASES.json --components $W/component_cache
check "construction cases: what holds by construction's own code" "12 cases, 0 failed" python3 -I $T/tests/construction_cases.py $CB $GP --components $W/component_cache
check "every refusal row can refuse: each condition has a planted defect (TR-3a)" "^36 of 36 conditions have a planted defect" python3 -I $T/tests/refusal_coverage.py $W/pgc-ri2-platforms/registry/platform-policy/PLATFORM_CONSTITUTION $W/pgc-ri2-platforms/registry/platform-policy/KIND_CONTRACT/PPKC_KIND_CONTRACT.md --defects $W/pgc-ri2-platforms/platforms/*/verification/defects/*.json $W/pgc-ri2-domains/*/verification/defects/*.json
check "lookalikes construction admits: conditions that refuse nothing their requirement permits (EN-3)" "^33 of 36 conditions have an admitted lookalike" python3 -I $T/tests/refusal_coverage.py $W/pgc-ri2-platforms/registry/platform-policy/PLATFORM_CONSTITUTION $W/pgc-ri2-platforms/registry/platform-policy/KIND_CONTRACT/PPKC_KIND_CONTRACT.md --defects $W/pgc-ri2-platforms/platforms/*/verification/defects/*.json $W/pgc-ri2-domains/*/verification/defects/*.json
check "acceptance cases" "6 cases, 0 failed" python3 -I $T/tests/acceptance_cases.py $CB $GP $C/ACCEPTANCE_CASES.json --components $W/component_cache
check "census" "every requirement belongs to exactly one place" python3 -I $T/lanes/check_census.py $SPEC $GP
check "condition language cases" "58 cases, 0 failed" python3 -I $T/tests/cel_cases.py $W/pgc-ri2-construction/tests/cel_cases.txt
check "platform ledger checks clean" "unplaced: 0" python3 -I $T/ledger/check_ledger.py check $T/../catalogs/PLATFORM_LEDGER_TEMPLATE.md dossier/CR_0_FULL_PLATFORM_LEDGER_LOCAL_UNSIGNED.md dossier/PLATFORM_DECISIONS_LOCAL_UNSIGNED.md
check "platform ledger rules refuse what construction would refuse" "5 cases, 0 failed" python3 -I $T/tests/ledger_cases.py $T/../catalogs/PLATFORM_LEDGER_TEMPLATE.md dossier/CR_0_FULL_PLATFORM_LEDGER_LOCAL_UNSIGNED.md dossier/PLATFORM_DECISIONS_LOCAL_UNSIGNED.md $C/LEDGER_DEFECTS.json
check "platform variants build from planted answers: no external effects and no doors; no keyed hashing and no keyed-hash door" "2 cases, 0 failed" python3 -I $T/tests/platform_build_cases.py $PL $W $C/PLATFORM_BUILD_CASES.json
check "the capability map implies what the genesis lists" "implies" python3 -I $T/ledger/check_capabilities.py dossier/CR_0_FULL_PLATFORM_LEDGER_LOCAL_UNSIGNED.md $T/../catalogs/CAPABILITY_MAP.md $GP
for c in ../../registry/platform-policy/PLATFORM_CONSTITUTION/*.md; do
  p=$(grep -m1 '^  restates:' $c | awk '{print $2}')
  check "rows of $(basename $c .md)" "." python3 -I $T/lanes/check_rows.py $c $SPEC/${p}_*.md --view views/$(basename $c)
done
check "reading views from the machine blocks; no prose names what its block lacks" "^0 of 86 artifacts with prose" python3 -I $T/lanes/draw_reading_views.py views/blocks $GP --compare
check "no kind contract writes out a part its block gives" "^0 parts restate what their block gives" python3 -I $T/lanes/draw_reading_views.py views/blocks $GP --compare
for d in collatz_conjecture address_book web_mail; do
  check "reading views of $d" "^wrote [0-9]+ views" bash -c "cd $W/pgc-ri2-domains/$d && python3 -I $T/lanes/draw_reading_views.py views construction_proposals/*_POLICY.yaml construction_proposals/*_BEHAVIOR.yaml construction_proposals/*_BINDING.yaml"
done
check "the meta-model view draws every kind the genesis seals, as a class with its fields, references and laws" "^wrote the meta-model of 42 kinds" python3 -I $T/lanes/draw_meta_model.py $I $(at $SNAP $G) $TMP/META_MODEL.md
for sys in local_unsigned signed_federated; do
  NAME=$(echo $sys | tr a-z A-Z)
  check "seeds of $sys regenerate unchanged" "^unchanged$" bash -c "cd $W/pgc-ri2-platforms/platforms/$sys && python3 -I $T/ledger/ledger_to_seeds.py $T/../catalogs/PLATFORM_LEDGER_TEMPLATE.md dossier/CR_0_FULL_PLATFORM_LEDGER_${NAME}.md dossier/PLATFORM_DECISIONS_${NAME}.md dossier/seeds >/dev/null && git diff --quiet -- dossier/seeds && echo unchanged"
done
}

s_collatz_checks() {
cd $D
check "ledger checks clean under the ledger laws" "open: 0" python3 -I $T/ledger/check_ledger.py check $L --laws $T/../catalogs/DOMAIN_LEDGER_LAWS.md
check "ledger defects" "11 cases, 0 failed" python3 -I $T/tests/ledger_cases.py $L verification/defects/LEDGER_DEFECTS.json
check "case defects" "6 cases, 0 failed" python3 -I $T/tests/case_defects.py $L registry verification/defects/CASE_DEFECTS.json
check "run cases regenerate unchanged" "^same$" bash -c "python3 -I $T/lanes/ledger_to_run_cases.py $L registry $TMP/run_cases.json >/dev/null && cmp -s $TMP/run_cases.json $RC && echo same"
check "behavior defects" "8 cases, 0 failed" python3 -I $T/tests/change_cases.py $CB registry $SNAP $P verification/defects/BEHAVIOR_DEFECTS.json
check "policy defects" "2 cases, 0 failed" python3 -I $T/tests/change_cases.py $CB registry $SNAP $G verification/defects/POLICY_DEFECTS.json
check "binding defects: each binding gives its component a base of fuel and rates of at least zero (B1)" "5 cases, 0 failed" python3 -I $T/tests/change_cases.py $CB registry $SNAP $S verification/defects/BINDING_DEFECTS.json
check "build defects: each cause stops the build at its stage" "6 cases, 0 failed" python3 -I $T/tests/build_cases.py $D $PL $W verification/defects/BUILD_DEFECTS.json
}

s_address_book_model() {
KD=$W/pgc-ri2-platforms/registry/platform-policy/KIND_CONTRACT
KS="$KD/PPKC_SUBDOMAIN.md $KD/PPKC_OBJECT_TYPE.md $KD/PPKC_LINK_TYPE.md $KD/PPKC_WORKFLOW.md"
LL=$T/../catalogs/DOMAIN_LEDGER_LAWS.md
KC="$KD/PPKC_KIND_CONTRACT.md $KS"
WR=$WM/registry/domain-policy
WI=$WM/registry/domain-behavior/WORKFLOW
WA="$WR/SUBDOMAIN/DPSD_ADDRESS_BOOK.yaml $WR/OBJECT_TYPE/DPOT_ACCOUNT.yaml $WR/OBJECT_TYPE/DPOT_CONTACT.yaml $WR/OBJECT_TYPE/DPOT_GROUP.yaml $WR/LINK_TYPE/DPLT_GROUP_MEMBERSHIP.yaml"
WN="$WI/DBWF_SIGN_IN.yaml $WI/DBWF_ADD_CONTACT.yaml $WI/DBWF_VIEW_CONTACT.yaml $WI/DBWF_LIST_CONTACTS.yaml $WI/DBWF_CHANGE_CONTACT.yaml $WI/DBWF_REMOVE_CONTACT.yaml $WI/DBWF_CREATE_GROUP.yaml $WI/DBWF_REMOVE_GROUP.yaml $WI/DBWF_ADD_CONTACT_TO_GROUP.yaml $WI/DBWF_REMOVE_CONTACT_FROM_GROUP.yaml $WI/DBWF_LIST_GROUPS.yaml $WI/DBWF_REVIEW_ACTIVITY.yaml"
check "address_book ledger checks clean under its laws" "28 of 28 questions answered" python3 -I $T/ledger/check_ledger.py check $WL --laws $KS $LL
check "address_book law breaches stop at the ledger, one event per operation (E1) and an event that would start an operation finding the caller's account among them" "23 cases, 0 failed" python3 -I $T/tests/ledger_cases.py $WL $WM/verification/defects/LEDGER_DEFECTS.json --laws $KS $LL
check "address_book models regenerate unchanged" "^same$" bash -c "python3 -I $T/lanes/ledger_to_models.py $WL $TMP/address_book_registry $I $(at $SNAP $G) >/dev/null && for f in $WA; do cmp -s \$f $TMP/address_book_registry/domain-policy/\$(basename \$(dirname \$f))/\$(basename \$f) || exit 1; done && echo same"
check "address_book workflows regenerate unchanged" "^same$" bash -c "python3 -I $T/lanes/ledger_to_behavior.py $WL $TMP/address_book_registry $I $(at $SNAP $G) --before-checks >/dev/null && for f in $WN; do cmp -s \$f $TMP/address_book_registry/domain-behavior/WORKFLOW/\$(basename \$f) || exit 1; done && echo same"
check "the ledger's model view equals the artifacts' view" "^same$" bash -c "python3 -I $T/ledger/check_ledger.py view $WM/dossier/CR_0_FULL_DOMAIN_LEDGER_ADDRESS_BOOK.md > $TMP/view_ledger.json && python3 -I $T/lanes/check_models.py --view -- $WA $WN > $TMP/view_artifacts.json && cmp -s $TMP/view_ledger.json $TMP/view_artifacts.json && echo same"
check "staged contracts, address_book models and workflow intents meet their conditions" "21 artifacts, 0 findings" python3 -I $T/lanes/check_models.py $KC -- $KS $WA $WN
check "address_book model defects, the subdomain laws among them" "23 cases, 0 failed" python3 -I $T/tests/model_cases.py $WM/verification/defects/MODEL_DEFECTS.json $KC -- $KS $WA $WM/verification/defects/DPSD_SECOND_SUBDOMAIN.yaml $WN
}

s_records() {
CONS=$(grep -l '"record_type":"construction"' $EVID/*.json | tr '\n' ' ')
check "every construction, check and run record fits the shape" " 0 misses" bash -c "cd $PL && python3 -I $T/evidence/check_records.py ../../registry $CONS $EVID/$R1.json $EVID/$R2.json --executions-of $EVID/$RUN.json"
}

s_probes() {
mkdir -p $TMP/probe_evidence
probe() { $X/run $(at $SNAP $B) collatz.sequence --caller "collatz user" step_budget= --data $TMP/probe_state --evidence $TMP/probe_evidence "$@" 2>&1; }
consequence() { python3 -I -c 'import json, sys; print(json.load(open(sys.argv[1]))["determinative"]["consequence"])' "$TMP/probe_evidence/$(record_of "$1").json"; }
OUT=$(probe --fuel 100 start=7)
check "a node whose ceiling is below a binding's base runs nothing of it (B1)" "above this node's ceiling of 100" printf '%s\n' "$OUT"
check "a run stopped by the platform records a closure failure (EN-9)" "^refused_closure_failure$" consequence "$OUT"
mkdir -p $TMP/no_component && cp -R $SNAP/. $TMP/no_component/ && NB=$(at $TMP/no_component $B) && rm -r $(dirname $(dirname $(dirname $NB)))/components/collatz_conjecture/DBCT_WORK_OUT_THE_SEQUENCE
check "a snapshot that lacks a component leaf runs nothing (EX-14)" "integrity" bash -c "$X/run $NB collatz.sequence --caller 'collatz user' --data $TMP/probe_state --evidence $TMP/probe_evidence --fuel $FUEL start=7 2>&1 || true"
OUT=$(probe --fuel $FUEL start=7 extra=1)
check "an entry the operation does not declare is refused (EX-14)" "which this operation does not take" printf '%s\n' "$OUT"
check "a refusal by the ingress records refused_by_rule (EN-9)" "^refused_by_rule$" consequence "$OUT"
OUT=$(probe --fuel $FUEL start=abc)
check "a refusal by a domain rule records refused_by_rule (EN-9)" "^refused_by_rule$" consequence "$OUT"
K4A=$(record_of "$($X/run $(at $SNAP $B) collatz.sequence --caller 'collatz user' start=27 step_budget= --data $TMP/probe_state --evidence $TMP/k4_evidence --fuel $FUEL)")
K4B=$(record_of "$($X/run $(at $SNAP $B) collatz.sequence --caller 'collatz user' start=27 step_budget=1000 --data $TMP/probe_state --evidence $TMP/k4_evidence --fuel $FUEL)")
check "an empty optional entry takes its declared value (K4)" "^same$" python3 -I -c 'import json, sys; c = [json.load(open(f))["determinative"]["captured_inputs"] for f in sys.argv[1:]]; print("same" if c[0] == c[1] else "differs")' $TMP/k4_evidence/$K4A.json $TMP/k4_evidence/$K4B.json
check "an execution record names the path that started its run" '"trigger":"command"' cat $TMP/k4_evidence/$K4A.json
check "every probe record fits the shape" "3 records, 0 misses" bash -c "cd $PL && python3 -I $T/evidence/check_records.py ../../registry $TMP/probe_evidence/*.json"
for s in 7 27 abc; do $X/run $(at $SNAP $B) collatz.sequence --caller "collatz user" step_budget= --data $TMP/chain_state --evidence $TMP/chain_evidence --fuel $FUEL start=$s >/dev/null 2>&1; done
check "a domain's execution records form one chain from its head (D52)" "^3 execution records chained, none missing$" python3 -I $T/evidence/check_chain.py $TMP/chain_state collatz_conjecture $TMP/chain_evidence
check "a removed execution record breaks the chain, and the walk names it (D52)" "is missing from" bash -c "rm -rf $TMP/chain_cut && cp -R $TMP/chain_evidence $TMP/chain_cut && M=\$(python3 -I -c 'import json,sys; print(json.load(open(sys.argv[1]))[\"observational\"][\"previous\"])' $TMP/chain_cut/\$(cat $TMP/chain_state/platform/heads/collatz_conjecture.head).json) && rm $TMP/chain_cut/\$M.json && python3 -I $T/evidence/check_chain.py $TMP/chain_state collatz_conjecture $TMP/chain_cut || true"
check "every chained record fits the shape" "3 records, 0 misses" bash -c "cd $PL && python3 -I $T/evidence/check_records.py ../../registry $TMP/chain_evidence/*.json"
}

s_derivation() {
cd $D
R="$EVID/$R1.json $EVID/$R2.json"
RR=$EVID/$RUN.json
check "derivation is complete" "collatz_conjecture is complete" python3 -I $T/evidence/registry_to_derivation.py $L registry $I $(at $SNAP $G) $TMP/DERIVATION.json --cases $RC --checks $R --runs $RR
check "derivation record reproduces" "^same$" bash -c "cmp -s $TMP/DERIVATION.json verification/DERIVATION_COLLATZ_CONJECTURE.json && echo same"
check "derivation defects" "7 cases, 0 failed" python3 -I $T/tests/derivation_cases.py $L registry $I $(at $SNAP $G) verification/defects/DERIVATION_DEFECTS.json --cases $RC --checks $R --runs $RR
}

s_web_collatz() {
PORT=7899
$X/serve $(at $SNAP $B) --data $TMP/serve_data --evidence $TMP/evidence --fuel $FUEL --port $PORT >$TMP/serve.log 2>&1 &
SERVER=$!
for _ in 1 2 3 4 5 6 7 8 9 10; do curl -s -o /dev/null http://127.0.0.1:$PORT/ && break; sleep 0.3; done
check "web page serves its forms" "^200$" curl -s -o /dev/null -w '%{http_code}' http://127.0.0.1:$PORT/
check "web page runs start 7" "Sequence computed" curl -s --data-urlencode operation=collatz.sequence --data-urlencode "caller=collatz user" --data-urlencode in.start=7 --data-urlencode in.step_budget= http://127.0.0.1:$PORT/run
check "web page refuses a foreign Origin" "^403$" curl -s -o /dev/null -w '%{http_code}' -H 'Origin: http://elsewhere.example' --data-urlencode operation=collatz.sequence http://127.0.0.1:$PORT/run
kill $SERVER 2>/dev/null
wait $SERVER 2>/dev/null
}

# the address_book page: built from the snapshot, it reaches the records only through declared operations
s_web_address_book() {
PORT=7898
$X/serve $(at $SNAP $WBB) --data $TMP/web_state --evidence $TMP/web_evidence --fuel $FUEL --port $PORT >$TMP/serve_address_book.log 2>&1 &
SERVER=$!
for _ in 1 2 3 4 5 6 7 8 9 10; do curl -s -o /dev/null http://127.0.0.1:$PORT/ && break; sleep 0.3; done
post() { curl -s --data-urlencode "operation=$1" --data-urlencode "caller=$2" "${@:3}" http://127.0.0.1:$PORT/run; }
check "the front page opens a person's page" "Open your page" curl -s http://127.0.0.1:$PORT/
check "ann's page refuses her views before she signs in" "Not authorized." curl -s "http://127.0.0.1:$PORT/home?caller=ann"
check "ann signs in through the page" "Signed in" post address_book.sign_in ann
check "ann adds Carol through the page" "Contact added" post address_book.add_contact ann --data-urlencode in.contact_name=Carol --data-urlencode in.email_address=carol@example.org
check "a second Carol is refused with its declared message" "Another contact already uses this email address." post address_book.add_contact ann --data-urlencode in.contact_name=Carol --data-urlencode in.email_address=carol@example.org
check "ann creates Family through the page" "Group created" post address_book.create_group ann --data-urlencode in.group_name=Family
check "ann adds Carol to Family through the page" "Contact added to group" post address_book.add_contact_to_group ann --data-urlencode in.contact=1 --data-urlencode in.group=1
check "adding Carol again says no change" "No change: the contact is already in this group." post address_book.add_contact_to_group ann --data-urlencode in.contact=1 --data-urlencode in.group=1
OUT=$(curl -s "http://127.0.0.1:$PORT/home?caller=ann")
check "ann's page shows Carol in Family" "<td>Carol</td><td>carol@example.org</td><td>Family</td>" printf '%s\n' "$OUT"
check "ann's page shows her activity, with no content" "address_book.add_contact_to_group" printf '%s\n' "$OUT"
check "ann's activity holds no name or address" "^0$" bash -c "printf '%s\n' \"\$1\" | grep -o '<h2>Review activity.*</section>' | grep -c 'carol@example.org\|Carol' || true" _ "$OUT"
post address_book.sign_in bob >/dev/null
OUT=$(curl -s "http://127.0.0.1:$PORT/home?caller=bob")
check "bob's page shows none of ann's records" "^0$" bash -c "printf '%s\n' \"\$1\" | grep -c 'Carol\|Family' || true" _ "$OUT"
check "bob cannot remove ann's contact through the page" "Not authorized." post address_book.remove_contact bob --data-urlencode in.contact=1
kill $SERVER 2>/dev/null
wait $SERVER 2>/dev/null
}

s_store() {
for s in $(folders $SNAP); do
  check "snapshot ${s#$SNAP/} is accepted" "^accepted snapshot" bash -c "'$CB' --accept '$s' | tail -1"
done
if [ "$MODE" = --live ]; then
  check "the live set gains no snapshot" "^same$" bash -c "[ $(folders $SNAP | wc -l) -eq $BEFORE ] && echo same"
fi
# D43: a store holds each artifact and component once, in the release folder that first sealed it
check "the store holds each artifact and component once" "^once$" python3 -I -c "import hashlib,sys; from pathlib import Path; s=Path(sys.argv[1]); fs=[f for f in s.glob('*/*/*/**/*') if f.is_file() and not f.name.startswith('.') and f.relative_to(s).parts[2] in ('artifacts','components')]; seen=[(f.relative_to(s).parts[3:], hashlib.sha256(f.read_bytes()).hexdigest()) for f in fs]; print('once' if fs and len(seen)==len(set(seen)) else f'{len(seen)-len(set(seen))} stored again')" $SNAP
}

s_regenerated() {
for f in $(cd $TMP/retired/before && find . -type f -not -name .DS_Store | sed 's|^\./||' | sort); do
  check "regenerates unchanged: ${f#pgc-ri2-}" "^same$" bash -c "cmp -s '$TMP/retired/before/$f' '$W/$f' && echo same"
done
check "regenerates no file it did not have before" "^none$" bash -c "cd $W && for g in $GENERATED; do find \$g -type f -not -name .DS_Store; done | while read f; do [ -f '$TMP/retired/before/'\$f ] || echo \$f; done | grep -c . | sed 's/^0$/none/'"
}

# Each domain replays its scenario into the store's data folder, so its records stay on disk for
# people to read. --live moves the last run's records aside first; --clean and scratch start empty.
s_scenarios() {
for s in "collatz_conjecture:$B:7:4 of 5" "address_book:$WBB:38:29 of 29" "book_library:$BLB:42:38 of 38" "web_wallet:$WWB:34:24 of 24" "web_shop:$SHB:43:32 of 33"; do
  dom=${s%%:*} rest=${s#*:} bind=${rest%%:*} rest=${rest#*:} steps=${rest%%:*} reach=${rest#*:}
  want $dom || continue
  if [ "$MODE" = --live ] && [ -d $INTO/data/$dom ]; then mkdir -p $TMP/retired_data && mv $INTO/data/$dom $TMP/retired_data/; fi
  NAME=$(echo $dom | tr a-z A-Z)
  OUT=$($X/run-scenario $(at $SNAP $bind) $W/pgc-ri2-domains/$dom/verification/SCENARIO_$NAME.json --data $INTO/data --evidence $EVID --fuel $FUEL 2>&1)
  check "the $dom scenario runs every operation, and its records stay in data/$dom" "^$steps steps, every operation exercised" printf '%s\n' "$OUT"
  check "the $dom scenario reaches $reach outcomes" "^outcomes: $reach reached$" printf '%s\n' "$OUT"
  check "the $dom scenario writes its report, one row per step" "^$steps$" bash -c "grep -c '^| [0-9]* |' $INTO/data/$dom/SCENARIO_REPORT.md"
  if [ -f $INTO/data/$dom/records.json ]; then
    check "every record the $dom scenario keeps carries its State Atom envelope, and every event its log announces the platform's event envelope" " 0 problems$" python3 -I $T/evidence/check_envelopes.py $INTO/data/$dom/records.json $dom $bind $PL/registry/platform-behavior/PLATFORM_EVIDENCE/PBEV_LOCAL_UNSIGNED.yaml
  fi
done
# a component that reads the store uses fuel in proportion to its records, so a store larger than
# any the build measured needs more fuel than any measured run: it earns that fuel from what it reads
if want address_book; then
  rm -rf $TMP/overrun && cp -R $INTO/data $TMP/overrun
  ab() { op=$1; shift; $X/run $(at $SNAP $WBB) $op --data $TMP/overrun --evidence $TMP/overrun_evidence --fuel $FUEL "$@" 2>&1; }
  for i in $(seq 35); do ab address_book.sign_in --caller ann >/dev/null; done
  OUT=$(ab address_book.review_activity --caller ann)
  check "a run on a store larger than any the build measured earns the fuel it needs (B1, EX-5)" "activity_reviewed" printf '%s\n' "$OUT"
  BASE=$(grep -m1 '^  base:' $WM/registry/domain-binding/DOMAIN_EXECUTION_RUNTIME_BINDING/DERB_REVIEW_ACTIVITY.yaml | awk '{print $2}')
  check "the run earned more fuel than its base, from the records it read (B1)" "^earned$" python3 -I -c 'import json, sys; p = json.load(open(sys.argv[1]))["determinative"]["path"]; print("earned" if any(s.get("credit", 0) > int(sys.argv[2]) and s["fuel"] > int(sys.argv[2]) for s in p) else "not earned")' $TMP/overrun_evidence/$(record_of "$OUT").json $BASE
fi
# the fuel profile: a row per binding, from the execution records under the snapshot; fuel counts the
# same on every machine, so the same evidence gives the same answer
if want address_book; then
  prof() { $I $(at $SNAP $WBB) --evidence $EVID --token $TOKEN platform::PBRO_PROFILE system=address_book 2>&1; }
  check "the fuel profile gives one row per address_book binding, with its runs against the fuel they earned" "^12$" bash -c "printf '%s\n' \"\$1\" | python3 -I -c 'import json,sys; print(len([r for r in json.load(sys.stdin)[\"steps\"] if r[\"base\"] > 0]))'" _ "$(prof)"
  check "the fuel profile gives the same answer twice from the same evidence" "^same$" bash -c "[ \"\$1\" = \"\$2\" ] && echo same" _ "$(prof)" "$(prof)"
fi
if want web_wallet; then
  check "a scenario refuses a store that already holds records" "already holds what earlier runs kept" bash -c "$X/run-scenario $(at $SNAP $WWB) $WW/verification/SCENARIO_WEB_WALLET.json --data $INTO/data --evidence $EVID --fuel $FUEL 2>&1; true"
fi
}

# each dossier lists its files in its manifest, and the tools read only what it lists (D62). The
# checks run after every build, since --clean moves aside the full ledgers a build writes from a diff
# a federation composes releases the store already holds, so it builds after every member
s_federation() {
FD=$W/pgc-ri2-federations/regression_suite
OUT=$(python3 -I $T/build.py federation $FD --workspace $W --into $INTO 2>&1)
check "one command builds regression_suite's manifest over the six members the store holds" "^named regression_suite.0@local_unsigned.0:manifest$" printf '%s\n' "$OUT"
FM=$(printf '%s\n' "$OUT" | awk '$1 == "manifest" {print $2}')
check "the manifest seals outside every platform folder" "^federations/regression_suite/releases/0/manifest$" bash -c "python3 -I $T/lib/store.py at $SNAP $FM | sed 's|^$SNAP/||'"
check "construction counts three authorities among the members, so the manifest composes a federation" "under 3 authorities, so it is a federation" bash -c "cd $FD/construction_proposals && $CB REGRESSION_SUITE.yaml --snapshots $SNAP --evidence $TMP/federation_judged"
check "the manifest lists six members, each by its release and binding identity" "^6$" bash -c "$I $(at $SNAP $FM) --evidence $EVID --token $TOKEN platform::PBRO_ARTIFACT_BY_IDENTITY identity=regression_suite::FPMF_REGRESSION_SUITE | python3 -I -c 'import json,sys; print(len(json.load(sys.stdin)[\"declaration\"][\"members\"]))'"
check "federation defects: each member resolves to a sealed binding on the platform, each domain appears once, each subscription meets a published event and a member event path that takes it, each version seals on the one before it, and each member accepts the federation (F1 to F6)" "11 cases, 0 failed" python3 -I $T/tests/change_cases.py $CB $FD/registry $SNAP $G $FD/verification/defects/FEDERATION_DEFECTS.json
check "the federation ledger checks clean" "3 of 3 questions answered" python3 -I $T/ledger/check_ledger.py check $T/../catalogs/FEDERATION_LEDGER_TEMPLATE.md $FD/dossier/CR_0_FULL_FEDERATION_LEDGER_REGRESSION_SUITE.md $FD/dossier/FEDERATION_DECISIONS_REGRESSION_SUITE.md
# the relay (plan 3b): peachy adds Gomer in address_book. The relay copies the event into web_mail's
# trail, and web_mail's listener sends the mailbox owner a notice through a stand-in mail server
FX=$TMP/federation_data FE=$TMP/federation_evidence
mkdir -p $FX $FE
printf '%s\n' '{"inbox": []}' > $TMP/federation_mailbox.json
$X/stand-in $TMP/federation_mailbox.json --secrets $FX/web_mail/mailbox.secrets >$TMP/federation_stand_in.log 2>&1 &
FSTAND=$!
for _ in 1 2 3 4 5 6 7 8 9 10; do [ -f $FX/web_mail/mailbox.secrets ] && break; sleep 0.3; done
frun() { $X/run $(at $SNAP $1) "${@:2}" --data $FX --evidence $FE --fuel $FUEL; }
frun $WBB address_book.sign_in --caller peachy >/dev/null 2>&1
check "peachy adds Gomer, and address_book announces contact added" "contact_added .accepted" frun $WBB address_book.add_contact --caller peachy "contact_name=Gomer Adams" email_address=gomer.adams@omnibachi.org
check "the relay copies the event into web_mail's trail, as the manifest subscribes it" "^1 events relayed$" bash -c "$X/relay $(at $SNAP $FM) --data $FX | tail -1"
check "relaying again copies nothing" "^0 events relayed$" bash -c "$X/relay $(at $SNAP $FM) --data $FX | tail -1"
OUT=$($X/deliver $(at $SNAP $WMB) web_mail --data $FX --evidence $FE --fuel $FUEL 2>&1)
check "web_mail's listener sends the mailbox owner a notice of the contact" "^delivered to web_mail::DBWF_SEND_MESSAGE: message_sent \(accepted\)" printf '%s\n' "$OUT"
FREC=$(printf '%s\n' "$OUT" | awk '$1 == "delivered" {print $NF}')
check "the notice's record names the relayed event as its cause, and web_mail's own standing policy" "^event [0-9a-f]{64} web_mail::DPCN_WEB_MAIL#WM-[0-9]+ holds$" python3 -I -c "import json,sys; r=json.load(open(sys.argv[1]))['determinative']; pol=[(x['rule'], x['result']) for x in r['results'] if '#WM-' in x['rule']]; print(r['trigger'], r['cause'], *pol[0])" $FE/$FREC.json
check "web_mail's listener owes nothing more" "^0 deliveries$" bash -c "$X/deliver $(at $SNAP $WMB) web_mail --data $FX --evidence $FE --fuel $FUEL | tail -1"
# 3c: the wallet accepts Isha, and the shop records her as a customer
mkdir -p $FX/platform/secrets && cp $INTO/data/platform/secrets/web_wallet.secret $FX/platform/secrets/
IK=$(python3 -I -c "import json,sys; print([p for p in json.load(open(sys.argv[1]))['people'] if p['handle'] == 'isha'][0]['wallet_public_key'])" $FD/verification/CAST.json)
ISHA=$(frun $WWB web_wallet.register_new_user --caller visitor first_name=Isha last_name=Adams email_address=isha.adams@omnibachi.org public_key=$IK | awk '$1 == "id:" {print $2}')
check "a compliance officer accepts Isha in the wallet" "user_accepted .accepted" frun $WWB web_wallet.accept_user --caller "compliance officer" user=$ISHA "grounds=Documents checked"
check "the relay copies user accepted into web_shop's trail" "^relayed [0-9a-f]{64} to web_shop$" $X/relay $(at $SNAP $FM) --data $FX
check "web_shop's listener records Isha as a customer" "^delivered to web_shop::DBWF_RECORD_CUSTOMER: customer_recorded \(accepted\)" bash -c "$X/deliver $(at $SNAP $SHB) web_shop --data $FX --evidence $FE --fuel $FUEL"
check "the customer holds Isha's wallet id and her public key, and no name or email address" "^one customer, as the wallet accepted her$" python3 -I -c "import json,sys; c=list(json.load(open(sys.argv[1]))['records']['customer'].values()); print('one customer, as the wallet accepted her' if c == [{'public_key': sys.argv[3], 'user': sys.argv[2]}] else c)" $FX/web_shop/records.json $ISHA $IK
# 3d: an order ships, and web_mail sends the shopkeeper a notice
IT=$(frun $SHB web_shop.add_item --caller shopkeeper title=Widget price=1250 | awk '$1 == "id:" {print $2}')
UN=$(frun $SHB web_shop.add_unit --caller shopkeeper item=$IT barcode=W-001 | awk '$1 == "id:" {print $2}')
frun $SHB web_shop.place_order --caller customer unit=$UN >/dev/null 2>&1
frun $SHB web_shop.pay_order --caller customer unit=$UN >/dev/null 2>&1
check "the warehouse picks the Widget, and the shop ships it" "^delivered an event to web_shop::DBWF_SHIP_ORDER$" frun $SHB web_shop.pick_order --caller warehouse unit=$UN
check "the relay copies order shipped into web_mail's trail" "^relayed [0-9a-f]{64} to web_mail$" $X/relay $(at $SNAP $FM) --data $FX
check "web_mail's listener sends the shopkeeper a notice" "^delivered to web_mail::DBWF_SEND_MESSAGE: message_sent \(accepted\)" bash -c "$X/deliver $(at $SNAP $WMB) web_mail --data $FX --evidence $FE --fuel $FUEL"
check "the relay owes nothing more" "^0 events relayed$" bash -c "$X/relay $(at $SNAP $FM) --data $FX | tail -1"
kill $FSTAND 2>/dev/null
wait $FSTAND 2>/dev/null
# 3e: a member leaves and joins again through the federation's changes, in a copy of the store. Each
# change seals the next manifest version on the one before it (F5)
FV=$TMP/federation_versions FVF=$TMP/federation_versions/regression_suite FVD=$TMP/federation_versions/regression_suite/dossier
mkdir -p $FVF/registry $FVF/construction_proposals && cp -R $SNAP $EVID $FV/ && rsync -a $FD/dossier $FVF/
members() { $I $(at $FV/snapshots $1) --evidence $FV/evidence --token $TOKEN platform::PBRO_ARTIFACT_BY_IDENTITY identity=regression_suite::FPMF_REGRESSION_SUITE | python3 -I -c 'import json,sys; print(len(json.load(sys.stdin)["declaration"]["members"]))'; }
f2() { python3 -I -c "import sys; sys.path.insert(0, sys.argv[1]); import ledger; from pathlib import Path; print(ledger.questions(Path(sys.argv[2]))['F-2']['raw'].rstrip())" $T/lib $1; }
fchange() { python3 -I $T/tests/answer.py diff $FVD/CR_$1_FULL_FEDERATION_LEDGER_REGRESSION_SUITE.md $FVD/FEDERATION_DECISIONS_REGRESSION_SUITE.md F-2 $2 REGRESSION_SUITE $3 >/dev/null; }
f2 $FD/dossier/CR_0_FULL_FEDERATION_LEDGER_REGRESSION_SUITE.md | grep -v 'domain: collatz_conjecture,' > $TMP/f2_leave.yaml
fchange 0 $TMP/f2_leave.yaml $FM
OUT=$(python3 -I $T/build.py federation $FVF --workspace $W --into $FV 2>&1)
check "the federation's change 1 seals manifest version 1 without collatz_conjecture, which leaves" "^named regression_suite.1@local_unsigned.0:manifest$" printf '%s\n' "$OUT"
FM1=$(printf '%s\n' "$OUT" | awk '$1 == "manifest" {print $2}' | tail -1)
check "version 1 seals on version 0, and names it as its baseline (F5)" "^$FM$" python3 -I -c "import json,sys; print(json.load(open(sys.argv[1] + '/root.json'))['provenance']['baseline'])" $(at $FV/snapshots $FM1)
check "version 1 lists five members, and version 0 still lists six" "^5 6$" echo "$(members $FM1) $(members $FM)"
check "version 0 stays accepted beside version 1" "^accepted snapshot" bash -c "$CB --accept $(at $FV/snapshots $FM) | tail -1"
f2 $FD/dossier/CR_0_FULL_FEDERATION_LEDGER_REGRESSION_SUITE.md > $TMP/f2_join.yaml
fchange 1 $TMP/f2_join.yaml $FM1
OUT=$(python3 -I $T/build.py federation $FVF --workspace $W --into $FV 2>&1)
check "change 2 seals manifest version 2 with collatz_conjecture, which joins again" "^named regression_suite.2@local_unsigned.0:manifest$" printf '%s\n' "$OUT"
FM2=$(printf '%s\n' "$OUT" | awk '$1 == "manifest" {print $2}' | tail -1)
check "version 2 lists six members" "^6$" echo "$(members $FM2)"
check "the relay runs on the newest version, and finds nothing new" "^0 events relayed$" bash -c "$X/relay $(at $FV/snapshots $FM2) --data $FX | tail -1"
f2 $FD/dossier/CR_0_FULL_FEDERATION_LEDGER_REGRESSION_SUITE.md | grep -v 'domain: web_mail,' > $TMP/f2_break.yaml
fchange 2 $TMP/f2_break.yaml $FM
check "a change that names another version than the one before it is refused before anything seals (F5)" "builds on $FM, and version 2 of regression_suite is $FM2" bash -c "python3 -I $T/build.py federation $FVF --workspace $W --into $FV 2>&1; true"
python3 -I $T/ledger/check_ledger.py rebase $FVD/CR_3_DIFF_REGRESSION_SUITE.md $FVD/CR_2_FULL_FEDERATION_LEDGER_REGRESSION_SUITE.md $FM2 >/dev/null
check "a leave that would break a subscription is refused before anything seals" "F-3 links address_book to web_mail. Each must be a member F-2 names" bash -c "python3 -I $T/build.py federation $FVF --workspace $W --into $FV 2>&1; true"
# 3f: the federation scenario tells one story with the cast, into data/federations/regression_suite
FSD=$INTO/data/federations/regression_suite
if [ "$MODE" = --live ] && [ -d $FSD ]; then mkdir -p $TMP/retired_data && mv $FSD $TMP/retired_data/federation; fi
mkdir -p $FSD/platform/secrets && cp $INTO/data/platform/secrets/web_wallet.secret $FSD/platform/secrets/
$X/stand-in $TMP/federation_mailbox.json --secrets $FSD/web_mail/mailbox.secrets >$TMP/federation_scenario_stand_in.log 2>&1 &
FSTAND=$!
for _ in 1 2 3 4 5 6 7 8 9 10; do [ -f $FSD/web_mail/mailbox.secrets ] && break; sleep 0.3; done
OUT=$(python3 -I $T/evidence/run_federation_scenario.py $(at $SNAP $FM) $FD/verification/SCENARIO_REGRESSION_SUITE.json --store $SNAP --data $FSD --evidence $EVID --fuel $FUEL --workspace $W --token $TOKEN 2>&1)
check "the federation scenario runs its steps across the members, and meets each relayed delivery it expects" "^15 steps, 7 deliveries, every expectation met$" printf '%s\n' "$OUT"
check "the federation scenario writes its report, one row per step and one per delivery" "^22$" bash -c "grep -c '^| [0-9][0-9]* |\|^|  | relayed |' $FSD/SCENARIO_REPORT.md"
check "the scenario refuses a data folder that holds records" "holds records already" bash -c "python3 -I $T/evidence/run_federation_scenario.py $(at $SNAP $FM) $FD/verification/SCENARIO_REGRESSION_SUITE.json --store $SNAP --data $FSD --evidence $EVID --fuel $FUEL --workspace $W --token $TOKEN; true"
kill $FSTAND 2>/dev/null
wait $FSTAND 2>/dev/null
}

s_manifests() {
for d in $W/pgc-ri2-domains/*/dossier $W/pgc-ri2-platforms/platforms/*/dossier $W/pgc-ri2-federations/*/dossier; do
  check "$(basename $(dirname $d)): its manifest lists every dossier file, and each one is present" "every file listed and present$" python3 -I $T/lib/manifest.py check $d
done
check "a manifest refuses a dossier file it does not list" "the manifest does not list it" bash -c "rm -rf $TMP/stray && cp -R $W/pgc-ri2-domains/web_mail/dossier $TMP/stray && touch $TMP/stray/CR_6_DIFF_WEB_MAIL.md && python3 -I $T/lib/manifest.py check $TMP/stray; true"
}

s_measures() {
check "every planted defect is refused and every removed rule noticed" "^escapes: 0 unplanned" \
  python3 -I $T/tests/measures.py $W/pgc-ri2-transformation/catalogs/COHERENCE_LAWS.md $TMP/out \
  --run-cases $W/pgc-ri2-domains/collatz_conjecture/verification/RUN_CASES_COLLATZ_CONJECTURE.json $W/pgc-ri2-domains/address_book/verification/RUN_CASES_ADDRESS_BOOK.json $W/pgc-ri2-domains/web_mail/verification/RUN_CASES_WEB_MAIL.json $W/pgc-ri2-domains/web_shop/verification/RUN_CASES_WEB_SHOP.json $W/pgc-ri2-domains/book_library/verification/RUN_CASES_BOOK_LIBRARY.json $W/pgc-ri2-domains/web_wallet/verification/RUN_CASES_WEB_WALLET.json \
  --defects $W/pgc-ri2-domains/*/verification/defects/*.json $PL/verification/defects/*.json $W/pgc-ri2-federations/*/verification/defects/*.json
# a failed check already shows the measures; a passed one shows them here
if grep -q '^escapes: 0 unplanned' "$TMP/out/$((PASS + FAIL)).txt"; then sed 's/^/      /' "$TMP/out/$((PASS + FAIL)).txt"; fi
}

# The shared writer (D68) writes every generated artifact. Its gate parses each one,
# writes it again and parses the result: an equal parse means an equal identity. It also fits each
# artifact to its kind contract, so the writer refuses nothing that construction admits.
s_writer() {
check "every generated artifact round-trips through the shared writer, and fits its kind contract" " 0 differ" python3 -I $T/tests/writer_cases.py $W/pgc-ri2-domains/*/registry/*/*/*.yaml $W/pgc-ri2-platforms/platforms/*/registry/*/*/*.yaml --kinds $W/pgc-ri2-platforms/registry/platform-policy/KIND_CONTRACT/*.md
}

printf '== %s%s · scratch %s\n' "$MODE" "${ONLY:+ · only $ONLY}" "$TMP" | tee -a "$LOG"
if [ "$MODE" = --clean ]; then
  echo "== clean slate: the old live set and generated files go to $TMP/retired"
  clean_slate
fi
run s_machines "machines" always
run s_change_requests "change requests" collatz_conjecture web_wallet web_mail web_shop
run s_platform "the platform, with one command" always
run s_platform_lanes "platform lanes and the signed_federated genesis" platform
run s_collatz "Collatz, with one command" collatz_conjecture
run s_address_book "address_book, with one command" address_book
run s_book_library "book_library, with one command" book_library
run s_web_wallet "web_wallet: the identity subdomain, then the wallet subdomain built on it" web_wallet
run s_web_mail "web_mail: CR_0, then CR_1 to CR_5, each built on the release before it from a signed CR (D57)" web_mail
run s_web_shop "web_shop: a shop whose orders wait for payment and ship on a join, from a signed CR_0 (plan 2c), CR_1, which records customers (plan 3c), and CR_2, an authority that accepts the federation (plan 3g)" web_shop
run s_collatz_event "Collatz with one operation that announces an event" collatz_conjecture
run s_web_wallet_changes "web_wallet: a rebase, an event renamed, refused removals and the release tag" web_wallet
run s_signed "signed_federated: signed snapshots, and a domain promoted unchanged" web_wallet
run s_listener "the listener: an accepted user's wallet opens through an event path" web_wallet
run s_platform_checks "platform" platform
run s_collatz_checks "Collatz checks" collatz_conjecture
run s_address_book_model "address_book semantic model" address_book
run s_records "records" collatz_conjecture
run s_probes "closure failures and rule refusals" collatz_conjecture
run s_derivation "derivation" collatz_conjecture
run s_web_collatz "web: the Collatz page" collatz_conjecture
run s_web_address_book "web: the address_book page" address_book
run s_federation "regression_suite: a federation over the six domains, three events relayed between them, a member that leaves and joins, and the cast's scenario (plan 3a to 3g)" full
run s_store "the store: every snapshot accepted, each leaf stored once" always
run s_writer "the shared writer: every generated artifact round-trips and fits its kind contract" always
if [ "$MODE" = --clean ]; then run s_regenerated "every regenerated file equals its old bytes" always; fi
run s_scenarios "scenarios: business records that stay in data/" always
run s_manifests "dossier manifests" always
run s_measures "the four measures" full

echo
if [ $FAIL -gt 0 ]; then
  echo "failed:"
  for f in "${FAILED[@]}"; do printf '  %s\n' "$f"; done
fi
echo "$PASS passed, $FAIL failed · $MODE${ONLY:+ · only $ONLY} · $(took $SECONDS) · genesis $G · bindings $B"
echo "each check's output: $TMP/out · one line per check: $LOG"
if [ "$MODE" = --clean ]; then
  echo "the old live set and generated files: $TMP/retired"
fi
[ $FAIL -eq 0 ]
