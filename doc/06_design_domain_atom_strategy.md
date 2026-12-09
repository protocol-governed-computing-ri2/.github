# Domain Atoms in RI-2: Implementation Strategy

Working paper. It turns the architecture (paper 01) and the state specification (paper 03) into
slices RI-2 can build.

## 1. Decision

- **GO.** RI-2 implements atoms, subdomains and federation in three slices, then scales the runtime
  in a fourth.
- RI-2 already has the atom's shape:
  - each workflow names its members (D60);
  - no contract serves two workflows;
  - one operation takes each transition.
- Changes land in RI-2's platform policy, tools and runtime.
- The standard changes after slice 2, through RI-2's proposed revision.

## 2. The model in one table

| Level | Unit of | Owns | Paper |
|---|---|---|---|
| Atom | Behavior | One workflow and its members | 02, 04, 05 |
| Subdomain | State | Its record types | 03 |
| Domain | Governance | Its subdomains, ledger, policy, snapshot | 01 |
| Federation | Composition | A manifest over domain snapshots | 01 |

## 3. Slices

### Slice 1 — atoms and subdomains inside a domain

| Work | Detail |
|---|---|
| Subdomain kind | `DPSD`, and a `subdomain` field on object types, link types and workflows |
| Subdomain laws | M1 to M6 (paper 03) |
| Declared reads | `reads` in the intent; runtime read grant |
| Reference fields | A field may reference a State Atom of a named record type |
| One event per atom | A law enforces D-77. Redesign `address_book` and the three-event `book_library` atom |
| Owned members | A rule refuses a contract that two workflows step through |
| Atom view | The inspector shows atoms by subdomain, with cross-subdomain reads |
| Proving case | `crypto_wallet` cut into identity and wallet subdomains |

**Done when:**
- the regression passes;
- each new law has a planted defect that is refused;
- `crypto_wallet` runs every case as two subdomains.

### Slice 2 — event activation inside a domain

| Work | Detail |
|---|---|
| TI_ paths | `paths` with `command` and `event` (paper 05) |
| Standing policy | An event path names the domain rule that authorizes the action |
| Listener | A cursor per listening atom over the activity trail, run by the platform scheduler |
| Envelope | The platform declares it. Trail entries and run records carry it (paper 04) |
| Delivery records | One per attempt. Processing is idempotent by event identity |
| EV_ fields | `meaning` and `version` |
| Proving case | One atom's event starts another atom in the same domain |

**Done when** the proving case:
- runs end to end;
- survives a replay and a duplicate delivery;
- names each authority in its run records.

### Slice 3 — federation

| Work | Detail |
|---|---|
| Namespaces | `<owner>.<domain>`, with an owner registry |
| Manifest | A sealed composition over domain snapshots |
| Service contracts | An interface many domains implement |
| Projections | Record types fed by another domain's events, with a freshness bound |
| Consent | A consent domain, consent projections, the stale-consent policy |
| Placement binding | Where an atom's runs execute |
| Store layout | One folder per domain. Federations outside platforms |
| Proving case | The NHC-OS newborn enrollment trace (paper 01, section 10) |

### Slice 4 — runtime scaling

Slices 1 to 3 put the boundaries a scaled runtime needs into the contracts and laws. Slice 4 makes
the runtime use them. The architecture does not change.

**What the earlier slices give it:**

| Enabler | From | Why it scales |
|---|---|---|
| A run commits inside one subdomain (M2) | Slice 1 | No distributed transactions. Each subdomain can sit on its own store |
| Declared `reads` and `affects` | Slice 1 | The platform knows each run's read and write sets before it runs |
| No link crosses subdomains (M3) | Slice 1 | A write never fans out across subdomains |
| Events are the only path across boundaries | Slice 2 | Work across a boundary is asynchronous and replayable |
| Identity independent of storage | Slice 1 | A record can move between stores, regions or providers |
| Placement binding | Slice 3 | Each atom's runs have a declared place |
| Deterministic, fuel-bounded runs on sealed snapshots | Today | Any worker runs any atom. Snapshots cache anywhere |

**The runtime today:** one process per run, and one record file per domain, rewritten whole on each
commit. It has no concurrency control.

| Work | Detail |
|---|---|
| Subdomain stores | One store per subdomain, behind the platform's store class. A commit writes only what changed |
| Concurrent runs | Runs whose declared read and write sets do not overlap run in parallel. Overlapping runs queue |
| Conflict check | Construction reports pairs of atoms that write the same record type, so the designer sees the hot spots |
| Workers | A pool of workers runs atoms from sealed snapshots, placed by the placement binding |
| Listener at scale | Event cursors per listening atom, partitioned by subdomain |
| Measures | Throughput, commit latency and queue depth for each subdomain, in the evidence |
| Proving case | The NHC-OS newborn trace under load, with the same records and evidence as one worker gives |

**Done when** the proving case:
- runs many concurrent requests with no lost or doubled commit;
- gives the same records and run records as a serial run of the same requests;
- shows that adding workers raises throughput until one subdomain's store is the limit.

**Execution units and languages.** Today each capability is one core WebAssembly module (D22). The
runtime runs it in `wasmi`, with fuel, and the module reaches the world only through `pgc.*`. Slice 4
may add larger units and more languages on the same rules.

| Idea | What it gives | What it needs |
|---|---|---|
| One component per atom | The atom becomes one deployable unit, which the placement binding places | The WebAssembly Component Model and a runtime that runs it, such as `wasmtime`. Each capability module keeps its own digest inside the component |
| A subdomain as a deployment unit | A subdomain's atoms and store move together, so a subdomain can be sharded | The host keeps enforcing M2, M3 and M5. A component never enforces a subdomain's boundary on its own |
| Other languages | A developer writes a capability in Python, Java, Go or C, as well as Rust | A deterministic WASI subset: no clock and no randomness, or both supplied through `pgc.*`. WasmGC for Java and Kotlin. Larger modules and slower starts for interpreted languages |

**Rules for every unit, in every language:**
- The capability module stays the unit that is checked: its digest, its input sets and its planted
  defects. A larger unit is built from checked modules.
- A module imports only what the host provides. The host refuses any other import.
- A run is deterministic and fuel-bounded. The same request on the same snapshot gives the same bytes.

**A naming choice before step 10 of slice 1.** That step renames the WebAssembly unit from module to
component. The Component Model already uses "component" for a unit built from modules. If RI-2
adopts the Component Model, one word would name two things. Either RI-2 calls its unit a
*capability module*, and keeps "component" for the Component Model, or it keeps "component" and
names the larger unit differently.

## 4. What waits

| Idea | Waits for |
|---|---|
| Large-object payloads, retention classes, resolvers | A domain that needs them |
| A deferred outcome in TE_ | Asynchronous runs across domains |
| Synchronous cross-domain queries | An NHC-OS case that needs one |
| Atom reuse by reference | Federation. Until then, reuse copies the atom into a subdomain |
| The Platform Atom | Dropped. Bindings and federation cover it |

## 5. Rules that hold throughout

1. Each member has one parent.
2. A run writes only its subdomain's record types.
3. One atom owns each transition.
4. Every read is declared.
5. One event per successful run.
6. Nothing grants authority by arriving.
7. A domain is admitted whole.
