#!/usr/bin/env bash
# Rebuild everything and run every check.
#
#   bash .github/process/regression.sh            seal into a scratch folder; the live set stays as it is
#   bash .github/process/regression.sh --live     seal into the live snapshots/ and evidence/
#   bash .github/process/regression.sh --clean    delete every generated file, then rebuild it all from what people write
#
# Every mode builds and tests the three machine workspaces. It then builds the platform and each
# domain with one command each (pgc-ri2-transformation/tools/build.py). The build regenerates
# every generated file in place, seals every proposal in order, checks each component and runs the
# run cases. The regression then runs every check the build leaves out: the defect suites, the
# planted modules, the probes, the record shape checks and the web pages.
#
# - The default mode writes snapshots and records to a scratch folder. It changes no live snapshot
#   or record. A generated file it rewrites keeps its bytes, unless a ledger or a tool changed.
# - --live seals into the live snapshots/ and evidence/. A committed proposal seals to the identity
#   already there, so the live set gains only new records. The script fails when a seal makes a
#   snapshot that was not there before.
# - --clean starts from a clean slate. It moves the live snapshots/, evidence/, module_cache/ and data/
#   aside, deletes every build folder and reading view, and deletes every generated file: the seeds,
#   every proposal, the domain's registry, its run cases and its derivation record. It then
#   regenerates each one from the platform and domain ledgers, the authored platform registry and the
#   component source, and seals the live set fresh. Every regenerated file must equal its old bytes.
#   After a platform or domain change, the first run reports the files that change. Commit them, and
#   the next run passes.
#
# Derivation must reproduce the committed derivation record byte for byte. The web smoke test keeps
# its entries in a scratch data folder, never in the live data/. A check passes when its command
# exits 0 and prints what the check expects. The script prints one line per check and exits 1 when
# any fails.

set -u
MODE=${1:-scratch}
case $MODE in scratch | --live | --clean) ;; *) echo "usage: regression.sh [--live | --clean]"; exit 2 ;; esac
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
WML="$T/../catalogs/DOMAIN_LEDGER_TEMPLATE.md $WMC/dossier/CR_3_FULL_DOMAIN_LEDGER_WEB_MAIL.md $WMC/dossier/DOMAIN_DECISIONS_WEB_MAIL.md"
WMOPS="list_inbox open_message mark_message send_message"
BL=$W/pgc-ri2-domains/book_library
BLL="$T/../catalogs/DOMAIN_LEDGER_TEMPLATE.md $BL/dossier/CR_0_FULL_DOMAIN_LEDGER_BOOK_LIBRARY.md $BL/dossier/DOMAIN_DECISIONS_BOOK_LIBRARY.md"
BLOPS="register_book register_additional_edition register_physical_copy update_bibliographic_information retire_book_record reinstate_book_record retire_physical_copy reinstate_physical_copy retrieve_book_details search_catalog"
CW=$W/pgc-ri2-domains/crypto_wallet
CWL="$T/../catalogs/DOMAIN_LEDGER_TEMPLATE.md $CW/dossier/CR_1_FULL_DOMAIN_LEDGER_CRYPTO_WALLET.md $CW/dossier/DOMAIN_DECISIONS_CRYPTO_WALLET.md"
CWOPS="register_participant accept_participant reject_participant list_participants create_wallet"
WOPS="sign_in add_contact view_contact list_contacts change_contact remove_contact create_group remove_group add_contact_to_group remove_contact_from_group list_groups review_activity"
# A component's bytes must not depend on the machine. With the rust-src component installed, rustc
# writes the standard library's local paths into a module. Map them back to /rustc/<commit>, as rustc
# does without rust-src, so every machine builds the same module digest.
export CARGO_TARGET_WASM32_UNKNOWN_UNKNOWN_RUSTFLAGS="--remap-path-prefix=$(cd $K && rustc --print sysroot)/lib/rustlib/src/rust=/rustc/$(cd $K && rustc -vV | awk '/commit-hash/{print $2}')"
L="$T/../catalogs/DOMAIN_LEDGER_TEMPLATE.md dossier/CR_0_FULL_DOMAIN_LEDGER_COLLATZ_CONJECTURE.md dossier/DOMAIN_DECISIONS_COLLATZ_CONJECTURE.md"
RC=verification/RUN_CASES_COLLATZ_CONJECTURE.json
FUEL=100000000
PASS=0
FAIL=0
if [ "$MODE" = scratch ]; then INTO=$TMP; else INTO=$W; fi
SNAP=$INTO/snapshots EVID=$INTO/evidence
mkdir -p $SNAP $EVID $TMP/serve_data

check() {
  local name=$1 want=$2
  shift 2
  local out code
  out=$("$@" 2>&1)
  code=$?
  printf '%s\n' "$out" > "$TMP/out/$((PASS + FAIL + 1)).txt"
  if [ $code -eq 0 ] && printf '%s\n' "$out" | grep -Eq -- "$want"; then
    PASS=$((PASS + 1))
    printf 'ok    %s\n' "$name"
  else
    FAIL=$((FAIL + 1))
    printf 'FAIL  %s (exit %s)\n' "$name" "$code"
    printf '%s\n' "$out" | tail -8 | sed 's/^/      /'
  fi
}

record_of() {
  printf '%s\n' "$1" | awk '/^record /{print $2}' | tail -1
}

GENERATED="pgc-ri2-platforms/platforms/local_unsigned/registry/platform-policy/PLATFORM_PROFILE/PPNP_LOCAL_UNSIGNED.yaml pgc-ri2-platforms/platforms/local_unsigned/registry/platform-policy/ENVIRONMENT_PROFILE/PPEP_LOCAL_UNSIGNED.yaml pgc-ri2-platforms/platforms/local_unsigned/registry/platform-behavior/PLACEMENT/PBPL_LOCAL_UNSIGNED.yaml pgc-ri2-platforms/platforms/local_unsigned/registry/platform-behavior/SCHEDULING/PBSC_LOCAL_UNSIGNED.yaml pgc-ri2-platforms/platforms/local_unsigned/registry/platform-behavior/STATE_AND_STORAGE/PBST_LOCAL_UNSIGNED.yaml pgc-ri2-platforms/platforms/local_unsigned/registry/platform-behavior/RECOVERY/PBRC_LOCAL_UNSIGNED.yaml pgc-ri2-platforms/platforms/local_unsigned/registry/platform-behavior/EXTERNAL_EFFECTS/PBEF_LOCAL_UNSIGNED.yaml pgc-ri2-platforms/platforms/local_unsigned/registry/platform-behavior/INTERACTION_BINDING/PBBD_LOCAL_UNSIGNED.yaml pgc-ri2-platforms/platforms/local_unsigned/registry/platform-behavior/PLATFORM_EVIDENCE/PBEV_LOCAL_UNSIGNED.yaml pgc-ri2-platforms/platforms/local_unsigned/registry/platform-behavior/BUDGET/PBBG_LOCAL_UNSIGNED.yaml pgc-ri2-platforms/platforms/local_unsigned/registry/platform-behavior/CHANGE_AND_VERSIONING/PBUP_LOCAL_UNSIGNED.yaml pgc-ri2-platforms/platforms/local_unsigned/registry/platform-behavior/DEBUG_LOG/PBDL_LOCAL_UNSIGNED.yaml pgc-ri2-platforms/platforms/local_unsigned/registry/platform-behavior/READ_OPERATION pgc-ri2-platforms/platforms/signed_federated/registry/platform-policy/PLATFORM_PROFILE/PPNP_SIGNED_FEDERATED.yaml pgc-ri2-platforms/platforms/signed_federated/registry/platform-policy/ENVIRONMENT_PROFILE/PPEP_SIGNED_FEDERATED.yaml pgc-ri2-platforms/platforms/signed_federated/registry/platform-behavior/PLACEMENT/PBPL_SIGNED_FEDERATED.yaml pgc-ri2-platforms/platforms/signed_federated/registry/platform-behavior/SCHEDULING/PBSC_SIGNED_FEDERATED.yaml pgc-ri2-platforms/platforms/signed_federated/registry/platform-behavior/STATE_AND_STORAGE/PBST_SIGNED_FEDERATED.yaml pgc-ri2-platforms/platforms/signed_federated/registry/platform-behavior/RECOVERY/PBRC_SIGNED_FEDERATED.yaml pgc-ri2-platforms/platforms/signed_federated/registry/platform-behavior/EXTERNAL_EFFECTS/PBEF_SIGNED_FEDERATED.yaml pgc-ri2-platforms/platforms/signed_federated/registry/platform-behavior/INTERACTION_BINDING/PBBD_SIGNED_FEDERATED.yaml pgc-ri2-platforms/platforms/signed_federated/registry/platform-behavior/PLATFORM_EVIDENCE/PBEV_SIGNED_FEDERATED.yaml pgc-ri2-platforms/platforms/signed_federated/registry/platform-behavior/BUDGET/PBBG_SIGNED_FEDERATED.yaml pgc-ri2-platforms/platforms/signed_federated/registry/platform-behavior/CHANGE_AND_VERSIONING/PBUP_SIGNED_FEDERATED.yaml pgc-ri2-platforms/platforms/signed_federated/registry/platform-behavior/DEBUG_LOG/PBDL_SIGNED_FEDERATED.yaml pgc-ri2-platforms/platforms/signed_federated/registry/platform-behavior/READ_OPERATION pgc-ri2-platforms/platforms/signed_federated/construction_proposals pgc-ri2-platforms/platforms/local_unsigned/dossier/seeds pgc-ri2-platforms/platforms/signed_federated/dossier/seeds pgc-ri2-platforms/platforms/local_unsigned/construction_proposals pgc-ri2-domains/collatz_conjecture/registry pgc-ri2-domains/collatz_conjecture/construction_proposals pgc-ri2-domains/collatz_conjecture/verification/RUN_CASES_COLLATZ_CONJECTURE.json pgc-ri2-domains/collatz_conjecture/verification/DERIVATION_COLLATZ_CONJECTURE.json pgc-ri2-domains/address_book/registry pgc-ri2-domains/address_book/construction_proposals pgc-ri2-domains/address_book/verification/RUN_CASES_ADDRESS_BOOK.json pgc-ri2-domains/address_book/verification/DERIVATION_ADDRESS_BOOK.json pgc-ri2-domains/book_library/registry pgc-ri2-domains/book_library/construction_proposals pgc-ri2-domains/book_library/verification/RUN_CASES_BOOK_LIBRARY.json pgc-ri2-domains/book_library/verification/DERIVATION_BOOK_LIBRARY.json pgc-ri2-domains/crypto_wallet/registry pgc-ri2-domains/crypto_wallet/construction_proposals pgc-ri2-domains/crypto_wallet/verification/RUN_CASES_CRYPTO_WALLET.json pgc-ri2-domains/crypto_wallet/verification/DERIVATION_CRYPTO_WALLET.json pgc-ri2-domains/crypto_wallet/dossier/CR_1_FULL_DOMAIN_LEDGER_CRYPTO_WALLET.md pgc-ri2-domains/web_mail/registry pgc-ri2-domains/web_mail/construction_proposals pgc-ri2-domains/web_mail/verification/RUN_CASES_WEB_MAIL.json pgc-ri2-domains/web_mail/verification/DERIVATION_WEB_MAIL.json"

echo "== $MODE · scratch $TMP"
if [ "$MODE" = --clean ]; then
  echo "== clean slate: the old live set and generated files go to $TMP/retired"
  mkdir -p $TMP/retired/before
  for f in snapshots evidence module_cache data; do
    [ -d $W/$f ] && mv $W/$f $TMP/retired/$f
    mkdir -p $W/$f
  done
  (cd $W && tar cf - $GENERATED) | (cd $TMP/retired/before && tar xf -)
  for g in $GENERATED; do rm -rf "${W:?}/$g"; done
  mkdir -p $W/pgc-ri2-platforms/platforms/local_unsigned/dossier/seeds $W/pgc-ri2-platforms/platforms/signed_federated/dossier/seeds $W/pgc-ri2-platforms/platforms/local_unsigned/construction_proposals $W/pgc-ri2-platforms/platforms/signed_federated/construction_proposals $D/registry $D/construction_proposals $WM/registry $WM/construction_proposals $WMC/registry $WMC/construction_proposals $BL/registry $BL/construction_proposals $CW/registry $CW/construction_proposals
  find $W/pgc-ri2-* -type d \( -name target -o -name views \) -prune -exec rm -rf {} +
  check "nothing generated is left" "^none$" bash -c "cd $W && ls $GENERATED 2>/dev/null | grep -v ':$' | grep -c . | sed 's/^0$/none/'"
fi
echo "== machines"
check "snapshot crates build and test" "test result: ok" bash -c "cd $W/pgc-ri2-snapshot && cargo build --release -q && cargo test --release -q"
check "construction builds and tests" "test result: ok" bash -c "cd $W/pgc-ri2-construction && cargo build --release -q && cargo test --release -q"
check "execution builds and tests" "36 passed" bash -c "cd $W/pgc-ri2-execution && cargo build --release -q && cargo test --release -q"
check "the mail client passes its tests against the stand-in" "12 passed" bash -c "cd $W/pgc-ri2-execution && cargo test --release -q -p pgc-ri2-mail"

echo "== change requests"
# each signed CR: its lines numbered, and its check clean, which also compares the committed
# ledger, decision log and case requests with a fresh projection. A later CR holds only its change,
# and its check composes it with the CRs before it and compares the committed diff too (D57)
for c in web_wallet:0 web_wallet:1 collatz_conjecture:0 web_mail:0 web_mail:1 web_mail:2 web_mail:3; do
  d=${c%:*} n=${c#*:}
  CRF=$W/pgc-ri2-domains/$d/dossier/change_requests/cr_$n/CR_${n}_REQUEST_$(printf '%s' $d | tr a-z A-Z).md
  check "$d CR_$n: every line is numbered" "0 unnumbered, 0 other problems" python3 -I $T/change_request/number_lines.py $CRF --check
  check "$d CR_$n: checks clean, and the committed projection equals it" " 0 problems" python3 -I $T/change_request/check_cr.py $CRF $W $(dirname $CRF)/carry
done

echo "== the platform, with one command"
BEFORE=$(folders $SNAP 2>/dev/null | wc -l)
OUT=$(python3 -I $T/build.py platform $PL --workspace $W --into $INTO 2>&1)
check "one command builds local_unsigned" "^genesis " printf '%s\n' "$OUT"
G=$(printf '%s\n' "$OUT" | awk '/^genesis /{print $2}')
# The build writes the operator token. Every read through the inspector names it and the evidence
# folder (SM-13, AI-18), and tools/lib/baseline.py takes both from the environment.
TOKEN=$INTO/data/platform/operator.token
export RI2_READER_TOKEN=$TOKEN RI2_READER_EVIDENCE=$EVID
check "one command builds signed_federated, a second profile on the same template" "^genesis " bash -c "python3 -I $T/build.py platform $W/pgc-ri2-platforms/platforms/signed_federated --workspace $W --into $TMP/build_federated"
check "the store commits whole or not at all, and replays the same" "7 of 7 store checks pass" $X/check-store $PR/target/wasm32-unknown-unknown/release/platform_store_records.wasm --fuel $FUEL
cd $PL
check "platform lanes regenerate unchanged" "^same$" bash -c "python3 -I $T/lanes/seeds_to_platform_lanes.py dossier/seeds/SEED_POLICY_LOCAL_UNSIGNED.yaml dossier/seeds/SEED_BEHAVIOR_LOCAL_UNSIGNED.yaml $T/../catalogs/PLATFORM_LANE_MAP.md $TMP/lanes >/dev/null && cd $TMP/lanes && for f in */*/*.yaml; do cmp -s \$f $PL/registry/\$f || exit 1; done && echo same"
F=$W/pgc-ri2-platforms/platforms/signed_federated/dossier/seeds
check "signed_federated's lanes regenerate unchanged" "^same$" bash -c "python3 -I $T/lanes/seeds_to_platform_lanes.py $F/SEED_POLICY_SIGNED_FEDERATED.yaml $F/SEED_BEHAVIOR_SIGNED_FEDERATED.yaml $T/../catalogs/PLATFORM_LANE_MAP.md $TMP/federated_lanes >/dev/null && cd $TMP/federated_lanes && for f in */*/*.yaml; do cmp -s \$f $W/pgc-ri2-platforms/platforms/signed_federated/registry/\$f || exit 1; done && echo same"
for sys in local_unsigned signed_federated; do
  S=$W/pgc-ri2-platforms/platforms/$sys/dossier/seeds; U=$(printf '%s' $sys | tr a-z A-Z)
  check "the lane map writes only what the kind contracts admit, for $sys" "^0 findings " python3 -I $T/lanes/check_lane_map.py $T/../catalogs/PLATFORM_LEDGER_TEMPLATE.md $T/../catalogs/PLATFORM_LANE_MAP.md $S/SEED_POLICY_$U.yaml $S/SEED_BEHAVIOR_$U.yaml $W/pgc-ri2-platforms/registry/platform-policy/*/*.md $(find $W/pgc-ri2-platforms/platforms/$sys/registry -name '*.md' | sort)
done
S=$W/pgc-ri2-platforms/platforms/local_unsigned/dossier/seeds
grep -v 'only_when: \[A-1' $T/../catalogs/PLATFORM_LANE_MAP.md > $TMP/PLANTED_LANE_MAP.md
check "the lane map check refuses a map that writes the interaction binding without a boundary" "the map refuses an answer the template allows: PBBD_LOCAL_UNSIGNED.actor_identity: C7-2 chose 'not applicable'" bash -c "python3 -I $T/lanes/check_lane_map.py $T/../catalogs/PLATFORM_LEDGER_TEMPLATE.md $TMP/PLANTED_LANE_MAP.md $S/SEED_POLICY_LOCAL_UNSIGNED.yaml $S/SEED_BEHAVIOR_LOCAL_UNSIGNED.yaml $W/pgc-ri2-platforms/registry/platform-policy/*/*.md; test \$? -eq 1"

echo "== Collatz, with one command"
OUT=$(python3 -I $T/build.py domain $D --platform $PL --workspace $W --into $INTO --package $TMP/releases 2>&1)
check "one command builds Collatz to an executable snapshot" "^executable snapshot " printf '%s\n' "$OUT"
check "the Collatz build seals on the same genesis" "^genesis $G$" printf '%s\n' "$OUT"
check "Collatz passes every run case end to end" "^24 of 24 cases pass their run" printf '%s\n' "$OUT"
check "Collatz is complete on all three measures" "^collatz_conjecture is complete$" printf '%s\n' "$OUT"
# the folder of the snapshot an identity names, through its store's names index (D42)
at() { python3 -I $T/lib/store.py at "$1" "$2"; }
# every snapshot folder a store's names index lists
folders() { python3 -I $T/lib/store.py folders "$1"; }
# a change's build output holds its from-scratch build too (D57); own() leaves those lines out
own() { printf '%s\n' "$OUT" | awk '/ from scratch, from /{skip=1} /^7\. from scratch: /{skip=0; next} !skip'; }
field() { own | awk -v k="$1" '$1 == k {print $2}'; }
check "inspector cases: a reader needs standing, and every read leaves a record" "16 cases, 0 failed" python3 -I $T/tests/inspector_cases.py $I $(at $SNAP $G) $W/pgc-ri2-platforms/registry
P=$(field policy) S=$(field behavior) B=$(field binding) RUN=$(field run)
R1=$(printf '%s\n' "$OUT" | awk '$1 == "check" && $3 ~ /DBCT_WORK_OUT_THE_SEQUENCE/ {print $2}')
R2=$(printf '%s\n' "$OUT" | awk '$1 == "check" && $3 ~ /DBCS_APPEND_THE_RUN/ {print $2}')
check "the Collatz package reruns every case from an empty folder, its planted module with it" "16 cases, 0 failed" python3 -I $T/tests/release_cases.py $I $X/run-cases $TMP/releases/$(field release) --fuel $FUEL

echo "== address_book, with one command"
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
check "address_book modules regenerate unchanged" "^same$" bash -c "python3 -I $T/lanes/ledger_to_modules.py $WL $TMP/address_book_modules $I $(at $SNAP $G) >/dev/null && for o in $WOPS; do for f in Cargo.toml rust-toolchain.toml src/lib.rs; do cmp -s $WI/\$o/\$f $TMP/address_book_modules/\$o/\$f || exit 1; done; done && echo same"
check "address_book run cases regenerate unchanged" "^same$" bash -c "python3 -I $T/lanes/ledger_to_run_cases.py $WL registry $TMP/address_book_run_cases.json --requests $WCR >/dev/null && cmp -s $TMP/address_book_run_cases.json $WRC && echo same"
# the planted defects: each makes one edit to a generated module, which the runtime must catch
WPL=""
for f in $WM/verification/defects/PLANTED_*.json; do
  N=$(basename $f .json)
  M=$(python3 -I -c "import json,sys; print(json.load(open(sys.argv[1]))['edit']['module'])" $f)
  check "planted $N builds" "^planted" bash -c "python3 -I $T/tests/plant_module.py $f $WI $TMP/$N && cd $TMP/$N/$M && cargo build -q --target wasm32-unknown-unknown --release"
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
cd $D
for s in $(folders $SNAP); do
  check "snapshot ${s#$SNAP/} is accepted" "^accepted snapshot" bash -c "'$CB' --accept '$s' | tail -1"
done
if [ "$MODE" = --live ]; then
  check "the live set gains no snapshot" "^same$" bash -c "[ $(folders $SNAP | wc -l) -eq $BEFORE ] && echo same"
fi
check "the Collatz binding holds each module it binds as a component leaf" "^6$" python3 -I -c "import json,sys; r=json.load(open(sys.argv[1]+'/root.json')); print(sum(1 for m in r['members'] for p in m['parts'] for l in p['leaves'] if l['type']=='component'))" $(at $SNAP $B)
# D43: a store holds each artifact and component once, in the release folder that first sealed it
check "the store holds each artifact and component once" "^once$" python3 -I -c "import hashlib,sys; from pathlib import Path; s=Path(sys.argv[1]); fs=[f for f in s.glob('*/*/*/**/*') if f.is_file() and f.relative_to(s).parts[2] in ('artifacts','components')]; seen=[(f.relative_to(s).parts[3:], hashlib.sha256(f.read_bytes()).hexdigest()) for f in fs]; print('once' if fs and len(seen)==len(set(seen)) else f'{len(seen)-len(set(seen))} stored again')" $SNAP
check "the runtime takes no module store: modules come only from the snapshot" "is not a flag of run" bash -c "$X/run $(at $SNAP $B) collatz.sequence --caller x --modules $W/module_cache --data $TMP/x --evidence $TMP/x --fuel 1 start=7 2>&1 || true"

echo "== book_library, with one command"
OUT=$(python3 -I $T/build.py domain $BL --platform $PL --workspace $W --into $INTO --package $TMP/releases 2>&1)
check "one command builds book_library to an executable snapshot" "^executable snapshot " printf '%s\n' "$OUT"
check "book_library passes every run case: sameness, lookups, states, filters, links and events" "^40 of 40 cases pass their run" printf '%s\n' "$OUT"
check "book_library is complete on all three measures" "^book_library is complete$" printf '%s\n' "$OUT"
check "each book_library component passes its checks" "^10$" bash -c "printf '%s\n' \"\$1\" | grep -c '^check [0-9a-f]* book_library::DBCS_'" _ "$OUT"
BLB=$(field binding)
BLREL=$(field release)
BLCK=$(printf '%s\n' "$OUT" | awk -v e=$EVID '$1 == "check" {printf "%s/%s.json ", e, $2}')
check "the book_library release package verifies, runs from an empty folder, traces each artifact and refuses each altered member" "16 cases, 0 failed" python3 -I $T/tests/release_cases.py $I $X/run-cases $TMP/releases/$BLREL --fuel $FUEL
check "book_library ledger checks clean under its laws" "25 of 25 questions answered" python3 -I $T/ledger/check_ledger.py check $BLL --laws $W/pgc-ri2-platforms/registry/platform-policy/KIND_CONTRACT/PPKC_OBJECT_TYPE.md $W/pgc-ri2-platforms/registry/platform-policy/KIND_CONTRACT/PPKC_LINK_TYPE.md $W/pgc-ri2-platforms/registry/platform-policy/KIND_CONTRACT/PPKC_WORKFLOW.md $T/../catalogs/DOMAIN_LEDGER_LAWS.md
check "book_library ledger defects: lookups, filters, links, sameness, events and a masked refusal (K8), and their lookalikes" "20 cases, 0 failed" python3 -I $T/tests/ledger_cases.py $BLL $BL/verification/defects/LEDGER_DEFECTS.json --laws $T/../catalogs/DOMAIN_LEDGER_LAWS.md
check "book_library modules regenerate unchanged" "^same$" bash -c "python3 -I $T/lanes/ledger_to_modules.py $BLL $TMP/book_library_modules $I $(at $SNAP $G) >/dev/null && for o in $BLOPS; do for f in Cargo.toml rust-toolchain.toml src/lib.rs; do cmp -s $BL/implementation/\$o/\$f $TMP/book_library_modules/\$o/\$f || exit 1; done; done && echo same"
check "book_library run cases regenerate unchanged" "^same$" bash -c "cd $BL && python3 -I $T/lanes/ledger_to_run_cases.py $BLL registry $TMP/book_library_run_cases.json --requests verification/CASE_REQUESTS_BOOK_LIBRARY.md >/dev/null && cmp -s $TMP/book_library_run_cases.json verification/RUN_CASES_BOOK_LIBRARY.json && echo same"
# the planted defects: each makes one edit to a generated module, which a run case must catch
BPL=""
for f in $BL/verification/defects/PLANTED_*.json; do
  N=$(basename $f .json)
  M=$(python3 -I -c "import json,sys; print(json.load(open(sys.argv[1]))['edit']['module'])" $f)
  check "planted $N builds" "^planted" bash -c "python3 -I $T/tests/plant_module.py $f $BL/implementation $TMP/bl_$N && cd $TMP/bl_$N/$M && cargo build -q --target wasm32-unknown-unknown --release"
  BPL="$BPL --planted $f $TMP/bl_$N/$M/target/wasm32-unknown-unknown/release/book_library_$M.wasm"
done
OUT=$(cd $BL && $X/run-cases $(at $SNAP $BLB) verification/RUN_CASES_BOOK_LIBRARY.json --evidence $EVID --fuel $FUEL $BPL 2>&1)
check "book_library run cases pass: earlier requests, store changes, events, and records with no content" "40 of 40 cases pass" printf '%s\n' "$OUT"
BLRUN=$(record_of "$OUT")
check "every book_library check record and run record fits the shape" " 0 misses" bash -c "cd $PL && python3 -I $T/evidence/check_records.py ../../registry $BLCK --executions-of $EVID/$BLRUN.json"
check "the runtime catches every book_library planted defect" "^3$" bash -c "printf '%s\n' \"\$1\" | grep -c '^ok   the planted defect'" _ "$OUT"
check "no book_library planted defect passes" "^0$" bash -c "printf '%s\n' \"\$1\" | grep -c '^FAIL the planted defect' || true" _ "$OUT"
check "a registration's record names the three events it announced" "^book_library::DBEV_BOOK_REGISTERED book_library::DBEV_PHYSICAL_COPY_REGISTERED book_library::DBEV_WORK_REGISTERED$" python3 -I -c "import json,sys; from pathlib import Path; print(next(' '.join(e['event'] for e in r['determinative']['announced']) for r in map(lambda f: json.loads(f.read_text()), sorted(Path(sys.argv[1]).glob('*.json'))) if 'WORK_REGISTERED' in str(r.get('determinative', {}).get('announced'))))" $EVID

echo "== crypto_wallet: a first release, then a change request built on it"
# the domain folder holds the latest change request, so the first release builds as it stood: from a
# copy whose registry and proposals start empty
CW0=$TMP/first_release/crypto_wallet
mkdir -p $CW0/registry $CW0/construction_proposals
rsync -a --exclude target $CW/dossier $CW/implementation $CW/verification $CW0/
OUT=$(python3 -I $T/build.py domain $CW0 --platform $PL --workspace $W --into $INTO --package $TMP/releases 2>&1)
check "one command builds crypto_wallet's first release, the participants" "^20 of 20 cases pass their run" printf '%s\n' "$OUT"
check "the first release is complete on all three measures" "^crypto_wallet is complete$" printf '%s\n' "$OUT"
CWR0=$(field release)
check "the first release verifies, runs from an empty folder and refuses each altered member" "16 cases, 0 failed" python3 -I $T/tests/release_cases.py $I $X/run-cases $TMP/releases/$CWR0 --fuel $FUEL
check "the first release carries only the requirements of change request 0" "^CRYPTO_WALLET_PROBLEM_STATEMENT.md CR_0_FULL_DOMAIN_LEDGER_CRYPTO_WALLET.md DOMAIN_DECISIONS_CRYPTO_WALLET.md DOMAIN_LEDGER_TEMPLATE.md MANIFEST_CRYPTO_WALLET.yaml$" bash -c "LC_ALL=C ls $TMP/releases/$CWR0/requirements | tr '\n' ' ' | sed 's/ $//'"
OUT=$(python3 -I $T/build.py domain $CW --platform $PL --workspace $W --into $INTO --package $TMP/releases --change $CW/dossier/CR_1_DIFF_WALLET.md --predecessor $TMP/releases/$CWR0 2>&1)
check "change request 1 builds the wallets on the first release" "^executable snapshot " printf '%s\n' "$OUT"
check "the change request passes every run case, old and new" "^30 of 30 cases pass their run" printf '%s\n' "$OUT"
check "the change request is complete on all three measures" "^crypto_wallet is complete$" printf '%s\n' "$OUT"
check "each of the three proposals lists only what changed" "^3$" bash -c "printf '%s\n' \"\$1\" | grep -c '^[346]\. the [a-z]* changes [0-9]* artifacts'" _ "$OUT"
check "the address comes from a transform a developer wrote, checked against the run cases" "^check [0-9a-f]* crypto_wallet::DBCT_DERIVE_THE_ADDRESS$" printf '%s\n' "$OUT"
CWB=$(field binding)
CWREL=$(field release)
CWCK=$(own | awk -v e=$EVID '$1 == "check" {printf "%s/%s.json ", e, $2}')
check "the change request's release names the first as its predecessor" "^$CWR0$" python3 -I -c "import json,sys; print(json.load(open(sys.argv[1]))['predecessor'])" $TMP/releases/$CWREL/release.json
check "the release chain verifies, and refuses a past release altered or left out" "18 cases, 0 failed" python3 -I $T/tests/release_cases.py $I $X/run-cases $TMP/releases/$CWREL --fuel $FUEL
check "construction seals one successor in a domain's chain, and refuses a second head" "2 cases, 0 failed" python3 -I $T/tests/head_cases.py $CB $CW $SNAP $W/module_cache CRYPTO_WALLET_POLICY registry/domain-policy/DOMAIN_CONSTITUTION/DPCN_CRYPTO_WALLET.yaml "Grounds are required to reject a participant." "Grounds are needed to reject a participant."
check "crypto_wallet's ledger checks clean under its laws" "25 of 25 questions answered" python3 -I $T/ledger/check_ledger.py check $CWL --laws $W/pgc-ri2-platforms/registry/platform-policy/KIND_CONTRACT/PPKC_OBJECT_TYPE.md $W/pgc-ri2-platforms/registry/platform-policy/KIND_CONTRACT/PPKC_LINK_TYPE.md $W/pgc-ri2-platforms/registry/platform-policy/KIND_CONTRACT/PPKC_WORKFLOW.md $T/../catalogs/DOMAIN_LEDGER_LAWS.md
check "crypto_wallet ledger defects: computations and what they read, finds in a state, one to one links, patterns, and their lookalikes" "12 cases, 0 failed" python3 -I $T/tests/ledger_cases.py $CWL $CW/verification/defects/LEDGER_DEFECTS.json
check "crypto_wallet modules regenerate unchanged" "^same$" bash -c "python3 -I $T/lanes/ledger_to_modules.py $CWL $TMP/crypto_wallet_modules $I $(at $SNAP $G) >/dev/null && for o in $CWOPS; do for f in Cargo.toml rust-toolchain.toml src/lib.rs; do cmp -s $CW/implementation/\$o/\$f $TMP/crypto_wallet_modules/\$o/\$f || exit 1; done; done && echo same"
check "crypto_wallet run cases regenerate unchanged" "^same$" bash -c "cd $CW && python3 -I $T/lanes/ledger_to_run_cases.py $CWL registry $TMP/crypto_wallet_run_cases.json --requests verification/CASE_REQUESTS_CRYPTO_WALLET.md >/dev/null && cmp -s $TMP/crypto_wallet_run_cases.json verification/RUN_CASES_CRYPTO_WALLET.json && echo same"
CPL=""
for f in $CW/verification/defects/PLANTED_*.json; do
  N=$(basename $f .json)
  M=$(python3 -I -c "import json,sys; print(json.load(open(sys.argv[1]))['edit']['module'])" $f)
  check "planted $N builds" "^planted" bash -c "python3 -I $T/tests/plant_module.py $f $CW/implementation $TMP/cw_$N && cd $TMP/cw_$N/$M && cargo build -q --target wasm32-unknown-unknown --release"
  CPL="$CPL --planted $f $TMP/cw_$N/$M/target/wasm32-unknown-unknown/release/crypto_wallet_$M.wasm"
done
OUT=$(cd $CW && $X/run-cases $(at $SNAP $CWB) verification/RUN_CASES_CRYPTO_WALLET.json --evidence $EVID --fuel $FUEL $CPL 2>&1)
check "crypto_wallet run cases pass with its planted modules beside them" "30 of 30 cases pass" printf '%s\n' "$OUT"
CWRUN=$(record_of "$OUT")
check "every crypto_wallet check record and run record fits the shape" " 0 misses" bash -c "cd $PL && python3 -I $T/evidence/check_records.py ../../registry $CWCK --executions-of $EVID/$CWRUN.json"
check "the runtime catches every crypto_wallet planted defect" "^3$" bash -c "printf '%s\n' \"\$1\" | grep -c '^ok   the planted defect'" _ "$OUT"
check "no crypto_wallet planted defect passes" "^0$" bash -c "printf '%s\n' \"\$1\" | grep -c '^FAIL the planted defect' || true" _ "$OUT"

echo "== web_mail: CR_0 to CR_3, each built on the release before, each from a signed CR (D57)"
# The chain builds in a copy whose registry and proposals start empty, so the live folder's later
# artifacts never meet an earlier CR, in either mode. Each later CR holds only its change, and each
# change build proves it equals its full ledger built from scratch. The copy's generated folders then
# replace the live ones: --clean refills them, and the default mode writes the same bytes back
WMC0=$TMP/first_release/web_mail
mkdir -p $WMC0/registry $WMC0/construction_proposals
rsync -a --exclude target $WMC/dossier $WMC/implementation $WMC/verification $WMC0/
OUT=$(python3 -I $T/build.py domain $WMC0 --platform $PL --workspace $W --into $INTO --package $TMP/releases 2>&1)
check "one command builds web_mail's first release, list inbox" "^9 of 9 cases pass their run" printf '%s\n' "$OUT"
check "web_mail's first release is complete on all three measures" "^web_mail is complete$" printf '%s\n' "$OUT"
WMREL=$(field release)
check "a second build reproduces the release identity" "^same$" bash -c "mkdir -p $TMP/again && python3 -I $T/build.py domain $WMC0 --platform $PL --workspace $W --into $TMP/again --package $TMP/releases_again 2>&1 | grep -qx 'release $WMREL' && echo same"
for c in "1:open a message:16" "2:mark a message:26" "3:send a message:34"; do
  n=${c%%:*} rest=${c#*:} what=${rest%:*} cases=${rest##*:}
  SCR=""
  [ $n = 3 ] && SCR="--scratch $TMP/web_mail_scratch"
  OUT=$(python3 -I $T/build.py domain $WMC0 --platform $PL --workspace $W --into $INTO --package $TMP/releases --change $WMC0/dossier/CR_${n}_DIFF_WEB_MAIL.md --predecessor $TMP/releases/$WMREL $SCR 2>&1)
  check "web_mail CR_$n, $what, passes every run case, old and new" "^$cases of $cases cases pass their run" printf '%s\n' "$OUT"
  check "web_mail CR_$n is complete on all three measures" "^web_mail is complete$" printf '%s\n' "$OUT"
  check "web_mail CR_$n equals its full ledger built from scratch, apart from the chain" "^7\. from scratch: the same executable snapshot, apart from the chain$" printf '%s\n' "$OUT"
  WMREL=$(field release)
done
rsync -a --delete $WMC0/registry/ $WMC/registry/
rsync -a --delete $WMC0/construction_proposals/ $WMC/construction_proposals/
cp $WMC0/verification/RUN_CASES_WEB_MAIL.json $WMC0/verification/DERIVATION_WEB_MAIL.json $WMC/verification/
check "all four web_mail components pass their checks" "^4$" bash -c "printf '%s\n' \"\$1\" | awk '\$1 == \"check\" && \$3 ~ /^web_mail::DBCS_/ {print \$3}' | sort -u | wc -l | tr -d ' '" _ "$OUT"
WMB=$(field binding)
check "web_mail's release chain verifies, and refuses a past release altered or left out" "18 cases, 0 failed" python3 -I $T/tests/release_cases.py $I $X/run-cases $TMP/releases/$WMREL --fuel $FUEL
# the behavior defects judge against the policy the from-scratch build sealed on the genesis
WMSP=$(printf '%s\n' "$OUT" | awk '/ from scratch, from /{on=1} on && $1 == "policy" {print $2; exit}')
check "web_mail behavior defects: each side effect asks what its door declares, reads the domain secret exactly when it imports keyed_hash, each name mirrors its reference (N1), and each workflow owns its contracts" "8 cases, 0 failed" bash -c "cd $WMC && python3 -I $T/tests/change_cases.py $CB registry $TMP/web_mail_scratch/store/snapshots $WMSP verification/defects/BEHAVIOR_DEFECTS.json"
check "web_mail ledger checks clean under its laws" "25 of 25 questions answered" python3 -I $T/ledger/check_ledger.py check $WML
check "web_mail modules regenerate unchanged" "^same$" bash -c "python3 -I $T/lanes/ledger_to_modules.py $WML $TMP/web_mail_modules $I $(at $SNAP $G) >/dev/null && for o in $WMOPS; do for f in Cargo.toml rust-toolchain.toml src/lib.rs; do cmp -s $WMC/implementation/\$o/\$f $TMP/web_mail_modules/\$o/\$f || exit 1; done; done && echo same"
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

echo "== events with one operation, a rebase, a removal, and the release tag"
# a copy of Collatz whose one operation announces an event
EV=$TMP/with_event/collatz_conjecture
mkdir -p $EV/registry $EV/construction_proposals
rsync -a --exclude target $D/dossier $D/implementation $D/verification $EV/
printf -- '- operation: compute sequence\n  event: sequence computed\n  carries: []\n' > $TMP/event.yaml
python3 -I $T/tests/answer.py set $EV/dossier/CR_0_FULL_DOMAIN_LEDGER_COLLATZ_CONJECTURE.md $EV/dossier/DOMAIN_DECISIONS_COLLATZ_CONJECTURE.md O-4 $TMP/event.yaml >/dev/null
OUT=$(python3 -I $T/build.py domain $EV --platform $PL --workspace $W --into $TMP/with_event_into 2>&1)
check "a domain with one operation announces an event, and passes every run case" "^24 of 24 cases pass their run" printf '%s\n' "$OUT"
check "its run records name the event" "^announced$" python3 -I -c "import json,sys; from pathlib import Path; print('announced' if any('DBEV_SEQUENCE_COMPUTED' in str(json.loads(f.read_text()).get('determinative', {}).get('announced')) for f in Path(sys.argv[1]).glob('*.json')) else 'none')" $TMP/with_event_into/evidence
# a change request drafted before a platform change points at the release again
mkdir -p $TMP/rebase
python3 -I -c "import re,sys; from pathlib import Path; t=Path(sys.argv[1]).read_text(); Path(sys.argv[2]).write_text(re.sub(r'(· baseline \x60)[0-9a-f]{64}', r'\g<1>' + '0'*64, t))" $CW/dossier/CR_1_DIFF_WALLET.md $TMP/rebase/CR_1_DIFF_WALLET.md
check "rebase points a change request at its predecessor release, and changes nothing else" "^same$" bash -c "python3 -I $T/ledger/check_ledger.py rebase $TMP/rebase/CR_1_DIFF_WALLET.md $CW/dossier/CR_0_FULL_DOMAIN_LEDGER_CRYPTO_WALLET.md $TMP/releases/$CWR0 >/dev/null && cmp -s $TMP/rebase/CR_1_DIFF_WALLET.md $CW/dossier/CR_1_DIFF_WALLET.md && echo same"
# a change request that removes an event, built on the wallets' release, in a copy of the store, so the
# live store keeps only the dossier's own releases
RM=$TMP/removal/crypto_wallet RMI=$TMP/removal_into
mkdir -p $RM $RMI && cp -R $SNAP $EVID $RMI/
rsync -a --exclude target $CW/dossier $CW/implementation $CW/verification $CW/registry $CW/construction_proposals $RM/
python3 -I -c "import sys; sys.path.insert(0, sys.argv[1]); import ledger; from pathlib import Path; raw = ledger.questions(Path(sys.argv[2]))['O-4']['raw']; print('\n- '.join(i for i in raw.split('\n- ') if 'participant rejected' not in i).rstrip())" $T/lib $RM/dossier/CR_1_FULL_DOMAIN_LEDGER_CRYPTO_WALLET.md > $TMP/quiet.yaml
CWH1=$(python3 -I -c "import json,sys; print(json.load(open(sys.argv[1]))['head'])" $TMP/releases/$CWREL/release.json)
python3 -I $T/tests/answer.py diff $RM/dossier/CR_1_FULL_DOMAIN_LEDGER_CRYPTO_WALLET.md $RM/dossier/DOMAIN_DECISIONS_CRYPTO_WALLET.md O-4 $TMP/quiet.yaml QUIET_REJECTION $CWH1 >/dev/null
OUT=$(python3 -I $T/build.py domain $RM --platform $PL --workspace $W --into $RMI --package $TMP/releases --change $RM/dossier/CR_2_DIFF_QUIET_REJECTION.md --predecessor $TMP/releases/$CWREL 2>&1)
check "a change request removes the event its ledger no longer names" "^4. the behavior changes 1 artifacts and removes 1$" printf '%s\n' "$OUT"
check "the release after the removal passes every run case" "^30 of 30 cases pass their run" printf '%s\n' "$OUT"
check "the release after the removal is complete" "^crypto_wallet is complete$" printf '%s\n' "$OUT"
CWR2=$(field release)
check "the release after the removal verifies down its chain, and lists the removed event as changed" "^verified crypto_wallet::DBEV_PARTICIPANT_REJECTED$" bash -c "$I --release $TMP/releases/$CWR2 >/dev/null && python3 -I -c \"import json,sys; r=json.load(open(sys.argv[1])); print('verified', next(c for c in r['changed'] if c.endswith('DBEV_PARTICIPANT_REJECTED')))\" $TMP/releases/$CWR2/release.json"
CWH2=$(python3 -I -c "import json,sys; print(json.load(open(sys.argv[1]))['head'])" $TMP/releases/$CWR2/release.json)
mkdir -p $TMP/removes
for case in "an event a workflow still announces|crypto_wallet::DBEV_PARTICIPANT_ACCEPTED|matches no identity" "a platform artifact|platform::PPKC_WORKFLOW|may not remove" "an artifact the baseline lacks|crypto_wallet::DBEV_NEVER_THERE|does not hold"; do
  IFS='|' read -r what gone says <<< "$case"
  printf 'proposal: REMOVE\nname: crypto_wallet.2@local_unsigned.0\nbaseline: %s\nproposed_by: domain_designer\nclosure:\n  claimed_profile: platform::PPNP_LOCAL_UNSIGNED\n  policy: []\ncandidates: []\nremoves:\n  - %s\n' $CWH2 $gone > $TMP/removes/P.yaml
  check "construction refuses to remove $what" "$says" bash -c "cd $TMP/removes && $CB P.yaml --snapshots $RMI/snapshots --evidence $TMP/removes/evidence; true"
done
check "a release's identity is published as a signed tag the owner makes" "tag -s release/crypto_wallet/cr-2 " python3 -I $T/release/package_to_tag.py $TMP/releases/$CWR2 $W/pgc-ri2-domains

echo "== signed_federated: signed snapshots, and a domain promoted unchanged"
SF=$W/pgc-ri2-platforms/platforms/signed_federated
PM=$TMP/promoted/crypto_wallet
mkdir -p $PM/registry $PM/construction_proposals
rsync -a --exclude target $CW/dossier $CW/implementation $CW/verification $PM/
rm -f $PM/dossier/CR_1_*
OUT=$(python3 -I $T/build.py domain $PM --platform $SF --workspace $W --into $TMP/signed 2>&1)
check "crypto_wallet's first release builds on the signed platform, and passes every run case" "^20 of 20 cases pass their run" printf '%s\n' "$OUT"
check "the promoted release is complete on all three measures" "^crypto_wallet is complete$" printf '%s\n' "$OUT"
PBN=$(field binding)
PB=$(at $TMP/signed/snapshots $PBN)
check "every snapshot on the signed platform carries the operator's signature" "^6$" bash -c "ls $TMP/signed/snapshots/signatures | grep -c '\.json$'"
check "promotion keeps every module, and every artifact but the profile it claims and the bindings' check records" "^DERB_ACCEPT_PARTICIPANT DERB_LIST_PARTICIPANTS DERB_REGISTER_PARTICIPANT DERB_REJECT_PARTICIPANT DPNP_CRYPTO_WALLET$" bash -c "diff -rq -x target $CW0/implementation $PM/implementation >/dev/null && diff -rq $CW0/registry $PM/registry | awk '{print \$2}' | xargs -n1 basename | sed 's/\.yaml$//' | sort | tr '\n' ' ' | sed 's/ $//'"
check "a node with no trusted key runs nothing from a signed snapshot" "give --trust" bash -c "$X/run-cases $PB $PM/verification/RUN_CASES_CRYPTO_WALLET.json --evidence $TMP/signed_runs --fuel $FUEL 2>&1; true"
$CB --keygen $TMP/other_operator >/dev/null
check "a node that trusts another key refuses the snapshot" "the verifier trusts" bash -c "$X/run-cases $PB $PM/verification/RUN_CASES_CRYPTO_WALLET.json --evidence $TMP/signed_runs --fuel $FUEL --trust $TMP/other_operator.pub 2>&1; true"
check "acceptance verifies the signature against the trusted key" "^accepted snapshot" bash -c "$CB --accept $PB --trust $TMP/signed/data/keys/signed_federated.pub | tail -1"
check "acceptance refuses a signed snapshot without a trusted key" "give --trust" bash -c "$CB --accept $PB; true"
mkdir -p $TMP/forged/snapshots && cp -R $TMP/signed/snapshots/. $TMP/forged/snapshots/ && python3 -I -c "import json,sys; p=sys.argv[1]; s=json.load(open(p)); s['signature']=s['signature'][::-1]; open(sys.argv[2],'w').write(json.dumps(s, separators=(',',':'), sort_keys=True))" $TMP/signed/snapshots/signatures/$PBN.json $TMP/forged/snapshots/signatures/$PBN.json
check "acceptance refuses a signature that does not hold" "does not hold" bash -c "$CB --accept $(at $TMP/forged/snapshots $PBN) --trust $TMP/signed/data/keys/signed_federated.pub; true"
CZ=$TMP/promoted/collatz_conjecture
mkdir -p $CZ/registry $CZ/construction_proposals
rsync -a --exclude target $D/dossier $D/implementation $D/verification $CZ/
check "a domain that needs a capability the platform lacks is refused before anything runs" "imports mutate_external, and 0 platform capabilities serve it" bash -c "python3 -I $T/build.py domain $CZ --platform $SF --workspace $W --into $TMP/signed_collatz 2>&1; true"

echo "== platform"
cd $PL
GP=construction_proposals/GENESIS_LOCAL_UNSIGNED.yaml
C=verification/defects
check "check_lanes refuses nothing" " 0 refused" python3 -I $T/lanes/check_lanes.py $GP
check "parity" "82 cases, 0 failed" python3 -I $T/evidence/check_parity.py $CB registry:../../registry $GP $C/PARITY_CASES.json
check "baseline cases" "15 cases, 0 failed" python3 -I $T/tests/baseline_cases.py $CB registry:../../registry $GP $C/BASELINE_CASES.json --modules $W/module_cache
check "construction cases: what holds by construction's own code" "12 cases, 0 failed" python3 -I $T/tests/construction_cases.py $CB $GP --modules $W/module_cache
check "every refusal row can refuse: each condition has a planted defect (TR-3a)" "^36 of 36 conditions have a planted defect" python3 -I $T/tests/refusal_coverage.py $W/pgc-ri2-platforms/registry/platform-policy/PLATFORM_CONSTITUTION $W/pgc-ri2-platforms/registry/platform-policy/KIND_CONTRACT/PPKC_KIND_CONTRACT.md --defects $W/pgc-ri2-platforms/platforms/*/verification/defects/*.json $W/pgc-ri2-domains/*/verification/defects/*.json
check "lookalikes construction admits: conditions that refuse nothing their requirement permits (EN-3)" "^33 of 36 conditions have an admitted lookalike" python3 -I $T/tests/refusal_coverage.py $W/pgc-ri2-platforms/registry/platform-policy/PLATFORM_CONSTITUTION $W/pgc-ri2-platforms/registry/platform-policy/KIND_CONTRACT/PPKC_KIND_CONTRACT.md --defects $W/pgc-ri2-platforms/platforms/*/verification/defects/*.json $W/pgc-ri2-domains/*/verification/defects/*.json
check "acceptance cases" "6 cases, 0 failed" python3 -I $T/tests/acceptance_cases.py $CB $GP $C/ACCEPTANCE_CASES.json --modules $W/module_cache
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
check "reading views from the machine blocks; no prose names what its block lacks" "^0 of 82 artifacts with prose" python3 -I $T/lanes/draw_reading_views.py views/blocks $GP --compare
check "no kind contract writes out a part its block gives" "^0 parts restate what their block gives" python3 -I $T/lanes/draw_reading_views.py views/blocks $GP --compare
for d in collatz_conjecture address_book web_mail; do
  check "reading views of $d" "^wrote [0-9]+ views" bash -c "cd $W/pgc-ri2-domains/$d && python3 -I $T/lanes/draw_reading_views.py views construction_proposals/*_POLICY.yaml construction_proposals/*_BEHAVIOR.yaml construction_proposals/*_BINDING.yaml"
done
for sys in local_unsigned signed_federated; do
  NAME=$(echo $sys | tr a-z A-Z)
  check "seeds of $sys regenerate unchanged" "^unchanged$" bash -c "cd $W/pgc-ri2-platforms/platforms/$sys && python3 -I $T/ledger/ledger_to_seeds.py $T/../catalogs/PLATFORM_LEDGER_TEMPLATE.md dossier/CR_0_FULL_PLATFORM_LEDGER_${NAME}.md dossier/PLATFORM_DECISIONS_${NAME}.md dossier/seeds >/dev/null && git diff --quiet -- dossier/seeds && echo unchanged"
done

echo "== Collatz checks"
cd $D
check "ledger checks clean under the ledger laws" "open: 0" python3 -I $T/ledger/check_ledger.py check $L --laws $T/../catalogs/DOMAIN_LEDGER_LAWS.md
check "ledger defects" "11 cases, 0 failed" python3 -I $T/tests/ledger_cases.py $L verification/defects/LEDGER_DEFECTS.json
check "case defects" "6 cases, 0 failed" python3 -I $T/tests/case_defects.py $L registry verification/defects/CASE_DEFECTS.json
check "run cases regenerate unchanged" "^same$" bash -c "python3 -I $T/lanes/ledger_to_run_cases.py $L registry $TMP/run_cases.json >/dev/null && cmp -s $TMP/run_cases.json $RC && echo same"
check "behavior defects" "8 cases, 0 failed" python3 -I $T/tests/change_cases.py $CB registry $SNAP $P verification/defects/BEHAVIOR_DEFECTS.json
check "policy defects" "2 cases, 0 failed" python3 -I $T/tests/change_cases.py $CB registry $SNAP $G verification/defects/POLICY_DEFECTS.json
check "build defects: each cause stops the build at its stage" "6 cases, 0 failed" python3 -I $T/tests/build_cases.py $D $PL $W verification/defects/BUILD_DEFECTS.json

echo "== address_book semantic model"
KD=$W/pgc-ri2-platforms/registry/platform-policy/KIND_CONTRACT
KS="$KD/PPKC_SUBDOMAIN.md $KD/PPKC_OBJECT_TYPE.md $KD/PPKC_LINK_TYPE.md $KD/PPKC_WORKFLOW.md"
LL=$T/../catalogs/DOMAIN_LEDGER_LAWS.md
KC="$KD/PPKC_KIND_CONTRACT.md $KS"
WR=$WM/registry/domain-policy
WI=$WM/registry/domain-behavior/WORKFLOW
WA="$WR/SUBDOMAIN/DPSD_ADDRESS_BOOK.yaml $WR/OBJECT_TYPE/DPOT_ACCOUNT.yaml $WR/OBJECT_TYPE/DPOT_CONTACT.yaml $WR/OBJECT_TYPE/DPOT_GROUP.yaml $WR/LINK_TYPE/DPLT_GROUP_MEMBERSHIP.yaml"
WN="$WI/DBWF_SIGN_IN.yaml $WI/DBWF_ADD_CONTACT.yaml $WI/DBWF_VIEW_CONTACT.yaml $WI/DBWF_LIST_CONTACTS.yaml $WI/DBWF_CHANGE_CONTACT.yaml $WI/DBWF_REMOVE_CONTACT.yaml $WI/DBWF_CREATE_GROUP.yaml $WI/DBWF_REMOVE_GROUP.yaml $WI/DBWF_ADD_CONTACT_TO_GROUP.yaml $WI/DBWF_REMOVE_CONTACT_FROM_GROUP.yaml $WI/DBWF_LIST_GROUPS.yaml $WI/DBWF_REVIEW_ACTIVITY.yaml"
check "address_book ledger checks clean under its laws" "25 of 25 questions answered" python3 -I $T/ledger/check_ledger.py check $WL --laws $KS $LL
check "address_book law breaches stop at the ledger" "18 cases, 0 failed" python3 -I $T/tests/ledger_cases.py $WL $WM/verification/defects/LEDGER_DEFECTS.json --laws $KS $LL
check "address_book models regenerate unchanged" "^same$" bash -c "python3 -I $T/lanes/ledger_to_models.py $WL $TMP/address_book_registry >/dev/null && for f in $WA; do cmp -s \$f $TMP/address_book_registry/domain-policy/\$(basename \$(dirname \$f))/\$(basename \$f) || exit 1; done && echo same"
check "address_book workflows regenerate unchanged" "^same$" bash -c "python3 -I $T/lanes/ledger_to_behavior.py $WL $TMP/address_book_registry $I $(at $SNAP $G) --before-checks >/dev/null && for f in $WN; do cmp -s \$f $TMP/address_book_registry/domain-behavior/WORKFLOW/\$(basename \$f) || exit 1; done && echo same"
check "the ledger's model view equals the artifacts' view" "^same$" bash -c "python3 -I $T/ledger/check_ledger.py view $WM/dossier/CR_0_FULL_DOMAIN_LEDGER_ADDRESS_BOOK.md > $TMP/view_ledger.json && python3 -I $T/lanes/check_models.py --view -- $WA $WN > $TMP/view_artifacts.json && cmp -s $TMP/view_ledger.json $TMP/view_artifacts.json && echo same"
check "staged contracts, address_book models and workflow intents meet their conditions" "21 artifacts, 0 findings" python3 -I $T/lanes/check_models.py $KC -- $KS $WA $WN
check "address_book model defects, the subdomain laws among them" "23 cases, 0 failed" python3 -I $T/tests/model_cases.py $WM/verification/defects/MODEL_DEFECTS.json $KC -- $KS $WA $WM/verification/defects/DPSD_SECOND_SUBDOMAIN.yaml $WN

echo "== records"
CONS=$(grep -l '"record_type":"construction"' $EVID/*.json | tr '\n' ' ')
check "every construction, check and run record fits the shape" " 0 misses" bash -c "cd $PL && python3 -I $T/evidence/check_records.py ../../registry $CONS $EVID/$R1.json $EVID/$R2.json --executions-of $EVID/$RUN.json"

echo "== closure failures and rule refusals"
mkdir -p $TMP/probe_evidence
probe() { $X/run $(at $SNAP $B) collatz.sequence --caller "collatz user" step_budget= --data $TMP/probe_state --evidence $TMP/probe_evidence "$@" 2>&1; }
consequence() { python3 -I -c 'import json, sys; print(json.load(open(sys.argv[1]))["determinative"]["consequence"])' "$TMP/probe_evidence/$(record_of "$1").json"; }
OUT=$(probe --fuel 100 start=7)
check "an outcome its step does not route stops the run (EX-5)" "routes no budget_exhausted" printf '%s\n' "$OUT"
check "a run stopped on an unrouted outcome records a closure failure (EN-9)" "^refused_closure_failure$" consequence "$OUT"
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
check "every probe record fits the shape" "3 records, 0 misses" bash -c "cd $PL && python3 -I $T/evidence/check_records.py ../../registry $TMP/probe_evidence/*.json"
for s in 7 27 abc; do $X/run $(at $SNAP $B) collatz.sequence --caller "collatz user" step_budget= --data $TMP/chain_state --evidence $TMP/chain_evidence --fuel $FUEL start=$s >/dev/null 2>&1; done
check "a domain's execution records form one chain from its head (D52)" "^3 execution records chained, none missing$" python3 -I $T/evidence/check_chain.py $TMP/chain_state collatz_conjecture $TMP/chain_evidence
check "a removed execution record breaks the chain, and the walk names it (D52)" "is missing from" bash -c "rm -rf $TMP/chain_cut && cp -R $TMP/chain_evidence $TMP/chain_cut && M=\$(python3 -I -c 'import json,sys; print(json.load(open(sys.argv[1]))[\"observational\"][\"previous\"])' $TMP/chain_cut/\$(cat $TMP/chain_state/platform/heads/collatz_conjecture.head).json) && rm $TMP/chain_cut/\$M.json && python3 -I $T/evidence/check_chain.py $TMP/chain_state collatz_conjecture $TMP/chain_cut || true"
check "every chained record fits the shape" "3 records, 0 misses" bash -c "cd $PL && python3 -I $T/evidence/check_records.py ../../registry $TMP/chain_evidence/*.json"

echo "== derivation"
R="$EVID/$R1.json $EVID/$R2.json"
RR=$EVID/$RUN.json
check "derivation is complete" "collatz_conjecture is complete" python3 -I $T/evidence/registry_to_derivation.py $L registry $I $(at $SNAP $G) $TMP/DERIVATION.json --cases $RC --checks $R --runs $RR
check "derivation record reproduces" "^same$" bash -c "cmp -s $TMP/DERIVATION.json verification/DERIVATION_COLLATZ_CONJECTURE.json && echo same"
check "address_book derivation record reproduces" "^same$" bash -c "cd $WM && python3 -I $T/evidence/registry_to_derivation.py $WL registry $I $(at $SNAP $G) $TMP/DERIVATION_ADDRESS_BOOK.json --cases $WRC --requests $WCR --checks $WCK --runs $EVID/$WBRUN.json >/dev/null && cmp -s $TMP/DERIVATION_ADDRESS_BOOK.json verification/DERIVATION_ADDRESS_BOOK.json && echo same"
check "derivation defects" "7 cases, 0 failed" python3 -I $T/tests/derivation_cases.py $L registry $I $(at $SNAP $G) verification/defects/DERIVATION_DEFECTS.json --cases $RC --checks $R --runs $RR

echo "== web"
PORT=7899
$X/serve $(at $SNAP $B) --data $TMP/serve_data --evidence $TMP/evidence --fuel $FUEL --port $PORT >$TMP/serve.log 2>&1 &
SERVER=$!
for _ in 1 2 3 4 5 6 7 8 9 10; do curl -s -o /dev/null http://127.0.0.1:$PORT/ && break; sleep 0.3; done
check "web page serves its forms" "^200$" curl -s -o /dev/null -w '%{http_code}' http://127.0.0.1:$PORT/
check "web page runs start 7" "Sequence computed" curl -s --data-urlencode operation=collatz.sequence --data-urlencode "caller=collatz user" --data-urlencode in.start=7 --data-urlencode in.step_budget= http://127.0.0.1:$PORT/run
check "web page refuses a foreign Origin" "^403$" curl -s -o /dev/null -w '%{http_code}' -H 'Origin: http://elsewhere.example' --data-urlencode operation=collatz.sequence http://127.0.0.1:$PORT/run
kill $SERVER 2>/dev/null
wait $SERVER 2>/dev/null
# the address_book page: built from the snapshot, it reaches the records only through declared operations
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

if [ "$MODE" = --clean ]; then
  echo "== every regenerated file equals its old bytes"
  for f in $(cd $TMP/retired/before && find . -type f -not -name .DS_Store | sed 's|^\./||' | sort); do
    check "regenerates unchanged: ${f#pgc-ri2-}" "^same$" bash -c "cmp -s '$TMP/retired/before/$f' '$W/$f' && echo same"
  done
  check "regenerates no file it did not have before" "^none$" bash -c "cd $W && for g in $GENERATED; do find \$g -type f -not -name .DS_Store; done | while read f; do [ -f '$TMP/retired/before/'\$f ] || echo \$f; done | grep -c . | sed 's/^0$/none/'"
fi

echo "== scenarios: business records that stay in data/"
# Each domain replays its scenario into the store's data folder, so its records stay on disk for
# people to read. --live moves the last run's records aside first; --clean and scratch start empty.
# web_wallet builds as a chain, like web_mail, in a copy whose registry and proposals start empty:
# CR_0, the identity subdomain, then CR_1, the wallet subdomain, which reads a user across subdomains
WW=$W/pgc-ri2-domains/web_wallet WWC=$TMP/first_release/web_wallet
mkdir -p $WWC/registry $WWC/construction_proposals
rsync -a --exclude target $WW/dossier $WW/implementation $WW/verification $WWC/
OUT=$(python3 -I $T/build.py domain $WWC --platform $PL --workspace $W --into $INTO --package $TMP/releases 2>&1)
check "one command builds web_wallet's first release, the identity subdomain" "^27 of 27 cases pass their run" printf '%s\n' "$OUT"
check "web_wallet's first release is complete on all three measures" "^web_wallet is complete$" printf '%s\n' "$OUT"
WWREL=$(field release)
OUT=$(python3 -I $T/build.py domain $WWC --platform $PL --workspace $W --into $INTO --package $TMP/releases --change $WWC/dossier/CR_1_DIFF_WEB_WALLET.md --predecessor $TMP/releases/$WWREL 2>&1)
check "web_wallet CR_1, the wallet subdomain, passes every run case, old and new" "^35 of 35 cases pass their run" printf '%s\n' "$OUT"
check "web_wallet CR_1 is complete on all three measures" "^web_wallet is complete$" printf '%s\n' "$OUT"
check "web_wallet CR_1 equals its full ledger built from scratch, apart from the chain" "^7\. from scratch: the same executable snapshot, apart from the chain$" printf '%s\n' "$OUT"
check "create_wallet reads the user across subdomains, and changes only its own" "^reads: \[web_wallet::DPOT_USER\]$" bash -c "grep -o 'reads: .*' $WWC/registry/domain-behavior/WORKFLOW/DBWF_CREATE_WALLET.yaml"
WWB=$(field binding)
rsync -a --delete $WWC/registry/ $WW/registry/
rsync -a --delete $WWC/construction_proposals/ $WW/construction_proposals/
cp $WWC/verification/RUN_CASES_WEB_WALLET.json $WWC/verification/DERIVATION_WEB_WALLET.json $WW/verification/
for s in "collatz_conjecture:$B:7:4 of 5" "address_book:$WBB:38:29 of 29" "book_library:$BLB:42:38 of 38" "web_wallet:$WWB:29:20 of 20"; do
  dom=${s%%:*} rest=${s#*:} bind=${rest%%:*} rest=${rest#*:} steps=${rest%%:*} reach=${rest#*:}
  if [ "$MODE" = --live ] && [ -d $INTO/data/$dom ]; then mkdir -p $TMP/retired_data && mv $INTO/data/$dom $TMP/retired_data/; fi
  NAME=$(echo $dom | tr a-z A-Z)
  OUT=$($X/run-scenario $(at $SNAP $bind) $W/pgc-ri2-domains/$dom/verification/SCENARIO_$NAME.json --data $INTO/data --evidence $EVID --fuel $FUEL 2>&1)
  check "the $dom scenario runs every operation, and its records stay in data/$dom" "^$steps steps, every operation exercised" printf '%s\n' "$OUT"
  check "the $dom scenario reaches $reach outcomes" "^outcomes: $reach reached$" printf '%s\n' "$OUT"
  check "the $dom scenario writes its report, one row per step" "^$steps$" bash -c "grep -c '^| [0-9]* |' $INTO/data/$dom/SCENARIO_REPORT.md"
done
check "a scenario refuses a store that already holds records" "already holds what earlier runs kept" bash -c "$X/run-scenario $(at $SNAP $WWB) $WW/verification/SCENARIO_WEB_WALLET.json --data $INTO/data --evidence $EVID --fuel $FUEL 2>&1; true"

echo "== dossier manifests"
# each dossier lists its files in its manifest, and the tools read only what it lists (D62). The
# checks run after every build, since --clean moves aside the full ledgers a build writes from a diff
for d in $W/pgc-ri2-domains/*/dossier $W/pgc-ri2-platforms/platforms/*/dossier; do
  check "$(basename $(dirname $d)): its manifest lists every dossier file, and each one is present" "every file listed and present$" python3 -I $T/lib/manifest.py check $d
done
check "a manifest refuses a dossier file it does not list" "the manifest does not list it" bash -c "rm -rf $TMP/stray && cp -R $W/pgc-ri2-domains/web_mail/dossier $TMP/stray && touch $TMP/stray/CR_4_DIFF_WEB_MAIL.md && python3 -I $T/lib/manifest.py check $TMP/stray; true"

echo "== the four measures"
check "every planted defect is refused and every removed rule noticed" "^escapes: 0 unplanned" \
  python3 -I $T/tests/measures.py $W/pgc-ri2-transformation/catalogs/COHERENCE_LAWS.md $TMP/out \
  --run-cases $W/pgc-ri2-domains/collatz_conjecture/verification/RUN_CASES_COLLATZ_CONJECTURE.json $W/pgc-ri2-domains/address_book/verification/RUN_CASES_ADDRESS_BOOK.json $W/pgc-ri2-domains/web_mail/verification/RUN_CASES_WEB_MAIL.json $W/pgc-ri2-domains/book_library/verification/RUN_CASES_BOOK_LIBRARY.json $W/pgc-ri2-domains/crypto_wallet/verification/RUN_CASES_CRYPTO_WALLET.json \
  --defects $W/pgc-ri2-domains/*/verification/defects/*.json $PL/verification/defects/*.json
# a failed check already shows the measures; a passed one shows them here
if grep -q '^escapes: 0 unplanned' "$TMP/out/$((PASS + FAIL)).txt"; then sed 's/^/      /' "$TMP/out/$((PASS + FAIL)).txt"; fi

echo
echo "$PASS passed, $FAIL failed · $MODE · genesis $G · bindings $B"
if [ "$MODE" = --clean ]; then
  echo "the old live set and generated files: $TMP/retired"
fi
[ $FAIL -eq 0 ]
