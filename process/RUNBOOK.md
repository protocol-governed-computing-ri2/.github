# RI-2 runbook

Each task below is one block. Paste a block into any shell and it runs: it sets its own paths and
finds the snapshot it needs by the proposal that sealed it. Only the one-time setup must come first.

| Task | Section |
|---|---|
| Browse a snapshot in the web page | [1](#1-browse-a-snapshot-in-the-web-page) |
| Ask a snapshot one question | [2](#2-ask-a-snapshot-one-question) |
| Rebuild everything and run every check, in one command | [0](#0-full-regression) |
| Clean the workspace to ground zero | [0a](#0a-clean-to-ground-zero) |
| Build a platform or a domain, in one command | [0b](#0b-build-a-platform-or-a-domain-with-one-command) |
| Build everything | [3](#3-build-everything) |
| Check everything | [4](#4-check-everything) |
| Check the rows after changing a constitution | [5](#5-check-the-rows) |
| Redraft and reseal the genesis after a policy change | [6](#6-redraft-and-reseal-the-genesis) |
| Seal a change against the genesis | [7](#7-seal-a-change-against-the-genesis) |
| Check a platform ledger, regenerate its seeds, and compare it with a proposal | [8](#8-platform-ledgers-and-seeds) |
| Check a domain ledger, or digest one answer | [8a](#8a-domain-ledgers) |
| Cut an instance | [9](#9-cut-an-instance) |
| Set up a new machine | [10](#10-set-up-a-new-machine) |

The reference at the end describes the workspace, what each check proves, and the git rules.

## 0. Full regression

`regression.sh` builds everything, seals every proposal in order, and runs every check in sections
4 to 8c, the record shape check and a web smoke test. It prints one line per check, and exits 1
when any fails. Choose one of the three commands.

```sh
cd ~/protocol-governed-computing-ri2
bash .github/process/regression.sh
bash .github/process/regression.sh --live
bash .github/process/regression.sh --clean
```

| Mode | Seals into | Changes |
|---|---|---|
| none | A scratch folder | No live file. Run it any time |
| `--live` | The live `snapshots/` and `evidence/` | Adds records to `evidence/`. Each committed proposal seals to the identity already there, and the run fails if a new snapshot appears |
| `--clean` | The live `snapshots/` and `evidence/`, from nothing | Moves the live `snapshots/`, `evidence/`, `modules/` and `state/` aside, deletes every build folder, reading view and generated file, then regenerates them all from the platform and domain ledgers, the authored platform registry and the component source. Every regenerated file must equal its old bytes. After a platform or domain change, the first run reports the files that change. Commit them, and the next run passes |

The run prints the scratch folder it used. For `--clean`, that folder also holds the old live set
and every file it deleted.

## 0a. Clean to ground zero

This block deletes everything a machine wrote, and keeps everything a person wrote. It deletes:

- every file git ignores in every repository: the Rust build folders, the Python caches, the reading
  views and the Finder files;
- the produced set at the workspace's top: `snapshots/`, `evidence/`, `modules/` and `state/`;
- every generated file git tracks: each platform's seeds and proposals, and each domain's registry,
  proposals, run cases and derivation record.

It keeps the dossiers, the authored platform registry, the component source, the planted defects,
the catalogs, the tools, the machine source and the documents. Section 0b rebuilds the rest.

```sh
W=~/protocol-governed-computing-ri2
cd $W
for r in pgc-ri2-transformation pgc-ri2-platforms pgc-ri2-domains pgc-ri2-construction pgc-ri2-snapshot pgc-ri2-execution .github; do git -C $r clean -fdXq; done
find $W -name .DS_Store -not -path "$W/.venv/*" -delete
rm -rf $W/snapshots $W/evidence $W/modules $W/state
rm -rf pgc-ri2-platforms/platforms/local_unsigned/dossier/seeds pgc-ri2-platforms/platforms/signed_federated/dossier/seeds
rm -rf pgc-ri2-platforms/platforms/local_unsigned/construction_proposals
rm -rf pgc-ri2-domains/collatz_conjecture/registry pgc-ri2-domains/collatz_conjecture/construction_proposals
rm -f pgc-ri2-domains/collatz_conjecture/verification/RUN_CASES_COLLATZ_CONJECTURE.json pgc-ri2-domains/collatz_conjecture/verification/DERIVATION_COLLATZ_CONJECTURE.json
rm -rf pgc-ri2-domains/address_book/registry pgc-ri2-domains/address_book/construction_proposals
rm -f pgc-ri2-domains/address_book/verification/RUN_CASES_ADDRESS_BOOK.json pgc-ri2-domains/address_book/verification/DERIVATION_ADDRESS_BOOK.json
rm -rf pgc-ri2-domains/webmail/registry pgc-ri2-domains/webmail/construction_proposals
rm -f pgc-ri2-domains/webmail/verification/RUN_CASES_WEBMAIL.json pgc-ri2-domains/webmail/verification/DERIVATION_WEBMAIL.json
```

To bring back the committed generated files without rebuilding, run
`git -C pgc-ri2-platforms checkout -- . && git -C pgc-ri2-domains checkout -- .` from the workspace.

## 0b. Build a platform or a domain with one command

`build.py` runs the whole chain from a dossier to an executable snapshot. It calls the same tools as
the sections below, in a fixed order, and decides nothing of its own. A domain builds its platform
first.

```sh
. "$HOME/.cargo/env"
W=~/protocol-governed-computing-ri2
T=$W/pgc-ri2-transformation/tools
PL=$W/pgc-ri2-platforms/platforms/local_unsigned
python3 -I $T/build/build.py platform $PL --workspace $W
python3 -I $T/build/build.py domain $W/pgc-ri2-domains/collatz_conjecture --platform $PL --workspace $W
python3 -I $T/build/build.py domain $W/pgc-ri2-domains/address_book --platform $PL --workspace $W
python3 -I $T/build/build.py domain $W/pgc-ri2-domains/webmail --platform $PL --workspace $W
```

| System | Stages |
|---|---|
| Platform | 1 the seeds · 2 the lanes · 3 the genesis proposal · 4 the platform modules · 5 the genesis seal |
| Domain | 1 declare: the ledger under the kind contracts · 2 derive: the model, the intents, the policy, the store modules, the behavior and the run cases · 3 seal the policy · 4 seal the behavior · 5 realize: build and check each component · 6 bind: generate and seal the runtime bindings · 7 run the run cases, and write the derivation record |

The build prints each identity it seals, each check record, the run record, and whether the domain
is complete. `--into <dir>` seals into `<dir>/snapshots` and records into `<dir>/evidence` instead
of the workspace's. Modules always go to `modules/`, named by their digests. Construction reads
each module a binding names from there when it seals, and keeps it as a component leaf.

**A refusal stops the build, and names its stage and its cause:** the designer's ledger, a
generator, the baseline, or construction or a check. For instance, `signed_federated` stops at
stage 2 and names each answer its designer has not decided.

**Every generated file comes back byte for byte.** `git status` in `pgc-ri2-platforms` and
`pgc-ri2-domains` lists only what a ledger or a tool changed.

**A change request makes the next full ledger.** The designer confirms each answer of a
`CR_<n>_DIFF_<NAME>.md`, and the worker logs it with `cr: <n>`. The tool checks that the diff names
its predecessor's exact bytes, reports the diff's reach, and writes the full ledger:

```sh
python3 -I $T/ledger/change_request.py apply <template> <predecessor full ledger> <out> <diff>...
```

**In development, a fix or an enhancement changes `CR_0` in place.** Change requests start once a
platform or domain is released. Until then each dossier holds one full ledger, `CR_0_FULL_…`.

## 1. Browse a snapshot in the web page

```sh
W=~/protocol-governed-computing-ri2
S=$(dirname $(grep -l '"proposal":"GENESIS_LOCAL_UNSIGNED"' $W/snapshots/*/root.json))
$W/pgc-ri2-snapshot/target/release/inspect $S --evidence $W/evidence --serve
```

Open http://127.0.0.1:7878/ and stop the server with Ctrl-C. To browse another snapshot, replace
`GENESIS_LOCAL_UNSIGNED` with the proposal that sealed it, such as
`ADDRESS_BOOK_BINDING`. Add `--port 7879` after `--serve` when 7878 is taken.

Add `?json` to any page's address to see the answers the page used.

## 2. Ask a snapshot one question

```sh
W=~/protocol-governed-computing-ri2
I=$W/pgc-ri2-snapshot/target/release/inspect
S=$(dirname $(grep -l '"proposal":"GENESIS_LOCAL_UNSIGNED"' $W/snapshots/*/root.json))
$I $S --reads                                                         # the questions this snapshot declares
$I $S platform::PBRO_ARTIFACTS_BY_KIND kind=authority               # identities of one kind
$I $S platform::PBRO_ARTIFACT_BY_IDENTITY identity=platform::PPAU_OWNER
$I $S platform::PBRO_GOVERNANCE_OF identity=platform::PBPL_LOCAL_UNSIGNED
$I $S platform::PBRO_SNAPSHOT_SELF
$I $S --evidence $W/evidence platform::PBRO_DETERMINATIONS_ABOUT identity=platform::PPNP_LOCAL_UNSIGNED
$I $S --show platform::PPAU_OWNER                                  # one leaf, indented for people
```

Pick the lines you need. Each answer prints in canonical JSON on one line, with exit status 0. A
refusal prints `refused:` and the reason, with exit status 1. A program calls the same command and
reads standard output.

## 3. Build everything

```sh
. "$HOME/.cargo/env"
W=~/protocol-governed-computing-ri2
(cd $W/pgc-ri2-snapshot && cargo build --release && cargo test --release)
(cd $W/pgc-ri2-construction && cargo build --release)
(cd $W/pgc-ri2-execution && cargo build --release)
```

Construction and execution depend on the format and conditions crates in `pgc-ri2-snapshot`, so the
snapshot workspace builds first. Section 8b builds the components.

## 4. Check everything

Run this after any change and before any commit. Each line must print what its comment shows.

```sh
W=~/protocol-governed-computing-ri2
B=$W/pgc-ri2-construction/target/release/construct
SPEC=~/protocol-governed-computing-standards/standards/spec
T=$W/pgc-ri2-transformation/tools
cd $W/pgc-ri2-platforms/platforms/local_unsigned
G=construction_proposals/GENESIS_LOCAL_UNSIGNED.yaml
C=verification/defects              # the platform's planted defects
python3 -I $T/checker/check_lanes.py $G | tail -1                # ... 0 refused
python3 -I $T/checker/parity.py $B registry:../../registry $G $C/PARITY_CASES.json | tail -1             # 41 cases, 0 failed
python3 -I $T/tests/baseline_cases.py $B registry:../../registry $G $C/BASELINE_CASES.json | tail -1   # 14 cases, 0 failed
python3 -I $T/tests/acceptance_cases.py $B $G $C/ACCEPTANCE_CASES.json | tail -1        # 5 cases, 0 failed
python3 -I $T/checker/census.py $SPEC construction_proposals/GENESIS_LOCAL_UNSIGNED.yaml | tail -1    # every requirement belongs to exactly one place
python3 -I $T/tests/cel_cases.py ../../../pgc-ri2-construction/tests/cel_cases.txt | tail -1    # 51 cases, 0 failed
(cd ../../../pgc-ri2-construction && cargo test --release 2>&1 | grep 'test result')    # 1 passed; 0 failed
```

When parity prints `DIFFERENT`, the two reports wait in the system's temporary folder:

```sh
diff "$(python3 -c 'import tempfile;print(tempfile.gettempdir())')"/parity_py.txt "$(python3 -c 'import tempfile;print(tempfile.gettempdir())')"/parity_rs.txt
```

## 5. Check the rows

A constitution's rows decide its requirements, and each row is the rule for its requirement. This
tool checks each constitution's rows against the part of the standard it restates. It also writes
a reading view per constitution into `views/`, which joins each row with the standard's text and
the conformance cases that prove it. Git ignores `views/`.

```sh
SPEC=~/protocol-governed-computing-standards/standards/spec
T=~/protocol-governed-computing-ri2/pgc-ri2-transformation/tools
cd ~/protocol-governed-computing-ri2/pgc-ri2-platforms/platforms/local_unsigned
for c in ../../registry/platform-policy/PLATFORM_CONSTITUTION/*.md; do
  p=$(grep -m1 '^  restates:' $c | awk '{print $2}')
  python3 -I $T/checker/check_rows.py $c $SPEC/${p}_*.md --view views/$(basename $c)
done
```

Then redraft and reseal the genesis (section 6).

`reading_views.py` writes a reading view of every artifact a proposal lists, from its machine
block alone. With `--compare` it reports each person's `.md` whose prose names an identity or a
field that its block does not hold. It reports drift and refuses nothing.

```sh
python3 -I $T/checker/reading_views.py views/blocks construction_proposals/GENESIS_LOCAL_UNSIGNED.yaml --compare
cd ~/protocol-governed-computing-ri2/pgc-ri2-domains/webmail
python3 -I $T/checker/reading_views.py views construction_proposals/WEBMAIL_POLICY.yaml construction_proposals/WEBMAIL_BEHAVIOR.yaml construction_proposals/WEBMAIL_BINDING.yaml
```

## 6. Redraft and reseal the genesis

Any change to a policy artifact changes the genesis. This block redrafts the genesis proposal,
moves the old snapshots and records aside, seals the genesis, accepts it, and seals the change
proposal on top of it. Run "Check everything" (section 4) before it. The draft lists every
artifact in the platform's registry and in the shared registry.

```sh
W=~/protocol-governed-computing-ri2
B=$W/pgc-ri2-construction/target/release/construct
T=$W/pgc-ri2-transformation/tools
cd $W/pgc-ri2-platforms/platforms/local_unsigned
python3 -I $T/generator/draft_proposal.py registry GENESIS_LOCAL_UNSIGNED platform::PPNP_LOCAL_UNSIGNED platform_architect construction_proposals/GENESIS_LOCAL_UNSIGNED.yaml --shared ../../registry
OLD=$(mktemp -d -t ri2-retired) && mkdir -p $OLD/snapshots $OLD/evidence && echo "old snapshots and records: $OLD"
mv $W/snapshots/* $OLD/snapshots/ 2>/dev/null; mv $W/evidence/* $OLD/evidence/ 2>/dev/null
$B construction_proposals/GENESIS_LOCAL_UNSIGNED.yaml --seal ../../../snapshots --evidence ../../../evidence --modules ../../../modules
G=$(basename $(dirname $(grep -l '"proposal":"GENESIS_LOCAL_UNSIGNED"' $W/snapshots/*/root.json)))
$B --accept ../../../snapshots/$G
cd $W/pgc-ri2-domains/collatz_conjecture
python3 -I $T/generator/draft_proposal.py registry COLLATZ_CONJECTURE_POLICY platform::PPNP_LOCAL_UNSIGNED domain_designer \
  construction_proposals/COLLATZ_CONJECTURE_POLICY.yaml --baseline $G registry/domain-policy/*/*.yaml
$B construction_proposals/COLLATZ_CONJECTURE_POLICY.yaml --snapshots ../../snapshots --seal ../../snapshots --evidence ../../evidence --modules ../../modules
```

The block prints the temporary folder that holds the old snapshots and records. The system clears
it in time. Then update the genesis identity in the workspace `CLAUDE.md` and in the newest SOTU
entry.

## 7. Seal a change against the genesis

A change lists only the files it changes. Replace `<NAME>` and the file list.

```sh
W=~/protocol-governed-computing-ri2
B=$W/pgc-ri2-construction/target/release/construct
T=$W/pgc-ri2-transformation/tools
cd $W/pgc-ri2-platforms/platforms/local_unsigned
G=$(basename $(dirname $(grep -l '"proposal":"GENESIS_LOCAL_UNSIGNED"' $W/snapshots/*/root.json)))
python3 -I $T/generator/draft_proposal.py registry <NAME> platform::PPNP_LOCAL_UNSIGNED platform_architect construction_proposals/<NAME>.yaml \
  --baseline $G registry/<lane>/<KIND>/<FILE>.md
$B construction_proposals/<NAME>.yaml --snapshots ../../../snapshots --seal ../../../snapshots --evidence ../../../evidence --modules ../../../modules
```

## 8. Platform ledgers and seeds

A platform designer answers one platform ledger per platform, copied from the platform template,
and a worker records each confirmed answer in the decision log beside it. `doc/DOSSIER_PROCESS.md`
is the process. Every platform ledger asks the same questions with the same options. A tool
generates one seed per lane from the ledger. Nobody edits a seed.

```sh
T=~/protocol-governed-computing-ri2/pgc-ri2-transformation/tools
cd ~/protocol-governed-computing-ri2/pgc-ri2-platforms/platforms/local_unsigned
P="$T/../catalogs/PLATFORM_LEDGER_TEMPLATE.md dossier/CR_0_FULL_PLATFORM_LEDGER_LOCAL_UNSIGNED.md dossier/PLATFORM_DECISIONS_LOCAL_UNSIGNED.md"
python3 -I $T/ledger/ledger.py check ${=P}
python3 -I $T/ledger/ledger.py next ${=P}
python3 -I $T/ledger/platform_seeds.py ${=P} dossier/seeds
python3 -I $T/ledger/implied_set.py dossier/CR_0_FULL_PLATFORM_LEDGER_LOCAL_UNSIGNED.md $T/../catalogs/CAPABILITY_MAP.md construction_proposals/GENESIS_LOCAL_UNSIGNED.yaml
```

The first line checks the ledger. The second tells a worker where the ledger stands. The third
regenerates the seeds, and writes them for an incomplete ledger too, because a seed is a draft. The
fourth compares the read operations and capabilities the ledger implies with those the proposal
holds. For the other platform, work in `pgc-ri2-platforms/platforms/signed_federated` and use
`SIGNED_FEDERATED`. It has no registry or proposal yet, so the last line does not apply.

## 8a. Domain ledgers

A designer answers one domain ledger per domain, copied from
`$T/../catalogs/DOMAIN_LEDGER_TEMPLATE.md`, and a worker records each confirmed answer in the
decision log beside it (`doc/DOSSIER_PROCESS.md`). The first command checks a ledger against its template and its log, and prints its state. The second
prints the digest of one answer, or one item of a list answer, for a new log entry. The third
plants one defect at a time, from the domain's own case file, and checks that the checker finds
each. Every tool below takes its content as arguments and holds none (Architecture §21).

```sh
T=~/protocol-governed-computing-ri2/pgc-ri2-transformation/tools
cd ~/protocol-governed-computing-ri2/pgc-ri2-domains/collatz_conjecture
D=.
python3 -I $T/ledger/ledger.py check $T/../catalogs/DOMAIN_LEDGER_TEMPLATE.md $D/dossier/CR_0_FULL_DOMAIN_LEDGER_COLLATZ_CONJECTURE.md $D/dossier/DOMAIN_DECISIONS_COLLATZ_CONJECTURE.md
python3 -I $T/ledger/ledger.py digest $D/dossier/CR_0_FULL_DOMAIN_LEDGER_COLLATZ_CONJECTURE.md O-5 3      # item 3 of O-5
python3 -I $T/tests/ledger_cases.py $T/../catalogs/DOMAIN_LEDGER_TEMPLATE.md $D/dossier/CR_0_FULL_DOMAIN_LEDGER_COLLATZ_CONJECTURE.md $D/dossier/DOMAIN_DECISIONS_COLLATZ_CONJECTURE.md $D/verification/defects/LEDGER_DEFECTS.json | tail -1    # 11 cases, 0 failed
```

A clean ledger generates its domain's policy lane under `registry/domain-policy/`: the profile, and
the constitution with one row per rule. The tool refuses unless the ledger checks clean, and the
same ledger always gives the same bytes. A domain arrives policy first: its policy is a change
against the genesis, and its behavior a later change against that. Both generators read the
platform only from the sealed genesis, through the inspector: the profile it claims, and its one
interaction binding.

```sh
I=../../pgc-ri2-snapshot/target/release/inspect
G=../../snapshots/$(basename $(dirname $(grep -l '"proposal":"GENESIS_LOCAL_UNSIGNED"' ../../snapshots/*/root.json)))
python3 -I $T/generator/generate_policy.py $T/../catalogs/DOMAIN_LEDGER_TEMPLATE.md $D/dossier/CR_0_FULL_DOMAIN_LEDGER_COLLATZ_CONJECTURE.md $D/dossier/DOMAIN_DECISIONS_COLLATZ_CONJECTURE.md registry $I $G
```

The same ledger generates the behavior lane under `registry/domain-behavior/`. The baseline's
binding tells the generator how the platform identifies a caller, and each workflow step declares
where its inputs come from (D24). Seal the behavior as a change against the domain's sealed policy,
`$P` from section 6. `--before-checks` leaves out the runtime bindings: they arrive after the component
checks, as a change of their own (section 8b). The third command plants step-input defects and
proposes each one against the sealed policy.

```sh
python3 -I $T/generator/generate_behavior.py $T/../catalogs/DOMAIN_LEDGER_TEMPLATE.md $D/dossier/CR_0_FULL_DOMAIN_LEDGER_COLLATZ_CONJECTURE.md $D/dossier/DOMAIN_DECISIONS_COLLATZ_CONJECTURE.md registry $I $G --before-checks
P=$(basename $(dirname $(grep -l '"proposal":"COLLATZ_CONJECTURE_POLICY"' ../../snapshots/*/root.json)))
python3 -I $T/generator/draft_proposal.py registry COLLATZ_CONJECTURE_BEHAVIOR platform::PPNP_LOCAL_UNSIGNED domain_designer \
  construction_proposals/COLLATZ_CONJECTURE_BEHAVIOR.yaml --baseline $P $(ls registry/domain-behavior/*/*.yaml | grep -v /RUNTIME_BINDING/)
../../pgc-ri2-construction/target/release/construct construction_proposals/COLLATZ_CONJECTURE_BEHAVIOR.yaml --snapshots ../../snapshots --seal ../../snapshots --evidence ../../evidence --modules ../../modules
python3 -I $T/tests/change_cases.py ../../pgc-ri2-construction/target/release/construct registry ../../snapshots $P $D/verification/defects/BEHAVIOR_DEFECTS.json | tail -1    # 7 cases, 0 failed
```

Generate the run cases. The tool checks every case against the generated rules first, and the
second command plants mistranslated rules one at a time.

```sh
python3 -I $T/generator/generate_cases.py $T/../catalogs/DOMAIN_LEDGER_TEMPLATE.md $D/dossier/CR_0_FULL_DOMAIN_LEDGER_COLLATZ_CONJECTURE.md $D/dossier/DOMAIN_DECISIONS_COLLATZ_CONJECTURE.md registry $D/verification/RUN_CASES_COLLATZ_CONJECTURE.json
python3 -I $T/tests/case_defects.py $T/../catalogs/DOMAIN_LEDGER_TEMPLATE.md $D/dossier/CR_0_FULL_DOMAIN_LEDGER_COLLATZ_CONJECTURE.md $D/dossier/DOMAIN_DECISIONS_COLLATZ_CONJECTURE.md registry $D/verification/defects/CASE_DEFECTS.json | tail -1    # 6 cases, 0 failed
```

After generating, write the derivation record and read the three measures. The first command
refuses when the registry holds an element that differs from its regeneration, or one no generator
wrote, or a record whose bytes do not match its name. The second plants those defects one at a
time. `R` names each component-check record that section 8b printed, such as
`R="../../evidence/<transform record>.json ../../evidence/<side effect record>.json"`, and `RR`
the `run_cases` record section 8c printed, as `RR=../../evidence/<record>.json`. `--cases` names
the run cases that derivation regenerates and compares. In zsh, write
`${=R}` so the shell splits it. Derivation prints `collatz_conjecture is complete` once every
measure is full.

```sh
python3 -I $T/generator/derivation.py $T/../catalogs/DOMAIN_LEDGER_TEMPLATE.md $D/dossier/CR_0_FULL_DOMAIN_LEDGER_COLLATZ_CONJECTURE.md $D/dossier/DOMAIN_DECISIONS_COLLATZ_CONJECTURE.md registry $I $G $D/verification/DERIVATION_COLLATZ_CONJECTURE.json --cases $D/verification/RUN_CASES_COLLATZ_CONJECTURE.json --checks ${=R} --runs $RR
python3 -I $T/tests/derivation_cases.py $T/../catalogs/DOMAIN_LEDGER_TEMPLATE.md $D/dossier/CR_0_FULL_DOMAIN_LEDGER_COLLATZ_CONJECTURE.md $D/dossier/DOMAIN_DECISIONS_COLLATZ_CONJECTURE.md registry $I $G $D/verification/defects/DERIVATION_DEFECTS.json --cases $D/verification/RUN_CASES_COLLATZ_CONJECTURE.json --checks ${=R} --runs $RR | tail -1    # 7 cases, 0 failed
```

## 8b. Components

Each component is a Rust crate beside its owner, built as a core WebAssembly module (D22). Its
`rust-toolchain.toml` pins the compiler, so a rebuild gives the same digest. A planted defect builds
from the same crate with a feature, into its own target folder.

```sh
. "$HOME/.cargo/env"
W=~/protocol-governed-computing-ri2
D=$W/pgc-ri2-domains/collatz_conjecture
K=$D/implementation/work_out_the_sequence
# The same module digest on every machine: map the standard library's local paths back to /rustc/<commit>.
export CARGO_TARGET_WASM32_UNKNOWN_UNKNOWN_RUSTFLAGS="--remap-path-prefix=$(cd $K && rustc --print sysroot)/lib/rustlib/src/rust=/rustc/$(cd $K && rustc -vV | awk '/commit-hash/{print $2}')"
(cd $K && cargo build --target wasm32-unknown-unknown --release)
(cd $K && cargo build --target wasm32-unknown-unknown --release --features planted_loop --target-dir target/planted_loop)
A=$D/implementation/append_the_run
(cd $A && cargo build --target wasm32-unknown-unknown --release)
P=$W/pgc-ri2-platforms/platforms/local_unsigned/implementation/mutate_external
(cd $P && cargo build --target wasm32-unknown-unknown --release)
```

A side effect reaches the world only through the platform's effect module (D23), so its check
takes that module too. It runs the input sets the side effect's owner gives, each on fresh scratch
stores. The run cases will reach it through the workflow's step inputs (D24).

The component checks run the module against its declaration in the domain's sealed behavior
snapshot `S` and against every run case that reaches it, then write a record to `evidence/` named
by its digest. The side effect's check also requires the platform's effect module to be the one
`PBCS_MUTATE_EXTERNAL` binds. Fuel caps each run. Each command prints `6 of 6 checks hold` and
`passed, bindable`, and exits 0 only on a pass.

```sh
cd $D
S=$W/snapshots/$(basename $(dirname $(grep -l '"proposal":"COLLATZ_CONJECTURE_BEHAVIOR"' $W/snapshots/*/root.json)))
$W/pgc-ri2-execution/target/release/check-component $S collatz_conjecture::DBWF_COMPUTE_SEQUENCE collatz_conjecture::DBCT_WORK_OUT_THE_SEQUENCE $K/target/wasm32-unknown-unknown/release/collatz_work_out_the_sequence.wasm verification/RUN_CASES_COLLATZ_CONJECTURE.json --fuel 100000000 --evidence $W/evidence --planted $K/PLANTED_LOOP_DETECTED.json $K/target/planted_loop/wasm32-unknown-unknown/release/collatz_work_out_the_sequence.wasm
$W/pgc-ri2-execution/target/release/check-component $S collatz_conjecture::DBWF_COMPUTE_SEQUENCE collatz_conjecture::DBCS_APPEND_THE_RUN $A/target/wasm32-unknown-unknown/release/collatz_append_the_run.wasm verification/RUN_CASES_COLLATZ_CONJECTURE.json --fuel 100000000 --evidence $W/evidence --platform platform::PBCS_MUTATE_EXTERNAL $P/target/wasm32-unknown-unknown/release/platform_mutate_external.wasm --inputs $A/INPUT_SETS.json
```

The machine asks M-1 once both components pass. The generator then writes one runtime binding per
M-1 answer, from the passing record `R` names for that capability (section 8a). Each binding names
the module digest, and the record as provenance. Construction admits it on its declaration alone,
and never reads evidence (AI-15). The derivation measure proves each binding matches a record that
passed (D20). Seal the bindings as a change against the behavior.

```sh
T=$W/pgc-ri2-transformation/tools
I=$W/pgc-ri2-snapshot/target/release/inspect
G=$W/snapshots/$(basename $(dirname $(grep -l '"proposal":"GENESIS_LOCAL_UNSIGNED"' $W/snapshots/*/root.json)))
python3 -I $T/generator/generate_behavior.py $T/../catalogs/DOMAIN_LEDGER_TEMPLATE.md dossier/CR_0_FULL_DOMAIN_LEDGER_COLLATZ_CONJECTURE.md dossier/DOMAIN_DECISIONS_COLLATZ_CONJECTURE.md registry $I $G --checks ${=R}
python3 -I $T/generator/draft_proposal.py registry COLLATZ_CONJECTURE_BINDING platform::PPNP_LOCAL_UNSIGNED domain_designer \
  construction_proposals/COLLATZ_CONJECTURE_BINDING.yaml --baseline $(basename $S) registry/domain-behavior/RUNTIME_BINDING/*.yaml
$W/pgc-ri2-construction/target/release/construct construction_proposals/COLLATZ_CONJECTURE_BINDING.yaml --snapshots ../../snapshots --seal ../../snapshots --evidence ../../evidence --modules ../../modules
```

## 8c. Run

Each block below sets its own paths, so you can paste it into a new terminal from any folder.

The runtime loads each module from the snapshot's component leaf, and checks it against the digest
its binding names (D25, RP1). Construction copied each module in when it sealed the binding. `run-cases` runs every run case end to end, each on
fresh state, and writes one `run_cases` record for derivation's `--runs` (section 8a). The runtime
reads the snapshot's execution plan and dispatches by integer address (D21). It checks the plan's
structure before it runs anything, and refuses a plan that fails (D27). `run` serves one request
against the workspace `state/`, and reconciles any intent without a receipt first. Every run writes
an execution record, also a refusal and a run that stops with a closure failure, such as a module
that runs out of fuel. The last command checks that each execution record of the run fits the shape
the platform defines.

```sh
W=~/protocol-governed-computing-ri2
T=$W/pgc-ri2-transformation/tools
X=$W/pgc-ri2-execution/target/release
D=$W/pgc-ri2-domains/collatz_conjecture
K=$D/implementation/work_out_the_sequence
A=$D/implementation/append_the_run
M=$W/pgc-ri2-platforms/platforms/local_unsigned/implementation/mutate_external
cd $D
mkdir -p $W/modules $W/state
for f in $K/target/wasm32-unknown-unknown/release/collatz_work_out_the_sequence.wasm $A/target/wasm32-unknown-unknown/release/collatz_append_the_run.wasm $M/target/wasm32-unknown-unknown/release/platform_mutate_external.wasm; do cp $f $W/modules/$(shasum -a 256 $f | cut -c1-64).wasm; done
B=$W/snapshots/$(basename $(dirname $(grep -l '"proposal":"COLLATZ_CONJECTURE_BINDING"' $W/snapshots/*/root.json)))
OUT=$($X/run-cases $B verification/RUN_CASES_COLLATZ_CONJECTURE.json --evidence $W/evidence --fuel 100000000 --planted $K/PLANTED_LOOP_DETECTED.json $K/target/planted_loop/wasm32-unknown-unknown/release/collatz_work_out_the_sequence.wasm | tail -2)
echo "$OUT"
R=$(echo "$OUT" | awk '/^record /{print $2}')
$X/run $B collatz.sequence --caller "collatz user" --state $W/state --evidence $W/evidence --fuel 100000000 start=27 step_budget=
(cd $W/pgc-ri2-platforms/platforms/local_unsigned && python3 -I $T/checker/record_shapes.py registry --executions-of $W/evidence/$R.json | tail -1)
```

The block prints:

- `24 of 24 cases pass their run`;
- `collatz.sequence: shows_the_sequence (accepted)`, with `largest_value: 9232`;
- `24 records, 0 misses`.

To run Collatz from the web, serve the same snapshot and open `http://127.0.0.1:7879/`. The server
listens on this host only, as the platform's interaction binding says, and answers only its own
pages: it refuses a request whose `Host` or `Origin` names another site. The name field offers the
names the domain's actors declare. Each run writes its execution record to `evidence/` and keeps
its entry in `state/`. Stop it with Ctrl-C.

```sh
W=~/protocol-governed-computing-ri2
B=$W/snapshots/$(basename $(dirname $(grep -l '"proposal":"COLLATZ_CONJECTURE_BINDING"' $W/snapshots/*/root.json)))
$W/pgc-ri2-execution/target/release/serve $B --state $W/state --evidence $W/evidence --fuel 100000000
```

## 8d. Webmail

Webmail reads and sends mail from one Gmail account. The old contacts domain also sealed snapshots
under the proposal name `WEBMAIL_BINDING`, so each block below picks the snapshot whose baseline the
committed binding proposal names. Its four operations reach the mailbox through
the platform's two doors to the outside: `PBCS_OBSERVE_EXTERNAL` lists and opens, and
`PBCS_MUTATE_EXTERNAL` marks and sends. The runtime opens the mailbox from its secrets file,
`state/webmail/mailbox.secrets`, which no snapshot, ledger, request or record holds. Build it with
section 0b. Its run cases reach a stand-in mail server on `127.0.0.1`, so they need no network.

**Try it offline.** `stand-in` serves a mailbox from a JSON file and writes the secrets file that
reaches it. It refuses to overwrite an existing secrets file. Use a scratch state folder, so the
live `state/` keeps no stand-in:

```sh
W=~/protocol-governed-computing-ri2
X=$W/pgc-ri2-execution/target/release
P=$W/pgc-ri2-domains/webmail/construction_proposals/WEBMAIL_BINDING.yaml
B=$(dirname $(grep -l "\"baseline\":\"$(awk '/^baseline:/{print $2}' $P)\",\"proposal\":\"WEBMAIL_BINDING\"" $W/snapshots/*/root.json))
S=$(mktemp -d)
cat > $S/mailbox.json <<'EOF'
{"inbox": [{"from": "Ann <ann@example.org>", "to": "owner@example.org", "subject": "Lunch on Friday", "date": "Mon, 2 Mar 2026 10:00:00 +0000", "text": "Shall we meet at noon?"}]}
EOF
$X/stand-in $S/mailbox.json --secrets $S/state/webmail/mailbox.secrets &
$X/serve $B --state $S/state --evidence $S/evidence --fuel 100000000
```

Open http://127.0.0.1:7879/. Stop both with Ctrl-C and `kill %1`.

**Smoke test against Gmail.** This is manual, because it needs a real account and the network.

1. In the Google Account, turn on 2-Step Verification, and create an app password under Security,
   then App passwords. Check that IMAP is on in Gmail's settings.
2. Serve webmail against the live state. A new state has no `state/webmail/mailbox.secrets`:

   ```sh
   W=~/protocol-governed-computing-ri2
   P=$W/pgc-ri2-domains/webmail/construction_proposals/WEBMAIL_BINDING.yaml
   B=$(dirname $(grep -l "\"baseline\":\"$(awk '/^baseline:/{print $2}' $P)\",\"proposal\":\"WEBMAIL_BINDING\"" $W/snapshots/*/root.json))
   $W/pgc-ri2-execution/target/release/serve $B --state $W/state --evidence $W/evidence --fuel 100000000
   ```

3. Open http://127.0.0.1:7879/. The first-start page asks for your name, Gmail address and app
   password, and writes the secrets file, readable by you alone.
4. Check each operation:
   - the inbox lists the newest 50 messages, with their unread, flagged and attachment marks;
   - opening a message shows its text, and the message stays unread in Gmail;
   - **Mark read** marks it read in Gmail, and a second **Mark read** says no change;
   - sending a message to yourself puts it in Gmail's Sent folder and in the inbox.
5. Check that no record holds content. Replace the words with a subject and an address you used:

   ```sh
   grep -l 'Lunch on Friday\|you@gmail.com' $W/evidence/*.json | wc -l    # prints 0
   ```

To set the mailbox up again, delete `state/webmail/mailbox.secrets` and reload the page.

**The intent log holds what a send asked.** The platform writes each change's intent to
`state/platform/intents_and_receipts` before it reaches Gmail, so it can reconcile an uncertain
outcome. A send's intent holds its addresses, subject and text, as an outbox would. It sits in
`state/`, never in `evidence/`.

## 8e. Release a domain

The build packages a domain with `--package`. The package holds the chain of seals, the dossier,
the run cases, the derivation record, the reading views and the records. The inspector verifies it,
and the run cases run from it with nothing else.

```sh
W=~/protocol-governed-computing-ri2
T=$W/pgc-ri2-transformation/tools
mkdir -p /tmp/releases
python3 -I $T/build/build.py domain $W/pgc-ri2-domains/webmail --platform $W/pgc-ri2-platforms/platforms/local_unsigned --workspace $W --package /tmp/releases
R=/tmp/releases/<release identity>
$W/pgc-ri2-snapshot/target/release/inspect --release $R
$W/pgc-ri2-snapshot/target/release/inspect --release $R --trace webmail::DBCS_SEND_MESSAGE
python3 -I $T/release/public_copy.py $R --out /tmp/public_releases
$W/pgc-ri2-snapshot/target/release/inspect --release /tmp/public_releases/$(basename $R)
H=$(python3 -c "import json;print(json.load(open('$R/release.json'))['head'])")
$W/pgc-ri2-execution/target/release/run-cases $R/snapshots/$H $R/verification/RUN_CASES_WEBMAIL.json --evidence /tmp/release_evidence --fuel 100000000
python3 -I $T/tests/release_cases.py $W/pgc-ri2-snapshot/target/release/inspect $W/pgc-ri2-execution/target/release/run-cases $R --fuel 100000000
```

## 8f. Build a change request on a release

A change request builds on the release before it. The build applies the diff, writes
`CR_<n>_FULL_…`, seals each lane against the snapshot before it, and packages the new release with
its predecessor. crypto_wallet's first two releases:

```sh
W=~/protocol-governed-computing-ri2
T=$W/pgc-ri2-transformation/tools
CW=$W/pgc-ri2-domains/crypto_wallet
PL=$W/pgc-ri2-platforms/platforms/local_unsigned
mkdir -p /tmp/releases /tmp/cw /tmp/first/crypto_wallet/registry /tmp/first/crypto_wallet/construction_proposals
rsync -a --exclude target $CW/dossier $CW/implementation $CW/verification /tmp/first/crypto_wallet/
python3 -I $T/build/build.py domain /tmp/first/crypto_wallet --platform $PL --workspace $W --into /tmp/cw --package /tmp/releases
R0=/tmp/releases/<the first release's identity>
python3 -I $T/build/build.py domain $CW --platform $PL --workspace $W --into /tmp/cw --package /tmp/releases \
  --change $CW/dossier/CR_1_DIFF_WALLET.md --predecessor $R0
$W/pgc-ri2-snapshot/target/release/inspect --release /tmp/releases/<the second release's identity>
```

The domain folder holds the latest change request. So an earlier release builds from a copy of the
domain whose registry and proposals start empty, as above. The verifier needs each earlier release
beside the one it verifies, in the same folder.

**Each system has one head.** Construction keeps one successor of each snapshot in a domain's chain,
in `<snapshots>/successors/<baseline>/<domain>`, and refuses a second. So while a change request is
still being drafted, build it into a scratch store such as `/tmp/cw`. A store that already holds an
earlier draft refuses the new one as a second head. Start that store again from empty.

**A platform change re-identifies every snapshot.** A change request drafted before it then names a
baseline that no longer exists, and the build refuses it. Point it at the rebuilt predecessor
release:

```sh
python3 -I $T/ledger/ledger.py rebase $CW/dossier/CR_1_DIFF_WALLET.md \
  $CW/dossier/CR_0_FULL_DOMAIN_LEDGER_CRYPTO_WALLET.md $R0
```

**A change request may remove an artifact.** When the ledger no longer implies an artifact, such as
an event no operation announces, the build lists it under `removes` in the behavior proposal, and
deletes its registry file after the seal. Construction refuses a removal that something still names.

**Publish each release's identity.** `tag.py` prints the signed tag command. Run it in the domains
repository:

```sh
python3 -I $T/release/tag.py /tmp/releases/<identity> $W/pgc-ri2-domains
```

## 9. Cut an instance

An instance is one consistent state of every repository (`.github/INSTANCES.md`). Cutting instance
`N` gives `main` one more commit holding `dev/<N>`'s tree, tags it `instance-<N>` in every
repository, and moves development to `dev/<N+1>`. First add the instance's section to
`.github/INSTANCES.md` on `dev/<N>`, and commit it. Then set `N`, and `D` to the one-line
description that section starts with, and run the block.
`git read-tree -u --reset` makes the files and the index match `dev/<N>` exactly, including the
files it deleted.

```sh
N=2
D="the platform local_unsigned and the domain collatz_conjecture, claiming the profile platform::PPNP_LOCAL_UNSIGNED"
cd ~/protocol-governed-computing-ri2
for r in pgc-ri2-transformation pgc-ri2-platforms pgc-ri2-domains pgc-ri2-construction pgc-ri2-snapshot pgc-ri2-execution .github; do
git -C $r checkout -q main
git -C $r read-tree -u --reset dev/$N
git -C $r commit -q -m "RI-2 instance $N: $D"
git -C $r tag -a instance-$N -m "RI-2 instance $N: $D" -m "See .github/INSTANCES.md"
git -C $r branch -m dev/$N dev/$((N+1))
git -C $r checkout -q dev/$((N+1))
git -C $r push origin main instance-$N
git -C $r push -u origin dev/$((N+1))
git -C $r push origin --delete dev/$N
done
```

## 10. Set up a new machine

```sh
mkdir -p ~/protocol-governed-computing-ri2 && cd ~/protocol-governed-computing-ri2
for r in .github pgc-ri2-transformation pgc-ri2-platforms pgc-ri2-domains pgc-ri2-construction pgc-ri2-snapshot pgc-ri2-execution; do
  git clone -b dev/1 https://github.com/protocol-governed-computing-ri2/$r.git
done
mkdir -p snapshots evidence
/opt/homebrew/opt/python@3.12/bin/python3.12 -m venv .venv
curl https://sh.rustup.rs -sSf | sh
mkdir -p ~/protocol-governed-computing-standards && cd ~/protocol-governed-computing-standards
git clone git@github.com:protocol-governed-computing-standards/standards.git
```

Then build everything (section 3), and redraft and reseal the genesis (section 6). The Python tools
use only the standard library, so the environment needs no package.

## Reference

### The workspace

RI-2 lives in one folder that is not itself a repository. Each repository inside it has its own
git, and nobody runs `git` at the workspace root.

| Folder | Holds |
|---|---|
| `.github/` | This runbook, and what applies to every repository |
| `pgc-ri2-transformation/` | The architecture, the SOTU, the shared catalogs and the Python tools. The tools hold no content |
| `pgc-ri2-platforms/` | One folder per platform, such as `local_unsigned/`, in the five folders below |
| `pgc-ri2-domains/` | One folder per domain, such as `collatz_conjecture/`, in the five folders below |
| `pgc-ri2-construction/` | The Rust construction: admits, refuses, seals and accepts |
| `pgc-ri2-snapshot/` | The snapshot format, the inspector and the condition language, as three Rust crates |
| `pgc-ri2-execution/` | The WebAssembly host, the checks, the runtime and the web edge, as four Rust crates |
| `modules/` | Each built module, named `<digest>.wasm`. Construction reads it when it seals; the runtime never does |
| `state/` | What runs keep: the platform's intent log and debug log, and each domain's bound places |
| `snapshots/` | Sealed snapshots, each in a folder named by its identity |
| `evidence/` | Determination records, each named by its digest |
| `.venv/` | The one Python environment |

Every platform and every domain folder has the same five folders, grouped by who writes them:

| Folder | Holds | Who writes it |
|---|---|---|
| `dossier/` | The definition: a platform or domain ledger, its decision log, its change requests, and a platform's seeds | The designer, through a worker. A tool writes the seeds |
| `registry/` | The lane artifacts, one folder per lane and one per kind | The architect for a platform. The generators for a domain |
| `implementation/` | One folder per component, holding its Rust source | The capability implementer |
| `construction_proposals/` | What construction takes, one file per sealing | `draft_proposal.py` |
| `verification/` | The proof: a domain's run cases and derivation record, and `defects/`, the planted defects | The tools, from the dossier and registry. People write the defects |

Construction writes `snapshots/` and `evidence/`. Nobody edits or commits them, and anyone can
rebuild them from the proposals. The standard lives outside the workspace, in its own
organization. RI-2 cites it by revision and never copies it.

### What each check proves

| Check | Proves |
|---|---|
| `check_lanes.py` | The Python reference checker admits the genesis proposal |
| `parity.py` | The Python checker and the Rust construction write the same report for the genesis and for every planted defect, and each defect is refused under the row it should name |
| `baseline_cases.py` | A change against a sealed snapshot is admitted or refused as the baseline rules say |
| `acceptance_cases.py` | Acceptance refuses each forged snapshot |
| `census.py` | Every requirement of the standard sits in exactly one constitution, or the profile leaves it out with a reason |
| `change_cases.py` | Construction refuses each planted defect in a domain's change against its sealed baseline, such as a step input that resolves to nothing (EX-7) |
| `record_shapes.py` | Every determination record it is given fits the shape `PPCN_EVIDENCE_ATTESTATION_PROVENANCE` defines |
| `run-cases` | Every run case ends, end to end through the runtime, in the outcome, result class, refusal, output and kept entry its case expects |
| `check-component` | A component exports the core-module interface, imports only what it declares, replies within its fuel with the same bytes each time, and gives every run case that reaches it the outcome the case expects |

### Git

- Development happens on `dev/<N>` in every repository, for instance `N`. Nobody commits to
  `main` directly: `main` holds one commit per instance, tagged `instance-<N>` (section 9).
- A commit message carries no co-author or tool line. Attribution lives once, in the README of
  `pgc-ri2-transformation`.
