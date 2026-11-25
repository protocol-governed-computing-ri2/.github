#!/usr/bin/env bash
# Rebuild everything and run every check.
#
#   bash .github/process/regression.sh            seal into a scratch folder; the live set stays as it is
#   bash .github/process/regression.sh --live     seal into the live snapshots/ and evidence/
#   bash .github/process/regression.sh --clean    delete every generated file, then rebuild it all from what people write
#
# Every mode builds the three machine workspaces and the three components, copies each module into
# modules/ under its digest, seals every proposal in order, checks each component, runs the run
# cases, and runs every platform and domain check, the record shape check and a web smoke test.
#
# - The default mode writes snapshots and records to a scratch folder. It changes no live file.
# - --live seals into the live snapshots/ and evidence/. A committed proposal seals to the identity
#   already there, so the live set gains only new records. The script fails when a seal makes a
#   snapshot that was not there before.
# - --clean starts from a clean slate. It moves the live snapshots/, evidence/, modules/ and state/
#   aside, deletes every build folder and reading view, and deletes every generated file: the seeds,
#   every proposal, the domain's registry, its run cases and its derivation record. It then
#   regenerates each one from the platform and domain ledgers, the authored platform registry and the
#   component source, and seals the live set fresh. Every regenerated file must equal its old bytes.
#   After a platform or domain change, the first run reports the files that change. Commit them, and
#   the next run passes.
#
# Derivation must reproduce the committed derivation record byte for byte. The web smoke test keeps
# its entries in a scratch state folder, never in the live state/. A check passes when its command
# exits 0 and prints what the check expects. The script prints one line per check and exits 1 when
# any fails.

set -u
MODE=${1:-scratch}
case $MODE in scratch | --live | --clean) ;; *) echo "usage: regression.sh [--live | --clean]"; exit 2 ;; esac
W=$(cd "$(dirname "$0")/../.." && pwd)
TMP=$(mktemp -d -t ri2-regression)
. "$HOME/.cargo/env"
T=$W/pgc-ri2-transformation/tools
CB=$W/pgc-ri2-construction/target/release/construct
I=$W/pgc-ri2-snapshot/target/release/inspect
X=$W/pgc-ri2-execution/target/release
SPEC=~/protocol-governed-computing-standards/standards/spec
PL=$W/pgc-ri2-platforms/platforms/local_unsigned
D=$W/pgc-ri2-domains/collatz_conjecture
WM=$W/pgc-ri2-domains/webmail
WL="$T/../catalogs/DOMAIN_LEDGER_TEMPLATE_V1.md $WM/dossier/CR_0_FULL_DOMAIN_LEDGER_WEBMAIL.md $WM/dossier/DOMAIN_DECISIONS_WEBMAIL.md"
K=$D/implementation/work_out_the_sequence
A=$D/implementation/append_the_run
PM=$PL/implementation/mutate_external
PR=$PL/implementation/store_records
WI=$WM/implementation
WRC=$WM/verification/RUN_CASES_WEBMAIL_V0.json
WCR=$WM/verification/CASE_REQUESTS_WEBMAIL_V0.md
WOPS="sign_in add_contact view_contact list_contacts change_contact remove_contact create_group remove_group add_contact_to_group remove_contact_from_group list_groups review_activity"
# A component's bytes must not depend on the machine. With the rust-src component installed, rustc
# writes the standard library's local paths into a module. Map them back to /rustc/<commit>, as rustc
# does without rust-src, so every machine builds the same module digest.
export CARGO_TARGET_WASM32_UNKNOWN_UNKNOWN_RUSTFLAGS="--remap-path-prefix=$(cd $K && rustc --print sysroot)/lib/rustlib/src/rust=/rustc/$(cd $K && rustc -vV | awk '/commit-hash/{print $2}')"
L="$T/../catalogs/DOMAIN_LEDGER_TEMPLATE_V0.md dossier/CR_0_FULL_DOMAIN_LEDGER_COLLATZ_CONJECTURE.md dossier/DOMAIN_DECISIONS_COLLATZ_CONJECTURE.md"
RC=verification/RUN_CASES_COLLATZ_CONJECTURE_V0.json
FUEL=100000000
PASS=0
FAIL=0
if [ "$MODE" = scratch ]; then SNAP=$TMP/snapshots EVID=$TMP/evidence; else SNAP=$W/snapshots EVID=$W/evidence; fi
mkdir -p $SNAP $EVID $TMP/state

check() {
  local name=$1 want=$2
  shift 2
  local out code
  out=$("$@" 2>&1)
  code=$?
  if [ $code -eq 0 ] && printf '%s\n' "$out" | grep -Eq -- "$want"; then
    PASS=$((PASS + 1))
    printf 'ok    %s\n' "$name"
  else
    FAIL=$((FAIL + 1))
    printf 'FAIL  %s (exit %s)\n' "$name" "$code"
    printf '%s\n' "$out" | tail -8 | sed 's/^/      /'
  fi
}

seal() {
  "$CB" "construction_proposals/$1.yaml" --snapshots $SNAP --seal $SNAP --evidence $EVID
}

sealed() {
  basename "$(dirname "$(grep -l "\"proposal\":\"$1\"" $SNAP/*/root.json)")"
}

record_of() {
  printf '%s\n' "$1" | awk '/^record /{print $2}' | tail -1
}

GENERATED="pgc-ri2-platforms/platforms/local_unsigned/registry/platform-policy/PLATFORM_PROFILE/PPNP_LOCAL_UNSIGNED_V0.yaml pgc-ri2-platforms/platforms/local_unsigned/registry/platform-policy/ENVIRONMENT_PROFILE/PPEP_LOCAL_UNSIGNED_V0.yaml pgc-ri2-platforms/platforms/local_unsigned/registry/platform-behavior/PLACEMENT/PBPL_LOCAL_UNSIGNED_V0.yaml pgc-ri2-platforms/platforms/local_unsigned/registry/platform-behavior/SCHEDULING/PBSC_LOCAL_UNSIGNED_V0.yaml pgc-ri2-platforms/platforms/local_unsigned/registry/platform-behavior/STATE_AND_STORAGE/PBST_LOCAL_UNSIGNED_V0.yaml pgc-ri2-platforms/platforms/local_unsigned/registry/platform-behavior/RECOVERY/PBRC_LOCAL_UNSIGNED_V0.yaml pgc-ri2-platforms/platforms/local_unsigned/registry/platform-behavior/EXTERNAL_EFFECTS/PBEF_LOCAL_UNSIGNED_V0.yaml pgc-ri2-platforms/platforms/local_unsigned/registry/platform-behavior/INTERACTION_BINDING/PBBD_LOCAL_UNSIGNED_V0.yaml pgc-ri2-platforms/platforms/local_unsigned/registry/platform-behavior/PLATFORM_EVIDENCE/PBEV_LOCAL_UNSIGNED_V0.yaml pgc-ri2-platforms/platforms/local_unsigned/registry/platform-behavior/BUDGET/PBBG_LOCAL_UNSIGNED_V0.yaml pgc-ri2-platforms/platforms/local_unsigned/registry/platform-behavior/CHANGE_AND_VERSIONING/PBUP_LOCAL_UNSIGNED_V0.yaml pgc-ri2-platforms/platforms/local_unsigned/registry/platform-behavior/DEBUG_LOG/PBDL_LOCAL_UNSIGNED_V0.yaml pgc-ri2-platforms/platforms/local_unsigned/dossier/seeds pgc-ri2-platforms/platforms/signed_federated/dossier/seeds pgc-ri2-platforms/platforms/local_unsigned/construction_proposals pgc-ri2-domains/collatz_conjecture/registry pgc-ri2-domains/collatz_conjecture/construction_proposals pgc-ri2-domains/collatz_conjecture/verification/RUN_CASES_COLLATZ_CONJECTURE_V0.json pgc-ri2-domains/collatz_conjecture/verification/DERIVATION_COLLATZ_CONJECTURE_V0.json pgc-ri2-domains/webmail/registry pgc-ri2-domains/webmail/construction_proposals pgc-ri2-domains/webmail/verification/RUN_CASES_WEBMAIL_V0.json"

echo "== $MODE · scratch $TMP"
if [ "$MODE" = --clean ]; then
  echo "== clean slate: the old live set and generated files go to $TMP/retired"
  mkdir -p $TMP/retired/before
  for f in snapshots evidence modules state; do
    [ -d $W/$f ] && mv $W/$f $TMP/retired/$f
    mkdir -p $W/$f
  done
  (cd $W && tar cf - $GENERATED) | (cd $TMP/retired/before && tar xf -)
  for g in $GENERATED; do rm -rf "${W:?}/$g"; done
  mkdir -p $W/pgc-ri2-platforms/platforms/local_unsigned/dossier/seeds $W/pgc-ri2-platforms/platforms/signed_federated/dossier/seeds $W/pgc-ri2-platforms/platforms/local_unsigned/construction_proposals $D/registry $D/construction_proposals $WM/registry $WM/construction_proposals
  find $W/pgc-ri2-* -type d \( -name target -o -name views \) -prune -exec rm -rf {} +
  check "nothing generated is left" "^none$" bash -c "cd $W && ls $GENERATED 2>/dev/null | grep -v ':$' | grep -c . | sed 's/^0$/none/'"
fi
echo "== build"
check "snapshot crates build and test" "test result: ok" bash -c "cd $W/pgc-ri2-snapshot && cargo build --release -q && cargo test --release -q"
check "construction builds and tests" "test result: ok" bash -c "cd $W/pgc-ri2-construction && cargo build --release -q && cargo test --release -q"
check "execution builds and tests" "28 passed" bash -c "cd $W/pgc-ri2-execution && cargo build --release -q && cargo test --release -q"
check "transform component builds" "^$" bash -c "cd $K && cargo build -q --target wasm32-unknown-unknown --release && cargo build -q --target wasm32-unknown-unknown --release --features planted_loop --target-dir target/planted_loop"
check "side effect component builds" "^$" bash -c "cd $A && cargo build -q --target wasm32-unknown-unknown --release"
check "platform effect component builds" "^$" bash -c "cd $PM && cargo build -q --target wasm32-unknown-unknown --release"
check "platform store component builds" "^$" bash -c "cd $PR && cargo build -q --target wasm32-unknown-unknown --release"
check "the store commits whole or not at all, and replays the same" "7 of 7 store checks pass" $X/check-store $PR/target/wasm32-unknown-unknown/release/platform_store_records.wasm --fuel $FUEL
if [ "$MODE" = --clean ]; then
  check "webmail modules generate" "12 modules" python3 -I $T/generator/generate_modules.py $WL $WI
fi
check "webmail modules regenerate unchanged" "^same$" bash -c "python3 -I $T/generator/generate_modules.py $WL $TMP/webmail_modules >/dev/null && for o in $WOPS; do for f in Cargo.toml rust-toolchain.toml src/lib.rs; do cmp -s $WI/\$o/\$f $TMP/webmail_modules/\$o/\$f || exit 1; done; done && echo same"
check "webmail modules build" "^$" bash -c "for o in $WOPS; do (cd $WI/\$o && cargo build -q --target wasm32-unknown-unknown --release) || exit 1; done"
# the planted defects: each makes one edit to a generated module, which the runtime must catch
WPL=""
for f in $WM/verification/defects/PLANTED_*.json; do
  N=$(basename $f .json)
  M=$(python3 -I -c "import json,sys; print(json.load(open(sys.argv[1]))['edit']['module'])" $f)
  check "planted $N builds" "^planted" bash -c "python3 -I $T/tests/plant_module.py $f $WI $TMP/$N && cd $TMP/$N/$M && cargo build -q --target wasm32-unknown-unknown --release"
  WPL="$WPL --planted $f $TMP/$N/$M/target/wasm32-unknown-unknown/release/webmail_$M.wasm"
done
mkdir -p $W/modules
for f in $K/target/wasm32-unknown-unknown/release/collatz_work_out_the_sequence.wasm $A/target/wasm32-unknown-unknown/release/collatz_append_the_run.wasm $PM/target/wasm32-unknown-unknown/release/platform_mutate_external.wasm $PR/target/wasm32-unknown-unknown/release/platform_store_records.wasm $WI/*/target/wasm32-unknown-unknown/release/webmail_*.wasm; do
  cp "$f" "$W/modules/$(shasum -a 256 "$f" | cut -c1-64).wasm"
done

if [ "$MODE" = --clean ]; then
  for sys in local_unsigned signed_federated; do
    NAME=$(echo $sys | tr a-z A-Z)
    check "seeds of $sys generate" "items" bash -c "cd $W/pgc-ri2-platforms/platforms/$sys && python3 -I $T/ledger/platform_seeds.py $T/../catalogs/PLATFORM_LEDGER_TEMPLATE_V2.md dossier/CR_0_FULL_PLATFORM_LEDGER_${NAME}.md dossier/PLATFORM_DECISIONS_${NAME}.md dossier/seeds"
  done
  check "platform lanes of local_unsigned generate" "wrote 12 artifacts" python3 -I $T/generator/platform_lanes.py $PL/dossier/seeds/SEED_POLICY_LOCAL_UNSIGNED_V0.yaml $PL/dossier/seeds/SEED_BEHAVIOR_LOCAL_UNSIGNED_V0.yaml $T/../catalogs/PLATFORM_LANE_MAP_V0.md $PL/registry
  cd $PL
  check "genesis redrafts" "wrote" python3 -I $T/generator/draft_proposal.py registry GENESIS_LOCAL_UNSIGNED_V0 platform::PPNP_LOCAL_UNSIGNED_V0 platform_architect construction_proposals/GENESIS_LOCAL_UNSIGNED_V0.yaml --shared ../../registry
fi

BEFORE=$(ls $SNAP | wc -l)
echo "== seal the platform"
cd $PL
check "genesis seals" "sealed snapshot" "$CB" construction_proposals/GENESIS_LOCAL_UNSIGNED_V0.yaml --seal $SNAP --evidence $EVID
G=$(sealed GENESIS_LOCAL_UNSIGNED_V0)
check "one command builds local_unsigned to the same genesis" "^genesis $G$" python3 -I $T/build/build.py platform $PL --workspace $W --into $TMP/build
check "one command refuses signed_federated at its ledger" "refused at stage 2, lanes: the cause is the designer's ledger" bash -c "python3 -I $T/build/build.py platform $W/pgc-ri2-platforms/platforms/signed_federated --workspace $W --into $TMP/build_federated; test \$? -eq 1"
check "platform lanes regenerate unchanged" "^same$" bash -c "python3 -I $T/generator/platform_lanes.py dossier/seeds/SEED_POLICY_LOCAL_UNSIGNED_V0.yaml dossier/seeds/SEED_BEHAVIOR_LOCAL_UNSIGNED_V0.yaml $T/../catalogs/PLATFORM_LANE_MAP_V0.md $TMP/lanes >/dev/null && cd $TMP/lanes && for f in */*/*.yaml; do cmp -s \$f $PL/registry/\$f || exit 1; done && echo same"
F=$W/pgc-ri2-platforms/platforms/signed_federated/dossier/seeds
check "signed_federated's lanes wait on its 7 undecided answers" "^7$" bash -c "python3 -I $T/generator/platform_lanes.py $F/SEED_POLICY_SIGNED_FEDERATED_V0.yaml $F/SEED_BEHAVIOR_SIGNED_FEDERATED_V0.yaml $T/../catalogs/PLATFORM_LANE_MAP_V0.md $TMP/federated_lanes | grep -c 'is not decided yet' || true"

echo "== seal Collatz"
cd $D
if [ "$MODE" = --clean ]; then
  check "domain policy regenerates" "wrote|unchanged" python3 -I $T/generator/generate_policy.py $L registry $I $SNAP/$G
  check "policy redrafts" "wrote" python3 -I $T/generator/draft_proposal.py registry COLLATZ_CONJECTURE_POLICY_V0 platform::PPNP_LOCAL_UNSIGNED_V0 domain_designer construction_proposals/COLLATZ_CONJECTURE_POLICY_V0.yaml --baseline $G $(ls registry/domain-policy/*/*.yaml)
fi
check "Collatz policy seals" "sealed snapshot" seal COLLATZ_CONJECTURE_POLICY_V0
P=$(sealed COLLATZ_CONJECTURE_POLICY_V0)
if [ "$MODE" = --clean ]; then
  check "domain behavior generates, without bindings" "wrote" python3 -I $T/generator/generate_behavior.py $L registry $I $SNAP/$G --before-checks
  check "run cases generate" "." python3 -I $T/generator/generate_cases.py $L registry $RC
  check "behavior redrafts" "wrote" python3 -I $T/generator/draft_proposal.py registry COLLATZ_CONJECTURE_BEHAVIOR_V0 platform::PPNP_LOCAL_UNSIGNED_V0 domain_designer construction_proposals/COLLATZ_CONJECTURE_BEHAVIOR_V0.yaml --baseline $P $(ls registry/domain-behavior/*/*.yaml | grep -v /RUNTIME_BINDING/)
fi
check "Collatz behavior seals" "sealed snapshot" seal COLLATZ_CONJECTURE_BEHAVIOR_V0
S=$(sealed COLLATZ_CONJECTURE_BEHAVIOR_V0)

echo "== seal webmail"
cd $WM
if [ "$MODE" = --clean ]; then
  check "webmail models generate" "4 artifacts" python3 -I $T/generator/generate_models.py $WL registry
  check "webmail intents generate" "wrote" python3 -I $T/generator/generate_behavior.py intents $WL registry
  check "webmail policy generates" "wrote|unchanged" python3 -I $T/generator/generate_policy.py $WL registry $I $SNAP/$G
  check "webmail policy redrafts" "wrote" bash -c "python3 -I $T/generator/draft_proposal.py registry WEBMAIL_POLICY_V0 platform::PPNP_LOCAL_UNSIGNED_V0 domain_designer construction_proposals/WEBMAIL_POLICY_V0.yaml --baseline $G \$(ls registry/domain-policy/*/*.yaml)"
fi
check "webmail policy seals, with its object and link types" "sealed snapshot" seal WEBMAIL_POLICY_V0
WP=$(sealed WEBMAIL_POLICY_V0)
if [ "$MODE" = --clean ]; then
  check "webmail behavior generates, without bindings" "wrote" python3 -I $T/generator/generate_behavior.py $WL registry $I $SNAP/$G --before-checks
  check "webmail behavior redrafts" "wrote" bash -c "python3 -I $T/generator/draft_proposal.py registry WEBMAIL_BEHAVIOR_V0 platform::PPNP_LOCAL_UNSIGNED_V0 domain_designer construction_proposals/WEBMAIL_BEHAVIOR_V0.yaml --baseline $WP \$(ls registry/domain-behavior/*/*.yaml)"
fi
check "webmail behavior seals: ten operations on the platform's record store" "sealed snapshot" seal WEBMAIL_BEHAVIOR_V0
if [ "$MODE" = --clean ]; then
  check "webmail run cases generate" "every transition runs" python3 -I $T/generator/generate_cases.py $WL registry $WRC --requests $WCR
fi
check "webmail run cases regenerate unchanged" "^same$" bash -c "python3 -I $T/generator/generate_cases.py $WL registry $TMP/webmail_run_cases.json --requests $WCR >/dev/null && cmp -s $TMP/webmail_run_cases.json $WRC && echo same"
cd $D

echo "== component checks"
OUT=$($X/check-component $SNAP/$S collatz_conjecture::DBWF_COMPUTE_SEQUENCE_V0 collatz_conjecture::DBCT_WORK_OUT_THE_SEQUENCE_V0 $K/target/wasm32-unknown-unknown/release/collatz_work_out_the_sequence.wasm $RC --fuel $FUEL --evidence $EVID --planted $K/PLANTED_LOOP.json $K/target/planted_loop/wasm32-unknown-unknown/release/collatz_work_out_the_sequence.wasm 2>&1)
check "transform passes its checks" "passed, bindable" printf '%s\n' "$OUT"
R1=$(record_of "$OUT")
OUT=$($X/check-component $SNAP/$S collatz_conjecture::DBWF_COMPUTE_SEQUENCE_V0 collatz_conjecture::DBCS_APPEND_THE_RUN_V0 $A/target/wasm32-unknown-unknown/release/collatz_append_the_run.wasm $RC --fuel $FUEL --evidence $EVID --platform platform::PBCS_MUTATE_EXTERNAL_V0 $PM/target/wasm32-unknown-unknown/release/platform_mutate_external.wasm --inputs $A/INPUT_SETS.json 2>&1)
check "side effect passes its checks" "passed, bindable" printf '%s\n' "$OUT"
R2=$(record_of "$OUT")

if [ "$MODE" = --clean ]; then
  check "bindings regenerate from the new checks" "wrote" python3 -I $T/generator/generate_behavior.py $L registry $I $SNAP/$G --checks $EVID/$R1.json $EVID/$R2.json
  check "bindings redraft" "wrote" python3 -I $T/generator/draft_proposal.py registry COLLATZ_CONJECTURE_BINDING_V0 platform::PPNP_LOCAL_UNSIGNED_V0 domain_designer construction_proposals/COLLATZ_CONJECTURE_BINDING_V0.yaml --baseline $S $(ls registry/domain-behavior/RUNTIME_BINDING/*.yaml)
fi
check "Collatz bindings seal" "sealed snapshot" seal COLLATZ_CONJECTURE_BINDING_V0
B=$(sealed COLLATZ_CONJECTURE_BINDING_V0)

echo "== webmail store side effects"
cd $WM
WB=$(sealed WEBMAIL_BEHAVIOR_V0)
WR=""
for o in $WOPS; do
  O=$(echo $o | tr a-z A-Z)
  OUT=$($X/check-component $SNAP/$WB webmail::DBWF_${O}_V0 webmail::DBCS_${O}_V0 $WI/$o/target/wasm32-unknown-unknown/release/webmail_$o.wasm $WI/$o/INPUT_SETS.json --fuel $FUEL --evidence $EVID --platform platform::PBCS_STORE_RECORDS_V0 $PR/target/wasm32-unknown-unknown/release/platform_store_records.wasm --inputs $WI/$o/INPUT_SETS.json 2>&1)
  check "$o passes its checks" "passed, bindable" printf '%s\n' "$OUT"
  WR="$WR $EVID/$(record_of "$OUT").json"
done
if [ "$MODE" = --clean ]; then
  check "webmail bindings generate from the checks" "wrote" python3 -I $T/generator/generate_behavior.py $WL registry $I $SNAP/$G --checks $WR
  check "webmail bindings redraft" "wrote" bash -c "python3 -I $T/generator/draft_proposal.py registry WEBMAIL_BINDING_V0 platform::PPNP_LOCAL_UNSIGNED_V0 domain_designer construction_proposals/WEBMAIL_BINDING_V0.yaml --baseline $WB \$(ls registry/domain-behavior/RUNTIME_BINDING/*.yaml)"
fi
check "webmail bindings seal" "sealed snapshot" seal WEBMAIL_BINDING_V0
WBB=$(sealed WEBMAIL_BINDING_V0)
WS=$TMP/webmail_state
wrun() { $X/run $SNAP/$WBB "$@" --modules $W/modules --state $WS --evidence $TMP/webmail_evidence --fuel $FUEL; }
check "ann signs in, and her account is created" "webmail.sign_in: signed_in" wrun webmail.sign_in --caller ann
check "ann adds Carol" "contact_added .accepted" wrun webmail.add_contact --caller ann "contact_name=Carol" "email_address=carol@example.org"
check "bob, who never signed in, is refused" "refused by webmail::DBTI_LIST_CONTACTS_V0#account" wrun webmail.list_contacts --caller bob
check "ann lists her contacts" "Carol" wrun webmail.list_contacts --caller ann
cp $WS/webmail/records.json $TMP/records.kept
sed -i '' 's/Carol/Mallory/' $WS/webmail/records.json
check "a store changed by hand stops the next run before any step" "differs from its last commit" wrun webmail.list_contacts --caller ann
cp $TMP/records.kept $WS/webmail/records.json
OUT=$($X/run-cases $SNAP/$WBB $WRC --modules $W/modules --evidence $EVID --fuel $FUEL $WPL 2>&1)
check "webmail run cases pass: earlier requests, store changes, and records with no content" "21 of 21 cases pass" printf '%s\n' "$OUT"
WRUN=$(record_of "$OUT")
check "every webmail check record and run record fits the shape" " 0 misses" bash -c "cd $PL && python3 -I $T/checker/record_shapes.py ../../registry $WR --executions-of $EVID/$WRUN.json"
check "the runtime catches every planted defect" "^5$" bash -c "printf '%s\n' \"\$1\" | grep -c '^ok   the planted defect'" _ "$OUT"
check "no planted defect passes" "^0$" bash -c "printf '%s\n' \"\$1\" | grep -c '^FAIL the planted defect' || true" _ "$OUT"
check "bob signs in, and cannot see Carol" "refused by webmail::DBTI_VIEW_CONTACT_V0#on_record" bash -c "$X/run $SNAP/$WBB webmail.sign_in --caller bob --modules $W/modules --state $WS --evidence $TMP/webmail_evidence --fuel $FUEL >/dev/null && $X/run $SNAP/$WBB webmail.view_contact --caller bob contact=1 --modules $W/modules --state $WS --evidence $TMP/webmail_evidence --fuel $FUEL"
cd $D
for s in $SNAP/*; do
  check "snapshot $(basename $s | cut -c1-12)… is accepted" "^accepted snapshot" bash -c "'$CB' --accept '$s' | tail -1"
done
if [ "$MODE" = --live ]; then
  check "the live set gains no snapshot" "^same$" bash -c "[ $(ls $SNAP | wc -l) -eq $BEFORE ] && echo same"
fi
for d in $(grep -h "^    digest:" registry/domain-behavior/RUNTIME_BINDING/*.yaml $WM/registry/domain-behavior/RUNTIME_BINDING/*.yaml | awk '{print $2}') $(grep -h "^    component:" $PL/registry/platform-behavior/PLATFORM_CAPABILITY_SIDE_EFFECT/*.md | awk '{print $2}'); do
  check "module store holds $(echo $d | cut -c1-12)… that a binding names" "yes" bash -c "test -f $W/modules/$d.wasm && echo yes"
done

echo "== platform"
cd $PL
GP=construction_proposals/GENESIS_LOCAL_UNSIGNED_V0.yaml
C=verification/defects
check "check_lanes refuses nothing" " 0 refused" python3 -I $T/checker/check_lanes.py $GP
check "parity" "41 cases, 0 failed" python3 -I $T/checker/parity.py $CB registry:../../registry $GP $C/PARITY_CASES_V0.json
check "baseline cases" "14 cases, 0 failed" python3 -I $T/tests/baseline_cases.py $CB registry:../../registry $GP $C/BASELINE_CASES_V0.json
check "acceptance cases" "5 cases, 0 failed" python3 -I $T/tests/acceptance_cases.py $CB $GP $C/ACCEPTANCE_CASES_V0.json
check "census" "every requirement belongs to exactly one place" python3 -I $T/checker/census.py $SPEC $GP
check "condition language cases" "58 cases, 0 failed" python3 -I $T/tests/cel_cases.py $W/pgc-ri2-construction/tests/cel_cases.txt
check "platform ledger checks clean" "unplaced: 0" python3 -I $T/ledger/ledger.py check $T/../catalogs/PLATFORM_LEDGER_TEMPLATE_V2.md dossier/CR_0_FULL_PLATFORM_LEDGER_LOCAL_UNSIGNED.md dossier/PLATFORM_DECISIONS_LOCAL_UNSIGNED.md
check "the capability map implies what the genesis lists" "implies" python3 -I $T/ledger/implied_set.py dossier/CR_0_FULL_PLATFORM_LEDGER_LOCAL_UNSIGNED.md $T/../catalogs/CAPABILITY_MAP_V1.md $GP
for c in ../../registry/platform-policy/PLATFORM_CONSTITUTION/*.md; do
  p=$(grep -m1 '^  restates:' $c | awk '{print $2}')
  check "rows of $(basename $c .md)" "." python3 -I $T/checker/check_rows.py $c $SPEC/${p}_*.md --view views/$(basename $c)
done
for sys in local_unsigned signed_federated; do
  NAME=$(echo $sys | tr a-z A-Z)
  check "seeds of $sys regenerate unchanged" "^unchanged$" bash -c "cd $W/pgc-ri2-platforms/platforms/$sys && python3 -I $T/ledger/platform_seeds.py $T/../catalogs/PLATFORM_LEDGER_TEMPLATE_V2.md dossier/CR_0_FULL_PLATFORM_LEDGER_${NAME}.md dossier/PLATFORM_DECISIONS_${NAME}.md dossier/seeds >/dev/null && git diff --quiet -- dossier/seeds && echo unchanged"
done

echo "== Collatz checks"
cd $D
check "ledger checks clean" "open: 0" python3 -I $T/ledger/ledger.py check $L
check "ledger defects" "11 cases, 0 failed" python3 -I $T/tests/ledger_cases.py $L verification/defects/LEDGER_DEFECTS_V0.json
check "case defects" "6 cases, 0 failed" python3 -I $T/tests/case_defects.py $L registry verification/defects/CASE_DEFECTS_V0.json
check "run cases regenerate unchanged" "^same$" bash -c "python3 -I $T/generator/generate_cases.py $L registry $TMP/run_cases.json >/dev/null && cmp -s $TMP/run_cases.json $RC && echo same"
check "behavior defects" "7 cases, 0 failed" python3 -I $T/tests/change_cases.py $CB registry $SNAP $P verification/defects/BEHAVIOR_DEFECTS_V0.json
check "policy defects" "2 cases, 0 failed" python3 -I $T/tests/change_cases.py $CB registry $SNAP $G verification/defects/POLICY_DEFECTS_V0.json

echo "== webmail semantic model"
KD=$W/pgc-ri2-platforms/registry/platform-policy/KIND_CONTRACT
KS="$KD/PPKC_OBJECT_TYPE_V0.md $KD/PPKC_LINK_TYPE_V0.md $KD/PPKC_INTENT_V0.md"
KC="$KD/PPKC_KIND_CONTRACT_V0.md $KS"
WR=$WM/registry/domain-policy
WI=$WM/registry/domain-behavior/INTENT
WA="$WR/OBJECT_TYPE/DPOT_ACCOUNT_V0.yaml $WR/OBJECT_TYPE/DPOT_CONTACT_V0.yaml $WR/OBJECT_TYPE/DPOT_GROUP_V0.yaml $WR/LINK_TYPE/DPLT_GROUP_MEMBERSHIP_V0.yaml"
WN="$WI/DBIN_SIGN_IN_V0.yaml $WI/DBIN_ADD_CONTACT_V0.yaml $WI/DBIN_VIEW_CONTACT_V0.yaml $WI/DBIN_LIST_CONTACTS_V0.yaml $WI/DBIN_CHANGE_CONTACT_V0.yaml $WI/DBIN_REMOVE_CONTACT_V0.yaml $WI/DBIN_CREATE_GROUP_V0.yaml $WI/DBIN_REMOVE_GROUP_V0.yaml $WI/DBIN_ADD_CONTACT_TO_GROUP_V0.yaml $WI/DBIN_REMOVE_CONTACT_FROM_GROUP_V0.yaml $WI/DBIN_LIST_GROUPS_V0.yaml $WI/DBIN_REVIEW_ACTIVITY_V0.yaml"
check "webmail ledger checks clean under its laws" "23 of 23 questions answered" python3 -I $T/ledger/ledger.py check $WL --laws $KS
check "webmail law breaches stop at the ledger" "15 cases, 0 failed" python3 -I $T/tests/ledger_cases.py $WL $WM/verification/defects/LEDGER_DEFECTS_V0.json --laws $KS
check "webmail models regenerate unchanged" "^same$" bash -c "python3 -I $T/generator/generate_models.py $WL $TMP/webmail_registry >/dev/null && for f in $WA; do cmp -s \$f $TMP/webmail_registry/domain-policy/\$(basename \$(dirname \$f))/\$(basename \$f) || exit 1; done && echo same"
check "webmail intents regenerate unchanged" "^same$" bash -c "python3 -I $T/generator/generate_behavior.py intents $WL $TMP/webmail_registry >/dev/null && for f in $WN; do cmp -s \$f $TMP/webmail_registry/domain-behavior/INTENT/\$(basename \$f) || exit 1; done && echo same"
check "the ledger's model view equals the artifacts' view" "^same$" bash -c "python3 -I $T/ledger/ledger.py view $WM/dossier/CR_0_FULL_DOMAIN_LEDGER_WEBMAIL.md > $TMP/view_ledger.json && python3 -I $T/checker/check_models.py --view -- $WA $WN > $TMP/view_artifacts.json && cmp -s $TMP/view_ledger.json $TMP/view_artifacts.json && echo same"
check "staged contracts, webmail models and intents meet their conditions" "19 artifacts, 0 findings" python3 -I $T/checker/check_models.py $KC -- $KS $WA $WN
check "webmail model defects" "13 cases, 0 failed" python3 -I $T/tests/model_cases.py $WM/verification/defects/MODEL_DEFECTS_V0.json $KC -- $KS $WA $WN

echo "== run"
OUT=$($X/run-cases $SNAP/$B $RC --modules $W/modules --evidence $EVID --fuel $FUEL --planted $K/PLANTED_LOOP.json $K/target/planted_loop/wasm32-unknown-unknown/release/collatz_work_out_the_sequence.wasm 2>&1)
check "run cases pass end to end" "24 of 24 cases pass their run" printf '%s\n' "$OUT"
RUN=$(record_of "$OUT")
CONS=$(grep -l '"record_type":"construction"' $EVID/*.json | tr '\n' ' ')
check "every construction, check and run record fits the shape" " 0 misses" bash -c "cd $PL && python3 -I $T/checker/record_shapes.py ../../registry $CONS $EVID/$R1.json $EVID/$R2.json --executions-of $EVID/$RUN.json"

echo "== closure failures and rule refusals"
mkdir -p $TMP/no_modules $TMP/probe_evidence
probe() { $X/run $SNAP/$B collatz.sequence --caller "collatz user" step_budget= --state $TMP/probe_state --evidence $TMP/probe_evidence "$@" 2>&1; }
consequence() { python3 -I -c 'import json, sys; print(json.load(open(sys.argv[1]))["determinative"]["consequence"])' "$TMP/probe_evidence/$(record_of "$1").json"; }
OUT=$(probe --fuel 100 --modules $W/modules start=7)
check "an outcome its step does not route stops the run (EX-5)" "routes no budget_exhausted" printf '%s\n' "$OUT"
check "a run stopped on an unrouted outcome records a closure failure (EN-9)" "^refused_closure_failure$" consequence "$OUT"
OUT=$(probe --fuel $FUEL --modules $TMP/no_modules start=7)
check "a module the store lacks stops the run (EX-14)" "the module store holds no module" printf '%s\n' "$OUT"
check "a run stopped on a missing module records a closure failure (EN-9)" "^refused_closure_failure$" consequence "$OUT"
OUT=$(probe --fuel $FUEL --modules $W/modules start=7 extra=1)
check "an entry the operation does not declare is refused (EX-14)" "which this operation does not take" printf '%s\n' "$OUT"
check "a refusal by the ingress records refused_by_rule (EN-9)" "^refused_by_rule$" consequence "$OUT"
OUT=$(probe --fuel $FUEL --modules $W/modules start=abc)
check "a refusal by a domain rule records refused_by_rule (EN-9)" "^refused_by_rule$" consequence "$OUT"
K4A=$(record_of "$($X/run $SNAP/$B collatz.sequence --caller 'collatz user' start=27 step_budget= --state $TMP/probe_state --evidence $TMP/k4_evidence --modules $W/modules --fuel $FUEL)")
K4B=$(record_of "$($X/run $SNAP/$B collatz.sequence --caller 'collatz user' start=27 step_budget=1000 --state $TMP/probe_state --evidence $TMP/k4_evidence --modules $W/modules --fuel $FUEL)")
check "an empty optional entry takes its declared value (K4)" "^same$" python3 -I -c 'import json, sys; c = [json.load(open(f))["determinative"]["captured_inputs"] for f in sys.argv[1:]]; print("same" if c[0] == c[1] else "differs")' $TMP/k4_evidence/$K4A.json $TMP/k4_evidence/$K4B.json
check "every probe record fits the shape" "4 records, 0 misses" bash -c "cd $PL && python3 -I $T/checker/record_shapes.py ../../registry $TMP/probe_evidence/*.json"

echo "== derivation"
R="$EVID/$R1.json $EVID/$R2.json"
RR=$EVID/$RUN.json
if [ "$MODE" = --clean ]; then
  check "derivation record rewrites" "collatz_conjecture is complete" python3 -I $T/generator/derivation.py $L registry $I $SNAP/$G verification/DERIVATION_COLLATZ_CONJECTURE_V0.json --cases $RC --checks $R --runs $RR
fi
check "derivation is complete" "collatz_conjecture is complete" python3 -I $T/generator/derivation.py $L registry $I $SNAP/$G $TMP/DERIVATION.json --cases $RC --checks $R --runs $RR
check "derivation record reproduces" "^same$" bash -c "cmp -s $TMP/DERIVATION.json verification/DERIVATION_COLLATZ_CONJECTURE_V0.json && echo same"
check "derivation defects" "7 cases, 0 failed" python3 -I $T/tests/derivation_cases.py $L registry $I $SNAP/$G verification/defects/DERIVATION_DEFECTS_V0.json --cases $RC --checks $R --runs $RR

echo "== web"
PORT=7899
$X/serve $SNAP/$B --modules $W/modules --state $TMP/state --evidence $TMP/evidence --fuel $FUEL --port $PORT >$TMP/serve.log 2>&1 &
SERVER=$!
for _ in 1 2 3 4 5 6 7 8 9 10; do curl -s -o /dev/null http://127.0.0.1:$PORT/ && break; sleep 0.3; done
check "web page serves its forms" "^200$" curl -s -o /dev/null -w '%{http_code}' http://127.0.0.1:$PORT/
check "web page runs start 7" "Shows the sequence" curl -s --data-urlencode operation=collatz.sequence --data-urlencode "caller=collatz user" --data-urlencode in.start=7 --data-urlencode in.step_budget= http://127.0.0.1:$PORT/run
check "web page refuses a foreign Origin" "^403$" curl -s -o /dev/null -w '%{http_code}' -H 'Origin: http://elsewhere.example' --data-urlencode operation=collatz.sequence http://127.0.0.1:$PORT/run
kill $SERVER 2>/dev/null
wait $SERVER 2>/dev/null
# the webmail page: built from the snapshot, it reaches the records only through declared operations
PORT=7898
$X/serve $SNAP/$WBB --modules $W/modules --state $TMP/web_state --evidence $TMP/web_evidence --fuel $FUEL --port $PORT >$TMP/serve_webmail.log 2>&1 &
SERVER=$!
for _ in 1 2 3 4 5 6 7 8 9 10; do curl -s -o /dev/null http://127.0.0.1:$PORT/ && break; sleep 0.3; done
post() { curl -s --data-urlencode "operation=$1" --data-urlencode "caller=$2" "${@:3}" http://127.0.0.1:$PORT/run; }
check "the front page opens a person's page" "Open your page" curl -s http://127.0.0.1:$PORT/
check "ann's page refuses her views before she signs in" "Not authorized." curl -s "http://127.0.0.1:$PORT/home?caller=ann"
check "ann signs in through the page" "Signed in" post webmail.sign_in ann
check "ann adds Carol through the page" "Contact added" post webmail.add_contact ann --data-urlencode in.contact_name=Carol --data-urlencode in.email_address=carol@example.org
check "a second Carol is refused with its declared message" "Another contact already uses this email address." post webmail.add_contact ann --data-urlencode in.contact_name=Carol --data-urlencode in.email_address=carol@example.org
check "ann creates Family through the page" "Group created" post webmail.create_group ann --data-urlencode in.group_name=Family
check "ann adds Carol to Family through the page" "Contact added to group" post webmail.add_contact_to_group ann --data-urlencode in.contact=1 --data-urlencode in.group=1
check "adding Carol again says no change" "No change: the contact is already in this group." post webmail.add_contact_to_group ann --data-urlencode in.contact=1 --data-urlencode in.group=1
OUT=$(curl -s "http://127.0.0.1:$PORT/home?caller=ann")
check "ann's page shows Carol in Family" "<td>Carol</td><td>carol@example.org</td><td>Family</td>" printf '%s\n' "$OUT"
check "ann's page shows her activity, with no content" "webmail.add_contact_to_group" printf '%s\n' "$OUT"
check "ann's activity holds no name or address" "^0$" bash -c "printf '%s\n' \"\$1\" | grep -o '<h2>Review activity.*</section>' | grep -c 'carol@example.org\|Carol' || true" _ "$OUT"
post webmail.sign_in bob >/dev/null
OUT=$(curl -s "http://127.0.0.1:$PORT/home?caller=bob")
check "bob's page shows none of ann's records" "^0$" bash -c "printf '%s\n' \"\$1\" | grep -c 'Carol\|Family' || true" _ "$OUT"
check "bob cannot remove ann's contact through the page" "Not authorized." post webmail.remove_contact bob --data-urlencode in.contact=1
kill $SERVER 2>/dev/null
wait $SERVER 2>/dev/null

if [ "$MODE" = --clean ]; then
  echo "== every regenerated file equals its old bytes"
  for f in $(cd $TMP/retired/before && find . -type f -not -name .DS_Store | sed 's|^\./||' | sort); do
    check "regenerates unchanged: ${f#pgc-ri2-}" "^same$" bash -c "cmp -s '$TMP/retired/before/$f' '$W/$f' && echo same"
  done
  check "regenerates no file it did not have before" "^none$" bash -c "cd $W && for g in $GENERATED; do find \$g -type f -not -name .DS_Store; done | while read f; do [ -f '$TMP/retired/before/'\$f ] || echo \$f; done | grep -c . | sed 's/^0$/none/'"
fi

echo
echo "$PASS passed, $FAIL failed · $MODE · genesis $G · bindings $B"
if [ "$MODE" = --clean ]; then
  echo "the old live set and generated files: $TMP/retired"
fi
[ $FAIL -eq 0 ]
