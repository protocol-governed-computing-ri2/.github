# RI-2 runbook

This runbook says how to set up the RI-2 workspace, build it, and run each tool. Every command here
runs as written. Each section starts from the workspace root unless it says otherwise.

## 1. The workspace

RI-2 lives in one folder that is not itself a repository. Each repository inside it has its own git.

```
~/protocol-governed-computing-ri2/
  .github/                   this runbook, and what applies to every repository
  pgc-ri2-transformation/    the architecture, the SOTU, the dossiers, the registry, the proposals, the Python tools
  pgc-ri2-construction/      the Rust construction: admits, refuses, seals, accepts
  pgc-ri2-snapshot/          the snapshot format and the inspector, as two Rust crates
  snapshots/                 sealed snapshots, each in a folder named by its identity
  evidence/                  determination records, each named by its digest
  .venv/                     the one Python environment
```

Construction writes `snapshots/` and `evidence/`. Nobody edits or commits them, and anyone can
rebuild them from the proposals.

The standard lives outside the workspace, in its own organization. RI-2 cites it by revision and
never copies it.

## 2. Set up once

```sh
mkdir -p ~/protocol-governed-computing-ri2 && cd ~/protocol-governed-computing-ri2
for r in .github pgc-ri2-transformation pgc-ri2-construction pgc-ri2-snapshot; do
  git clone -b dev/1 https://github.com/protocol-governed-computing-ri2/$r.git
done
mkdir -p snapshots evidence
/opt/homebrew/opt/python@3.12/bin/python3.12 -m venv .venv   # Python 3.12 from Homebrew
curl https://sh.rustup.rs -sSf | sh                  # Rust from rustup, once

mkdir -p ~/protocol-governed-computing-standards && cd ~/protocol-governed-computing-standards
git clone git@github.com:protocol-governed-computing-standards/standards.git
```

The Python tools use only the standard library, so the environment needs no package.

## 3. Name the paths once per shell

Every later section uses these names.

```sh
. "$HOME/.cargo/env"
source ~/protocol-governed-computing-ri2/.venv/bin/activate
W=~/protocol-governed-computing-ri2
SPEC=~/protocol-governed-computing-standards/standards/spec
B=$W/pgc-ri2-construction/target/release/construct
I=$W/pgc-ri2-snapshot/target/release/inspect
```

## 4. Build

```sh
(cd $W/pgc-ri2-snapshot && cargo build --release && cargo test --release)
(cd $W/pgc-ri2-construction && cargo build --release)
```

Construction depends on the format crate in `pgc-ri2-snapshot` by path, so build that first.

## 5. Check everything

Run this after any change, before any commit. Every line must end as shown in its comment.

```sh
cd $W/pgc-ri2-transformation
python3 -I tools/check_lanes.py proposals/GENESIS_LOCAL_UNSIGNED_V0.yaml | tail -1   # 0 refused
python3 -I tools/parity.py $B | tail -1                  # 39 cases, 0 failed
python3 -I tools/baseline_cases.py $B | tail -1          # 12 cases, 0 failed
python3 -I tools/acceptance_cases.py $B | tail -1        # 5 cases, 0 failed
python3 -I tools/census.py $SPEC proposals/GENESIS_LOCAL_UNSIGNED_V0.yaml | tail -1   # every requirement belongs to exactly one place
```

| Check | What it proves |
|---|---|
| `check_lanes.py` | The Python reference checker admits the genesis proposal |
| `parity.py` | The Python checker and the Rust construction write the same report for the genesis and for every planted defect, and each defect is refused under the invariant it should name |
| `baseline_cases.py` | A change against a sealed snapshot is admitted or refused as the baseline rules say |
| `acceptance_cases.py` | Acceptance refuses each forged snapshot |
| `census.py` | Every requirement of the standard sits in exactly one constitution, or the profile leaves it out with a reason |

When parity reports `DIFFERENT`, the two reports sit in the system's temporary folder as
`parity_py.txt` and `parity_rs.txt`. Compare them with `diff`.

## 6. Change a policy artifact

A constitution's rows decide its requirements, and a tool generates the invariants from them.
Nobody edits a generated invariant.

1. Edit the artifact in `pgc-ri2-transformation/registry/`.
2. If you changed a constitution's `enforcement` rows, regenerate every invariant and its reading
   view:

   ```sh
   cd $W/pgc-ri2-transformation
   for c in registry/platform-policy/PLATFORM_CONSTITUTION/*.md; do
     p=$(grep -m1 '^  restates:' $c | awk '{print $2}')
     python3 -I tools/derive_assertions.py $c $SPEC/${p}_*.md registry/platform-policy/PLATFORM_INVARIANT --view views/$(basename $c)
   done
   ```

   The reading views in `views/` join each row with the standard's text. Git ignores them.
3. Redraft the genesis proposal. The drafter lists every artifact in the registry. The genesis
   leaves out the successor `PBEV_LOCAL_UNSIGNED_V1`, so delete its line:

   ```sh
   python3 -I tools/draft_proposal.py registry GENESIS_LOCAL_UNSIGNED_V0 platform::PPNP_LOCAL_UNSIGNED_V0 platform_architect proposals/GENESIS_LOCAL_UNSIGNED_V0.yaml
   sed -i '' '/PBEV_LOCAL_UNSIGNED_V1/d' proposals/GENESIS_LOCAL_UNSIGNED_V0.yaml
   ```

4. Run every check (section 5).
5. Seal the new genesis and redraft each change proposal against it (section 7).

## 7. Seal, accept, and build on a snapshot

Construction refuses to judge a proposal without an evidence folder, because every determination
leaves a record.

```sh
cd $W/pgc-ri2-transformation
$B proposals/GENESIS_LOCAL_UNSIGNED_V0.yaml --seal ../snapshots --evidence ../evidence   # prints the identity
$B --accept ../snapshots/<identity>                                                       # all six acceptance checks
```

A change lists only the files it changes, against a sealed baseline:

```sh
python3 -I tools/draft_proposal.py registry EVIDENCE_HASH_CHAIN_LOCAL_UNSIGNED_V0 platform::PPNP_LOCAL_UNSIGNED_V0 platform_architect \
  proposals/EVIDENCE_HASH_CHAIN_LOCAL_UNSIGNED_V0.yaml --baseline <genesis-identity> registry/platform-behavior/PLATFORM_EVIDENCE/PBEV_LOCAL_UNSIGNED_V1.md
$B proposals/EVIDENCE_HASH_CHAIN_LOCAL_UNSIGNED_V0.yaml --snapshots ../snapshots --seal ../snapshots --evidence ../evidence
```

A new genesis makes the old snapshots stale. Move them out of `snapshots/` and their records out
of `evidence/` before sealing again, so the folders hold only what the current proposals produce.

## 8. Read a snapshot

The inspector opens a snapshot only after acceptance checks 1 to 5 pass. It answers only the reads
the snapshot itself declares.

```sh
S=$W/snapshots/<identity>
$I $S --reads                                                           # the declared reads
$I $S platform::PBRO_ARTIFACTS_BY_KIND_V0 kind=authority                 # one answer, in canonical form
$I $S --evidence $W/evidence platform::PBRO_DETERMINATIONS_ABOUT_V0 identity=platform::PPNP_LOCAL_UNSIGNED_V0
$I $S --show platform::PPAU_OWNER_V0                                    # one leaf, indented for people
$I $S --evidence $W/evidence --serve                                    # the web page
```

Open http://127.0.0.1:7878/ for the web page. It shows the snapshot, the kinds map, each kind with
its contract, each artifact, each constitution's rows linked to their invariants, and the records
about an identity. Add `?json` to a page's address to see the answers it used. Stop the server with
Ctrl-C. `--port <n>` picks another port.

## 9. Checklists and seeds

A designer owns one checklist per platform. A tool generates one seed per lane from it, and nobody
edits a seed.

```sh
cd $W/pgc-ri2-transformation
python3 -I tools/checklist_seeds.py dossiers/local-unsigned/CHECKLIST_LOCAL_UNSIGNED_V0.md dossiers/local-unsigned/seeds
python3 -I tools/implied_set.py dossiers/local-unsigned/CHECKLIST_LOCAL_UNSIGNED_V0.md dossiers/CAPABILITY_MAP_V0.md proposals/GENESIS_LOCAL_UNSIGNED_V0.yaml
```

The first regenerates the seeds after the checklist changes. The second compares the read
operations and capabilities the checklist implies with those the proposal holds. Every checklist
offers the same items and answers, so an item added to one is added to all of them.

## 10. Git

- Development happens on `dev/1` in every repository. Nobody commits to `main` directly.
- A commit message carries no co-author or tool line. Attribution lives once, in the README of
  `pgc-ri2-transformation`.
- Never run `git` at the workspace root. It is not a repository.

When a slice closes, `main` receives one commit holding `dev/1`'s tree, tagged `slice-<n>`. Run
this in each repository, with the slice's name in the message. `git read-tree -u --reset dev/1`
makes the files and the index match `dev/1` exactly, including files `dev/1` deleted:

```sh
git checkout main && git read-tree -u --reset dev/1 && git commit -m "Slice <n>: <name>" \
  && git tag slice-<n> && git push && git push origin slice-<n> && git checkout dev/1
```

The first slice started each `main` instead with `git checkout --orphan main dev/1`.

## 11. Where to read next

- `pgc-ri2-transformation/doc/SOTU.md`: the newest entry is the current state.
- `pgc-ri2-transformation/doc/RI-2_ARCHITECTURE_DISCUSSION.md`: the architecture.
- `pgc-ri2-snapshot/SPECIFICATION.md`: the snapshot's bytes.
