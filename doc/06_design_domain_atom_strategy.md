# Domain Atoms in RI-2: Implementation Strategy

Working paper. It turns the architecture (paper 01) and the state specification (paper 03) into
slices RI-2 can build.

## 1. Decision

- **GO.** RI-2 implements atoms, modules and federation, in three slices.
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
| Module | State | Its record types | 03 |
| Domain | Governance | Its modules, ledger, policy, snapshot | 01 |
| Federation | Composition | A manifest over domain snapshots | 01 |

## 3. Slices

### Slice 1 — atoms and modules inside a domain

| Work | Detail |
|---|---|
| Module kind | `DPMD`, and a `module` field on object types, link types and workflows |
| Module laws | M1 to M6 (paper 03) |
| Declared reads | `reads` in the intent; runtime read grant |
| Reference fields | A field may reference a State Atom of a named record type |
| One event per atom | A law enforces D-77. Redesign `address_book` and the three-event `book_library` atom |
| Owned members | A rule refuses a contract that two workflows step through |
| Atom view | The inspector shows atoms by module, with cross-module reads |
| Proving case | `crypto_wallet` cut into identity and wallet modules |

**Done when:**
- the regression passes;
- each new law has a planted defect that is refused;
- `crypto_wallet` runs every case as two modules.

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

## 4. What waits

| Idea | Waits for |
|---|---|
| Large-object payloads, retention classes, resolvers | A domain that needs them |
| A deferred outcome in TE_ | Asynchronous runs across domains |
| Synchronous cross-domain queries | An NHC-OS case that needs one |
| Atom reuse by reference | Federation. Until then, reuse copies the atom into a module |
| The Platform Atom | Dropped. Bindings and federation cover it |

## 5. Rules that hold throughout

1. Each member has one parent.
2. A run writes only its module's record types.
3. One atom owns each transition.
4. Every read is declared.
5. One event per successful run.
6. Nothing grants authority by arriving.
7. A domain is admitted whole.
