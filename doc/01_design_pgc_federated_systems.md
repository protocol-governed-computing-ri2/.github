# PGC Federated Systems — Summary-Level Architecture Design

**Status:** Design proposal  
**Scope:** Large, multi-domain, distributed, asynchronous and federated business systems  
**Example proving domain:** National Health Care Operating System (NHC-OS)

## 1. Purpose

This document defines a summary-level architecture for building large federated systems using Protocol-Governed Computing (PGC).

The design separates two concerns:

- **Governance:** Which business behavior is admitted, under what authority, and as which versioned system state?
- **Execution:** Where and how is each unit of workload executed and scaled?

It supports independent domain ownership, asynchronous communication, geographic distribution, hierarchical federation and independent evolution. It is domain-neutral; NHC-OS is an example, not a special case.

## 2. Foundational separation: governance boundary and workload boundary

PGC uses two distinct architectural boundaries.

### 2.1 Snapshot: logical governance boundary

A domain Snapshot is the version-controlled, admitted unit of governance. Its manifest identifies the exact artifacts and versions that constitute the Snapshot. The Snapshot is admitted as a coherent set; its constituent artifacts are not independently versioned governance units.

The Snapshot governs:

- The workflows admitted to the domain.
- The permitted relationships among those workflows.
- Event contracts and event-driven communication relationships.
- Actor interactions and their authorization conditions.
- Declared domain behavior and permitted effects.
- The exact artifact set and versions represented by its manifest.

The Snapshot is immutable after admission. A change produces a new candidate Snapshot that must pass the applicable construction and admission process.

### 2.2 Domain Atom: physical workload boundary

A Domain Atom (DA) encapsulates an independently identifiable unit of business workload.

A DA contains one uniquely identifiable workflow (`WF_`) and its supporting components:

- `TI_` — Transport Ingress
- `EV_` — Event Contract
- `CC_` — Capability Contract
- `CT_` — Capability Transformation
- `CS_` — Capability Side Effects
- `TE_` — Transport Egress

The Actor (`AC_`) and Runtime Binding (`RB_`) are external to the DA.

The DA defines the workload boundary. Its `TI_` and `TE_` contracts define its transport boundaries. Its execution may be placed, replicated or scaled independently where the declared state and consistency rules permit.

**Core distinction:** The Snapshot defines what is governed and admitted. The DA defines an encapsulated unit of workload. Physical deployment boundaries do not redefine governance boundaries.

## 3. Domain architecture

A business domain is represented by an admitted Snapshot containing a coherent set of DAs and their governed relationships.

A domain owns and controls:

- Its Snapshot and manifest.
- Its business workflows and DA definitions.
- Its business state and state ownership rules.
- Its event contracts and published interfaces.
- Its authorization policies and admission evidence.
- Its version history and evolution lifecycle.

A domain may be deployed on one or many runtime environments. It may be distributed across regions or infrastructure providers without changing its logical identity or governance boundary.

A business module should become an independent domain when it has a sufficiently distinct business responsibility, state ownership, authorization boundary, evolution lifecycle or operational ownership. The number of domains follows business decomposition; it is not a predetermined deployment target.

## 4. Federation

Federation is the governed composition of independently governed domain Snapshots.

A federated system does not require all domains to share one Snapshot, runtime, database, release cycle or administrative owner.

Each participating domain retains its own identity and governance authority, admitted Snapshot and manifest, business state ownership, authorization rules, runtime deployment choices, and evolution lifecycle.

Federation establishes the contracts and relationships through which those domains cooperate.

### 4.1 Federation Manifest

A Federation Manifest is a composition declaration that identifies the participating domain Snapshots and the permitted relationships among them.

At minimum, it identifies:

- Each participating domain and its exact admitted Snapshot version.
- Published interfaces and event contract versions used between domains.
- Permitted event subscriptions and other cross-domain interactions.
- Applicable authorization and admission conditions.
- Compatibility constraints and required guarantees.
- The federation's identity and version.

The Federation Manifest references each domain's own manifest. It does not copy or replace the domain's internal manifest.

The Federation Manifest is not, by itself, a new business domain or a substitute for a Snapshot. It is a proposal for describing and admitting a federated composition. If federation-level workflows or business behavior are required, model and govern them explicitly rather than hiding them inside the manifest.

## 5. Communication and authority

Federated domains communicate through explicit, versioned contracts. They do not depend on direct access to another domain's internal DAs or private state.

Communication may include events emitted by a domain and consumed by another domain, explicit Actor interactions, and other declared contract-based exchanges where required.

### 5.1 Events communicate facts; they do not grant authority

An event reports that something happened. It is not, by itself, a command or authorization.

The receiving domain must establish its own authority before performing a consequential business action.

Three authorization questions remain distinct:

1. **Actor authorization:** May this Actor request the action?
2. **Interaction authorization:** May this domain receive or participate in this declared interaction?
3. **Action authorization:** May this workflow perform this particular action under the current conditions?

Admission may authorize a domain to receive a class of events. It does not grant blanket authority to perform every action that might follow.

An action must execute under an explicit authorization basis, such as standing policy or an explicit, scoped delegation. The basis and decision must be independently inspectable.

**Invariant:** No business action executes merely because an event arrived, a subscription exists, or another domain emitted the event.

## 6. Asynchronous execution and state

Federated communication is asynchronous unless a contract explicitly declares otherwise.

The architecture must not assume that a sequence of cross-domain events is equivalent to one distributed database transaction.

Each domain owns its business state. Other domains obtain information through declared interfaces, events, references or explicitly governed projections. Global addressability does not imply shared ownership or access authority.

Event and execution records should preserve the information needed to establish identity, causality, time, authorization and evidence. At minimum, distinguish:

- Business occurrence time from record time.
- Event identity from delivery-attempt identity.
- Causation and correlation.
- Producer identity and consumer execution identity.
- Initiating Actor context, when one exists.
- Authorization evidence for consequential actions.
- Processing outcome and resulting evidence.

An automated action may have no initiating human Actor. It must still have an explicit policy or delegated authority basis.

### 6.1 Required asynchronous behavior

Each relevant contract and runtime design must declare the guarantees it requires, including:

- Delivery semantics and retry behavior.
- Duplicate detection and idempotency.
- Ordering scope, if ordering is required.
- Concurrency and conflict handling.
- Timeout and failure handling.
- Replay behavior and preservation of event identity.
- Durable recording of outcomes and evidence.
- Compensation or recovery behavior for multi-step business processes.

Do not claim global ordering or exactly-once execution unless the system provides and verifies the corresponding guarantees. Prefer explicit, bounded guarantees over implicit assumptions.

## 7. Hierarchical federation and scale

Federation may be hierarchical.

A large domain may be partitioned into independently governed subdomains. Each subdomain has its own Snapshot and manifest. A parent-level federation composition identifies how those subdomains cooperate.

For example:

- The enterprise or national system federates domain Snapshots.
- A domain may federate regional, organizational or capability-based subdomain Snapshots.
- Each subdomain may distribute its DAs across multiple runtime environments.

This supports scale along several dimensions:

| Dimension | Architectural mechanism |
|---|---|
| Workload | Execute DAs independently |
| Compute | Bind execution instances to appropriate `RB_` environments |
| Throughput | Partition work and state using declared business keys |
| Geography | Deploy domain or subdomain Snapshots across regions |
| Organization | Assign independent ownership of domain Snapshots |
| Evolution | Admit compatible Snapshot versions independently |

Partitioning must preserve declared business invariants and state ownership. Replication must not create competing authorities over the same business state.

Federation is not permission to split a domain arbitrarily. A partition is appropriate when its responsibility, state ownership, authorization and interaction contracts can be made explicit.

## 8. Independent evolution and compatibility

A domain may construct, admit and release a new Snapshot without requiring every other domain to release at the same time.

The federation must nevertheless identify which versions it admits and whether their published contracts are compatible.

A domain release does not silently update the Federation Manifest. A change to a participating Snapshot or a cross-domain contract requires the applicable compatibility assessment and federation admission.

The architecture should support:

- Multiple admitted versions during controlled migration, where needed.
- Explicit compatibility declarations.
- Planned producer and consumer transitions.
- Rejection of incompatible compositions.
- Evidence of the exact versions used by a running federated composition.

No domain may silently change another domain's admitted behavior.

## 9. Core architectural invariants

A conforming PGC federated-system design should preserve these invariants:

1. **Snapshot authority:** The admitted Snapshot is the logical governance boundary for its domain.
2. **Manifest integrity:** A Snapshot manifest identifies the exact artifact set and versions admitted as a coherent unit.
3. **DA encapsulation:** Each DA is an independently identifiable workload unit with explicit transport ingress and egress.
4. **Boundary independence:** Deployment topology does not determine governance boundaries.
5. **Domain autonomy:** Each domain retains its own identity, authority, state ownership and evolution lifecycle.
6. **Contracted interaction:** Cross-domain communication occurs through explicitly admitted, versioned contracts.
7. **No ambient authority:** Events, subscriptions, causal history and global addressability do not grant business-action authority.
8. **Action authorization:** Every consequential action has an explicit, inspectable authorization basis.
9. **Asynchronous honesty:** Delivery, ordering, consistency and recovery guarantees are declared, not assumed.
10. **Controlled evolution:** Changes to domain Snapshots and federated compositions pass the applicable compatibility and admission process.
11. **Hierarchical composition:** Domains may federate into subdomains without surrendering independent governance.
12. **Evidence:** Execution, communication, authorization and evolution leave sufficient evidence for independent inspection.

## 10. NHC-OS as a proving example

If NHC-OS is decomposed into eighteen independently governed business domains, each domain can have its own Snapshot and manifest. The NHC-OS federation composition then identifies the exact domain Snapshot versions and the permitted relationships among them.

The count of eighteen is illustrative, not normative. A domain may later be subdivided—for example, by region or operational responsibility—when its business and governance boundaries support independent federation.

A newborn enrollment process illustrates why this matters. Identity, eligibility, coverage, clinical records and payment may belong to separate domains. Their workflows can execute asynchronously and independently, while governed events and contracts coordinate the overall business process.

No domain needs unrestricted access to another domain's state. No event automatically authorizes the receiving domain to act. The system can evolve each domain independently while preserving an inspectable record of the admitted federation.

## 11. Design summary

The architecture can be stated in four propositions:

- **Snapshot governs.** It defines the admitted logical behavior and relationships of a domain.
- **Domain Atom executes.** It encapsulates an independently identifiable unit of workload with explicit transport boundaries.
- **Federation composes.** It connects independently governed domain Snapshots through admitted contracts and explicit authorization conditions.
- **Evidence establishes.** It makes construction, admission, communication, execution, authorization and evolution independently inspectable.

This structure allows a large system to scale across workloads, infrastructure, geography and organizational ownership without weakening its governance model.

---

**Design note:** This is a summary-level architecture proposal. It does not prescribe a particular message broker, database, cloud platform, deployment topology, consensus protocol or regional partitioning algorithm. Those are implementation choices constrained by the declared contracts, consistency requirements, authority model and admission rules.
