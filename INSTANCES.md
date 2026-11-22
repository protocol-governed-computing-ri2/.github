# RI-2 instances

An instance is one complete, consistent state of every RI-2 repository. Each repository's `main`
holds one commit per instance, tagged `instance-<N>`, and every repository carries the same tag for
the same instance. Development of instance N happens on `dev/<N>`.

The identities below let anyone check an instance: rebuild it with
`bash .github/process/regression.sh --clean`, and each sealed snapshot must come back with the
identity listed here.

---

## Instance 1

`instance-1`: the platform `local_unsigned` and the domain `collatz_conjecture`, claiming the
profile `platform::PPNP_LOCAL_UNSIGNED_V0`.

**One platform, one domain, end to end.** A designer's answers become a sealed platform, a domain
generated from its ledger, checked WebAssembly components, and governed runs from the command line
and a browser, each leaving a record.

### What it holds

| Repository | Holds |
|---|---|
| `pgc-ri2-transformation` | The dossier process, the platform and domain ledger templates, the capability map, and the tools in four role folders: `ledger/`, `generator/`, `checker/`, `tests/` |
| `pgc-ri2-platforms` | `local_unsigned`: complete, sealed. `signed_federated`: a platform ledger being designed, with its seeds |
| `pgc-ri2-domains` | `collatz_conjecture`: complete on all three measures |
| `pgc-ri2-construction` | Admission, the baseline rules, sealing, tokenization and acceptance |
| `pgc-ri2-snapshot` | The snapshot format, the inspector with its web page, and the condition language |
| `pgc-ri2-execution` | The WebAssembly host, the six component checks, run cases end to end, the runtime and the web edge |
| `.github` | The runbook, the regression and this manifest |

### Snapshots

Each snapshot seals against the one above it.

| Proposal | Snapshot identity | Leaves |
|---|---|---|
| `GENESIS_LOCAL_UNSIGNED_V0` | `db9588c820750f4e8e1af3ce9e3620906a1d0b44299d8cdec86b15f36d0fe3b0` | 93 |
| `EVIDENCE_HASH_CHAIN_LOCAL_UNSIGNED_V0` | `1e228c0edf31b0e368296ed964b65b7b21acc03f6b7d5e4e355b74c98abc8723` | 94 |
| `COLLATZ_CONJECTURE_POLICY_V0` | `2377dbd70c58d0dcbc0dfaec135254eafaed54102556ba6a0573e6590d2ce770` | 95 |
| `COLLATZ_CONJECTURE_BEHAVIOR_V0` | `d6c3b56f6832fa7f7f9bd9dc3c53015e15690c3851a9d832551dc47fb6bc15b6` | 105 |
| `COLLATZ_CONJECTURE_BINDING_V0` | `a6a3fcb87637d2450418c515c10740fef83ab5a13c45fca9d8edd7b209a3d059` | 107 |

The bindings snapshot names the check records of the run that wrote it, so a clean rebuild gives a
new bindings identity. The four snapshots before it must come back unchanged.

### Modules

| Component | Module digest |
|---|---|
| `collatz_conjecture::DBCT_WORK_OUT_THE_SEQUENCE_V0` | `40c35645816fee421576f7418f6fbafd0a2551e209a8f0389cd1dde24bffcdef` |
| `collatz_conjecture::DBCS_APPEND_THE_RUN_V0` | `df41baa91434ebe38b08e257ac5731b556ac02c9d36234ba06e74b867148ef50` |
| `platform::PBCS_MUTATE_EXTERNAL_V0` | `fdaa36fee0ae9787cea8fc80e272a26e4f2b7bac37c84e545b9fa13f44178f54` |

Each component's `rust-toolchain.toml` pins its compiler, so a rebuild gives the same digest.

### Standard

Every constitution restates the standard at revision `06749db`.

### Regression

| Mode | Result |
|---|---|
| `--clean` | 108 of 108 |
| scratch | 67 of 67 |
| `--live` | 68 of 68 |

### Not in this instance

- **Change requests.** The dossier process defines them. The tools that apply and merge a diff come
  next.
- **A second platform.** `signed_federated` has a ledger with open answers, and no lanes.
- **Policy change after genesis.** Construction refuses a policy artifact in a change until that gate
  is designed.
- **The independent conformance checker**, `pgc-ri2-conformance`.
