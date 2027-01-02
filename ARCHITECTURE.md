# Architecture — RI-2

This document describes what RI-2 is, how its repositories compose, and the rules every one of them
follows. Read it before any code. It assumes no prior familiarity with Protocol-Governed Computing.

Each repository has an `ARCHITECTURE.md` of its own that describes that repository alone. The
standard states the general rules. `pgc-ri2-transformation/doc/DECISIONS.md` keeps every decision of RI-2 with its reason.

---

## 1. What RI-2 is

RI-2 is a reference realization of the Open PGC Standard. It shows, end to end, how a system runs
only what people declared and accepted, and leaves a record of every decision it makes.

> First write down what must be done, in artifacts people can read. Then build the machines that
> compile and run it.

RI-2 builds the human side first. A domain's owner approves rules in plain words, and a platform's designer answers a
ledger. Tools turn both into artifacts a person accepts. Only then do the machines admit those artifacts, seal them into a
snapshot, and run the snapshot.

**What RI-2 is not.** It is not the standard. The standard lives in its own organization,
`protocol-governed-computing-standards`, and RI-2 cites it by revision and never copies it. RI-2 is
also not a product. It is the smallest complete system that proves each requirement it claims.

## 2. How the repositories compose

```
   HUMAN SIDE                                              MACHINE SIDE
   people decide                                           machines build and run

   pgc-ri2-platforms ──┐                          ┌──▶ pgc-ri2-construction
   pgc-ri2-conformance ┤  dossier                 │      admit · refuse · seal · accept
                       │                          │
                       │    │ rules, or answers   │              │
                       │    ▼                     │              ▼
                       │  registry                │      snapshots/<identity>  ◀── pgc-ri2-snapshot
                       │    │ lane artifacts      │              │                  format · inspector
                       │    ▼                     │              │                  conditions
                       │  construction_proposals ─┘              ▼
                       │                                  pgc-ri2-execution
                       │                                    host · checks · runtime · web edge
   pgc-ri2-transformation                                         │
     tools · catalogs ──── run over every system folder           ▼
                                                              evidence/
```

Notice the one bridge. **The human side hands the machine side nothing but authored artifacts**, listed
by a proposal with the digest of each file. Construction reads only what a proposal lists, and the
runtime reads only what construction sealed.

## 3. The central idea: three sets, kept apart

Every file in RI-2 belongs to exactly one of three sets.

| Set | Holds | Who writes it |
|---|---|---|
| **Authored set** | The lane artifacts: what each platform and domain must do, and the policy that judges it | People, who accept each artifact at a declared gate. A tool may draft one |
| **Implementation** | The code behind each declared capability, built as a component | People, following the declarations |
| **Produced set** | The snapshots, their projections, and the evidence of every decision | Machines. Nobody edits it |

An authored artifact holds no code, and code holds no rules. An artifact names its implementation
by the digest of the component's bytes. To change what the system does, a person changes the authored
set and the machines build again. The same authored set always gives the same snapshot identity.

**A requester never supplies a rule.** Policy supplies every rule and every parameter of a rule, and so does governed state that
an authorized transition wrote.

## 4. Seven lanes, one engine

| Lane | Code | Owner | States |
|---|---|---|---|
| Platform policy | `PP` | The platform authority | What every platform under it must satisfy: profiles, constitutions, kind definitions |
| Platform behavior | `PB` | The platform designer | How the platform runs: placement, storage, delivery, evidence, read operations, the eight state operations and the doors |
| Platform binding | `PE` | The platform architect | Which protocols reach the platform, how it knows a reader, and which component realizes each door |
| Domain policy | `DP` | The business authority | The rules that limit a domain, and its profile |
| Domain behavior | `DB` | The forward-deployed business architect | What a business system does: actors, workflows with everything they own, transforms, side effects and service contracts |
| Domain binding | `DE` | The business authority, through the change request and its bindings | How the platform knows each actor, who may start each workflow, and which component realizes each transform and side effect |
| Federation policy | `FP` | The system architect | Which member releases compose, what each may ask of another, and the duties they owe together |

**Behavior claims policy, and policy judges behavior.** Each lane seals in its own governed change.
A policy lane seals before the behavior it judges, and a binding lane after the behavior it binds.
Policy, behavior and binding express the semantic, kinetic and binding models of one system (D152). Every kind code has four letters: the lane,
then the kind, as in `DBWF`. A code names a kind, never an authority.
`pgc-ri2-transformation/doc/TERMS.md` lists every code.

**Seven rules hold across the lanes:**

1. **One lane, one family.** Each kind belongs to exactly one lane.
2. **One engine and one format.** Every lane uses the same tools, and writes YAML machine blocks. The machine side reads
   nothing else.
3. **Domain policy narrows platform policy,** and never widens it.
4. **Policy and behavior pass separate gates.** One gate for both could accept a rule and the thing it judges in one change,
   and NP-7 forbids that.
5. **Two parties accept a profile change, as a change of its own.** The platform architect proposes it. A domain architect, or
   the owner before any domain exists, accepts it too.
6. **One shared platform, autonomous domains.** The platform owns the eight state operations, and every other component stays
   with its owner. A platform change reaches a domain when the domain seals on the new platform release.
7. **Each authority names the role that accepts for it,** and construction compares that role with the one each artifact names. The
   owner appoints who holds the role, and signs which key approves a domain's rules. That key signs the rules of each change.

## 5. The order of sealing

1. **Platform policy, behavior and binding seal the genesis, in that order.** The genesis snapshot
   holds no business content.
2. **A platform change seals against the genesis**, as a successor snapshot.
3. **A domain arrives as three governed changes** against the platform's snapshot: its policy, then
   its behavior, then its binding: the identifications, the grants and the realization of each checked
   component.

Each change names its baseline by identity, so anyone can rebuild the whole chain from the proposals
and get the same identities.

**A domain ships as releases.** The build packages each release into one folder whose root lists
every member by digest: the chain of seals with every component, the change requests with their rules, the cases
and the records. The inspector verifies a package, and the run cases run from it
with nothing else. Each later change request holds only what it changes. Its release seals each
lane against the previous release's head, lists only the artifacts that changed, and may remove
one that the rules no longer give. Construction keeps one head per system, so a chain never forks.
The owner publishes each release's identity as a signed tag.

## 6. Where everything lives

| Repository | Holds |
|---|---|
| `pgc-ri2-transformation` | The tools every platform and domain uses, the shared catalogs, and the documents about building RI-2 |
| `pgc-ri2-platforms` | One folder per platform: `signed_federated`, which every domain runs on, with every snapshot signed by the operator; and `local_unsigned`, an example that nothing runs on |
| `pgc-ri2-conformance` | The regression (`conform.sh`) and every live system: the domains `web_contacts`, `web_mail_client`, `web_wallet`, `web_shop` and `web_fun`, and the federation `web`, a manifest over the domains |
| `pgc-ri2-construction` | Admission, sealing and acceptance |
| `pgc-ri2-snapshot` | The snapshot format, the inspector and the condition language |
| `pgc-ri2-execution` | The WebAssembly host, the component checks, the runtime and the web edge |
| `.github` | This document, and the record of each instance |

**Every platform and every domain folder has the same five folders,** grouped by who writes them:

| Folder | Holds | Who writes it |
|---|---|---|
| `dossier/` | A domain's change requests, or a platform's ledger, decision log and seeds | The owner or the designer, through a worker. A tool writes the seeds |
| `registry/` | The lane artifacts, one folder per lane and one per kind | The architect for a platform. The generators for a domain |
| `implementation/` | One folder per component, holding its Rust source | The generator for a domain, around each algorithm that somebody wrote beside the change request. The capability implementer for a platform |
| `construction_proposals/` | What construction takes, one file per sealing | The draft tool |
| `verification/` | The run cases, the state cases, the scenario, and the planted defects | The generator writes the run cases. People write the rest |

The workspace that holds the repositories also holds the produced set, outside every repository:

| Folder | Holds |
|---|---|
| `snapshots/` | Each sealed snapshot, in the folder its name gives. `names.json` binds each name to its identity |
| `evidence/` | Each determination record, named by its digest |
| `component_cache/` | A build cache, not part of the produced set: each built component, named `<digest>.wasm`. The component checks run it, and construction copies it into a component leaf when it seals; the runtime never reads it |
| `data/` | What runs keep: each domain's databases and views, the platform's logs and each domain's bound places |

**Repositories follow the people who do the work.** Each content repository holds the artifacts of the authorities those people
answer to. A domain that another team owns moves to a repository of its own, and so does a platform profile whose owner is a
separate party. A new repository starts when the work first needs it.

**A platform and a domain share a folder shape, and stay different things.** The platform is the parent in governance only: its
sealed snapshot is each domain's baseline.

## 7. Rules every repository follows

1. **Each artifact defines what it is.** Every tool ignores file names and folder paths, and reads
   only the identity written inside the artifact. A move changes no identity.
2. **Nothing enters by discovery.** Every tool and machine reads the files it is handed, never a
   folder it scans.
3. **Tools hold no content.** Each tool takes its registry, proposal and case files as arguments.
   Each platform and domain keeps its own cases.
4. **A content repository reads another only through a sealed snapshot.** A domain reads what the
   platform offers from its baseline, through the inspector.
5. **Every decision writes a record**, and a refusal gets as full a record as an admission. Every
   record has one shape, which the platform's policy defines. The table below says what each record is about.
6. **Generated files have one producer.** Nobody edits a seed, a generated artifact or a produced
   file. A disagreement means the copy is stale, and the tools refuse it.
7. **The machines fail hard.** No fallback, no default and no guess stands in for a missing
   declaration.

**What each record names:**

| Activity | What governs it | What it decided about | What came in |
|---|---|---|---|
| Transformation | The baseline snapshot | The dossier revision at its phase | The dossier revision |
| Construction | The claimed profile | The proposal's digest | `<proposal>@<baseline snapshot>` |
| Acceptance | The claimed profile | The snapshot | The snapshot |
| Execution | The profile the running snapshot claims | The digest of the operation, the caller and the request | `<request digest>@<snapshot>` |

A consequence and its record are one value, so no activity returns one without the other. The record tells a closure failure
apart from a rule refusal. `PPEC` marks each field as determinative or observational.

## 8. Try it

One command rebuilds everything and runs every check:

```sh
cd ~/protocol-governed-computing-ri2
bash pgc-ri2-conformance/conform.sh
```

It builds the machines, seals the platform's genesis, builds the five domains and the federation, runs
every case and planted defect, applies two test changes to a filled store, and reports what proves each
rule. It prints one line per section, and a summary that counts every check.

Then browse what it sealed, and run a domain from a browser. The runbook,
`pgc-ri2-transformation/doc/RUNBOOK.md`, gives both commands.

## 9. How to know it works

`conform.sh --clean` is the one to trust. It moves the produced set aside, regenerates every generated
file from the change requests, the ledgers, the authored platform registry and the platform's component source, and compares each
with its committed bytes. A clean result proves three things at once: the chain starts from nothing, every
generator reproduces its output, and every snapshot identity comes back unchanged.

A domain counts as complete when three things hold:

- **its rules are settled:** no question is open, and the key that the owner appointed signed them;
- **its artifacts are current:** each one matches what the rules give;
- **its cases pass:** the player and the engine agree on every one.

The regression reports four measures of prevention: each coherence law has a planted defect,
every planted defect is refused, removing any generated rule makes a run case notice, and no defect
passes unplanned.

> Construction or an earlier check rejects every design defect that a declared coherence law covers, unless the law names a
> later stage. The regression shows this for each law.

The claim leaves out a wrong design, a class of defect no law covers yet, a law that is itself wrong, and a bug inside a
component. The owner and the run cases catch a wrong design. No machine can tell that a consistent design solves the wrong
problem.

## 10. Where the architecture is explained

- The standard, `protocol-governed-computing-standards`: every general rule. Start with its `0b`.
- `pgc-ri2-transformation/doc/DECISIONS.md`: every decision and its reason.
- `pgc-ri2-platforms/PLATFORM_MAP.md`: the whole platform under seven questions about a run.
- `pgc-ri2-transformation/doc/TERMS.md`: RI-2's own names, every kind code and each retired name.
- `pgc-ri2-transformation/doc/WRITING_A_DOMAIN.md`: how an owner defines a domain.
- `pgc-ri2-transformation/doc/DOSSIER_PROCESS.md`: how a designer defines a platform or a federation.
- `pgc-ri2-snapshot/SPECIFICATION.md` §7: what a release holds and how it is verified.
- `pgc-ri2-transformation/doc/ROADMAP.md`: the open work.
- `pgc-ri2-snapshot/SPECIFICATION.md`: the snapshot's bytes.
- `pgc-ri2-transformation/doc/RUNBOOK.md`: every command.
