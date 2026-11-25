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

---

## Instance 2

`instance-2`: the platform `local_unsigned` and the domains `collatz_conjecture` and `webmail`,
claiming the profile `platform::PPNP_LOCAL_UNSIGNED_V0`.

**Two domains on one generated platform, with state, ownership and enforcement at run time.** The
platform's own lanes come from its seeds. Webmail keeps each person's contacts and groups in a
record store. The runtime grants each run exactly the changes its operation declares, checks every
commit, and refuses a store changed outside it. A person's page is generated from the snapshot.

### What it holds

| Repository | Holds |
|---|---|
| `pgc-ri2-transformation` | The dossier process, the platform and domain ledger templates, the capability map, the platform lane map, and the tools in four role folders: `ledger/`, `generator/`, `checker/`, `tests/` |
| `pgc-ri2-platforms` | The shared platform registry. `local_unsigned`: complete, sealed, its 12 lane artifacts generated from its seeds. `signed_federated`: a platform ledger with seven undecided answers, which the lane generator names |
| `pgc-ri2-domains` | `collatz_conjecture` and `webmail`: each generated from its ledger. Webmail's 12 store modules are generated too |
| `pgc-ri2-construction` | Admission, the baseline rules, sealing, tokenization and acceptance |
| `pgc-ri2-snapshot` | The snapshot format, the inspector with its web page, and the condition language |
| `pgc-ri2-execution` | The WebAssembly host, the component checks, run cases end to end, the runtime with its record store, and the web edge with each person's page |
| `.github` | The runbook, the regression and this manifest |

### Snapshots

Each snapshot seals against the one named before it: each domain's policy against the genesis, its
behavior against its policy, and its bindings against its behavior. A clean rebuild must give every
identity below.

| Proposal | Snapshot identity | Leaves |
|---|---|---|
| `GENESIS_LOCAL_UNSIGNED_V0` | `aec3d6fc4b8a0d18fb9f7bc15b8ed55697faf236b772e5d7c687da185d221bd1` | 96 |
| `COLLATZ_CONJECTURE_POLICY_V0` | `5e10f77f259eb7f60a92c538f4ae2ab704ad166ef85709c30af770f6d70103c3` | 98 |
| `COLLATZ_CONJECTURE_BEHAVIOR_V0` | `46051abea0c586967ea160c42fd17d9bb41b44d9b7bca02e7bd517470aa7748a` | 108 |
| `COLLATZ_CONJECTURE_BINDING_V0` | `9f784ae91504a3b042e62a3f99543195b4f121b6294bb228e6930a2a7b046c0b` | 110 |
| `WEBMAIL_POLICY_V0` | `75f76b777c51a550dfee9c1937a039b14dc5d812d31709f50e923f751cd88a95` | 102 |
| `WEBMAIL_BEHAVIOR_V0` | `20768bf37d14333a0201636edd40752b76ed112c9392b552bfcf5ad7d7efb519` | 178 |
| `WEBMAIL_BINDING_V0` | `eefc741ba804c0db64e5b376aba358131718a296f3d433896b4334c337dd1702` | 190 |

A binding names its check record by the digest of the record's determinative part, so the
bindings snapshots come back unchanged too.

### Modules

| Component | Module digest |
|---|---|
| `collatz_conjecture::DBCT_WORK_OUT_THE_SEQUENCE_V0` | `40c35645816fee421576f7418f6fbafd0a2551e209a8f0389cd1dde24bffcdef` |
| `collatz_conjecture::DBCS_APPEND_THE_RUN_V0` | `df41baa91434ebe38b08e257ac5731b556ac02c9d36234ba06e74b867148ef50` |
| `webmail::DBCS_SIGN_IN_V0` | `9fee68e83858add9be930650c84b9760858cf516b2a45b18f23c70fdee5000ce` |
| `webmail::DBCS_ADD_CONTACT_V0` | `1b50478a0d2684119135d40bb3048d7559d143a6a9473a5411835d63293b3733` |
| `webmail::DBCS_VIEW_CONTACT_V0` | `f5ea4e966f648598aaa72715bd1992312047a0646c3d20e9ae208ad07875ae35` |
| `webmail::DBCS_LIST_CONTACTS_V0` | `3148f91767be68ad6972984ece7b66fdabc0389bc8c96be8ebeb766b18416887` |
| `webmail::DBCS_CHANGE_CONTACT_V0` | `9e3db64ddc3dc550f912dafb5616a56473a9dd354c21f0bc0b2c84556a32f72f` |
| `webmail::DBCS_REMOVE_CONTACT_V0` | `ff279bf671061b5451144f1eb0c649ac69bb4ac5d4541dd7907c36e8ab16ab43` |
| `webmail::DBCS_CREATE_GROUP_V0` | `ab85e1a5cbb3c2e5f70e755a5637a4787910e854f1b092d08715146fa03dcf40` |
| `webmail::DBCS_REMOVE_GROUP_V0` | `0df9e49ba52812d6e09a2fe302cc7323a3110062bf747a77c70ce409e24000d4` |
| `webmail::DBCS_ADD_CONTACT_TO_GROUP_V0` | `1244974255a74714f969a5efb2f38ba8aa2d25a565c789ebfac4f88e9f67a298` |
| `webmail::DBCS_REMOVE_CONTACT_FROM_GROUP_V0` | `ce9302d648989cdf1195d6350e7f1442f6e51cd1184d4385bbed8f709a48c9ee` |
| `webmail::DBCS_LIST_GROUPS_V0` | `eb0dcedfc320c4369ed668895f6bc481708c813ab51d27406137fb917af3fd97` |
| `webmail::DBCS_REVIEW_ACTIVITY_V0` | `bcc065aaef2702933f1f60747608712aaa566a8466122a139e1815e57a89b786` |
| `platform::PBCS_MUTATE_EXTERNAL_V0` | `fdaa36fee0ae9787cea8fc80e272a26e4f2b7bac37c84e545b9fa13f44178f54` |
| `platform::PBCS_STORE_RECORDS_V0` | `8210c24f928d869abfde0fd8fd67b54cebc9099b5975c7fc5034f2074595b285` |

Each component's `rust-toolchain.toml` pins its compiler, so a rebuild gives the same digest.

### Standard

Every constitution restates the standard at revision `06749db`.

### Regression

| Mode | Result |
|---|---|
| `--clean` | 308 of 308 |
| scratch | 148 of 148 |
| `--live` | 149 of 149 |

### Not in this instance

- **Reachability by case.** Every outcome has a result class (K3), and 12 webmail outcomes have no
  run case yet.
- **Structured answers in place of prose.** Three generator rules still read the designer's words:
  an operation's `thing`, a refusal outcome matched to a unique field, and a link change.
- **A second platform.** `signed_federated` has seven undecided answers, and no lanes.
- **Standard revision `v2`**, under which the snapshot carries the version. It is proposed, and
  waits for the owner.
- **24 rows whose proof is still a test to write,** and the independent conformance checker,
  `pgc-ri2-conformance`.
