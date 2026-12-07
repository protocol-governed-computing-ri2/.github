# Atoms in PGC: Domain, State and Platform Atoms

This paper sets out one idea and the three views of it so far: the owner's, Claude's and ChatGPT's.
It reconciles them into one picture, names what RI-2 already has and what the idea would change, and
ends with the criteria for a GO or NO-GO decision.

## The decision in brief

**The idea:** make one unit, the atom, the boundary of design, change, admission and execution.
Domains, modules and families of domains then become compositions of atoms, not containers of them.

**The recommendation:**

- **GO** for a bounded experiment on paper, which models existing RI-2 domains as atoms and finds
  every place where an atom reaches past its declared contract.
- **NO-GO for now** on any change to RI-2, PGSpec or the standard. Adoption waits for the experiment
  to pass its criteria (§7).

**The question that decides it:** can an atom be governed on its own without owning every piece of
data it needs? All three views agree that this is the crux.

---

## 1. The idea

### 1.1 Where it comes from

The genesis workflow showed that a workflow is a natural unit of change. RI-2 already builds a
domain one workflow at a time: each change request adds one workflow (MR-21), and each type-1
workflow has one trigger, one all-or-nothing change and exactly one event (D-4, D-77). The owner
asked what happens if the workflow becomes the unit of everything else as well.

### 1.2 The owner's proposal

1. **An atom is a set of singletons** built around one workflow, which any number of actors invoke.
2. **Atoms compose** modules, domains and families of domains, up to major business software such as
   national health care (the NHC-OS project).
3. **Atoms communicate only through events.**
4. **Each atom is a closed unit of design, change and execution.** It needs only the events or
   commands that wake it, and the events it announces. Atoms generate events, and actors generate
   commands.
5. **A snapshot draws the boundaries people read,** as modules and domains. The machine deals with
   globally addressable atoms.

The owner's later view widened the idea to three kinds of atom, a security model and a view of
boundaries (§1.3 to §1.6).

### 1.3 Three kinds of atom

| Atom | Unit of change | What it is |
|---|---|---|
| **Domain Atom (DA)**, first called the Functional Atom | One workflow | The behavior: one workflow and the kinds it needs |
| **State Atom (SA)** | One name-value pair | The state: a named value that Domain Atoms read and write |
| **Platform Atom (PA)** | To be defined | Where atoms run: a placement such as one node or a federation |

**The Domain Atom's members.** The owner wrote the tuple as `<WF, IN, EV | CC, CT, CC, RB | TI, TE>`.
The repeated CC is most likely CS, the capability side effect, and RB is RI-2's execution runtime
binding, `DERB`. The reconciled tuple is:

| Group | Members |
|---|---|
| The workflow and what triggers it | `WF` workflow, `IN` intent, `EV` event |
| What it runs | `CC` capability contract, `CT` capability transform, `CS` capability side effect, `ERB` execution runtime binding |
| How data crosses its edge | `TI` transport ingress, `TE` transport egress |

Actors (`AC`) stand outside the atom: any number of them invoke it. In RI-2 each code carries its
lane in front, as in `DBWF`.

**What "singleton" means.** Each member is declared once and has one global identity. "Singleton"
never limits executions: one atom runs many times at once, each run with its own context. Two
members are not singletons. The actors are many by design. The binding depends on where the
workflow runs, so one workflow can have several bindings, one per placement. RI-2 already keeps the
binding apart from the lanes, in its own part (D41).

### 1.4 The State Atom

- **A name** is globally unique, and extends the artifact namespace.
- **A value** is a scalar, a vector (a row) or a matrix (a table), and never a tensor.
- **Access** extends the workflow authorization model to read, write and delete, as in Unix.
- **Storage** is any commercial database the side effect and the platform policy choose. Logical
  databases are compositions of State Atoms, mapped to physical storage.
- **Another Possibility**
State Atom = a globally addressable, typed name:value object representing an independently governed unit of authoritative business state. Its value may contain primitive attributes, structured records, collections, and explicit references to other State Atoms.

- *Example Relationships*

   ```yaml
   name: relationship:98765

   value:
   relationship_type: LEGAL_GUARDIAN
   subject: person:12345
   object: person:67890
   valid_from: "2026-12-01"
   valid_to: null
   status: ACTIVE
  ```

- *Example Logical State Atom representation*

   For example, define a registry for a newborn's lifecycle:

   ```yaml
   name: registry:newborn:12345

   value:
   type: APPEND_ONLY_EVENT_REGISTRY
   schema_version: 1

   events:
      - event_id: evt-000001
         event_type: BIRTH_REGISTERED
         subject: person:12345
         occurred_at: 2026-12-01T09:15:00Z
         recorded_at: 2026-12-01T09:15:03Z
         producer: FA:BIRTH_REGISTRATION
         payload:
         jurisdiction: Oregon

      - event_id: evt-000002
         event_type: IDENTITY_CONFIRMED
         subject: person:12345
         occurred_at: 2026-12-01T09:20:00Z
         recorded_at: 2026-12-01T09:20:01Z
         producer: FA:IDENTITY_RESOLUTION
         payload:
         identity_status: CONFIRMED
   ```


This is the logical representation. It does not imply that the entire sequence is physically stored as one document or one database row.

  The relationship is itself a named, addressable object. This has several advantages

   - Both people retain independent identities.
   - One person can have multiple relationships.
   - Relationships have their own lifecycle.
   - Relationships can carry evidence, dates, status and authorization.
   - Changing a relationship does not require rewriting either person's record.

### 1.5 The Platform Atom

The Platform Atom names a placement:

- one node with a CPU, as one process with threads;
- one node with a GPU, as several processes with threads;
- several federated nodes, in the cloud, across operating systems and in containers such as LXC or
  Docker.

Its unit of change is still open.

### 1.6 Security and boundaries

**Roles map to compositions of Domain Atoms.** A role receives a set of Domain Atoms and the
privileges that apply. One Domain Atom can serve several roles for reading. Write and delete rights
take a stricter profile.

**Events form the control plane, and transports the data plane.** An event wakes an atom. `TI` and
`TE` carry its data.

**Three boundaries stay apart.** The software boundary can shrink to a single Domain Atom, or it can
group many, once each transport is classed as internal to the software or crossing to the outside
world. The platform boundary is orthogonal to the software boundary. The system boundary takes in
both. How far each shrinks depends on how fine-grained the model is.

---

## 2. The three views, reconciled

| Topic | Owner | Claude | ChatGPT | Reconciled position |
|---|---|---|---|---|
| Worth pursuing? | Yes, without deep research | Yes, with little research | Yes, through a controlled experiment, not research | Pursue it through an experiment on paper |
| The unit | One workflow is one atom | Matches RI-2's type-1 workflow | The smallest independently governed unit of design, change, admission and execution | Adopt ChatGPT's wording. The workflow is the atom's core |
| Communication | Events only | Workflows already connect only through events (D-5) | Events only, with queries and state treated with care | Events carry control. Reads need a declared path (§3.1) |
| State | Not addressed at first. The State Atom answers it later | The crux: records shared across workflows are a second channel | Owning, changing and reading state are three questions. Model C: one writer, declared readers | Model C, with State Atoms owned by one Domain Atom (§3.1) |
| Commands and events | Actors send commands, atoms announce events | Not addressed | An event is a fact and grants no authority. It must not be a disguised command | Adopt ChatGPT's contract (§3.3) |
| Singleton | Every member a singleton | Not addressed | One declaration and one identity, never one execution | Adopt ChatGPT's meaning. The binding and the actors are not singletons (§1.3) |
| Policy | Not addressed | Policy is set per domain, so a reused atom needs a rule | Bind policy when the atom joins a domain, explicitly and sealed | Bind policy at composition (§3.2) |
| Consistency | Not addressed | Changes across atoms become consistent only eventually, which needs compensation | Atomic within an atom; coordination across atoms declared, with compensation as its own governed action | Adopt ChatGPT's split (§3.4) |
| The snapshot | Boundaries for people. The machine sees atoms | "Only a human-facing view" | The snapshot seals the admitted composition and its authority | ChatGPT is right. Global addressing never grants global authority (§3.5) |
| Reuse | Families of domains composed from atoms | Atoms reused across domains | Reuse needs policy bound per composition | Reuse is the main payoff, and policy binding is its price |
| Test case | NHC-OS | `web_mail`'s `CR_1` to `CR_3` | `web_mail` first, then the NHC-OS newborn slice | `web_mail` and `address_book`, then NHC-OS (§7) |

Two corrections came out of the exchange. Claude called the snapshot "only a human-facing view".
ChatGPT corrected this: a snapshot is sealed executable state that carries authority, and the
reconciled view keeps that. The owner's later view added what the first two missed: state becomes an
atom in its own right, and placement becomes one too.

---

## 3. The questions to settle

### 3.1 Who owns state

**Three questions, which need not share an answer:** who owns the authoritative state, who may change
it, and who may read it.

| Model | Rule | Strength | Cost |
|---|---|---|---|
| A. Shared domain state | Every atom reaches common records, subject to permissions | Simple. It is RI-2 today (D-5) | Hidden coupling through shared data. Atoms are closed over behavior only |
| B. Exclusive ownership | Each atom owns its records. Others learn of changes through events | The strongest isolation | Reads become projections fed by events |
| C. One writer, declared readers | Each atom alone writes its state. Others read it through declared contracts | Ownership without full event sourcing | Each read is a declared dependency, which the composition must check |

**Model C is the hypothesis to test, and the State Atom fits it.** A State Atom has exactly one
owning Domain Atom, the only one that writes or deletes it. Any other Domain Atom reads it only
through a declared read. Construction can then check that every read and every write is declared, as
it checks references today.

**The State Atom must not weaken today's data model.** RI-2 records carry more than name-value pairs:

- a lifecycle, whose transitions the coherence law S4 keeps consistent;
- links between records, with their cardinality, which S1 and S3 check;
- uniqueness within a scope;
- an all-or-nothing change across several values in one run.

A State Atom therefore needs a declared type, and the record shapes, lifecycles and links must stay
declarable over sets of State Atoms. One Domain Atom's run must still change all of its State Atoms
together, or none of them. If name-value pairs cannot carry these guarantees, the State Atom loses
what RI-2's laws prove today.

**Where RI-2 already reaches past events.** The modeling rules list five ways one workflow needs
another (MR-1 to MR-5). Two of them are exactly the second channel: a record that another workflow
creates (MR-2), and a state that another workflow sets (MR-3). Under Model C each such need becomes
a declared read or an owned write. The experiment counts them.

### 3.2 Who supplies the policy

**Bind policy when an atom joins a domain.** The atom declares the policy inputs it needs. The
domain's composition supplies them, and the snapshot seals the binding. The atom never finds its
policy in ambient runtime context. This keeps RI-2's split: platform policy governs capabilities and
constraints, domain policy governs domain decisions, and the atom's contract names what it needs.
The other option, one variant of the atom per policy context, gives up the reuse that makes atoms
worth having.

### 3.3 Commands and events

| Property | Command | Event |
|---|---|---|
| Meaning | Requests an action | Reports what happened |
| Origin | An actor, or an authorized external initiator | A Domain Atom |
| Direction | Toward one atom | From one atom to whoever listens |
| Result | Accepted, refused or deferred | A published fact |
| Authority | Needs authorization | Grants none |

**An event never acts as a command.** `NewbornRegistered` means a registration happened. The coverage
atom still judges its own conditions before it changes anything. Each atom declares both of its
wake-up paths: commands from actors, and events from other atoms.           

### 3.4 Consistency across atoms

**An atom's run is all or nothing. A composition of atoms is only eventually consistent.** When step
four of five succeeds and step five fails, the composition needs a declared answer. The coordination
model must cover delivery, duplicates, ordering, retries, timeouts, deferred outcomes and processes
left incomplete. A compensation is its own declared action, with its own authority and evidence. It
never erases an earlier event. RI-2's proposed answer to how an event starts a follow-on workflow
already leans this way: a cursor for each listener over the activity trail.

**Determinism needs care.** Today one run gives one determination record, which replays exactly. A
composition spreads one business outcome over several records. The composite outcome must stay
reproducible from those records and the events between them.

### 3.5 What the snapshot seals

**The snapshot seals the admitted composition:** the atoms, their contracts and bindings, the policy
bound to them and the coordination rules. People read its modules and domains. The machine addresses
atoms globally, and runs them only within the authority and composition the snapshot established.
**Global addressing never becomes global authority.**

**Sealing atoms alone is an open design point.** If each atom is sealed alone, a composition is a
seal over sealed atoms. RI-2 already stores each artifact once across a chain of releases (D43), so
sealing smaller units fits its store. The open point is admission: construction judges a candidate
against a closure, and the closure of a reused atom changes with each domain it joins.

### 3.6 Security

**A role receives a composition of Domain Atoms**, with read rights broader than write and delete
rights. This maps onto RI-2 today: actors (`DBAC`) invoke operations, each operation carries an
authorization rule, and a record can have an owner. The State Atom adds read, write and delete rights
for each name. One check must hold across both: a role's rights over a State Atom never exceed the
rights of the Domain Atoms it can invoke.

---

## 4. What RI-2 already has

| The idea needs | RI-2 has |
|---|---|
| One trigger, one change, one event | The type-1 workflow (D-4, D-77) |
| Composition through events | Workflows connect only through events (D-5) |
| One unit of change | Each change request adds one workflow (MR-21) |
| Global identities | Absolute identities, such as `web_mail::DBWF_LIST_INBOX` |
| A durable record of what happened | The activity trail every domain keeps from genesis (D-19) |
| Bindings apart from behavior | The binding part, outside the lanes (D41) |
| Each artifact stored once across releases | The release folders of a chain (D43) |
| Placement as a declared fact | The platform's placement, environment profile and budget artifacts |
| Typed stores | The platform's store classes: mutable record, append-only log, registry |
| Authorization per operation | Actors and their authorization rules |

## 5. What the idea would change

| Area | Today | With atoms |
|---|---|---|
| Records | Shared across a domain's workflows (D-5) | Owned by one Domain Atom, read through declared contracts |
| Policy | One domain profile judges every workflow in the domain | Bound to each atom when it joins a domain |
| Sealing | One release seals a domain's change | Atoms sealed alone, and compositions sealed over them |
| Identity | `<domain>::<KIND>_<NAME>` | A namespace that outlives any one domain |
| Admission | Construction judges a proposal against one closure | Construction judges an atom against each composition it joins |
| The ledger and the CR | One ledger per domain, one CR per change | Possibly one ledger per atom, composed into a domain |
| The standard | Domain profiles (`6c`) and snapshots (`3b`) as written | Revised for atoms. This reaches beyond the `v2` RI-2 has drafted |

---

## 6. Benefits, costs and risks

**Benefits:**

- One boundary for design, change, admission and execution, so every change stays local and can be
  inspected.
- Reuse across domains and families of domains, which NHC-OS needs.
- Smaller seals, and a clear view of what each change touches.
- An access model that follows the composition: a role is a set of atoms.

**Costs:**

- A revision of the standard's metamodel, larger than `v2`.
- RI-2 rework in identity, sealing, admission, the ledger, the CR format and the regression.
- A coordination model across atoms, with compensation and deterministic replay.

**Risks:**

- State Atoms as bare name-value pairs would lose the record guarantees RI-2's laws prove today.
- Model C reads may grow until most atoms depend on most others, which is Model A by another name.
- The Platform Atom overlaps the platform profile and placement RI-2 already has. Without a unit of
  change, it is too early to design.

---

## 7. The experiment and the criteria for GO

### 7.1 Scope

1. **`web_mail`:** list inbox, open message, mark message and send message, as four Domain Atoms.
   `web_mail` keeps no records of its own, since the mailbox lives outside and is reached through the
   platform's doors. So it tests reads, events, transports and the snapshot. It cannot test who owns
   state.
2. **`address_book`:** a subset with owned records, links between them (contacts in groups), a
   lifecycle and record ownership per user. It tests the State Atom and Model C.
3. **One reuse case:** one Domain Atom placed in both domains, such as signing in, to test policy
   bound at composition.
4. **The NHC-OS newborn slice,** only after the first three pass.

Everything stays on paper. Nothing in RI-2, PGSpec or the standard changes.

### 7.2 The questions for each atom

| Question | What the experiment must establish |
|---|---|
| Identity | Does it have one stable global identity? |
| Invocation | Can several actors invoke it, through declared commands? |
| Input | Are all of its required inputs declared? |
| State | Which State Atoms does it own, and which does it only read? |
| Reads | How does it obtain information another atom owns? |
| Output | Does it announce only events, and are its transports declared as internal or external? |
| Policy | Which policy inputs does it declare, and which composition binds them? |
| Change | Can it change without changing an unrelated atom? |
| Execution | Can several runs proceed at once, and does each stay all or nothing? |
| Composition | Can one snapshot seal the arrangement, with every law RI-2 proves today? |

### 7.3 GO criteria

The idea earns a GO for design work in RI-2 when the experiment shows all five:

1. **Every cross-workflow need is declared.** Each MR-2 and MR-3 need in both domains becomes either
   an owned write or a declared read, and none stays implicit.
2. **Few reads cross atoms.** Most atoms read few State Atoms they do not own. If most need most,
   Model C has collapsed into Model A, and atoms add little to today's workflows.
3. **No law is lost.** Lifecycles, links, uniqueness and the all-or-nothing run hold over State
   Atoms, and each coherence law still has a place to be checked.
4. **Policy binds at composition.** The reused atom runs in both domains under each domain's policy,
   with nothing found at run time.
5. **The snapshot seals it.** One sealed composition carries the authority, the bindings and the
   coordination rules, and each run still gives a determination record that replays.

**A NO-GO follows** if criterion 1, 2 or 3 fails. The idea then stays an idea (P27 in the roadmap),
and RI-2 keeps the workflow as its unit of change inside a domain.

### 7.4 What to settle before the experiment

- The Domain Atom's tuple, with `CS` in place of the second `CC`, and the binding as `ERB`.
- The names: Domain Atom, State Atom and Platform Atom.
- The State Atom's value types, and how a record's shape is declared over them.
- The Platform Atom stays out of the experiment until its unit of change is defined.

---

## 8. Open questions

1. Is a State Atom a single value, or a typed record that a name addresses?
2. Does one ledger answer for one atom, with a domain's ledger composed from them?                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                       
3. How does construction admit a reused atom whose closure differs in each composition?
4. Which transports count as internal to the software, and which cross to the outside world?
5. What is the Platform Atom's unit of change: a placement, a binding, or a platform profile?
6. Which parts of the standard change, and does that wait for `v2` or come after it?
