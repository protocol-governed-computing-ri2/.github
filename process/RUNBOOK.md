# RI-2 runbook

Each task below is one block. Paste a block into any shell and it runs: it sets its own paths and
finds the snapshot it needs by the proposal that sealed it. Only the one-time setup must come first.

| Task | Section |
|---|---|
| Set up a new machine | [1](#1-set-up-a-new-machine) |
| Build the machines | [2](#2-build-the-machines) |
| Build a platform or a domain, in one command | [3](#3-build-a-platform-or-a-domain) |
| Rebuild everything and run every check, in one command | [4](#4-rebuild-and-check-everything) |
| Check the platform: parity, baseline, acceptance, census and rows | [5](#5-check-the-platform) |
| Look inside a snapshot, in the web page or one question at a time | [6](#6-look-inside-a-snapshot) |
| Run a domain: its run cases, one request, the web page, web_mail | [7](#7-run-a-domain) |
| Release a domain, and build a change request on a release | [8](#8-release-a-domain) |
| Work step by step: ledgers, seeds, lanes, components and bindings | [9](#9-step-by-step) |
| Clean the workspace to ground zero | [10](#10-clean-to-ground-zero) |
| Cut an instance | [11](#11-cut-an-instance) |

The reference at the end describes the workspace, what each check proves, and the git rules.

## 1. Set up a new machine

Set `N` to the current development branch, `dev/<N>`.

```sh
N=6
mkdir -p ~/protocol-governed-computing-ri2 && cd ~/protocol-governed-computing-ri2
for r in .github pgc-ri2-transformation pgc-ri2-platforms pgc-ri2-domains pgc-ri2-federations pgc-ri2-construction pgc-ri2-snapshot pgc-ri2-execution; do
  git clone -b dev/$N https://github.com/protocol-governed-computing-ri2/$r.git
done
mkdir -p snapshots evidence component_cache data
/opt/homebrew/opt/python@3.12/bin/python3.12 -m venv .venv
curl https://sh.rustup.rs -sSf | sh
mkdir -p ~/protocol-governed-computing-standards && cd ~/protocol-governed-computing-standards
git clone git@github.com:protocol-governed-computing-standards/standards.git
```

Then build the machines (section 2), and build everything (section 3). The Python tools use only the
standard library, so the environment needs no package.

## 2. Build the machines

```sh
. "$HOME/.cargo/env"
W=~/protocol-governed-computing-ri2
(cd $W/pgc-ri2-snapshot && cargo build --release && cargo test --release)
(cd $W/pgc-ri2-construction && cargo build --release && cargo test --release)
(cd $W/pgc-ri2-execution && cargo build --release && cargo test --release)
```

Construction and execution depend on the format and conditions crates in `pgc-ri2-snapshot`, so the
snapshot workspace builds first. The build tool builds each component itself (section 3).

## 3. Build a platform or a domain

`build.py` runs the whole chain from a dossier to an executable snapshot. It calls the same tools as
section 9, in a fixed order, and decides nothing of its own. A domain builds its platform first.

```sh
. "$HOME/.cargo/env"
W=~/protocol-governed-computing-ri2
T=$W/pgc-ri2-transformation/tools
PL=$W/pgc-ri2-platforms/platforms/local_unsigned
python3 -I $T/build.py platform $PL --workspace $W
for d in address_book book_library web_shop; do
  python3 -I $T/build.py domain $W/pgc-ri2-domains/$d --platform $PL --workspace $W
done
```

`collatz_conjecture`, `web_mail` and `web_wallet` build as chains of releases: sections 7a, 7b and 8.

**A signed platform.** `signed_federated`'s profile asks for a signed manifest (A-7, A-15). Its
build makes the operator key the first time, in the store's `data/keys/signed_federated.key`, and
signs every snapshot it seals. Each runtime binary and `construct --accept` then verifies the
signature against `--trust data/keys/signed_federated.pub`. A domain builds on it as on any
platform, unchanged, when the platform offers every capability the domain uses:

```sh
python3 -I $T/build.py platform $W/pgc-ri2-platforms/platforms/signed_federated --workspace $W
mkdir -p /tmp/promoted/web_wallet/registry /tmp/promoted/web_wallet/construction_proposals
rsync -a --exclude target $W/pgc-ri2-domains/web_wallet/dossier $W/pgc-ri2-domains/web_wallet/implementation \
  $W/pgc-ri2-domains/web_wallet/verification /tmp/promoted/web_wallet/
python3 -I $T/build.py domain /tmp/promoted/web_wallet --platform $W/pgc-ri2-platforms/platforms/signed_federated \
  --workspace $W --into /tmp/signed
```

| System | Stages |
|---|---|
| Platform | 1 the seeds · 2 the lanes · 3 the genesis proposal · 4 the platform components · 5 the genesis seal |
| Domain | 1 declare: the ledger under the kind contracts, or the change request applied · 2 derive: the model, the policy, the store components, the behavior and the run cases · 3 seal the policy · 4 seal the behavior · 5 realize: build and check each component · 6 bind: generate and seal the execution runtime bindings (`DERB`) · 7 run the run cases, and write the derivation record · 8 the release package, with `--package` |

The build prints each identity it seals, each check record, the run record, and whether the domain
is complete. `--into <dir>` seals into `<dir>/snapshots` and records into `<dir>/evidence` instead
of the workspace's. Components always go to `component_cache/`, named by their digests. Construction reads
each component a binding names from there when it seals, and keeps it as a component leaf.

**A refusal stops the build, and names its stage and its cause:** the designer's ledger, a
generator, the baseline, or construction or a check. For instance, `signed_federated` stops at
stage 2 and names each answer its designer has not decided.

**Every generated file comes back byte for byte.** `git status` in `pgc-ri2-platforms` and
`pgc-ri2-domains` lists only what a ledger or a tool changed.

**In development, a fix or an enhancement changes `CR_0` in place.** Change requests start once a
platform or domain is released (section 8).

## 4. Rebuild and check everything

`pgc-ri2-conformance/conform.sh` is the regression. It builds the machines, seals both platforms'
genesis, builds `web_contacts`, and runs its change request checks, planted defects, state cases,
scenario and release test. It then reports the four measures. A failed check prints its command,
what it wanted and its output, and the run exits 1. The conformance README describes each check.

```sh
cd ~/protocol-governed-computing-ri2
bash pgc-ri2-conformance/conform.sh           # build into a scratch folder; the workspace stays as it is
bash pgc-ri2-conformance/conform.sh --clean   # move snapshots/, evidence/ and data/ aside, and build them fresh
```

Every regenerated file must equal its committed bytes, including the sealed identities in
`web_contacts/verification/IDENTITIES.txt`. After a change, the first run names the files that
differ. Commit them, and the next run passes.

**Use the system in a browser.** One server serves every domain release it is given. It changes no
store, and it refuses to start on a store that activation has not brought in line with the release:

```sh
pgc-ri2-execution/target/release/serve snapshots/local_unsigned.0/web_contacts/releases/0/behavior \
  --data data --evidence evidence --fuel 1000000
```

Open http://127.0.0.1:7879/. The splash page lists each domain the server serves. Choose one, and sign
in with an email address from the cast, such as `isha.adams@omnibachi.org`, or as
`contacts administrator`. Each person sees only the operations their name may call. The
administrator also reads the contacts database. Give `serve` web_mail_client's release beside
web_contacts' to serve both.

A store must be activated before its first request. After `--clean`, the scenario has already
activated `data/web_contacts`. For a new data folder, or a new release, check readiness, then activate
at the revision it reports. Readiness only checks and reports. Activation checks the domain, the
release before and the store's revision, and commits once:

```sh
R=pgc-ri2-execution/target/release
S=snapshots/local_unsigned.0/web_contacts/releases/0/behavior
$R/ready $S --data data                       # prints the calls, and: activate with --expect web_contacts=<n>
$R/activate $S --data data                    # a new store needs no --expect; an existing one names its revision
$R/ready $S --data data --type web_contacts.contact   # READ_RECORD_TYPE: the definition and revision the store holds
$R/run $S contacts.register --caller isha.adams@omnibachi.org --data data --evidence evidence --fuel 1000000 first_name=Isha current_email=isha.adams@omnibachi.org web_wallet=false
```

## 5. Check the platform

Run this after any platform change and before any commit. Each line must print what its comment
shows.

```sh
W=~/protocol-governed-computing-ri2
B=$W/pgc-ri2-construction/target/release/construct
SPEC=~/protocol-governed-computing-standards/standards/spec
T=$W/pgc-ri2-transformation/tools
cd $W/pgc-ri2-platforms/platforms/local_unsigned
G=construction_proposals/GENESIS_LOCAL_UNSIGNED.yaml
C=verification/defects              # the platform's planted defects
python3 -I $T/lanes/check_lanes.py $G | tail -1                                                        # ... 0 refused
python3 -I $T/evidence/check_parity.py $B registry:../../registry $G $C/PARITY_CASES.json | tail -1               # 82 cases, 0 failed
python3 -I $T/tests/baseline_cases.py $B registry:../../registry $G $C/BASELINE_CASES.json --components $W/component_cache | tail -1   # 15 cases, 0 failed
python3 -I $T/tests/construction_cases.py $B $G --components $W/component_cache | tail -1                             # 12 cases, 0 failed
python3 -I $T/tests/acceptance_cases.py $B $G $C/ACCEPTANCE_CASES.json --components $W/component_cache | tail -1      # 6 cases, 0 failed
python3 -I $T/lanes/check_census.py $SPEC $G | tail -1                                                        # every requirement belongs to exactly one place
python3 -I $T/tests/cel_cases.py $W/pgc-ri2-construction/tests/cel_cases.txt | tail -1                    # 58 conditions evaluated alike, 0 failed
```

When parity prints `DIFFERENT`, the two reports wait in the system's temporary folder:

```sh
diff "$(python3 -c 'import tempfile;print(tempfile.gettempdir())')"/parity_py.txt "$(python3 -c 'import tempfile;print(tempfile.gettempdir())')"/parity_rs.txt
```

**Check the rows after changing a constitution.** A constitution's rows decide its requirements, and
each row is the rule for its requirement. This block checks each constitution's rows against the
part of the standard it restates, and writes a reading view per constitution into `views/`, which
joins each row with the standard's text. Git ignores `views/`. Then redraft and reseal the genesis
(section 9c).

```sh
SPEC=~/protocol-governed-computing-standards/standards/spec
T=~/protocol-governed-computing-ri2/pgc-ri2-transformation/tools
cd ~/protocol-governed-computing-ri2/pgc-ri2-platforms/platforms/local_unsigned
for c in ../../registry/platform-policy/PLATFORM_CONSTITUTION/*.md; do
  p=$(grep -m1 '^  restates:' $c | awk '{print $2}')
  python3 -I $T/lanes/check_rows.py $c $SPEC/${p}_*.md --view views/$(basename $c)
done
```

**Reading views.** `draw_reading_views.py` writes a view of every artifact a proposal lists, from its
machine block alone. With `--compare` it reports each `.md` whose prose names an identity or a field
that its block does not hold. It reports drift and refuses nothing. The view of a shared policy
artifact, such as a kind contract or a constitution, is the whole artifact: the author's prose, with
the header rows and standard sections the block gives (D59). `--compare` also reports each of those
parts an author wrote out, which only repeats the block.

```sh
python3 -I $T/lanes/draw_reading_views.py views/blocks construction_proposals/GENESIS_LOCAL_UNSIGNED.yaml --compare
cd ~/protocol-governed-computing-ri2/pgc-ri2-domains/web_mail
python3 -I $T/lanes/draw_reading_views.py views construction_proposals/WEB_MAIL_POLICY.yaml construction_proposals/WEB_MAIL_BEHAVIOR.yaml construction_proposals/WEB_MAIL_BINDING.yaml
```

## 6. Look inside a snapshot

**Only a reader with standing reads (SM-13, AI-18).** `local_unsigned` gives the operator alone
standing, and identifies the operator by a token that only the operator's account can read. The build
writes it once, into `data/platform/operator.token`. Every read names it and the evidence folder,
and leaves a read record there. A read without the token is refused, also on the same machine.

**Each domain on a platform that offers keyed hashing has its own secret (D47).** The build writes it
once, into `data/platform/secrets/<domain>.secret`: 64 hex characters that only its owner can read. Only the
platform's keyed-hash door uses it, through the host. No snapshot, ledger, request, record or
evidence holds it. Deleting it changes every hash the domain makes from then on.

**A computation that hashes with the secret is a side effect (D48).** Its ledger's C-2 says
`reads_only: its inputs and the domain's secret`, and M-1 binds it to the place `domain_secret`. Its
crate in `implementation/` imports `pgc.keyed_hash` and nothing else, and its `INPUT_SETS.json` states
the exact hashes under `STAND_IN_SECRET`, which Python's `hmac` gives.

**A record identified by a keyed address needs the domain's secret (D49).** Its ledger's C-1 says
`identity: the service assigns, as a keyed address`. The store assigns each identifier from its
counter and the secret, so the platform must offer the keyed-hash door. A field the store numbers
within a key says `numbered_within` (D50), and a created record's fixed values are O-1 `sets` (D51).

**A domain's execution records form a chain (D52).** Each names the one before it in `previous`, and
the platform keeps the head in `data/platform/heads/<domain>.head`. Walk it:
`python3 -I pgc-ri2-transformation/tools/evidence/check_chain.py data <domain> evidence`.

**In the web page:**

```sh
W=~/protocol-governed-computing-ri2
S=$W/snapshots/local_unsigned.0/genesis/releases/0/binding
$W/pgc-ri2-snapshot/target/release/inspect $S --evidence $W/evidence --token $W/data/platform/operator.token --serve
```

Open the address the command prints. It carries the token once, and the page keeps it in a cookie
after that. Stop the server with Ctrl-C. To browse another snapshot, give its folder,
such as `$W/snapshots/local_unsigned.0/collatz_conjecture/releases/0/binding`. Add
`--port 7879` after `--serve` when 7878 is taken. Add `?json` to any page's address to see the
answers the page used. On a domain's snapshot, the **Atoms** page shows each atom on one row, grouped
under the subdomain that owns it: its workflow, ingress, egress, steps, capabilities, bindings, event
and the record types it reads, marking each read across a subdomain. A dash is an absence the ledger
decided, and under each heading are the ledger questions that decide it (D66).

**One question at a time:**

```sh
W=~/protocol-governed-computing-ri2
I=$W/pgc-ri2-snapshot/target/release/inspect
S=$W/snapshots/local_unsigned.0/genesis/releases/0/binding
A="--evidence $W/evidence --token $W/data/platform/operator.token"   # who reads, and where each read is recorded
$I $S ${=A} --reads                                                      # the questions this snapshot declares
$I $S ${=A} platform::PBRO_ARTIFACTS_BY_KIND kind=authority              # identities of one kind
$I $S ${=A} platform::PBRO_ARTIFACT_BY_IDENTITY identity=platform::PPAU_OWNER
$I $S ${=A} platform::PBRO_GOVERNANCE_OF identity=platform::PBPL_LOCAL_UNSIGNED
$I $S ${=A} platform::PBRO_SNAPSHOT_SELF
$I $W/snapshots/local_unsigned.0/web_wallet/releases/2/binding ${=A} platform::PBRO_OPERATIONS system=web_wallet   # each atom whole, by subdomain
$I $S ${=A} platform::PBRO_DETERMINATIONS_ABOUT identity=platform::PPNP_LOCAL_UNSIGNED
$I $S ${=A} --show platform::PPAU_OWNER                                  # one leaf, indented for people
$I $S ${=A} --view platform::PPAU_OWNER                                  # its reading view (D63)
```

**The fuel profile** (D74, D88). A run earns its fuel from the data it is handed: each binding
declares a `base`, a cost `per_record` the store hands back and a cost `per_byte` of the request and
of each store reply. The profile gives one row per workflow step: the workflow, the step, the
component, its three costs, and the runs, median, 95th percentile and maximum fuel that the
execution records under the snapshot show. `peak_percent` is the most any run used of the fuel it
earned. The **Profile** page of `--serve` shows the same rows. To see one binding's costs, show its
leaf:

```sh
B=$W/snapshots/local_unsigned.0/address_book/releases/0/binding
$I $B ${=A} platform::PBRO_PROFILE system=address_book
$I $B ${=A} --show address_book::DERB_REVIEW_ACTIVITY
```

Pick the lines you need. Each answer prints in canonical JSON on one line, with exit status 0. A
refusal prints `refused:` and the reason, with exit status 1. A program calls the same command and
reads standard output.

## 7. Run a domain

Build the domain first (section 3). The runtime loads each component from the snapshot's component
leaf, and checks it against the digest its binding names (D25, RP1). It reads the snapshot's
execution plan, dispatches by integer address (D21), and checks the plan's structure before it runs
anything (D27). Every run writes an execution record, also a refusal and a run that stops with a
closure failure, such as a component that runs out of fuel.

**The run cases, one request, and the record shapes.** `run-cases` runs every run case end to end,
each on fresh state, and writes one `run_cases` record. `run` serves one request against the
workspace `data/`, and reconciles any intent without a receipt first. The last command checks that
each execution record of the run fits the shape the platform defines.

```sh
W=~/protocol-governed-computing-ri2
T=$W/pgc-ri2-transformation/tools
X=$W/pgc-ri2-execution/target/release
cd $W/pgc-ri2-domains/collatz_conjecture
B=$W/snapshots/local_unsigned.0/collatz_conjecture/releases/0/binding
OUT=$($X/run-cases $B verification/RUN_CASES_COLLATZ_CONJECTURE.json --evidence $W/evidence --fuel 100000000 | tail -2)
echo "$OUT"                                                                                 # 24 of 24 cases pass their run
R=$(echo "$OUT" | awk '/^record /{print $2}')
$X/run $B collatz.sequence --caller "collatz user" --data $W/data --evidence $W/evidence --fuel 100000000 start=27 step_budget=
(cd $W/pgc-ri2-platforms/platforms/local_unsigned && python3 -I $T/evidence/check_records.py ../../registry --executions-of $W/evidence/$R.json | tail -1)   # 0 misses
```

`run` prints `collatz.sequence: sequence_computed (accepted)`, with `largest_value: 9232`.

**From the web.** Serve the same snapshot and open http://127.0.0.1:7879/. The server listens on
this host only, as the platform's interaction binding says, and answers only its own pages: it
refuses a request whose `Host` or `Origin` names another site. The name field offers the names the
domain's actors declare. Each run writes its execution record to `evidence/` and keeps its entry in
`data/`. Stop it with Ctrl-C.

```sh
W=~/protocol-governed-computing-ri2
B=$W/snapshots/local_unsigned.0/collatz_conjecture/releases/0/binding
$W/pgc-ri2-execution/target/release/serve $B --data $W/data --evidence $W/evidence --fuel 100000000
```

### 7a. web_mail

`web_mail` reads and sends mail from one Gmail account. Its four operations reach the mailbox through
the platform's two doors to the outside: `PBCS_OBSERVE_EXTERNAL` lists and opens, and
`PBCS_MUTATE_EXTERNAL` marks and sends. The runtime opens the mailbox from its secrets file,
`data/web_mail/mailbox.secrets`, which no snapshot, ledger, request or record holds. Its run cases
reach a stand-in mail server on `127.0.0.1`, so they need no network.

**It is a chain of signed CRs** (section 9a, D57). `CR_0` lists the inbox, and `CR_1` opens, marks and
sends a message. Each sits in `dossier/change_requests/cr_<n>/`, and each later
CR holds only its change, with its diff projected as `dossier/CR_<n>_DIFF_WEB_MAIL.md`. It rehosts
the retired `webmail` (PGSpec-RI1 D-79, D-80). The retired regression built that chain; slice 2 rehosts it.
To build it into the live set, build `CR_0`'s release from a copy, as it stood, then `CR_1` on it:

```sh
W=~/protocol-governed-computing-ri2
T=$W/pgc-ri2-transformation/tools
WM=$W/pgc-ri2-domains/web_mail
PL=$W/pgc-ri2-platforms/platforms/local_unsigned
R=$(mktemp -d)
mkdir -p $R/first/web_mail/registry $R/first/web_mail/construction_proposals $R/releases
rsync -a --exclude target $WM/dossier $WM/implementation $WM/verification $R/first/web_mail/
python3 -I $T/build.py domain $R/first/web_mail --platform $PL --workspace $W --into $W --package $R/releases | tee $R/0.log
for n in 1; do
  P=$R/releases/$(awk '$1 == "release" {print $2}' $R/$((n - 1)).log)
  python3 -I $T/build.py domain $WM --platform $PL --workspace $W --into $W --package $R/releases \
    --change $WM/dossier/CR_${n}_DIFF_WEB_MAIL.md --predecessor $P | tee $R/$n.log
done
```

Each change build ends with `web_mail is complete`, after it prints `7. from scratch: the same
executable snapshot, apart from the chain`. It gives `web_mail.1`. Its four capabilities are
generated by `tools/lanes/ledger_to_components.py`; a developer wrote each `INPUT_SETS.json`.
`conform.sh --clean` moves the live set aside, so build `web_mail` again after it.

**Try it offline.** `stand-in` serves a mailbox from a JSON file and writes the secrets file that
reaches it. It refuses to overwrite an existing secrets file. Use a scratch data folder, so the
live `data/` keeps no stand-in:

```sh
W=~/protocol-governed-computing-ri2
X=$W/pgc-ri2-execution/target/release
B=$W/snapshots/local_unsigned.0/web_mail/releases/2/binding
S=$(mktemp -d)
cat > $S/mailbox.json <<'EOF'
{"inbox": [{"from": "Ann <ann@example.org>", "to": "owner@example.org", "subject": "Lunch on Friday", "date": "Mon, 2 Mar 2026 10:00:00 +0000", "text": "Shall we meet at noon?"}]}
EOF
$X/stand-in $S/mailbox.json --secrets $S/data/web_mail/mailbox.secrets &
$X/serve $B --data $S/data --evidence $S/evidence --fuel 100000000
```

Open http://127.0.0.1:7879/. Stop both with Ctrl-C and `kill %1`.

**Smoke test against Gmail.** This is manual, because it needs a real account and the network.

1. In the Google Account, turn on 2-Step Verification, and create an app password under Security,
   then App passwords. Check that IMAP is on in Gmail's settings.
2. Serve `web_mail` against the live data. A new data folder has no `data/web_mail/mailbox.secrets`:

   ```sh
   W=~/protocol-governed-computing-ri2
   B=$W/snapshots/local_unsigned.0/web_mail/releases/2/binding
   $W/pgc-ri2-execution/target/release/serve $B --data $W/data --evidence $W/evidence --fuel 100000000
   ```

3. Open http://127.0.0.1:7879/. The first-start page asks for your name, Gmail address and app
   password, and writes the secrets file, readable by you alone.
4. Check each operation as `mailbox owner`:
   - the inbox lists the newest 50 messages, with their unread, flagged and attachment marks;
   - opening a message shows its text, and the message stays unread in Gmail;
   - **Mark read** marks it read in Gmail, and a second **Mark read** says no change;
   - sending a message to yourself puts it in Gmail's Sent folder and in the inbox.
5. Check that no record holds content. Replace the words with a subject and an address you used:

   ```sh
   grep -l 'Lunch on Friday\|you@gmail.com' $W/evidence/*.json | wc -l
   ```

   It prints 0.

To set the mailbox up again, delete `data/web_mail/mailbox.secrets` and reload the page.

**The intent log holds what a send asked.** The platform writes each change's intent to
`data/platform/intents_and_receipts` before it reaches Gmail, so it can reconcile an uncertain
outcome. A send's intent holds its addresses, subject and text, as an outbox would. It sits in
`data/`, never in `evidence/`.

### 7b. web_wallet

`web_wallet` is a web wallet in two subdomains (design 2b §7). `CR_0` builds the identity
subdomain: users register, and a compliance officer accepts or rejects them. `CR_1` adds the wallet
subdomain: each accepted user gets one Ethereum account, at the address their public key gives,
worked out by a transform a developer wrote. Each CR is signed, in
`dossier/change_requests/cr_<n>/` (section 9a). Build `CR_0`'s release from a copy, then `CR_1` on
it, as for web_mail:

```sh
W=~/protocol-governed-computing-ri2
T=$W/pgc-ri2-transformation/tools
WW=$W/pgc-ri2-domains/web_wallet
PL=$W/pgc-ri2-platforms/platforms/local_unsigned
R=$(mktemp -d)
mkdir -p $R/first/web_wallet/registry $R/first/web_wallet/construction_proposals $R/releases
rsync -a --exclude target $WW/dossier $WW/implementation $WW/verification $R/first/web_wallet/
python3 -I $T/build.py domain $R/first/web_wallet --platform $PL --workspace $W --into $W --package $R/releases | tee $R/0.log
P=$R/releases/$(awk '$1 == "release" {print $2}' $R/0.log)
for n in 1 2; do
  python3 -I $T/build.py domain $WW --platform $PL --workspace $W --into $W --package $R/releases \
    --change $WW/dossier/CR_${n}_DIFF_WEB_WALLET.md --predecessor $P | tee $R/$n.log
  P=$R/releases/$(awk '$1 == "release" {print $2}' $R/$n.log | tail -1)
done
```

`CR_2` lets an accepted user's wallet open at once: the acceptance's event starts `create_wallet`
through the domain's listener (section 7c).

The build writes the domain's secret once, into `data/platform/secrets/web_wallet.secret`, and ends
with `web_wallet is complete`. Register, accept and create a wallet through the runtime or the web
page:

```sh
B=snapshots/local_unsigned.0/web_wallet/releases/2/binding
pgc-ri2-execution/target/release/run $B web_wallet.register_new_user --caller visitor \
  --data data --evidence evidence --fuel 100000000 first_name=John last_name=Smith email_address=john@example.com
pgc-ri2-execution/target/release/serve $B --data data --evidence evidence --fuel 100000000 --port 7879
python3 -I pgc-ri2-transformation/tools/evidence/check_chain.py data web_wallet evidence
```

### 7c. Events and time: web_shop

An event can start a workflow (design 3c and 3d). After each request, the platform's scheduler raises
each time event that has come due, and the domain's listener delivers every new event to the
workflows that wait on it. Each delivery writes a run record or a delivery record. `web_shop` proves
all three paths (D87). Paying and picking an order ships it, once the unit stands picked (a join,
D83). An order left unpaid for an hour cancels itself, and its unit goes back on the shelf (a
deadline, D84 and D85).

```sh
W=~/protocol-governed-computing-ri2
X=$W/pgc-ri2-execution/target/release
B=$W/snapshots/local_unsigned.0/web_shop/releases/0/binding
S=$(mktemp -d)
r() { $X/run $B "$@" --data $S/data --evidence $S/evidence --fuel 1000000000; }
r web_shop.add_item --caller shopkeeper title=Teapot price=2400
r web_shop.add_unit --caller shopkeeper item=1 barcode=T-001
r web_shop.place_order --caller customer unit=1
r web_shop.pay_order --caller customer unit=1
r web_shop.pick_order --caller warehouse unit=1                     # the listener ships the order
r web_shop.add_unit --caller shopkeeper item=1 barcode=T-002
r web_shop.place_order --caller customer unit=2
$X/deliver $B web_shop --data $S/data --evidence $S/evidence --fuel 1000000000 --now +3601   # an hour on: the order cancels
```

`deliver` delivers whatever the listener owes, and `--now` gives the scheduler a time, as an
instant or as seconds from now. A delivery whose run stops parks. `--release <event_id>` delivers a
parked event again, and `--again <event_id>` repeats a delivery, which its delivery key drops. Prices
are in pence, since the canonical form refuses text that reads as a decimal number.

**A scenario tells the domain's story.** Each domain's `verification/SCENARIO_<DOMAIN>.json` runs
every operation at least once, and may let time pass. `run-scenario` replays it into a data folder
that holds no records yet, checks each step's outcome and what its events start, and writes
`SCENARIO_REPORT.md` beside the records, one row per step with a link to its execution record:

```sh
$X/run-scenario $B $W/pgc-ri2-domains/web_shop/verification/SCENARIO_WEB_SHOP.json --data $(mktemp -d) --evidence $S/evidence --fuel 1000000000
```

### 7d. A federation: regression_suite

A federation composes domains through a sealed manifest (design 2a, D90 to D103). Its steward writes
the federation's ledger in `pgc-ri2-federations/<federation>/dossier/`, and each change `CR_<n>` of
that ledger seals manifest version `n` on version `n-1` (F5). Each member names in its own profile
the federations that may compose it (B-8, F6). Construction counts the authorities the members
answer to: one makes a composition, and two or more make a federation. Build the domains first, then
the manifest:

```sh
W=~/protocol-governed-computing-ri2
T=$W/pgc-ri2-transformation/tools
X=$W/pgc-ri2-execution/target/release
F=$W/pgc-ri2-federations/regression_suite
python3 -I $T/build.py federation $F --workspace $W --into $W
M=$W/snapshots/federations/regression_suite/releases/0/manifest
```

The manifest lists each subscription: a publisher, its published event and a subscriber. `relay`
reads the manifest only from its sealed, accepted snapshot, and copies each subscribed event into
the subscriber's trail. The subscriber's own listener then delivers it under its own constitution:

```sh
$X/relay $M --data $W/data
$X/deliver $W/snapshots/local_unsigned.0/web_mail/releases/5/binding web_mail --data $W/data --evidence $W/evidence --fuel 1000000000
```

An event never carries a field an operation erases (V4), so no trail and no other member holds an
erasable value. `web_wallet`'s `forget_user` erases a user's names and email address, and publishes
`user forgotten`, which carries only the user's identifier.

**The federation's scenario tells one story across its members.** Its people come from
`verification/CAST.json`. `run_federation_scenario.py` runs each step on the binding the manifest
names, relays after each step, and checks each delivery it expects. It writes `SCENARIO_REPORT.md`
into a data folder that holds no records yet. web_mail's steps need its stand-in mail server:

```sh
D=$W/data/federations/regression_suite
mkdir -p $D/platform/secrets && cp $W/data/platform/secrets/web_wallet.secret $D/platform/secrets/
printf '%s\n' '{"inbox": []}' > /tmp/mailbox.json
$X/stand-in /tmp/mailbox.json --secrets $D/web_mail/mailbox.secrets &
python3 -I $T/evidence/run_federation_scenario.py $M $F/verification/SCENARIO_REGRESSION_SUITE.json --store $W/snapshots --data $D --evidence $W/evidence --fuel 1000000000 --workspace $W --token $W/data/platform/operator.token
kill %1
```

## 8. Release a domain

**Package a release.** The build packages a domain with `--package`. The package holds the chain of
seals, the dossier, the run cases, the derivation record and the records. The inspector renders an
artifact's reading view on demand, so the package holds none (D63). The
inspector verifies it and traces an artifact to its ledger question, and the run cases run from it
with nothing else. `package_to_public_copy.py` writes a copy that withholds the decision logs and keeps their
digests.

```sh
W=~/protocol-governed-computing-ri2
T=$W/pgc-ri2-transformation/tools
mkdir -p /tmp/releases
python3 -I $T/build.py domain $W/pgc-ri2-domains/collatz_conjecture --platform $W/pgc-ri2-platforms/platforms/local_unsigned --workspace $W --package /tmp/releases
R=/tmp/releases/<release identity>
$W/pgc-ri2-snapshot/target/release/inspect --release $R
$W/pgc-ri2-snapshot/target/release/inspect --release $R --trace collatz_conjecture::DBCS_APPEND_THE_RUN
$W/pgc-ri2-snapshot/target/release/inspect --release $R --view collatz_conjecture::DBWF_COMPUTE_SEQUENCE
python3 -I $T/release/package_to_public_copy.py $R --out /tmp/public_releases
$W/pgc-ri2-snapshot/target/release/inspect --release /tmp/public_releases/$(basename $R)
$W/pgc-ri2-execution/target/release/run-cases $R/snapshots/local_unsigned.0/collatz_conjecture/releases/0/binding $R/verification/RUN_CASES_COLLATZ_CONJECTURE.json --evidence /tmp/release_evidence --fuel 100000000
python3 -I $T/tests/release_cases.py $W/pgc-ri2-snapshot/target/release/inspect $W/pgc-ri2-execution/target/release/run-cases $R --fuel 100000000
```

**Build a change request on a release.** A change request, `CR_<n>_DIFF_<NAME>.md`, builds on the
release before it. The designer confirms each answer of the diff, and the worker logs it with
`cr: <n>`. The build applies the diff, writes `CR_<n>_FULL_…`, seals each lane against the snapshot
before it, and packages the new release with its predecessor. web_wallet's two releases, into a
scratch store:

```sh
W=~/protocol-governed-computing-ri2
T=$W/pgc-ri2-transformation/tools
WW=$W/pgc-ri2-domains/web_wallet
PL=$W/pgc-ri2-platforms/platforms/local_unsigned
mkdir -p /tmp/releases /tmp/ww /tmp/first/web_wallet/registry /tmp/first/web_wallet/construction_proposals
rsync -a --exclude target $WW/dossier $WW/implementation $WW/verification /tmp/first/web_wallet/
python3 -I $T/build.py domain /tmp/first/web_wallet --platform $PL --workspace $W --into /tmp/ww --package /tmp/releases
R0=/tmp/releases/<the first release's identity>
python3 -I $T/build.py domain $WW --platform $PL --workspace $W --into /tmp/ww --package /tmp/releases \
  --change $WW/dossier/CR_1_DIFF_WEB_WALLET.md --predecessor $R0
$W/pgc-ri2-snapshot/target/release/inspect --release /tmp/releases/<the second release's identity>
```

The domain folder holds the latest change request. So an earlier release builds from a copy of the
domain whose registry and proposals start empty, as above. The verifier needs each earlier release
beside the one it verifies, in the same folder.

**Each system has one head.** A snapshot in a domain's chain has one successor in the store, and
construction refuses a second: it reads the roots the names index lists, each naming its baseline. So while a change request is
still being drafted, build it into a scratch store such as `/tmp/ww`. A store that already holds an
earlier draft refuses the new one as a second head. Start that store again from empty.

**A platform change re-identifies every snapshot.** A change request drafted before it then names a
baseline that no longer exists, and the build refuses it. Point it at the rebuilt predecessor
release:

```sh
python3 -I $T/ledger/check_ledger.py rebase $WW/dossier/CR_1_DIFF_WEB_WALLET.md \
  $WW/dossier/CR_0_FULL_DOMAIN_LEDGER_WEB_WALLET.md $R0
```

**A change request may remove an artifact.** When the ledger no longer implies an artifact, such as
an event no operation announces, the build lists it under `removes` in the behavior proposal, and
deletes its registry file after the seal. Construction refuses a removal that something still names.

**Publish each release's identity.** `package_to_tag.py` prints the signed tag command. The owner runs it in
the domains repository:

```sh
python3 -I $T/release/package_to_tag.py /tmp/releases/<identity> $W/pgc-ri2-domains
```

## 9. Step by step

The sections below follow the pipeline. Each tool's folder names its stage, and its file name says
what it does: `<from>_to_<to>.py` transforms, `check_<what>.py` checks, and `draw_<what>.py` draws.

| Stage | Tools, in order | Section |
| --- | --- | --- |
| `change_request/` | `number_lines`, `cr_to_package`, `package_to_ledger`, `draw_diagrams`, `check_cr` | 9a |
| `ledger/` | `check_ledger`, `diff_to_ledger`, `ledger_to_seeds`, `check_capabilities` | 9b, 9e |
| `lanes/` | `seeds_to_platform_lanes`, `check_lane_map`; `ledger_to_models`, `ledger_to_policy`, `ledger_to_behavior`, `ledger_to_components`, `ledger_to_run_cases`; `check_lanes`, `check_models`, `check_rows`, `check_census`, `draw_reading_views` | 9b, 9e |
| `proposal/` | `registry_to_proposal`, then `construct` seals it | 9c, 9d, 9f |
| `evidence/` | `registry_to_derivation`, `check_records`, `check_chain`, `check_parity` | 9e |
| `release/` | `snapshot_to_package`, `package_to_public_copy`, `package_to_tag` | 8 |

`build.py` (section 3) runs every stage after the CR, in order. Run the tools by hand to see one
step at a time, or to find why a step refuses. Each tool takes its content as arguments and holds
none. The shared code they import is in `lib/`: `ledger`, `condition_language`, `model_view` and
`baseline`.

### 9a. Change requests

A domain's CR is one document: the owner's prose, every line numbered, and the package as YAML
blocks under the lines (`pgc-ri2-transformation/design/4b_design_change_requests.md`). It sits in the domain's
`dossier/change_requests/cr_<n>/CR_<n>_REQUEST_<DOMAIN>.md`. The tools in `tools/change_request/`
number it, check it, project it into the domain's ledger and draw its diagrams. Each tool takes the
CR file, and refuses one whose name disagrees with its folder or with the domain its DN-1 declares.
`package_to_ledger.py` writes the CR's entry in the dossier's manifest, and every later tool finds
the CR's files there (D62). Check a dossier with
`python3 -I pgc-ri2-transformation/tools/lib/manifest.py check <dossier>`.
They read YAML with `lib/ledger.py`, so they read a CR exactly as RI-2 reads a ledger. Each
exits 0 on success, 1 when the CR breaks the format, and 3 on a defect of its own. `build.py`
starts from the projected ledger, so it runs none of them.

| Tool | Makes |
| --- | --- |
| `number_lines.py` | A number, `Q<n>.<m>`, on every line of a CR, which never changes |
| `cr_to_package.py` | `package.yaml` beside the CR: every element of its YAML blocks, in id order. Git ignores it |
| `draw_diagrams.py` | `diagrams/` beside the CR, committed: records, lifecycles, the workflow map, the rules and the run cases |
| `package_to_ledger.py` | The domain's full ledger and decision log in `dossier/`, and its case requests in `verification/`. The same CR always gives the same bytes |
| `check_cr.py` | The check report in `carry/`: the trace, the rules of form, the state-by-event check, every run case run, RI-2's ledger check on the projection, the committed projection and the diagrams |
| `template_to_schema.py` | `catalogs/CR_SCHEMA.md`: each kind's fields and values, the rule language and the laws, drawn from RI-2 |

After the owner changes a CR, renumber it, project it, redraw its diagrams and check it. Then build
the domain (section 3).

```sh
W=~/protocol-governed-computing-ri2
C=$W/pgc-ri2-transformation/tools/change_request
F=$W/pgc-ri2-domains/web_wallet/dossier/change_requests/cr_0/CR_0_REQUEST_WEB_WALLET.md
python3 -I $C/number_lines.py $F --check
python3 -I $C/package_to_ledger.py $F $W/pgc-ri2-transformation
python3 -I $C/draw_diagrams.py $F $W/pgc-ri2-transformation
python3 -I $C/check_cr.py $F $W $(dirname $F)/carry
```

`check_cr.py` projects again into a temporary folder, and writes only its report into `carry/`. It
reports a problem when the committed ledger, decision log, case requests or diff differ from that
projection. `conform.sh` runs these checks for every CR it builds.

**A later CR holds only its change** (D57). `CR_<n>` names a new element by a new id, and restates
a changed one whole under its id. Every tool composes `CR_0` to `CR_<n>` into the full package:
`cr_to_package.py` writes it as `package.yaml`, and `draw_diagrams.py` draws it whole.
`package_to_ledger.py` also writes `dossier/CR_<n>_DIFF_<DOMAIN>.md`, the questions whose answer
changed. It builds on the head of the `CR_<n-1>` release, which `--baseline` names the first time;
later runs keep the committed diff's baseline. It refuses unless `diff_to_ledger.py` applies the
diff to the full ledger the projection writes, byte for byte. `web_mail`'s `CR_1`:

```sh
F=$W/pgc-ri2-domains/web_mail/dossier/change_requests/cr_1/CR_1_REQUEST_WEB_MAIL.md
python3 -I $C/package_to_ledger.py $F $W/pgc-ri2-transformation --baseline <the CR_0 release's head>
python3 -I $C/check_cr.py $F $W $(dirname $F)/carry
```

The build then applies the diff on the `CR_<n-1>` release (section 8). For a signed CR it refuses a
diff that applies to anything but the projected ledger. It also builds the full ledger from scratch,
and refuses a change whose executable snapshot differs from that build beyond the chain.

After RI-2's template, kind contracts, ledger laws, condition language or design change, redraw the
schema:

```sh
python3 -I $C/template_to_schema.py $W $W/pgc-ri2-transformation/catalogs/CR_SCHEMA.md
```

### 9b. Platform ledgers and seeds

A platform designer answers one platform ledger per platform, copied from the platform template,
and a worker records each confirmed answer in the decision log beside it
(`pgc-ri2-transformation/design/4a_design_dossier_process.md`). Every platform ledger asks the same questions
with the same options. A tool generates one seed per lane from the ledger. Nobody edits a seed.

```sh
T=~/protocol-governed-computing-ri2/pgc-ri2-transformation/tools
cd ~/protocol-governed-computing-ri2/pgc-ri2-platforms/platforms/local_unsigned
P="$T/../catalogs/PLATFORM_LEDGER_TEMPLATE.md dossier/CR_0_FULL_PLATFORM_LEDGER_LOCAL_UNSIGNED.md dossier/PLATFORM_DECISIONS_LOCAL_UNSIGNED.md"
python3 -I $T/ledger/check_ledger.py check ${=P}
python3 -I $T/ledger/check_ledger.py next ${=P}
python3 -I $T/ledger/ledger_to_seeds.py ${=P} dossier/seeds
python3 -I $T/lanes/check_lane_map.py $T/../catalogs/PLATFORM_LEDGER_TEMPLATE.md $T/../catalogs/PLATFORM_LANE_MAP.md dossier/seeds/SEED_POLICY_LOCAL_UNSIGNED.yaml dossier/seeds/SEED_BEHAVIOR_LOCAL_UNSIGNED.yaml ../../registry/platform-policy/*/*.md $(find registry -name '*.md' | sort)
python3 -I $T/ledger/check_capabilities.py dossier/CR_0_FULL_PLATFORM_LEDGER_LOCAL_UNSIGNED.md $T/../catalogs/CAPABILITY_MAP.md construction_proposals/GENESIS_LOCAL_UNSIGNED.yaml
```

The first line checks the ledger. The second tells a worker where the ledger stands. The third
regenerates the seeds, and writes them for an incomplete ledger too, because a seed is a draft. The
fourth proves that every artifact the lane map can write from these seeds, with one answer changed
at a time, fits its kind contract (D58). The fifth compares the read operations and capabilities the ledger implies with those the proposal
holds. For the other platform, work in `pgc-ri2-platforms/platforms/signed_federated` and use
`SIGNED_FEDERATED`. It has no registry or proposal yet, so the last line does not apply. In bash,
write `$P` where zsh writes `${=P}`.

### 9c. Redraft and reseal the genesis

Any change to a policy artifact changes the genesis. This block redrafts the genesis proposal,
moves the old snapshots and records aside, seals the genesis, accepts it, and seals Collatz's policy
on top of it. Run section 5 before it. The draft lists every artifact in the platform's registry
and in the shared registry.

```sh
W=~/protocol-governed-computing-ri2
B=$W/pgc-ri2-construction/target/release/construct
T=$W/pgc-ri2-transformation/tools
cd $W/pgc-ri2-platforms/platforms/local_unsigned
python3 -I $T/proposal/registry_to_proposal.py registry GENESIS_LOCAL_UNSIGNED platform::PPNP_LOCAL_UNSIGNED platform_architect construction_proposals/GENESIS_LOCAL_UNSIGNED.yaml --shared ../../registry --name local_unsigned.0
OLD=$(mktemp -d -t ri2-retired) && mkdir -p $OLD/snapshots $OLD/evidence && echo "old snapshots and records: $OLD"
mv $W/snapshots/* $OLD/snapshots/ 2>/dev/null; mv $W/evidence/* $OLD/evidence/ 2>/dev/null
$B construction_proposals/GENESIS_LOCAL_UNSIGNED.yaml --seal ../../../snapshots --evidence ../../../evidence --components ../../../component_cache
G=$(shasum -a 256 $W/snapshots/local_unsigned.0/genesis/releases/0/binding/root.json | cut -c1-64)
$B --accept ../../../snapshots/local_unsigned.0/genesis/releases/0/binding
cd $W/pgc-ri2-domains/collatz_conjecture
python3 -I $T/proposal/registry_to_proposal.py registry COLLATZ_CONJECTURE_POLICY platform::PPNP_LOCAL_UNSIGNED domain_designer \
  construction_proposals/COLLATZ_CONJECTURE_POLICY.yaml --name collatz_conjecture.0@local_unsigned.0 --baseline $G registry/domain-policy/*/*.yaml
$B construction_proposals/COLLATZ_CONJECTURE_POLICY.yaml --snapshots ../../snapshots --seal ../../snapshots --evidence ../../evidence --components ../../component_cache
```

The block prints the temporary folder that holds the old snapshots and records. The system clears
it in time. Then update the genesis identity in the workspace `CLAUDE.md` and in the SOTU, and
rebase each domain's drafted change request (section 8).

### 9d. Seal a change against the genesis

A change lists only the files it changes. Replace `<NAME>` and the file list. Add `--removes` and
the identities after the files to remove artifacts.

```sh
W=~/protocol-governed-computing-ri2
B=$W/pgc-ri2-construction/target/release/construct
T=$W/pgc-ri2-transformation/tools
cd $W/pgc-ri2-platforms/platforms/local_unsigned
G=$(shasum -a 256 $W/snapshots/local_unsigned.0/genesis/releases/0/binding/root.json | cut -c1-64)
python3 -I $T/proposal/registry_to_proposal.py registry <NAME> platform::PPNP_LOCAL_UNSIGNED platform_architect construction_proposals/<NAME>.yaml \
  --name local_unsigned.0 --baseline $G registry/<lane>/<KIND>/<FILE>.md
$B construction_proposals/<NAME>.yaml --snapshots ../../../snapshots --seal ../../../snapshots --evidence ../../../evidence --components ../../../component_cache
```

### 9e. Domain ledgers and lanes

A designer answers one domain ledger per domain, copied from
`catalogs/DOMAIN_LEDGER_TEMPLATE.md`, and a worker records each confirmed answer in the decision
log beside it (`design/4a_design_dossier_process.md`). The first command checks a ledger against its template,
its log and the ledger laws, and prints its state. The second prints the digest of one answer, or
one item of a list answer, for a new log entry. The third plants one defect at a time and checks
that the checker finds each.

```sh
W=~/protocol-governed-computing-ri2
T=$W/pgc-ri2-transformation/tools
cd $W/pgc-ri2-domains/collatz_conjecture
L="$T/../catalogs/DOMAIN_LEDGER_TEMPLATE.md dossier/CR_0_FULL_DOMAIN_LEDGER_COLLATZ_CONJECTURE.md dossier/DOMAIN_DECISIONS_COLLATZ_CONJECTURE.md"
python3 -I $T/ledger/check_ledger.py check ${=L} --laws $T/../catalogs/DOMAIN_LEDGER_LAWS.md          # open: 0
python3 -I $T/ledger/check_ledger.py digest dossier/CR_0_FULL_DOMAIN_LEDGER_COLLATZ_CONJECTURE.md O-5 3   # item 3 of O-5
python3 -I $T/tests/ledger_cases.py ${=L} verification/defects/LEDGER_DEFECTS.json | tail -1      # 11 cases, 0 failed
```

A clean ledger generates the domain's policy lane under `registry/domain-policy/`: the profile, and
the constitution with one row per rule. A domain arrives policy first: its policy is a change
against the genesis, and its behavior a later change against that. The generators read the platform
only from the sealed genesis, through the inspector.

```sh
I=$W/pgc-ri2-snapshot/target/release/inspect
B=$W/pgc-ri2-construction/target/release/construct
G=$(shasum -a 256 $W/snapshots/local_unsigned.0/genesis/releases/0/binding/root.json | cut -c1-64)
python3 -I $T/lanes/ledger_to_policy.py ${=L} registry $I $W/snapshots/local_unsigned.0/genesis/releases/0/binding
python3 -I $T/tests/change_cases.py $B registry $W/snapshots $G verification/defects/POLICY_DEFECTS.json | tail -1    # 2 cases, 0 failed
```

The same ledger generates the behavior lane under `registry/domain-behavior/`. `--before-checks`
leaves out the execution runtime bindings, which arrive after the component checks (section 9f). Seal the
behavior against the domain's sealed policy, `P`. The last command plants behavior defects and
proposes each one against the sealed policy.

```sh
python3 -I $T/lanes/ledger_to_behavior.py ${=L} registry $I $W/snapshots/local_unsigned.0/genesis/releases/0/binding --before-checks
P=$(shasum -a 256 $W/snapshots/local_unsigned.0/collatz_conjecture/releases/0/policy/root.json | cut -c1-64)
python3 -I $T/proposal/registry_to_proposal.py registry COLLATZ_CONJECTURE_BEHAVIOR platform::PPNP_LOCAL_UNSIGNED domain_designer \
  construction_proposals/COLLATZ_CONJECTURE_BEHAVIOR.yaml --name collatz_conjecture.0@local_unsigned.0 --baseline $P registry/domain-behavior/*/*.yaml
$B construction_proposals/COLLATZ_CONJECTURE_BEHAVIOR.yaml --snapshots ../../snapshots --seal ../../snapshots --evidence ../../evidence --components ../../component_cache
python3 -I $T/tests/change_cases.py $B registry $W/snapshots $P verification/defects/BEHAVIOR_DEFECTS.json | tail -1  # 8 cases, 0 failed
```

Generate the run cases. The tool checks every case against the generated rules first, and the
second command plants mistranslated rules one at a time.

```sh
python3 -I $T/lanes/ledger_to_run_cases.py ${=L} registry verification/RUN_CASES_COLLATZ_CONJECTURE.json
python3 -I $T/tests/case_defects.py ${=L} registry verification/defects/CASE_DEFECTS.json | tail -1    # 6 cases, 0 failed
```

After the bindings and the run (sections 9f and 7), write the derivation record and read the three
measures. Derivation refuses an element that differs from its regeneration, one no generator
wrote, and a record whose bytes do not match its name. `R` names each component-check record
section 9f printed, as `R="$W/evidence/<record>.json …"`, and `RR` the `run_cases` record section 7
printed, as `RR=$W/evidence/<record>.json`. Derivation prints `collatz_conjecture is complete` once
every measure is full.

```sh
python3 -I $T/evidence/registry_to_derivation.py ${=L} registry $I $W/snapshots/local_unsigned.0/genesis/releases/0/binding verification/DERIVATION_COLLATZ_CONJECTURE.json --cases verification/RUN_CASES_COLLATZ_CONJECTURE.json --checks ${=R} --runs $RR
python3 -I $T/tests/derivation_cases.py ${=L} registry $I $W/snapshots/local_unsigned.0/genesis/releases/0/binding verification/defects/DERIVATION_DEFECTS.json --cases verification/RUN_CASES_COLLATZ_CONJECTURE.json --checks ${=R} --runs $RR | tail -1    # 7 cases, 0 failed
```

### 9f. Components and bindings

Each component is a Rust crate beside its owner, built as a core WebAssembly module (D22). Its
`rust-toolchain.toml` pins the compiler, so a rebuild gives the same digest. A planted defect builds
from the same crate with a feature, into its own target folder.

```sh
. "$HOME/.cargo/env"
W=~/protocol-governed-computing-ri2
D=$W/pgc-ri2-domains/collatz_conjecture
K=$D/implementation/work_out_the_sequence
# The same component digest on every machine: map the standard library's local paths back to /rustc/<commit>.
export CARGO_TARGET_WASM32_UNKNOWN_UNKNOWN_RUSTFLAGS="--remap-path-prefix=$(cd $K && rustc --print sysroot)/lib/rustlib/src/rust=/rustc/$(cd $K && rustc -vV | awk '/commit-hash/{print $2}')"
(cd $K && cargo build --target wasm32-unknown-unknown --release)
(cd $K && cargo build --target wasm32-unknown-unknown --release --features planted_loop --target-dir target/planted_loop)
A=$D/implementation/append_the_run
(cd $A && cargo build --target wasm32-unknown-unknown --release)
M=$W/pgc-ri2-platforms/platforms/local_unsigned/implementation/mutate_external
(cd $M && cargo build --target wasm32-unknown-unknown --release)
```

The component checks run each component against its declaration in the domain's sealed behavior
snapshot `S`, and against every run case that reaches it, then write a record to `evidence/` named
by its digest. A side effect reaches the world only through the platform's effect component (D23), so
its check takes that component too, and runs the input sets its owner gives, each on fresh scratch
stores. Fuel caps each run. The check runs each input set again three times, to measure what a
binding's costs must be: with each listed record handed back eight times, with each input eight
times as long, and with each text the store hands back eight times as long (D89). Each command
prints `passed, bindable`, and exits 0 only on a pass.

```sh
cd $D
S=$W/snapshots/local_unsigned.0/collatz_conjecture/releases/0/behavior
$W/pgc-ri2-execution/target/release/check-component $S collatz_conjecture::DBWF_COMPUTE_SEQUENCE collatz_conjecture::DBCT_WORK_OUT_THE_SEQUENCE $K/target/wasm32-unknown-unknown/release/collatz_work_out_the_sequence.wasm verification/RUN_CASES_COLLATZ_CONJECTURE.json --fuel 100000000 --evidence $W/evidence --planted $K/PLANTED_LOOP_DETECTED.json $K/target/planted_loop/wasm32-unknown-unknown/release/collatz_work_out_the_sequence.wasm
$W/pgc-ri2-execution/target/release/check-component $S collatz_conjecture::DBWF_COMPUTE_SEQUENCE collatz_conjecture::DBCS_APPEND_THE_RUN $A/target/wasm32-unknown-unknown/release/collatz_append_the_run.wasm verification/RUN_CASES_COLLATZ_CONJECTURE.json --fuel 100000000 --evidence $W/evidence --platform platform::PBCS_MUTATE_EXTERNAL $M/target/wasm32-unknown-unknown/release/platform_mutate_external.wasm --inputs $A/INPUT_SETS.json
```

Once both components pass, the generator writes one execution runtime binding (`DERB`) per M-1 answer, from the
passing record `R` names for that capability. Each binding names the component digest, and the record
as provenance. It declares the fuel a run earns: the dearest measured run as its `base`, and the
steepest rise the measuring runs show as `per_record` and `per_byte`. Construction admits it on its declaration alone, and never reads evidence (AI-15).
Construction copies each component from `component_cache/` into the snapshot as a component leaf, so copy the
components there first. Seal the bindings as a change against the behavior.

```sh
mkdir -p $W/component_cache
for f in $K/target/wasm32-unknown-unknown/release/collatz_work_out_the_sequence.wasm $A/target/wasm32-unknown-unknown/release/collatz_append_the_run.wasm $M/target/wasm32-unknown-unknown/release/platform_mutate_external.wasm; do cp $f $W/component_cache/$(shasum -a 256 $f | cut -c1-64).wasm; done
T=$W/pgc-ri2-transformation/tools
I=$W/pgc-ri2-snapshot/target/release/inspect
L="$T/../catalogs/DOMAIN_LEDGER_TEMPLATE.md dossier/CR_0_FULL_DOMAIN_LEDGER_COLLATZ_CONJECTURE.md dossier/DOMAIN_DECISIONS_COLLATZ_CONJECTURE.md"
G=$W/snapshots/local_unsigned.0/genesis/releases/0/binding
python3 -I $T/lanes/ledger_to_behavior.py ${=L} registry $I $G --checks ${=R}
python3 -I $T/proposal/registry_to_proposal.py registry COLLATZ_CONJECTURE_BINDING platform::PPNP_LOCAL_UNSIGNED domain_designer \
  construction_proposals/COLLATZ_CONJECTURE_BINDING.yaml --name collatz_conjecture.0@local_unsigned.0 --baseline $(shasum -a 256 $S/root.json | cut -c1-64) registry/domain-binding/DOMAIN_EXECUTION_RUNTIME_BINDING/*.yaml
$W/pgc-ri2-construction/target/release/construct construction_proposals/COLLATZ_CONJECTURE_BINDING.yaml --snapshots ../../snapshots --seal ../../snapshots --evidence ../../evidence --components ../../component_cache
```

## 10. Clean to ground zero

This block deletes everything a machine wrote, and keeps everything a person wrote. It deletes:

- every file git ignores in every repository: the Rust build folders, the Python caches, the reading
  views and the Finder files;
- the produced set at the workspace's top: `snapshots/`, `evidence/` and `data/`, with the build cache `component_cache/`;
- every generated file git tracks: each platform's seeds and proposals, and each domain's registry,
  proposals, run cases and derivation record.

It keeps the dossiers, the authored platform registry, the component source, the case requests, the
planted defects, the catalogs, the tools, the machine source and the documents. Section 3 rebuilds
the rest.

```sh
W=~/protocol-governed-computing-ri2
cd $W
for r in pgc-ri2-transformation pgc-ri2-platforms pgc-ri2-domains pgc-ri2-federations pgc-ri2-construction pgc-ri2-snapshot pgc-ri2-execution .github; do git -C $r clean -fdXq; done
find $W -name .DS_Store -not -path "$W/.venv/*" -delete
rm -rf $W/snapshots $W/evidence $W/component_cache $W/data
rm -rf pgc-ri2-platforms/platforms/local_unsigned/dossier/seeds pgc-ri2-platforms/platforms/signed_federated/dossier/seeds
rm -rf pgc-ri2-platforms/platforms/local_unsigned/construction_proposals
for d in collatz_conjecture address_book book_library web_wallet web_mail; do
  D=$(echo $d | tr a-z A-Z)
  rm -rf pgc-ri2-domains/$d/registry pgc-ri2-domains/$d/construction_proposals
  rm -f pgc-ri2-domains/$d/verification/RUN_CASES_$D.json pgc-ri2-domains/$d/verification/DERIVATION_$D.json
done
```

To bring back the committed generated files without rebuilding, run
`git -C pgc-ri2-platforms checkout -- . && git -C pgc-ri2-domains checkout -- .` from the workspace.

## 11. Cut an instance

An instance is one consistent state of every repository (`.github/INSTANCES.md`). Cutting instance
`N` gives `main` one more commit holding `dev/<N>`'s tree, tags it `instance-<N>` in every
repository, and moves development to `dev/<N+1>`. First add the instance's section to
`.github/INSTANCES.md` on `dev/<N>`, and commit it. Then set `N`, and `D` to the one-line
description that section starts with, and run the block. `git read-tree -u --reset` makes the files
and the index match `dev/<N>` exactly, including the files it deleted.

```sh
N=6
D="<the one-line description from .github/INSTANCES.md>"
cd ~/protocol-governed-computing-ri2
for r in pgc-ri2-transformation pgc-ri2-platforms pgc-ri2-domains pgc-ri2-federations pgc-ri2-construction pgc-ri2-snapshot pgc-ri2-execution .github; do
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

## Reference

### The workspace

RI-2 lives in one folder that is not itself a repository. Each repository inside it has its own
git, and nobody runs `git` at the workspace root.

| Folder | Holds |
|---|---|
| `.github/` | The architecture, this runbook, the regression, and what applies to every repository |
| `pgc-ri2-transformation/` | The Python tools, the shared catalogs, the design documents in `design/`, and the workspace in `doc/` (the SOTU, the roadmap and the proposed standard revision). The tools hold no content |
| `pgc-ri2-platforms/` | One folder per platform, such as `platforms/local_unsigned/`, in the five folders below, and the registry every platform shares |
| `pgc-ri2-domains/` | One folder per domain, such as `collatz_conjecture/`, in the five folders below |
| `pgc-ri2-federations/` | One folder per federation, such as `regression_suite/`: its ledger, decision log, generated profile and manifest, cast, scenario and planted defects. It holds no domain's artifacts and no code |
| `pgc-ri2-construction/` | The Rust construction: admits, refuses, seals and accepts |
| `pgc-ri2-snapshot/` | The snapshot format, the inspector and the condition language, as three Rust crates |
| `pgc-ri2-execution/` | The WebAssembly host, the checks, the runtime and the web edge, as Rust crates, and the mail client |
| `component_cache/` | A build cache, not part of the produced set: each built component, named `<digest>.wasm`. The component checks run it, and construction copies it into a component leaf when it seals; the runtime never reads it. Deleting it costs only a rebuild |
| `data/` | What runs keep: the platform's intent log and debug log, each domain's bound places, `federations/<federation>/`, what a federation's scenario writes across its members, and `keys/`, a signed platform's operator key |
| `snapshots/` | Sealed snapshots, each in the folder its name gives, such as `local_unsigned.0/collatz_conjecture/releases/0/binding/`, holding its root and projections, inside one folder per system that stores each version of each artifact and component once (D43, D61); `names.json`, which binds each name to its identity; and `signatures/`, a signed platform's signature over each identity |
| `evidence/` | Determination records, each named by its digest |
| `.venv/` | The one Python environment |

Every platform and every domain folder has the same five folders, grouped by who writes them:

| Folder | Holds | Who writes it |
|---|---|---|
| `dossier/` | The definition: its manifest, `MANIFEST_<SYSTEM>.yaml`, which lists every file below (D62); a platform or domain ledger, its decision log, its change requests, and a platform's seeds | The designer, through a worker. A tool writes the seeds and each full ledger after the first |
| `registry/` | The lane artifacts, one folder per lane and one per kind | The architect for a platform. The generators for a domain |
| `implementation/` | One folder per component, holding its Rust source | The generators for a store component. The capability implementer for the rest |
| `construction_proposals/` | What construction takes, one file per sealing | `registry_to_proposal.py` |
| `verification/` | The proof: a domain's case requests, run cases and derivation record, and `defects/`, the planted defects | The tools, from the dossier and registry. People write the case requests and the defects |

Construction writes `snapshots/` and `evidence/`. Nobody edits or commits them, and anyone can
rebuild them from the proposals. The standard lives outside the workspace, in its own
organization. RI-2 cites it by revision and never copies it.

### What each check proves

| Check | Proves |
|---|---|
| `check_lanes.py` | The Python reference checker admits the genesis proposal |
| `check_parity.py` | The Python checker and the Rust construction write the same report for the genesis and for every planted defect, and each defect is refused under the row it should name |
| `baseline_cases.py` | A change against a sealed snapshot is admitted or refused as the baseline rules say |
| `construction_cases.py` | What holds by construction's own code holds |
| `acceptance_cases.py` | Acceptance refuses each forged snapshot |
| `check_census.py` | Every requirement of the standard sits in exactly one constitution, or the profile leaves it out with a reason |
| `refusal_coverage.py` | Each condition has a planted defect it refuses, and a lookalike it admits |
| `ledger_cases.py` | The ledger checker finds each planted ledger defect, and admits each lookalike |
| `change_cases.py` | Construction refuses each planted defect in a domain's change against its sealed baseline, such as a step input that resolves to nothing (EX-7) |
| `check_records.py` | Every determination record it is given fits the shape `PPCN_EVIDENCE_ATTESTATION_PROVENANCE` defines |
| `check-component` | A component exports the core-module interface, imports only what it declares, replies within its fuel with the same bytes each time, and gives every run case that reaches it the outcome the case expects. Its measuring runs give the binding's costs |
| `run-cases` | Every run case ends, end to end through the runtime, in the outcome, result class, refusal, output and kept entry its case expects, and the runtime catches each planted component |
| `run-scenario` | A domain's story, told in requests, reaches each outcome it expects, starts the runs it names, and exercises every operation |
| `release_cases.py` | A release verifies, runs from an empty folder, and refuses each altered or missing member, down its chain |
| `head_cases.py` | Construction reseals the same successor, and refuses a second head |
| `measures.py` | The four measures: law coverage, defect detection, mutation detection and escapes |

### Git

- Development happens on `dev/<N>` in every repository. Nobody commits to `main` directly: `main`
  holds one commit per instance, tagged `instance-<N>` (section 11).
- A release tag, `release/<domain>/cr-<n>`, is signed by the owner (section 8).
- A commit message carries no co-author or tool line. Attribution lives once, in the README of
  `pgc-ri2-transformation`.
