# TI_ and TE_ — Canonical Data Interface Components of a Domain Atom
Status: Summary-level design proposal
Scope: Domain Atom (DA), State Atom (SA), data ingress and egress.
1. Purpose
Every Domain Atom has exactly one TI_ and one TE_ component.
- TI_ defines how business data enters the DA.
- TE_ defines how processed business data leaves the DA.
Both define explicit, typed, versioned data contracts. They establish the data boundary of the DA independently of its internal workflow implementation.

Actual business data is represented by State Atom instances. TI_ and TE_ define the structure and rules those instances must satisfy.
2. Design principles
1. One of each: Every DA has exactly one TI_ and one TE_.
2. Explicit contracts: Both define data structure, types, constraints, and validation rules.
3. Transport independence: Contracts define logical data interfaces, not a specific transport technology.
4. State Atom alignment: Actual data is represented by typed, addressable State Atom instances.
5. Transformation separation: CT_ handles declared data transformations. TI_ and TE_ do not embed transformation logic.
6. Side-effect separation: CS_ governs persistence and other declared side effects under CC_.
7. Authority separation: Data delivery does not grant authority. Authorization is established independently.
8. Context preservation: Actor, event, causality, correlation, execution, and Snapshot references remain available through the execution context.
9. Versioned contracts: Every data exchange identifies the applicable contract version.
10. No implicit data: Undeclared inputs, outputs, or transformations are not silently accepted.
3. TI_ — Transport Ingress
TI_ defines the complete data ingress boundary of a DA.

It specifies:
- Input data fields and their semantic meaning.
- Data types, structures, and cardinality.
- Required and optional fields.
- Validation constraints and permitted values.
- References to existing State Atoms.
- Accepted ingress sources and interaction paths.
- Data mapping requirements for different invocation sources.
- Invalid, incomplete, or inconsistent input handling.
Example
TI_NEWBORN_REGISTRATION:
  contract_id: "TI:DA:NEWBORN_REGISTRATION"
  version: 1

  ingress:
    accepted_sources:
      - COMMAND
      - EVENT

  payload:
    schema_id: "SA_SCHEMA:NEWBORN_REGISTRATION_INPUT"
    schema_version: 1

    fields:
      - name: birth_details
        type: "SA_REF:BIRTH_DETAILS"
        required: true

      - name: mother_identity
        type: "SA_REF:PERSON_IDENTITY"
        required: true

      - name: birth_location
        type: "SA_REF:LOCATION"
        required: true

  validation:
    required_references_must_resolve: true
    schema_validation: true

  failure_handling:
    invalid_input: REFUSE
    incomplete_input: REFUSE


The example illustrates a logical contract, not a mandatory serialization format.
4. TE_ — Transport Egress
TE_ defines the complete data egress boundary of a DA.

It specifies:
- Output data fields and their semantic meaning.
- Data types, structures, and cardinality.
- Required and optional fields.
- References to newly created or updated State Atoms.
- Declared output outcomes.
- Output validation requirements.
- Permitted egress destinations and delivery requirements.
Example
TE_NEWBORN_REGISTRATION:
  contract_id: "TE:DA:NEWBORN_REGISTRATION"  

  egress:
    payload:
      schema_id: "SA_SCHEMA:NEWBORN_REGISTRATION_RESULT"

      
      fields:
        - name: registration_outcome
          type: ENUM
          required: true
          values:
            - REGISTERED
            - REFUSED
            - DEFERRED

        - name: registration_record
          type: "SA_REF:NEWBORN_REGISTRATION"
          required: false

        - name: person_identity
          type: "SA_REF:PERSON_IDENTITY"
          required: false

        - name: reason_code
          type: CODE
          required: false

  delivery:
    schema_validation: true
    preserve_execution_reference: true


A result must distinguish successful completion, refusal, and deferral. Missing data must not be used to imply an outcome.
5. Relationship to other DA components
Component	Responsibility
WF_	Defines business intent and behavior
TI_	Defines the ingress data contract
CT_	Transforms data as declared
CC_	Governs capability execution and permitted operations
CS_	Handles persistence and declared side effects
TE_	Defines the egress data contract
EV_	Defines events published for asynchronous communication

The logical data flow is:
       AC_ / EV_
           |
           v
          TI_
           |
           v
          CT_
           |
           v
          WF_
           |
           +-------> CS_  (state and side effects)
           |
           v
          TE_
           |
           v
       AC_ / DA


CC_ governs the permitted operations and side effects. RB_ provides the external runtime binding.
6. Interaction with EV_
TI_ and EV_ have different responsibilities.
- TI_ defines the data required to execute the DA.
- EV_ reports a business fact and carries its event and causal context.
When an event activates a DA, the admitted composition explicitly defines how event data maps to the receiving DA's TI_ contract.

The mapping may:
- Extract values from the event payload.
- Resolve State Atom references.
- Combine event data with explicitly permitted existing state.
The mapping must not be inferred from matching field names.

Event arrival does not automatically satisfy the receiving workflow's input requirements or grant authority to execute.
7. Relationship to State Atoms
The contracts and actual data instances are separate.
- TI_ defines the accepted input structure.
- TE_ defines the produced output structure.
- State Atoms hold the actual values.
Each execution must identify the input and output State Atom instances associated with that execution.

A State Atom reference must resolve to a declared type and conform to its applicable schema.

This allows data to be independently addressed, referenced, inspected, and reused without embedding entire records in transport messages.
8. Runtime execution context
Every ingress and egress exchange must be traceable to its workflow execution.

The execution context should preserve references to:
execution_context:
  execution_id: "EXE:<unique-id>"
  domain_atom_id: "DA:<DA-ID>"
  snapshot_id: "SNAP:<immutable-id>"

  initiating_actor_id: "AC:<actor-id>"
  triggering_event_id: null

  input:
    contract_id: "TI:<DA-ID>"
    state_atom_id: "SA:<input-id>"

  output:
    contract_id: "TE:<DA-ID>"
    state_atom_id: "SA:<output-id>"


The Actor and event fields depend on the invocation path. An automated execution under standing policy need not have a human initiating Actor, but its authorization basis must remain independently inspectable.
9. Design invariants
1. Each DA has exactly one TI_ and one TE_.
2. Every ingress payload conforms to its declared TI_ version.
3. Every egress payload conforms to its declared TE_ version.
4. Actual data values are represented by typed State Atom instances.
5. Every execution links to its input and output data instances.
6. All transformations are explicitly declared and governed.
7. All persistence and side effects are governed through CS_ and CC_.
8. Event-to-ingress mapping is explicit.
9. Actor and authorization context is preserved independently of business payload data.
10. Data exchange never implicitly grants authority.

Design summary
TI_ defines how a Domain Atom receives business data. TE_ defines how it delivers processed business data. Both are explicit, typed, versioned transport contracts. Actual values reside in State Atom instances. CT_ transforms data, CS_ handles declared side effects, and CC_ governs the permitted operations.

One ingress contract. One egress contract. Explicit data boundaries. No implicit authority.
