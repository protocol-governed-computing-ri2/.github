# PGC State Atom (SA) --- Design

**Status:** Design proposal
**Scope:** Logical representation, streaming, persistence and retrieval
of data in distributed PGC systems
**Related components:** Domain Atom (DA), TI\_, TE\_, CC\_, CS\_, CT\_,
EV\_ and RB\_

## 1. Purpose

This document defines the State Atom (SA) as the common logical unit for
representing, addressing, streaming, persisting and retrieving data
across a large distributed PGC system.

The design supports multiple physical storage technologies, including
relational databases, key-value stores, document databases, object
stores, event stores, time-series systems and analytical platforms.

The design separates:

- Logical data identity and meaning from physical storage location.

- Data transport from data persistence.

- A State Atom from the database record, file, object or message used to
  store or transfer it.

- Data access from authorization to perform a business action.

A State Atom is a logical data unit. It is not a physical database
record, a database, or a miniature per-atom store.

## 2. Relationship to TI\_ and TE\_

TI\_ and TE\_ define the transport boundaries of a Domain Atom.

- TI\_ defines the data a DA can receive, including accepted structure,
  types, constraints and ingress paths.

- TE\_ defines the data a DA can emit, including structure, types,
  constraints, outcomes and egress paths.

- A State Atom represents a typed, identifiable unit of data that may be
  transported, retained, referenced or retrieved.

The normal data path is:

Producing DA

\|

TE\_

\|

+\-\-\-- transient response or stream

\|

+\-\-\-- candidate durable data

\|

CC\_ / CS\_ govern persistence

\|

State Atom identity and metadata

\|

Storage abstraction / placement

\|

Relational, object, key-value,

document, event or other store

The reverse path is:

Authorized retrieval

\|

Resolve State Atom reference

\|

Read from appropriate physical store

\|

Validate identity, type and schema

\|

TI\_

\|

Consuming DA

### 2.1 Important qualification

Not every TE\_ output is persisted. An output may be:

1.  A transient response that is not retained.

2.  A new State Atom candidate that is retained under an explicit
    persistence contract.

3.  A reference to an existing State Atom.

4.  A stream of State Atoms or data records.

5.  A status or acknowledgement describing an operation.

Persistence is a business side effect. It must be declared and
authorized through the DA\'s governing contracts and executed through
its side-effect mechanism (CS\_) under CC\_. A TE\_ output does not, by
itself, authorize persistence.

Similarly, a TI\_ may receive inline data, a State Atom reference, or a
stream. The ingress contract must declare which forms it accepts.

## 3. Definition and design principle

A **State Atom** is a globally addressable, typed logical data unit with
defined identity, schema, content or content reference, lifecycle and
evidence.

It is the smallest logical unit that the system addresses and governs as
a data object. It may represent a business fact, entity state, document,
media object, measurement, event instance or other declared data.

Atomicity here is logical. It does not require one physical file, one
database row, one transaction or one storage device.

A State Atom may be physically represented by:

- One row or a group of rows.

- One document.

- One object or a set of object chunks.

- One key-value entry.

- One event-store record.

- A combination of records across stores.

The physical representation is an implementation mapping. It must not
redefine the State Atom\'s logical identity or business meaning.

### 3.1 Core principles

1.  **Logical identity:** A State Atom has a stable, globally unique
    identifier.

2.  **Typed meaning:** Its type and schema define the meaning and
    structure of its content.

3.  **Location independence:** Its identity does not encode or depend on
    a database, bucket, region or provider.

4.  **Explicit lifecycle:** Creation, revision, retention, archival and
    deletion rules are declared.

5.  **Governed access:** Addressability does not grant read, write or
    action authority.

6.  **Evidence:** Relevant creation, revision, access, transfer and
    lifecycle operations can be inspected.

7.  **Storage neutrality:** The same logical model can map to different
    physical storage systems.

8.  **No per-atom database:** State Atoms share managed storage services
    and indexes; each atom does not create its own database or service.

## 4. State Atom logical envelope

A State Atom has a common envelope independent of its domain-specific
payload.

The following is a conceptual field set. A concrete PGC profile may
define required fields, permitted values and encoding.

  --------------------------------------------------------------------------
  **Field**           **Purpose**
  ------------------- ------------------------------------------------------
  sa_id:               Stable, globally unique State Atom identity

  sa_type:             Declared logical data type

  schema_id:           Identifier of the payload schema

  revision:            Revision identifier or sequence within the State
                      Atom\'s lifecycle

  created_at:          Time the logical atom was created

  recorded_at:         Time the system durably recorded this representation

  producer_da_id:      DA responsible for producing the atom, when applicable

  execution_id:        Producing execution identity, when applicable

  snapshot_id:         Admitted Snapshot under which it was produced, when
                      applicable

  payload_ref:         Logical or resolvable reference to the payload, if not
                      carried inline

  content_digest:      Integrity digest of the defined content representation

  lifecycle_status:    Declared lifecycle state

  evidence_refs:       References to relevant creation, authorization and
                      processing evidence

  relationship_refs   Explicit references to related State Atoms
  --------------------------------------------------------------------------

The payload contains domain-specific data governed by sa_type and its
schema.

The envelope should remain compact. Large payloads, such as medical
images, scanned documents, genomic files or bulk datasets, should
normally be stored as objects and referenced by the State Atom envelope
rather than copied into every message.

### 4.1 Identity and revision

The sa_id identifies the logical State Atom, not its physical location.

A revision identifies a particular recorded version of that atom. A
system should not silently overwrite historical content when the
business or audit requirements require revision history.

A useful default is:

- Stable logical identity for the continuing business object.

- Explicit revision identity for each retained version.

- Immutable revision content where history and evidence matter.

- A governed current-version pointer or projection for efficient reads.

Not every data type requires immutable revisions forever. The lifecycle
and retention policy must reflect the data\'s business meaning, legal
requirements and operational purpose. Where a mutable current
representation is used, the system must still define concurrency
control, version checks and the evidence required to reconstruct
relevant prior states.

### 4.2 Relationships

State Atoms may refer to other State Atoms through typed, explicit
relationships.

Examples include:

- A newborn record references an identity record.

- A claim references an encounter and provider record.

- A clinical document references a patient and an encounter.

- An event instance references the State Atoms relevant to the reported
  fact.

A relationship is data, not authority. A reference does not imply
permission to read or modify the referenced atom.

Do not require all relationships to be physically stored as database
foreign keys. A relationship may be represented in the atom payload, a
managed relationship index, a graph store or another declared mapping.

## 5. State Atom and Event Atom

An event instance conforming to an EV\_ event contract is a State Atom.

The distinction is:

- EV\_ defines the event contract: what event instances mean and how
  they are structured.

- An event instance is a particular immutable fact that occurred.

- The event instance is represented and addressed as a State Atom.

- Delivery attempts, consumer processing and acknowledgements are
  separate execution or evidence records; they are not changes to the
  original event fact.

An event is not a command and does not grant authority. The receiving DA
must establish its own authorization before performing a consequential
action.

The State Atom model therefore covers event records as well as other
retained business data. It does not replace the EV\_ contract.

## 6. Streaming model

State Atoms may be moved individually or as streams. A stream is a
transport and processing mechanism; it is not a new form of identity for
the atoms it carries.

A stream may contain:

- Complete State Atom envelopes and payloads.

- Envelopes with references to separately stored payloads.

- Change records or revisions for identified State Atoms.

- Event instances that are themselves State Atoms.

- Batches of State Atom references.

The stream contract must declare the record format, schema versions,
ordering scope, delivery behavior, checkpoint behavior and error
handling.

### 6.1 Streaming requirements

A scalable streaming implementation should provide:

- **Bounded buffering:** Producers must not overwhelm consumers or
  exhaust memory.

- **Backpressure or flow control:** Consumers can signal capacity or
  slow processing.

- **Chunking:** Large payloads are split into bounded chunks or
  transferred through object storage.

- **Checkpointing:** Consumers can resume from a durable position.

- **Idempotency:** Reprocessing a record does not unintentionally repeat
  a business effect.

- **Deduplication:** Duplicate delivery can be detected within a
  declared scope.

- **Ordering scope:** Ordering guarantees are explicit, for example per
  State Atom, business key or partition.

- **Failure isolation:** A bad record need not stop unrelated partitions
  or streams.

- **Dead-letter or quarantine handling:** Invalid or repeatedly failing
  records are retained for controlled investigation.

- **Integrity checks:** Content digests or equivalent checks detect
  corruption or incomplete transfer.

- **Traceability:** Stream records preserve source identity, causality
  and processing evidence.

Do not assume global ordering or exactly-once delivery. Most distributed
stream systems provide bounded delivery guarantees, not universal
exactly-once business effects. Prefer at-least-once delivery combined
with idempotent processing unless a stronger end-to-end guarantee is
explicitly designed and verified.

### 6.2 Large object streaming

Large objects should normally be transferred separately from small
control envelopes.

A typical pattern is:

1.  The producer creates or obtains the object.

2.  The object is written to an approved object store using a managed
    upload protocol.

3.  The system verifies completion and content integrity.

4.  A State Atom is recorded with the object reference, schema, digest
    and relevant metadata.

5.  The producer emits a TE\_ response or event containing the State
    Atom identity and permitted reference.

6.  A consumer resolves the reference under its own access authorization
    and streams the object through its TI\_ path.

The system must not publish a usable reference before the object is
durably available and verified. Incomplete multipart uploads and
orphaned objects require cleanup and evidence.

## 7. Persistence architecture

The State Atom is storage-neutral. A storage abstraction maps logical
atoms to one or more physical storage technologies.

The mapping may use a single store or multiple stores according to data
shape, access pattern, scale, durability, locality, retention and
analytical requirements.

### 7.1 Suitable storage classes

  -----------------------------------------------------------------------
  **Storage class**      **Typical use**
  ---------------------- ------------------------------------------------
  Relational database    Strongly structured records, constraints,
                         transactional updates and relational queries

  Key-value store        High-throughput lookup by known key, counters
                         and compact state

  Document database      Variable or nested business records and
                         document-oriented access

  Object store           Large files, images, video, scans, archives and
                         bulk payloads

  Event store / append   Immutable event history and ordered change
  log                    records within a declared scope

  Time-series store      Measurements and time-indexed observations

  Search index           Text search and retrieval projections

  Analytical warehouse / Reporting, large-scale analysis and historical
  lakehouse              aggregation

  Graph store            Relationship-intensive queries and traversals
  -----------------------------------------------------------------------

These are physical implementation choices, not separate State Atom
types. One logical State Atom may have a canonical durable
representation and one or more derived projections or indexes.

### 7.2 Storage mapping and placement

A storage mapping should be selected using declared characteristics such
as:

- State Atom type and schema.

- Expected payload size and access pattern.

- Read/write rate and concurrency.

- Transactional and consistency requirements.

- Durability and availability requirements.

- Geographic and data-residency constraints.

- Retention, archival and deletion requirements.

- Security classification and encryption requirements.

- Cost and performance objectives.

A logical State Atom reference should be resolved through a managed
registry or resolver. It should not expose a permanent physical bucket
path or database address as its identity.

The resolver may return an authorized physical location, a read service,
a stream endpoint or a temporary access mechanism. Resolution and access
must be authorized independently.

### 7.3 Canonical representation and projections

For each State Atom type, the design should identify which
representation is authoritative.

Other physical representations may be:

- Read replicas.

- Search indexes.

- Analytical projections.

- Cached views.

- Materialized joins.

- Regional copies.

- Format conversions.

A projection is not automatically authoritative. It must identify its
source, version or watermark, freshness guarantees and reconstruction
method.

Avoid uncontrolled dual writes to multiple independent stores. Use a
declared write path, durable change record or outbox-style mechanism so
that derived projections can be rebuilt and reconciled.

## 8. Persistence and retrieval lifecycle

A typical persistence lifecycle is:

1.  A DA executes under an admitted Snapshot.

2.  Its workflow produces data and exposes it through TE\_.

3.  The DA\'s declared CC\_ and CS\_ rules determine whether the data
    may be persisted and which effects are permitted.

4.  The persistence service validates the State Atom type, schema,
    identity, authorization and lifecycle rules.

5.  The payload and metadata are durably recorded in the selected
    storage class.

6.  Integrity and commit evidence are recorded.

7.  The State Atom becomes resolvable according to its access policy.

8.  TE\_ returns a result, State Atom identity or permitted reference.

For retrieval:

1.  A consuming DA declares the required ingress in TI\_.

2.  The caller or workflow supplies a State Atom identity or an accepted
    query/reference.

3.  The access path checks whether the caller and workflow may read the
    requested data.

4.  The resolver locates the authoritative representation or approved
    projection.

5.  The system validates schema and revision requirements.

6.  The data is streamed or delivered to the DA through TI\_.

7.  Retrieval and processing evidence is recorded where required.

A reference may be passed through multiple domains, but each access is
independently authorized. Possession of an identifier is not proof of
permission.

## 9. Consistency, concurrency and transactions

The State Atom design must not imply one global transaction across all
storage systems or domains.

Each State Atom type and operation must declare its consistency
requirements. Examples include:

- Strong consistency for a critical current-state transition.

- Optimistic concurrency using revision or version checks.

- Eventual consistency for search and analytical projections.

- Append-only history for events and audit-relevant facts.

- Bounded staleness for regional read replicas.

For concurrent updates, the system must define conflict detection and
resolution. Options include version checks, compare-and-swap, partition
ownership, serialized processing by business key, or explicit domain
conflict workflows.

Cross-domain processes should use explicit business-process semantics
such as durable workflow state, retries, compensating actions and
unresolved-state handling. They should not pretend that distributed
asynchronous steps form one atomic database transaction.

## 10. Security, authority and data governance

State Atom identity and global addressability do not grant authority.

The system must distinguish:

- Permission to resolve an identifier.

- Permission to read the payload or selected fields.

- Permission to create a State Atom.

- Permission to revise or supersede a State Atom.

- Permission to delete, archive or export it.

- Authority to perform the business action represented by the data.

These permissions may be governed by different policies and may vary by
Actor, DA, purpose, domain, jurisdiction, data classification and
current circumstances.

The persistence path must enforce declared authorization, data
classification, encryption, retention, residency and deletion
requirements. Access to sensitive payloads should be auditable. Evidence
records should avoid unnecessarily duplicating sensitive data.

## 11. Retention, archival and deletion

A State Atom type must have a declared lifecycle policy. Depending on
the data, the policy may include:

- Active retention.

- Revision and supersession.

- Archival.

- Legal hold.

- Expiration.

- Deletion or approved destruction.

- Preservation of required audit evidence.

Deletion must account for replicas, caches, projections, object
versions, backups and derived indexes. The system should distinguish
logical deletion, removal from active access, and verified physical
deletion where required.

Immutable event history or legally required evidence may have different
retention rules from mutable business records. Do not apply one
universal retention policy to all State Atoms.

## 12. Federation and cross-domain data exchange

Federated domains exchange State Atom identities, references, event
instances or contract-conforming payloads through admitted interfaces.

A domain does not gain direct access to another domain\'s storage merely
because it knows a State Atom identifier.

Cross-domain data exchange must declare:

- Which State Atom types or schemas may be exchanged.

- Which fields or payloads are exposed.

- Whether the exchange is inline, referenced or streamed.

- The permitted purpose and authorization conditions.

- Schema and revision compatibility.

- Data residency and retention constraints.

- Freshness and consistency guarantees.

- Evidence and failure-handling requirements.

A receiving domain may maintain a local projection of externally sourced
data where its business needs require it. The projection must retain
source identity and provenance, and must not be mistaken for ownership
of the source State Atom.

## 13. Reference envelope examples

The following examples are illustrative, not normative schemas.

### 13.1 Small State Atom with inline payload

{

\"sa_id\": \"sa:identity:8f21\...\",

\"sa_type\": \"PersonIdentity\",

\"schema_id\": \"identity.person\",

\"created_at\": \"2026-12-08T18:00:00Z\",

\"recorded_at\": \"2026-12-08T18:00:01Z\",

\"payload\": {

\"identity_status\": \"verified\",

\"verification_level\": \"level-2\"

},

\"content_digest\": \"sha256:\...\",

\"evidence_refs\": \[\"evref:\...\"\]

}

### 13.2 Large object represented by a State Atom reference

{

\"sa_id\": \"sa:clinical-image:91ac\...\",

\"sa_type\": \"ClinicalImage\",

\"schema_id\": \"clinical.image\",

\"created_at\": \"2026-12-08T18:05:00Z\",

\"recorded_at\": \"2026-12-08T18:05:04Z\",

\"payload_ref\": {

\"resolver_key\": \"object-ref:\...\",

\"media_type\": \"image/dicom\",

\"content_digest\": \"sha256:\...\",

\"size_bytes\": 48200192

},

\"evidence_refs\": \[\"evref:\...\"\]

}

The examples intentionally omit physical bucket names, credentials and
permanent storage URLs. A resolver supplies an authorized access path
when required.

## 14. Core architectural invariants

A conforming State Atom design should preserve these invariants:

1.  **Logical identity:** Every State Atom has a stable, globally unique
    logical identifier.

2.  **Typed interpretation:** Every persisted atom is interpreted
    through an identified schema and version.

3.  **Location independence:** Physical storage location is not the
    State Atom\'s identity.

4.  **Transport separation:** TI\_ and TE\_ define transport contracts;
    they do not define physical storage.

5.  **Explicit persistence:** Persistence is a declared and authorized
    side effect, not an automatic consequence of emitting TE\_ data.

6.  **Reference safety:** A State Atom reference does not grant read or
    write access.

7.  **Storage neutrality:** One logical model can map to multiple
    physical storage systems.

8.  **No per-atom database:** State Atoms use shared, managed storage
    infrastructure and indexes.

9.  **Integrity:** Persisted content can be checked against its declared
    integrity information.

10. **Concurrency:** Revision and conflict behavior are explicit for
    each mutable data type.

11. **Streaming discipline:** Flow control, checkpointing, retries,
    deduplication and ordering scope are declared.

12. **Projection clarity:** Derived copies and indexes identify their
    source and freshness; they are not silently treated as canonical.

13. **Lifecycle governance:** Retention, archival and deletion are
    declared by data type and purpose.

14. **Independent authorization:** Resolution, reading, mutation and
    business action are separately governed.

15. **Evidence:** Required creation, persistence, access, transfer and
    lifecycle operations are independently inspectable.

## 15. Design summary

The design can be stated in five propositions:

- **TI\_ receives.** It defines the data a DA can accept.

- **TE\_ emits.** It defines the data a DA can expose.

- **State Atom identifies.** It gives retained or referenced data a
  typed, globally addressable logical identity.

- **Storage services persist.** They map State Atoms to scalable
  physical stores without changing their logical identity.

- **Governance authorizes.** It controls creation, access, mutation,
  retention and business use independently of addressability.

The resulting architecture supports small structured records and very
large objects, synchronous reads and asynchronous streams, local and
federated storage, and independent domain evolution.

**Design note:** This is a summary-level design proposal. It does not
mandate a specific database, object store, message broker, serialization
format, resolver implementation, consistency protocol or cloud provider.
Those choices must satisfy the declared State Atom contracts, data
lifecycle, security, authority and evidence requirements.

**One architectural point worth carrying into the next design
iteration:** the State Atom resolver and storage abstraction should be
shared platform services, not DA-specific infrastructure. DAs declare
what they need to persist or retrieve; the platform determines the
approved physical placement and access path under the governing
contracts.
