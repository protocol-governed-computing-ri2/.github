# Plan: merge IN_ into WF_

This plan removes the intent kind (`DBIN`) and moves its declaration into the workflow (`DBWF`) as
a required `intent` section. The merged shape is the one in `02_design_domain_atom.md` §15.2.

## Goal and bar

- **The merge changes form only.** Every run case gives the same outcome before and after, and
  every planted defect is still caught.
- **The machine writes one artifact per operation where it wrote two.** The registries lose 47
  intent files across the six domains.
- **No `DBIN` identity survives** outside the signed change requests, which stay as historical
  records.

## Decisions the plan makes

1. **The workflow holds `intent: {operation, inputs, affects, works_out}`.** The fields keep their
   current meaning and the field language.
2. **The workflow names its TI_ and TE_.** The workflow gains `ingress` and `egress` fields, and
   TI_ and TE_ lose their `intent` field. Rule GO-5 lets an operational workflow refer to a
   contractual ingress, and forbids the reverse. Law N1 moves into the workflow contract.
3. **The execution plan drops the `intent` entry.** An operation finds the workflow that names its
   ingress, and the egress that workflow names. A workflow entry takes its inputs from its own
   `intent.inputs`. The refusal becomes `two_workflows_name_one_ingress`.
4. **The workflow kind contract takes over rules K1, K2 and K4** and their conditions. Each
   condition reads `x.declaration.intent.<field>` where it read `x.declaration.<field>`. A refusal
   names `PPKC_WORKFLOW` in place of `PPKC_INTENT`.
5. **The model view keeps one entry per operation:** the workflow's intent section.
   `check_models.py` judges it by the workflow contract's intent rules.
6. **The intent-and-receipt protocol keeps its name for now.** The runtime's `intents_and_receipts`
   log and the ledger option "intent, receipt and reconcile" stay as they are. Renaming them
   changes platform module digests, and belongs to a later batch.
7. **The change lands as one platform batch with one genesis reseal per platform** (design D19).

## Steps

### 1. Platform policy (`pgc-ri2-platforms/registry/platform-policy/`)

- Delete `KIND_CONTRACT/PPKC_INTENT.md`.
- `PPKC_WORKFLOW`: replace the `intent` reference with the `intent` section and its four fields.
  Add K1, K2 and K4 with their conditions. Rewrite N1 so that a workflow's check contract mirrors
  its name. Merge the requirements `PPKC_INTENT` restated into the workflow contract's rows.
- `PPKC_TRANSPORT_INGRESS`, `PPKC_TRANSPORT_EGRESS`: rename the field to `workflow`, set
  `to_kind: workflow`, and reword N1 and the normalization row.
- `PPKV`: drop the intent row and its contract entry.
- `PPAU_DOMAINS`: drop `intent` from the kinds it governs.
- `PPCN_EXECUTION_MODEL`: in EX-7 `step_input_unresolved`, set `asked` to
  `get(x, "declaration.intent.inputs")`.
- `PPPJ_EXECUTION_PLAN`: reword its source and derivation, and drop the refusal.
- Run `check_rows.py` on every constitution and `check_census.py`. Every requirement still sits in
  exactly one place.

### 2. Shared catalogs and tools (`pgc-ri2-transformation`)

- `PLATFORM_LEDGER_TEMPLATE` A-2: drop the option "DBIN intent".
- `DOMAIN_LEDGER_TEMPLATE` O-1: seeds `DBWF`, `DBCC`.
- `CR_TEMPLATE` Q8: drop the Intent row. `check_cr.py` stops checking it, and so reads the old
  signed requests without complaint.
- `template_to_schema.py`: drop `PPKC_INTENT` from its contracts, point the link row at
  `PPKC_WORKFLOW`, and regenerate `CR_SCHEMA.md`.
- `ledger_to_behavior.py`: write the intent section inside each workflow. Remove the `intents`
  subcommand and the INTENT file.
- `build.py`: remove the stage-2 step "the intents". Check first that no stage reads a `DBIN` file
  from the registry.
- `model_view.py`, `check_models.py`, `ledger.py`: build and judge the intent section in place of
  the intent kind.
- `ledger_to_run_cases.py`: a case names its `workflow` in place of its `intent`.
- `tests/model_cases.py`: expect the refusals under `PPKC_WORKFLOW`.

### 3. Construction, snapshot and execution (Rust)

- `pgc-ri2-construction/src/plan.rs`: find the workflow from `ingress.workflow`, read inputs from
  `workflow.intent.inputs`, find the egress by `workflow`, and drop `intent` from the plan entry.
- `pgc-ri2-snapshot/crates/inspector`: `writers` and `transitions` walk the workflows' intent
  sections and name the workflow. The operations table and the web page drop the Intent column.
  Check that the declared reads still describe their output fields.
- `pgc-ri2-execution/crates/runtime`: read `when_empty`, the declared inputs and `affects` from the
  workflow artifact. Update the unit tests that build a plan entry with `intent`.
- `pgc-ri2-execution/crates/checks`: a case reaches a transform when it names the workflow.
- Rebuild all three, then run `check_parity.py` to show that the Python checker and construction
  still agree.

### 4. Platform ledgers, seeds and genesis

For `local_unsigned` and `signed_federated`:

- Remove "DBIN intent" from the A-2 answer, and record the new digest in the decision log
  (`check_ledger.py digest`).
- Regenerate the seeds with `ledger_to_seeds.py`, then redraft and reseal the genesis (runbook §9b,
  §9c). Update the parity and ledger defect files that name the intent kind.

### 5. Domains (`pgc-ri2-domains`, all six)

- Delete every `registry/domain-behavior/INTENT/` folder.
- Regenerate each domain with `build.py`, or with its release chain for `web_mail` and
  `crypto_wallet`. This rewrites the workflows, ingresses, egresses, proposals, run cases and
  derivation records.
- Update the planted defects that name the intent kind or `PPKC_INTENT`: `MODEL_DEFECTS.json`,
  `PLANTED_UNDECLARED_CHANGE.json` and `BEHAVIOR_DEFECTS.json`.
- Projection from the signed change requests rewrites the "seeds" line in the copied ledgers. The
  signed requests themselves stay unchanged.

### 6. Documents

- `reference/DESIGN.md`: add a decision row for the merge, and remove `DBIN` from the kind table
  and the dossier maps.
- Update the `ARCHITECTURE.md` of transformation, execution and domains, plus `CR_FORMAT.md`,
  `ROADMAP.md`, `PROPOSED_STANDARD_REVISION.md` and the runbook's stage list for a domain build.

### 7. Verify

1. Run `bash .github/process/regression.sh --clean`. It lists every regenerated file that changes,
   and only the files this plan names may appear.
2. Commit those files on `dev/4` in each repository, then run `regression.sh` again. Every check
   passes.
3. Compare run outcomes: every run case gives the outcome it gave before the merge.
4. Search all repositories for `DBIN` and `PPKC_INTENT`. Only the signed change requests may still
   show either.

## Commits

One commit per repository on `dev/4`, in this order: platforms (policy), transformation,
construction, snapshot, execution, platforms (ledgers, seeds and genesis), domains, then `.github`.
The owner runs every commit.
