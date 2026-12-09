# EV_ — Canonical Event Component of a Domain Atom

**Status:** Summary-level design proposal  
**Scope:** Domain Atom (DA), State Atom (SA), asynchronous event-driven execution  
**Design objective:** Define one canonical event contract per DA and a globally addressable, immutable event record for every event instance.

---

## 1. Design decision

`EV_` is the **event contract** of a Domain Atom. It defines the event envelope, event semantics, payload contract, and evidence requirements.

At runtime, each emitted event is an immutable **event instance** represented as a typed, globally addressable State Atom.

Keep three records conceptually distinct:

1. **EV_ contract** — what events this DA may publish and the structure they must follow.
2. **Event instance** — the immutable record of a particular occurrence.
3. **Delivery/processing evidence** — what happened when subscribing workflows received and processed that event.

The event contract is declared once with the DA. Event instances and delivery evidence are created as execution proceeds.

## 2. Governing principles

1. **An event reports a fact.** It does not request or command another workflow to act.
2. **An event grants no authority.** Receipt, subscription, reachability, producer identity, and causal history do not authorize a business action.
3. **Causality is explicit.** Every event identifies its producing DA and execution, and records the initiating Actor and command when one exists.
4. **Authorization is independently evidenced.** A receiving DA must establish its own authority for every consequential business action, through applicable standing policy or explicitly declared delegation.
5. **Events are immutable.** Corrections and subsequent developments are new events linked to the earlier event; an emitted event is never silently rewritten.
6. **Identity is global.** Every event instance has a globally unique, stable address.
7. **Concurrency is expected.** The model supports parallel workflows, threads, processes, retries, and asynchronous delivery without relying on a single global execution order.
8. **Evidence is linked, not hidden.** The event identifies its relevant evidence records by stable address.

## 3. Canonical event instance

Every event instance uses the following logical structure. Fields marked *required* are part of the canonical envelope. Domain-specific information belongs in `payload`, not in the generic envelope.

```yaml
event:
  identity:
    event_id: "EVT:<globally-unique-id>"       # required; immutable global identity
    event_type: "BIRTH_REGISTERED"             # required; semantic event name
    contract_id: "EV:<producer-DA>:<version>"  # required; EV_ contract occurrence time
    recorded_at: "2026-12-07T14:18:22.463Z"    # required; durable record time

  producer:
    domain_atom_id: "DA:BIRTH_REGISTRATION"    # required
    execution_id: "EXE:<globally-unique-id>"   # required
    snapshot_id: "SNAP:<immutable-id>"         # required; admitted composition
    workflow_version: "1.0"                    # required

  causality:
    correlation_id: "COR:<globally-unique-id>" # required; end-to-end business flow
    causation_event_id: null                    # prior event, if event-triggered
    initiating_command_id: "CMD:<unique-id>"   # command, if command-triggered
    initiating_actor_id: "AC:<stable-id>"      # Actor, if one initiated the chain
    parent_execution_id: null                   # immediate parent execution, if any

  payload:
    schema_id: "PAYLOAD:BIRTH_REGISTERED"
    schema_version: 1
    data:
      person_id: "PERSON:12345"
      registration_id: "REG:98765"

  integrity:
    content_digest: "sha256:<digest>"
    producer_seal: "EVIDENCE:<producer-seal-id>"

  evidence_refs:
    - "EVIDENCE:<authorization-decision-id>"
    - "EVIDENCE:<execution-trace-id>"
```

This is a logical model, not a required serialization format. A conforming implementation may use another encoding if it preserves the same semantics and required information.

## 4. Field semantics

### 4.1 Identity

- `event_id` uniquely and permanently identifies this event instance across the PGC environment.
- `event_type` names the fact that occurred. Use a stable, domain-defined name.
- `contract_id` identify the exact `EV_` declaration governing the event.

An event ID must never be reused. A retry of delivery refers to the same event ID; it does not create a new event instance.

### 4.2 Time

Record at least two timestamps:

- `occurred_at`: when the business fact occurred, as determined by the producing workflow.
- `recorded_at`: when the event became durably recorded.

Use timezone-qualified timestamps in a defined standard format, such as RFC 3339. Do not assume that timestamps from different machines establish a reliable total order. Where ordering matters, declare an ordering scope and use an explicit sequence or causal relationship within that scope.

### 4.3 Producer and execution

Identify the producing DA, its particular execution, the workflow version, and the admitted Snapshot under which it ran.

This allows an inspector to establish which governed behavior produced the event. The producer identity is provenance; it is not authority for a consumer's action.

### 4.4 Causality and Actor traceability

The event records the causal chain as far as it is known:

- `initiating_actor_id`: the Actor that initiated the business chain, when there was one.
- `initiating_command_id`: the command that directly initiated the producer execution, when applicable.
- `causation_event_id`: the event that directly triggered the producer execution, when applicable.
- `correlation_id`: the stable identifier linking records belonging to the same end-to-end business process.
- `parent_execution_id`: the immediate upstream execution, when applicable.

An automated workflow may execute under standing policy without a human Actor initiating that particular action. In The authorization evidence must still identify the Actor as no ambient authorization is permitted.
Where a chain has both an original initiating Actor and several downstream executions, preserve the original Actor reference while also recording each immediate causal link. This provides both end-to-end attribution and local causality.

### 4.5 Payload

The payload (payload is proxy for TI/TE) contains the domain-specific facts reported by the event. It is governed by a separately identified schema and version. 

The generic envelope must not attempt to standardize every domain's business data. The `EV_` contract declares the payload schema, required fields, and compatibility rules.

Do not place commands, executable instructions, or implicit permissions in the payload.

### 4.6 Integrity and evidence

- `content_digest` supports integrity checking of the canonical event content.
- `producer_seal` references evidence that establishes the producer's sealed event record.
- `evidence_refs` links relevant authorization, execution, and other supporting evidence by globally stable identifiers.

Evidence references must resolve to inspectable records. The event should not duplicate the entire evidence package. Evidence records should themselves be immutable or versioned and addressable.

## 5. Authorization boundary — no ambient authority

The event envelope carries attribution and causal context. It does **not** carry transferable authority.

A receiving workflow must establish two separate conditions:

1. **Admission-time permission:** its DA is authorized within the admitted Snapshot to subscribe to and receive this event type.
2. **Execution-time authority:** the receiving DA has authority to perform the particular business action it proposes to take in the current circumstances.

The second determination must produce inspectable authorization evidence identifying at least:

- receiving DA and execution;
- evaluated business action and subject;
- authority basis (for example, standing policy or explicit delegation);
- applicable policy/delegation and version;
- admitted Snapshot or composition;
- decision and relevant causal references.

The initiating Actor is recorded for traceability. That Actor's authority does not automatically flow to downstream workflows. A producer cannot confer authority by publishing an event, and a subscription cannot confer authority to perform every action that might follow.

**Invariant:** No business action executes merely because an event arrived. Every consequential action executes under an explicit, independently verifiable authority basis.

## 6. Delivery and processing are separate records

Do not put mutable delivery state into the immutable event instance. One event may be delivered to many subscribers, retried, or processed concurrently.

Represent each delivery/processing attempt with its own record, linked to `event_id`, including as applicable:

- subscriber DA and subscription identity/version;
- delivery attempt ID and attempt number;
- delivery time and outcome;
- consumer execution ID and Snapshot ID;
- processing outcome: accepted, refused, deferred, or failed;
- resulting action authorization evidence;
- resulting event IDs, if processing emits further events;
- retry, deduplication, and error references.

This permits one immutable event to have many independent delivery and processing histories without mutating the original fact.

## 7. Asynchronous and concurrent execution rules

The canonical model must support multiple subscribers and concurrent processing.

- **At-least-once delivery:** assume an event may be delivered more than once unless a stronger delivery guarantee is explicitly established.
- **Idempotency:** consumers must detect repeated processing using stable event and operation identities. A retry must not silently create a second business effect.
- **Ordering:** do not imply a global order across all events. Declare ordering requirements only where business semantics require them, with a defined scope (for example, per subject or aggregate) and an explicit sequence/causal mechanism.
- **Parallelism:** independent events and independent subscribers may execute concurrently.
- **Failure handling:** record retries, refusals, deferrals, timeouts, and terminal failures as separate evidence. Do not erase prior attempts.
- **Replay:** replay must preserve original event identity and content. A replay is a new processing attempt, not a new occurrence.
- **Atomic publication:** the producing DA must not expose an event as successfully published unless the event record is durably committed according to the declared execution contract.

The implementation may use queues, logs, brokers, threads, processes, or other transport mechanisms. These are runtime realizations, not part of the event's business identity.

## 8. What belongs in EV_ versus elsewhere

| Concern | Belongs in |
|---|---|
| Event meaning and event type | `EV_` contract |
| Generic event envelope | `EV_` contract |
| Domain payload schema | `EV_` contract reference |
| Actual occurrence and payload | Event instance (State Atom) |
| Producer DA, execution, Snapshot | Event instance |
| Initiating Actor and causal references | Event instance |
| Event occurrence and record timestamps | Event instance |
| Event integrity and evidence references | Event instance |
| Which DAs may subscribe | Admitted composition / subscription authorization |
| Delivery attempts and processing outcomes | Delivery/processing evidence |
| Authority to perform downstream action | Receiving DA's authorization determination |
| Queue, broker, thread, process, transport | Runtime realization |

## 9. Minimal `EV_` contract shape

At summary level, each DA's single `EV_` declaration should define:

```yaml
EV_<DOMAIN_ATOM>:
  contract_id: "EV:<DA_ID>"

  event_type: "<STABLE_EVENT_NAME>"
  semantic_definition: "<FACT_THIS_EVENT_REPORTS>"

  envelope:
    required:
      - event_id
      - event_type
      - contract_id
      - contract_version
      - occurred_at
      - recorded_at
      - producer
      - causality
      - payload
      - integrity
      - evidence_refs

  producer:
    domain_atom: "<DA_ID>"

  payload:
    schema_id: "<PAYLOAD_SCHEMA_ID>"

  delivery_semantics:
    duplicate_delivery: "possible"
    ordering: "<none-or-explicit-scope-and-rule>"
    replay: "same-event-identity"

  consumer_constraints:
    subscription_required: true
    event_confers_authority: false
    consumer_action_authorization_required: true

  evidence:
    event_record: "immutable"
    delivery_processing: "separate-records"
    authorization_decision: "separately-addressable"
```

This is a summary-level contract shape. Exact field types, cardinalities, canonical serialization, digest algorithm, signature/seal format, retention, and transport guarantees belong in the detailed standard or profile.

## 10. Design invariants

A conforming EV_ design must preserve these invariants:

1. One DA has one declared `EV_` contract under the agreed baseline.
2. Every event instance conforms to an identified contract version.
3. Every event instance has a globally unique, immutable identity.
4. Every event instance records occurrence time and durable record time.
5. Every event instance identifies its producer DA, execution, and admitted Snapshot.
6. Actor and causal context are recorded whenever present and are never fabricated when absent.
7. Event content reports facts; it does not issue commands or confer authority.
8. Every consequential consumer action has its own inspectable authorization basis.
9. Delivery and processing histories do not mutate the event instance.
10. Retries and replay preserve event identity and support idempotent processing.
11. No global total ordering is assumed unless explicitly specified.
12. Evidence is addressable and independently inspectable.

---

**Design summary:** `EV_` defines the event contract. Each emitted event is an immutable State Atom carrying identity, time, producer, Actor and causal context, payload, integrity, and evidence references. Delivery is separately evidenced. Events coordinate asynchronous workflows, but never transfer authority.
