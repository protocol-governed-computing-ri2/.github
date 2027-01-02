# RI-2 instances

An instance is one complete, consistent state of every RI-2 repository. Each repository's `main`
holds one commit per instance, tagged `instance-<N>`, and every repository carries the same tag for
the same instance. Development of instance N happens on `dev/<N>`. `main` starts at instance 10. The tags of
instances 1 to 9 keep the earlier ones.

For instance 14, run `bash pgc-ri2-conformance/conform.sh --clean` from the workspace.
Compare the resulting snapshot identities with the table under instance 14. Earlier entries describe
the repositories and regression tools that existed at the time of each release.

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

---

## Instance 3

`instance-3`: the platforms `local_unsigned` and `signed_federated`, and the domains
`collatz_conjecture`, `address_book`, `webmail`, `book_library` and `crypto_wallet`.

**Two profiles from one template, five domains, releases in a chain, and signed snapshots.** Every
domain is generated from its ledger. crypto_wallet ships two releases, the second built on the
first. `signed_federated` signs every snapshot with the operator's key, and crypto_wallet's first
release builds on it unchanged.

### What it holds

| Repository | Holds |
|---|---|
| `pgc-ri2-transformation` | The design (`reference/DESIGN.md`, decisions D1 to D40), the dossier process, the release package, the ledger templates, the lane map and the capability map, and the tools: `ledger/`, `generator/`, `checker/`, `tests/`, `build/` and `release/` |
| `pgc-ri2-platforms` | The shared policy registry. `local_unsigned`: one machine, no signing. `signed_federated`: several node roles, no external effects, every snapshot signed. Each platform's 19 lane artifacts are generated from its seeds |
| `pgc-ri2-domains` | `collatz_conjecture`, `address_book`, `webmail`, `book_library` and `crypto_wallet`, each generated from its ledger. crypto_wallet holds change request 1 |
| `pgc-ri2-construction` | Admission, the baseline rules with removal, sealing, one head per system, signing, and acceptance |
| `pgc-ri2-snapshot` | The snapshot format with the operator's signature, the inspector with release verification and tracing, and the condition language |
| `pgc-ri2-execution` | The WebAssembly host, the component checks, run cases end to end, the runtime with its record store and its identity and link checks, the mail client, and the web edge. Every node verifies a signed snapshot |
| `.github` | The architecture, the runbook, the regression and this manifest |

### Snapshots

Each snapshot seals against the one named before it. A clean rebuild must give every identity
below. `signed_federated`'s snapshots also carry the operator's signature, which a new key changes
and which no identity covers.

| Proposal | Snapshot identity | Leaves |
|---|---|---|
| `GENESIS_LOCAL_UNSIGNED` | `32129a78cf384c15c54c37a0c39054ee8240ebcd3be1f81b85e1ad60740d7941` | 102 |
| `COLLATZ_CONJECTURE_POLICY` | `a28d471214a0bdbcde00ecded4ea413fdf4ff158463b9f861c6df1157d495943` | 104 |
| `COLLATZ_CONJECTURE_BEHAVIOR` | `f540776324fee21486a49a02f8a27da111ea8b17b2d8da3f9c40bcba632f55ec` | 114 |
| `COLLATZ_CONJECTURE_BINDING` | `60d9b105fa7d8160d22ef8eea92cb5329919eda79942c7fab12b208e4bb5a0e8` | 118 |
| `ADDRESS_BOOK_POLICY` | `0dc2f20e9a27d7f6260346b3173a7a7f6f6cbe86e2710823c02fc530fcfada21` | 108 |
| `ADDRESS_BOOK_BEHAVIOR` | `9ad0cfcf7e6357a078b4f2ee9dabacf8479514ffe5a730f343a53e0c083587c9` | 184 |
| `ADDRESS_BOOK_BINDING` | `6bc802d08feed8af05c5e3657b935d4328590f51e8b876211c0e40ba9763b580` | 208 |
| `WEBMAIL_POLICY` | `40974425e006afd411560c4504ed4e463332af86ad6438449c608c5ea3f84544` | 104 |
| `WEBMAIL_BEHAVIOR` | `b29d70e3d951f7ff60da8929637b6d45814e8eba69e5138c43e71784706a56d7` | 131 |
| `WEBMAIL_BINDING` | `ebc92f467502c2e0bcd1e7e244b1f1b977f4cd9a5bb68b6d3b94df23cbfccf26` | 139 |
| `BOOK_LIBRARY_POLICY` | `0ad6bc82dc0ebfeedbca8746b849b2a4077c6dfd3eaac0f489d4ac3a3ef636cd` | 109 |
| `BOOK_LIBRARY_BEHAVIOR` | `7e51bf60010be73a3b6defc4a20ce4bfe2c83cea96092d5436a17568a2505a05` | 184 |
| `BOOK_LIBRARY_BINDING` | `c5e4cd2a9869ada1a68e5de364687a18ab4d73bdb6058d7da096c4dbec56ffce` | 204 |
| `CRYPTO_WALLET_POLICY`, change request 0 | `b1ce239c89b14a129f318129e6803bdbb2ae19c832a88f8fac3bf1ea627a6b5b` | 105 |
| `CRYPTO_WALLET_BEHAVIOR`, change request 0 | `dcf8802eaecce8395a441849366568f1e92815bf6ccf0e6d6884000c27fe863d` | 136 |
| `CRYPTO_WALLET_BINDING`, change request 0 | `49901ba838f7cc392ef1b268a882c26453d30ed90b2c3026a4793f0319a58a95` | 144 |
| `CRYPTO_WALLET_POLICY`, change request 1 | `f80c1b53000e9b806389b258b689e78e4e78c454e6481e180bb21a308d1340ea` | 146 |
| `CRYPTO_WALLET_BEHAVIOR`, change request 1 | `c73b53e29c5dec5bc7c0861757586694afc124025ff904b1b164d445671970e8` | 156 |
| `CRYPTO_WALLET_BINDING`, change request 1 | `2a13e276062f5dcc75f795c2045fcb817ac82b5c1c489ec743204faf2bb26beb` | 160 |
| `GENESIS_SIGNED_FEDERATED` | `5b781b9acc02fba5f3d4a6587a83aab70e671ef170d3c75ee450ff9db0a1d04f` | 98 |

### Modules

| Component | Module digest |
|---|---|
| `platform::PBCS_MUTATE_EXTERNAL` | `4d8c622ec2c4ade0c7c12f5dfa656d43ef9dc870d51f67f4a3e32cd0c1c923e8` |
| `platform::PBCS_OBSERVE_EXTERNAL` | `2617278e34ab5ed13edee072fcb665d2db04a05beaa6786808e0e74415a7bb3b` |
| `platform::PBCS_STORE_RECORDS` | `8210c24f928d869abfde0fd8fd67b54cebc9099b5975c7fc5034f2074595b285` |
| `collatz_conjecture::DBCT_WORK_OUT_THE_SEQUENCE` | `40c35645816fee421576f7418f6fbafd0a2551e209a8f0389cd1dde24bffcdef` |
| `collatz_conjecture::DBCS_APPEND_THE_RUN` | `df41baa91434ebe38b08e257ac5731b556ac02c9d36234ba06e74b867148ef50` |
| `address_book::DBCS_SIGN_IN` | `9fee68e83858add9be930650c84b9760858cf516b2a45b18f23c70fdee5000ce` |
| `address_book::DBCS_ADD_CONTACT` | `1b50478a0d2684119135d40bb3048d7559d143a6a9473a5411835d63293b3733` |
| `address_book::DBCS_VIEW_CONTACT` | `f5ea4e966f648598aaa72715bd1992312047a0646c3d20e9ae208ad07875ae35` |
| `address_book::DBCS_LIST_CONTACTS` | `d12ed8efa542809516d7185b724d3ae285c4650115d2b8b1137434ab029bac08` |
| `address_book::DBCS_CHANGE_CONTACT` | `2e7965df39654183dbbfc9614aba359d0e4dc90d22d57edc1f521dbe8e131406` |
| `address_book::DBCS_REMOVE_CONTACT` | `ff279bf671061b5451144f1eb0c649ac69bb4ac5d4541dd7907c36e8ab16ab43` |
| `address_book::DBCS_CREATE_GROUP` | `a615f1fbb52ea94073bc7037ccbd3a79432acf905acb4f44029df1716b4ff417` |
| `address_book::DBCS_REMOVE_GROUP` | `0df9e49ba52812d6e09a2fe302cc7323a3110062bf747a77c70ce409e24000d4` |
| `address_book::DBCS_ADD_CONTACT_TO_GROUP` | `1244974255a74714f969a5efb2f38ba8aa2d25a565c789ebfac4f88e9f67a298` |
| `address_book::DBCS_REMOVE_CONTACT_FROM_GROUP` | `0d9530e711e8962fa3e3636adc67a05a5ea624badc252748c7f55ba8c5e61b08` |
| `address_book::DBCS_LIST_GROUPS` | `eb0dcedfc320c4369ed668895f6bc481708c813ab51d27406137fb917af3fd97` |
| `address_book::DBCS_REVIEW_ACTIVITY` | `811bc77719edc0cb04f0014bd447912caf87e95f435e0d17dbd20e5f76153aa1` |
| `webmail::DBCS_LIST_INBOX` | `90bb632fac5cff54d7752e4094fc8d3290a6b23700da12f151872af6dd59e5a8` |
| `webmail::DBCS_OPEN_MESSAGE` | `6c348b470b461c8bad8966a48a835c4abcc412e3caa48546d08ad295c3ee375d` |
| `webmail::DBCS_MARK_MESSAGE` | `b31363041e02ccfc492aadbd4c923fbea21930edebd479b8a77d1db480fec8f8` |
| `webmail::DBCS_SEND_MESSAGE` | `0e620fd3264a75f141ef71e1a10e121325e2c76544db6b98c7aed9e39f0857a6` |
| `book_library::DBCS_REGISTER_BOOK` | `11ba986d6d211f0a4c403658a95193a87e3e4a17ece930a16232de8886aee26d` |
| `book_library::DBCS_REGISTER_ADDITIONAL_EDITION` | `e4dce39439c9900cf0c8448412cfe95ee38b78fc92a8d05139877f1f211cc4fc` |
| `book_library::DBCS_REGISTER_PHYSICAL_COPY` | `ae63c9f1f685e9de4c0f17513ac5dabec31f92cd1a5fe36ddb19be0e9f905c28` |
| `book_library::DBCS_RETRIEVE_BOOK_DETAILS` | `8554a2f489631aba9e76e4c7c1d2dbf4b252491c16c5dc31fe006573b7db0c77` |
| `book_library::DBCS_SEARCH_CATALOG` | `ae8c7b37b0d0d8482e47b1ab4ae4727df4656cfd54eedabdf7168c9867d25622` |
| `book_library::DBCS_UPDATE_BIBLIOGRAPHIC_INFORMATION` | `c475a801a5c53ff7fe6944d6fc6d46e2e798d495b9c0d43979990c977dbe715f` |
| `book_library::DBCS_RETIRE_BOOK_RECORD` | `517de43881bbaa50c785e9993ea1e2c3b35a12442531446953f881d85a0f7ef0` |
| `book_library::DBCS_REINSTATE_BOOK_RECORD` | `8506555cbb0ba53fc23ceebb9a343e8905b1c09451af96d5b745f4c0005332b8` |
| `book_library::DBCS_RETIRE_PHYSICAL_COPY` | `bf43d16847b5f89d2023f3b5f16d01f6e11554a3a94e322f68dc2dd76d58bbf3` |
| `book_library::DBCS_REINSTATE_PHYSICAL_COPY` | `98bab771be26b1bdc4b08a92316f9473ec99aaee9b2e850a9c88c7585c41a4c3` |
| `crypto_wallet::DBCS_REGISTER_PARTICIPANT` | `c0c82745cd6bf99d9c390dad6bea9d9efe54d51f87737022e86313e4e9758914` |
| `crypto_wallet::DBCS_ACCEPT_PARTICIPANT` | `5026afe89eeb85653868f104423d01598a3f6b77b2dbda218d1428e1433c760a` |
| `crypto_wallet::DBCS_REJECT_PARTICIPANT` | `45038d4af5135c3f809ac75a747a917acbf07d020cf7cc72f29245724891c4e2` |
| `crypto_wallet::DBCS_LIST_PARTICIPANTS` | `be4a0dbb55b9ba30d081a9149f1a2969aa0e64658412755d03d91a6ab3dd22dd` |
| `crypto_wallet::DBCS_CREATE_WALLET` | `1f86b621716296351aa2b0a9e2bc1b0df320c6f0774f3228ebaab552dffe11d1` |
| `crypto_wallet::DBCT_DERIVE_THE_ADDRESS` | `113ccf32a60d990a6c650a68ebeffccf45671f9d39199a6e7726f18981ff73d4` |

Each component's `rust-toolchain.toml` pins its compiler, so a rebuild gives the same digest.

### Standard

Every constitution restates the standard at revision `06749db`.

### Regression

| Mode | Result |
|---|---|
| scratch | 215 of 215 |

The four measures: 13 of 13 laws have a planted defect, 372 of 372 planted defects are refused, 43
of 43 removed rules are noticed, and no defect escapes unplanned.

### Not in this instance

- **A real federation.** `signed_federated` runs every node role in one process.
- **Signed releases.** A release package does not carry the signatures yet.
- **The independent conformance checker,** `pgc-ri2-conformance`, and standard revision `v2`.

---

## Instance 4

`instance-4`: the platforms `local_unsigned` and `signed_federated`, and the domains
`collatz_conjecture`, `address_book`, `book_library`, `web_wallet` and `web_mail`, as atoms and
subdomains.

**Atoms and subdomains inside a domain.** A domain's records belong to subdomains, and each atom
belongs to one: it owns its workflow, its interface (ingress, egress and one event) and the
capability chains it steps through. A read across subdomains is declared, and the runtime grants only
declared reads. web_wallet replaces crypto_wallet: two signed change requests, the identity
subdomain and then the wallet subdomain built on it. Each stored record carries its State Atom
envelope, and the inspector shows the atoms by subdomain.

### What it holds

| Repository | Holds |
|---|---|
| `pgc-ri2-transformation` | The canonical design in `reference/`: `DESIGN.md` (decisions to D66), papers 00 to 05, the formats and the dossier process. The catalogs, with law E1 among 25 laws. The tools by stage: `change_request/`, `ledger/`, `lanes/`, `proposal/`, `evidence/`, `release/`, `lib/` and `tests/`, with `build.py` on top |
| `pgc-ri2-platforms` | The shared policy registry, with the subdomain kind `DPSD` and laws M1 to M6, S8, A1 and E1. `local_unsigned` and `signed_federated`, each with its dossier manifest |
| `pgc-ri2-domains` | Five domains, each generated from its ledger, each with its manifest and scenario. web_wallet and web_mail are chains of two signed CRs |
| `pgc-ri2-construction` | Admission, the baseline rules with removal, sealing into one folder per system, one head per system, signing, and acceptance |
| `pgc-ri2-snapshot` | The snapshot format with its store layout (D61), the inspector with release verification, tracing, reading views on demand and the Atoms page, and the condition language |
| `pgc-ri2-execution` | The WebAssembly host, the component checks, run cases end to end, the runtime with declared reads and the State Atom envelope, scenarios with their reports, the mail client, and the web edge |
| `.github` | The architecture, the runbook, the regression in sections with `--domain`, and this manifest |

### Snapshots

Each snapshot seals against the one before it: each system's policy against its baseline, its
behavior against its policy, and its binding against its behavior. Each change request's release
seals on the release before it. A clean rebuild must give every identity below.
`signed_federated`'s snapshots also carry the operator's signature, which a new key changes and which
no identity covers.

| Snapshot | Identity | Leaves |
|---|---|---|
| `local_unsigned.0:policy` | `54b42b303672826bcfd34853edccf2705e067441177d887d3e701655e02f0d23` | 76 |
| `local_unsigned.0:behavior` | `d5bdec9b46f165d1832c2438acbe35d5d512a5b9d5e138b74fcc3b64d08e1a1d` | 99 |
| `local_unsigned.0:binding` | `00c5aadf7f79e8a15e0ce5762250fad586bea4e8e3cd02d709364354fa6c4aca` | 107 |
| `collatz_conjecture.0@local_unsigned.0:policy` | `b10930be3397cf24074498ad8a8464a8bb3f45e18a503ae211493a948d090710` | 110 |
| `collatz_conjecture.0@local_unsigned.0:behavior` | `0f9494f13967f5df73cc8486ebe4904c7cc09c9ee8942a8ede544709fd779aa5` | 120 |
| `collatz_conjecture.0@local_unsigned.0:binding` | `28f4b50e7bb6908c10bbd8ff7bc2c20242d5111543a716ec05ea2a9237e93556` | 124 |
| `address_book.0@local_unsigned.0:policy` | `996cf351d4c6a88b588d78cb4332fa091eca14cf34d065fc7f1694a89dea6318` | 114 |
| `address_book.0@local_unsigned.0:behavior` | `4239e996ea8059a57edb8e8d986870135257ba55d59524dc612a86d49765b807` | 190 |
| `address_book.0@local_unsigned.0:binding` | `59fc306cf99bcbbb3bedfe474fb0485880cc2b14b98c0fedd453eef8825ae945` | 214 |
| `book_library.0@local_unsigned.0:policy` | `dc5ae4517c94ccd8f5f18fa0ad8ef0332b0d86abc639366f37e04a784c482e1a` | 115 |
| `book_library.0@local_unsigned.0:behavior` | `b61a350471d04b757599275d33cc5ec04d62d3a55b9b3b51ee66debccea5fcd2` | 180 |
| `book_library.0@local_unsigned.0:binding` | `38355dded8f6d91e530c6e4131f4b87334423c1e71fac58e806b7eac3336bde2` | 200 |
| `web_wallet.0@local_unsigned.0:policy` | `e878990bd38f65dae1207c86e7fa16adc289a0db1504331e9fd5c94eb88bc57d` | 115 |
| `web_wallet.0@local_unsigned.0:behavior` | `aa9c5f35a9436c8a782c32c904c5a3bcdae5239f476e93c568a51062771225c8` | 146 |
| `web_wallet.0@local_unsigned.0:binding` | `d3efc7cddcefd96e394b3233e53ff491c01c17c03a294b941dd77faa502b2b73` | 156 |
| `web_wallet.1@local_unsigned.0:policy` | `41c8d6177ded0fd07c3323f5baca20ca32dcdc579576d0ddfaee5dd4a81f3ec1` | 158 |
| `web_wallet.1@local_unsigned.0:behavior` | `b75bac20c4f0a51d05df51593bd7a99a08af0028676a9e6c50d5e61834fc2ab0` | 166 |
| `web_wallet.1@local_unsigned.0:binding` | `7ecfa9a93fb8197a9a7d2eb7705bcaa0344364de5ee86dab5fd69c9b28c128f3` | 170 |
| `web_mail.0@local_unsigned.0:policy` | `079017a521081b88e9b52110143caabc065b25bdf2d8c64bc4d3689d774f654e` | 110 |
| `web_mail.0@local_unsigned.0:behavior` | `a9c52dbe5a9113e75de7fdb20c2edb9c3edcda658f6264c92a22435ea9da6fc6` | 118 |
| `web_mail.0@local_unsigned.0:binding` | `b17959ed11c804d7c0d69941e4ef248ae1ddf46aa1c209bcc4024d63f7a5ebc9` | 120 |
| `web_mail.1@local_unsigned.0:policy` | `bdb43fb0ef8240add37637b3c922f09a7c80567d9ed956dc0f368cfd688f49c6` | 120 |
| `web_mail.1@local_unsigned.0:behavior` | `5c38cdc13e853d0425d94fc707ff088bcf4fa4e6344f359c212407f674abf739` | 141 |
| `web_mail.1@local_unsigned.0:binding` | `b580a46a56ec183f0e98b87965b9f8f9d63745537928445ee8e89fdd61d300d6` | 147 |
| `signed_federated.0:policy` | `a47d9e560c030e07d225f80f652a80a6f6e5871908e2fa08f50c0f6f9c40304c` | 76 |
| `signed_federated.0:behavior` | `e719e98601b085dcbf03c35f2ad2b17f160701695640fa4c98216bf99c733b8b` | 99 |
| `signed_federated.0:binding` | `799a1c8702df1015c25b6a6690429a1d064f2adf52c7db49f4e248d93ba8fa74` | 103 |

### Components

| Component | Digest |
|---|---|
| `platform::PBCS_KEYED_HASH` | `d881caf43098505a545e3f24357bdbdf4e722d35c8bd6d7bd6c1b1a9aae00db3` |
| `platform::PBCS_MUTATE_EXTERNAL` | `4d8c622ec2c4ade0c7c12f5dfa656d43ef9dc870d51f67f4a3e32cd0c1c923e8` |
| `platform::PBCS_OBSERVE_EXTERNAL` | `2617278e34ab5ed13edee072fcb665d2db04a05beaa6786808e0e74415a7bb3b` |
| `platform::PBCS_STORE_RECORDS` | `8210c24f928d869abfde0fd8fd67b54cebc9099b5975c7fc5034f2074595b285` |
| `collatz_conjecture::DBCT_WORK_OUT_THE_SEQUENCE` | `40c35645816fee421576f7418f6fbafd0a2551e209a8f0389cd1dde24bffcdef` |
| `collatz_conjecture::DBCS_APPEND_THE_RUN` | `df41baa91434ebe38b08e257ac5731b556ac02c9d36234ba06e74b867148ef50` |
| `address_book::DBCS_SIGN_IN` | `fc1df6bb7b459c10c23e3e9568dc934943ea16e33c3652661bb6aa111007a0e8` |
| `address_book::DBCS_ADD_CONTACT` | `1d3ad8f28a5ea8e4f70025c576375cbf080297d07a2ef3cdecdbe6c745855995` |
| `address_book::DBCS_VIEW_CONTACT` | `4bfaf7f25426c2fb0af3a7881aecd0e50df70e0e9224877103334af3dcc3decf` |
| `address_book::DBCS_LIST_CONTACTS` | `812a5b1450f51aca7144736600a888ad67d968eebc8e31925b3abcd0c0389539` |
| `address_book::DBCS_CHANGE_CONTACT` | `a785ca69ac411716dbcdefd64be396fcae6ad0f6f6c74c936503169bc490f0c5` |
| `address_book::DBCS_REMOVE_CONTACT` | `c981c59cac16cb258af1a285b38b4af492c84d0b5eba942d25c429b7da96079b` |
| `address_book::DBCS_CREATE_GROUP` | `e1a4fc2d3e6743b400cf5e6c27c275e881cf2a4068816f4e1f7ba9879a4ddba2` |
| `address_book::DBCS_REMOVE_GROUP` | `0c7ccd7a5bf55b8207f9ca9d2a9b427b2c6549556123eb97eb604ada6cdfef72` |
| `address_book::DBCS_ADD_CONTACT_TO_GROUP` | `ba90805797e9377e2fdf69cf4bbaa70f254458f9b5fc1f8b94a61de0344e41c9` |
| `address_book::DBCS_REMOVE_CONTACT_FROM_GROUP` | `a878b31990be32c3c3259aedd027c35f9248fa15160db655726478656d102deb` |
| `address_book::DBCS_LIST_GROUPS` | `855e557adc9e063f7f051590d2bf8e097930cbb7f8abdd3a518ee4918431eb1e` |
| `address_book::DBCS_REVIEW_ACTIVITY` | `799800730dcb1b89e41f2f2466fedcc1acce8f5df5390e39f311d73cd1716e7c` |
| `book_library::DBCS_REGISTER_BOOK` | `0b07ec545734bbd195e3559918e7add6e44db46efa11a2c1dc638793f9529d8c` |
| `book_library::DBCS_REGISTER_ADDITIONAL_EDITION` | `7f60db960dca7ccb79f733328fdf70470efe27b3920cf787658261527dc4c01b` |
| `book_library::DBCS_REGISTER_PHYSICAL_COPY` | `c648b5f28399af03ae722ac0a6305cdcda76fde370a933efa42b64b3fce8e345` |
| `book_library::DBCS_RETRIEVE_BOOK_DETAILS` | `6b19c6b23cd8763c71f1414193b40b0373e5d6d08827a6a1317ceb4a5342715a` |
| `book_library::DBCS_SEARCH_CATALOG` | `82e19766249ac30f4304dc7436436c982805d849c6361e915f3e690fad55d6a1` |
| `book_library::DBCS_UPDATE_BIBLIOGRAPHIC_INFORMATION` | `31b2f8b8e8382d62ef19f3fee6ae37e3078d29a9fecddf4c305d4916b2294278` |
| `book_library::DBCS_RETIRE_BOOK_RECORD` | `172c8f7cb81d91db40ca91f1b5ddc0d3628b960507797c49860f908c39fa26f3` |
| `book_library::DBCS_REINSTATE_BOOK_RECORD` | `ae10679159b1a303cd99ebd3e4df2fc4f982d9ef97d725baee0b7f970927a169` |
| `book_library::DBCS_RETIRE_PHYSICAL_COPY` | `d9a7de3c817483ae194fa110d97df82d7748b38f8e4c186ee9c8324bd015e739` |
| `book_library::DBCS_REINSTATE_PHYSICAL_COPY` | `88bb084bfab252f10350545bf9913a4d1f141b3aff5025b42b61bbaea979eeb3` |
| `web_wallet::DBCS_REGISTER_NEW_USER` | `af133313caf8356b540458b497d8626d6881c15c9903c70087f5951ce186d9dd` |
| `web_wallet::DBCS_WORK_OUT_THE_HANDLE_AND_THE_FINGERPRINTS` | `1e0696e536e576610b24eebe7ab62d4884a09472116ad00562dd18b2b3134db1` |
| `web_wallet::DBCS_ACCEPT_USER` | `165a74721279ee44405566153fede48d1664125afb8c358c088a1d56108f19bc` |
| `web_wallet::DBCS_REJECT_USER` | `402ee588fe3bd645b9e0e1ad633cc4cc55527bbf18022972fb46f19a89f17150` |
| `web_wallet::DBCS_LIST_USERS` | `3d9fe5fabffde0bc564727e35b4dfffaaa75fe9bb66c7177c50b27a80f226563` |
| `web_wallet::DBCS_CREATE_WALLET` | `d5ec043ebad0d82aec3fc94aff60ff7a5dcf247f569a305730fc9c7788294a08` |
| `web_wallet::DBCT_DERIVE_THE_ADDRESS` | `73261e34ed1bab45a278c866f578ab7e57c7eb5c28abfa42cd5992128ab797b3` |
| `web_mail::DBCS_LIST_INBOX` | `6d2d3557027e512ce960ec439d97a80ccef5061272e9cd98b21fe3be111f3038` |
| `web_mail::DBCS_OPEN_MESSAGE` | `f584c1196a18fc04e850b6928c153e54dcd68e5e052fe262d59a07c4994bdc94` |
| `web_mail::DBCS_MARK_MESSAGE` | `30035848f7bfbf979d5f5f0c0a8c11f6cfdd5cd71971fa3cb75aa252f07c45f5` |
| `web_mail::DBCS_SEND_MESSAGE` | `206ed56fd2987c7d33aac69e4207e95ffc5f12a5d514f938cc87413933d6507f` |

Each component's `rust-toolchain.toml` pins its compiler, so a rebuild gives the same digest.

### Standard

Every constitution restates the standard at revision `06749db`.

### Regression

| Mode | Result |
|---|---|
| `--clean` | 640 of 641. The one failure was Finder's `.DS_Store` files in the store, and the store check now skips dot files, as acceptance does |
| scratch | 281 of 281 |

The four measures: 25 of 25 laws have a planted defect, 422 of 422 planted defects are refused, 49
of 49 removed rules are noticed, and no defect escapes unplanned.

### Not in this instance

- **Event activation.** An event starts no atom yet. Slice 2 adds event paths, listeners and
  delivery records (papers 04 and 05).
- **Federation.** Projections across domains, manifests and consent wait for slice 3.
- **Atom packages.** Each capability is one component. Packaging an atom with the Component Model
  waits for slice 4.
- **The independent conformance checker,** `pgc-ri2-conformance`, and standard revision `v2`.

---

## Instance 5

`instance-5`: the platforms `local_unsigned` and `signed_federated`, and the domains
`collatz_conjecture`, `address_book`, `book_library`, `web_wallet`, `web_mail` and `web_shop`.

**Event-driven subdomain execution.** An event an atom announces can start another atom's workflow.
Each domain's listener delivers every new event to the workflows that wait on it, under a standing
policy of the domain's constitution. Each delivery leaves a run record or a delivery record. A join
waits until its record stands in the right state. A deadline lets time start a run: the platform's
scheduler alone reads the clock, and raises each time event once. A run earns its fuel from the data
it is handed, so no margin guesses at real use. web_wallet's `CR_2` opens an accepted user's wallet
at once. `web_shop` ships a paid, picked order, and cancels an unpaid one after an hour.

### What it holds

| Repository | Holds |
|---|---|
| `pgc-ri2-transformation` | The canonical design in `reference/`: `DESIGN.md` (decisions to D89), papers 00 to 05, the formats and the dossier process. The catalogs, with 39 laws, among them C1, W1 and D1 for correlation, joins and deadlines. The tools by stage, with `build.py` on top |
| `pgc-ri2-platforms` | The shared policy registry: the event's shape, the event and deadline paths, the listener, the standing policy, and earned fuel in the runtime binding. `local_unsigned` and `signed_federated`, each with its dossier manifest |
| `pgc-ri2-domains` | Six domains, each generated from its ledger, each with its manifest and scenario. collatz_conjecture is a chain of two signed CRs, web_mail and web_wallet of three |
| `pgc-ri2-construction` | Admission, the baseline rules with removal, sealing into one folder per system, one head per system, signing, and acceptance |
| `pgc-ri2-snapshot` | The snapshot format, the inspector with release verification, tracing, reading views, the Atoms page and the fuel profile, and the condition language |
| `pgc-ri2-execution` | The WebAssembly host with earned fuel, the component checks with their measuring runs, run cases end to end, the runtime with the listener, the scheduler and `deliver`, scenarios with their reports, the mail client, and the web edge |
| `.github` | The architecture, the runbook, the regression in sections with `--domain`, and this manifest |

### Snapshots

Each snapshot seals against the one before it: each system's policy against its baseline, its
behavior against its policy, and its binding against its behavior. Each change request's release
seals on the release before it. A clean rebuild must give every identity below.
`signed_federated`'s snapshots also carry the operator's signature, which a new key changes and which
no identity covers.

| Snapshot | Identity | Leaves |
|---|---|---|
| `local_unsigned.0:policy` | `1baf7fb0560633c90926fcbad2903730b5865b17dde5ceaf0ec15371bf159c48` | 77 |
| `local_unsigned.0:behavior` | `685c7e99e23ea4da20adfd129c095df6e9a0156c020d797428d2743bad3e91f6` | 102 |
| `local_unsigned.0:binding` | `54710b16a291c9f81ec91837caa1fdd5258ff3e243867a5ddd04334bb7e1d1c7` | 110 |
| `collatz_conjecture.0@local_unsigned.0:policy` | `b46ce6ef302815cbf55f3fdbc1705b4f33104e45e458e35688cd9f394c71923d` | 113 |
| `collatz_conjecture.0@local_unsigned.0:behavior` | `254f46ef52729da9678eaefd2135316c6d3a44f9e85bcef0e8d41eb22dd5642e` | 123 |
| `collatz_conjecture.0@local_unsigned.0:binding` | `639cea0e80a36ee45baf0fa808963ce576930cc06ac9c508aef741320117f3c7` | 127 |
| `collatz_conjecture.1@local_unsigned.0:behavior` | `5b0cb59485663276b4dfa714ee71fe1733c74a46005ecce7f2760da7a9f6f6b5` | 127 |
| `collatz_conjecture.1@local_unsigned.0:binding` | `05b0714d6d128398fb9757ccb173c4a55cae3327d61368d4f609e303e2ae8a63` | 127 |
| `address_book.0@local_unsigned.0:policy` | `9c4d27cfdb9416c59cb2259cb008b65c5c0e356a803e8cba706939d14baef5e4` | 117 |
| `address_book.0@local_unsigned.0:behavior` | `54f87a71d8c94f80094b8317eca40202f6f8583da9da66df94ceb6feeff90273` | 193 |
| `address_book.0@local_unsigned.0:binding` | `5123bb403dcbe490b4db8ec86f79ce9b7e94938ef5b8b73df7c4af805f1ba4ec` | 217 |
| `book_library.0@local_unsigned.0:policy` | `ed91d910c7d409f69a9915eaf6c5fb1a8ed3d09ffae8c271ade40a0c04788311` | 118 |
| `book_library.0@local_unsigned.0:behavior` | `cebabba9154902593b159dacc136722150863bd266c054de17811d1abc637f32` | 183 |
| `book_library.0@local_unsigned.0:binding` | `74f3e746db1da4e4bbe19f01a8ace8e4a7113bf524bab8c7fef82ff5bdd74863` | 203 |
| `web_wallet.0@local_unsigned.0:policy` | `e851e5a6f5a7f82bd89eacf2daee4941a44fbc5b94cc782e947cf7d008543e43` | 118 |
| `web_wallet.0@local_unsigned.0:behavior` | `5e43f7e118aad11312b2321ba55822a6be8ccb671b47d57ce9a137b50e233ae5` | 149 |
| `web_wallet.0@local_unsigned.0:binding` | `fb6f604a7debab7fe137c71d0e4fd1fbb748c5fc7fee3b29411bb514a686265f` | 159 |
| `web_wallet.1@local_unsigned.0:policy` | `6dcb04fb8fa9dea8671b9c02543d53596fe7637a57fe1271c6166d3cbd7e48e1` | 161 |
| `web_wallet.1@local_unsigned.0:behavior` | `2cf0a18620c3923005c228b027c586c9f35bc790cd961947e938cd4e31154f1d` | 169 |
| `web_wallet.1@local_unsigned.0:binding` | `8eb6287ce117d775a32d3b1f2c665425028d2ef707cf1bd472c4e968ec573d0c` | 173 |
| `web_wallet.2@local_unsigned.0:policy` | `5503df888eecf949ff6dc4a73c0dcb635fb760eb2816b2c80d6810330f4cde9a` | 173 |
| `web_wallet.2@local_unsigned.0:behavior` | `299476a25e5d8eff53eea5a97f386de7bdf2fe6378bda06e5d6c07f89c00b5d3` | 173 |
| `web_wallet.2@local_unsigned.0:binding` | `e9a647fec4290a921ac2264c2d4abc5cec416d1cef3c7bb44988d1ce708aa91e` | 173 |
| `web_mail.0@local_unsigned.0:policy` | `8626b702a995d3f7d82eaff891aa708319645445cc11fdc79b1ac83113980835` | 113 |
| `web_mail.0@local_unsigned.0:behavior` | `e98c461de443512b04cb94d137ed4dd747f5d248d81bdcadcf8be15a5dfd69bb` | 121 |
| `web_mail.0@local_unsigned.0:binding` | `93cb884c727bdee507280dbd59d42d2e0ac22c4f319b1f5bf28ab20afb17ab4f` | 123 |
| `web_mail.1@local_unsigned.0:policy` | `be239b4c0a232daee3874ce6a712957b1c492caef5f5e7aee37f4a29f71e6c19` | 123 |
| `web_mail.1@local_unsigned.0:behavior` | `8ae307910dc79ff6d9c7b126d40cde682b715a5a5666251a8a072943f72ca25d` | 144 |
| `web_mail.1@local_unsigned.0:binding` | `78da722729ba4a653d69e509b69640b670455aba793e6276e40cfeab4a40556e` | 150 |
| `web_mail.2@local_unsigned.0:behavior` | `30ce78db056b9b0c4f823e739bc8675d57850d2d524df06f7883881f3ff7a9b2` | 150 |
| `web_mail.2@local_unsigned.0:binding` | `c997596eb5c3829f9a28ac74964890210f9047dfb14b8892e3697efd3ff31a59` | 150 |
| `web_shop.0@local_unsigned.0:policy` | `59a918a58775743e5becb704e4e74f2ae102e4d9636014c6c449ce963e4cabc5` | 116 |
| `web_shop.0@local_unsigned.0:behavior` | `8a0db926d315ca9794405eacbe3c8b5eaa8b14b6e594dacc986a5a8360ae35b7` | 169 |
| `web_shop.0@local_unsigned.0:binding` | `fe9df653bf347390613c68bd830f1e96102946561169d1b9f01b0ed402d9a927` | 185 |
| `signed_federated.0:policy` | `f6032b9b399dc49667ca4f800e65a59a10708dc39b5f3ed12cbdef54bce477e5` | 77 |
| `signed_federated.0:behavior` | `7566f4e3f44d10b7ac7d81bd773a3af1b495c80de3bac890f4e419f377eff781` | 102 |
| `signed_federated.0:binding` | `2ecadcd3a9e8b3ada3dbf363b62b24bb8066e771086f12ba5c6a083ddb37050c` | 106 |

### Components

| Component | Digest |
|---|---|
| `platform::PBCS_KEYED_HASH` | `d881caf43098505a545e3f24357bdbdf4e722d35c8bd6d7bd6c1b1a9aae00db3` |
| `platform::PBCS_MUTATE_EXTERNAL` | `4d8c622ec2c4ade0c7c12f5dfa656d43ef9dc870d51f67f4a3e32cd0c1c923e8` |
| `platform::PBCS_OBSERVE_EXTERNAL` | `2617278e34ab5ed13edee072fcb665d2db04a05beaa6786808e0e74415a7bb3b` |
| `platform::PBCS_STORE_RECORDS` | `8210c24f928d869abfde0fd8fd67b54cebc9099b5975c7fc5034f2074595b285` |
| `collatz_conjecture::DBCS_APPEND_THE_RUN` | `df41baa91434ebe38b08e257ac5731b556ac02c9d36234ba06e74b867148ef50` |
| `collatz_conjecture::DBCT_WORK_OUT_THE_SEQUENCE` | `40c35645816fee421576f7418f6fbafd0a2551e209a8f0389cd1dde24bffcdef` |
| `address_book::DBCS_ADD_CONTACT` | `1d3ad8f28a5ea8e4f70025c576375cbf080297d07a2ef3cdecdbe6c745855995` |
| `address_book::DBCS_ADD_CONTACT_TO_GROUP` | `ba90805797e9377e2fdf69cf4bbaa70f254458f9b5fc1f8b94a61de0344e41c9` |
| `address_book::DBCS_CHANGE_CONTACT` | `a785ca69ac411716dbcdefd64be396fcae6ad0f6f6c74c936503169bc490f0c5` |
| `address_book::DBCS_CREATE_GROUP` | `e1a4fc2d3e6743b400cf5e6c27c275e881cf2a4068816f4e1f7ba9879a4ddba2` |
| `address_book::DBCS_LIST_CONTACTS` | `812a5b1450f51aca7144736600a888ad67d968eebc8e31925b3abcd0c0389539` |
| `address_book::DBCS_LIST_GROUPS` | `855e557adc9e063f7f051590d2bf8e097930cbb7f8abdd3a518ee4918431eb1e` |
| `address_book::DBCS_REMOVE_CONTACT` | `c981c59cac16cb258af1a285b38b4af492c84d0b5eba942d25c429b7da96079b` |
| `address_book::DBCS_REMOVE_CONTACT_FROM_GROUP` | `a878b31990be32c3c3259aedd027c35f9248fa15160db655726478656d102deb` |
| `address_book::DBCS_REMOVE_GROUP` | `0c7ccd7a5bf55b8207f9ca9d2a9b427b2c6549556123eb97eb604ada6cdfef72` |
| `address_book::DBCS_REVIEW_ACTIVITY` | `799800730dcb1b89e41f2f2466fedcc1acce8f5df5390e39f311d73cd1716e7c` |
| `address_book::DBCS_SIGN_IN` | `fc1df6bb7b459c10c23e3e9568dc934943ea16e33c3652661bb6aa111007a0e8` |
| `address_book::DBCS_VIEW_CONTACT` | `4bfaf7f25426c2fb0af3a7881aecd0e50df70e0e9224877103334af3dcc3decf` |
| `book_library::DBCS_REGISTER_ADDITIONAL_EDITION` | `4ea99b541d8eae8af554af1fd9b4e8580222a1e5c0042944cb4bae2f430889d4` |
| `book_library::DBCS_REGISTER_BOOK` | `7013767f55f6d0595e734a8872f120c352ab53f11246b985183e2724b0501cc4` |
| `book_library::DBCS_REGISTER_PHYSICAL_COPY` | `c648b5f28399af03ae722ac0a6305cdcda76fde370a933efa42b64b3fce8e345` |
| `book_library::DBCS_REINSTATE_BOOK_RECORD` | `ae10679159b1a303cd99ebd3e4df2fc4f982d9ef97d725baee0b7f970927a169` |
| `book_library::DBCS_REINSTATE_PHYSICAL_COPY` | `88bb084bfab252f10350545bf9913a4d1f141b3aff5025b42b61bbaea979eeb3` |
| `book_library::DBCS_RETIRE_BOOK_RECORD` | `172c8f7cb81d91db40ca91f1b5ddc0d3628b960507797c49860f908c39fa26f3` |
| `book_library::DBCS_RETIRE_PHYSICAL_COPY` | `d9a7de3c817483ae194fa110d97df82d7748b38f8e4c186ee9c8324bd015e739` |
| `book_library::DBCS_RETRIEVE_BOOK_DETAILS` | `6b19c6b23cd8763c71f1414193b40b0373e5d6d08827a6a1317ceb4a5342715a` |
| `book_library::DBCS_SEARCH_CATALOG` | `82e19766249ac30f4304dc7436436c982805d849c6361e915f3e690fad55d6a1` |
| `book_library::DBCS_UPDATE_BIBLIOGRAPHIC_INFORMATION` | `c629be515ec89b2a4a52aadda4e6023f3d3a3eb32e515d6920464fba03bf3eab` |
| `web_wallet::DBCS_ACCEPT_USER` | `165a74721279ee44405566153fede48d1664125afb8c358c088a1d56108f19bc` |
| `web_wallet::DBCS_CREATE_WALLET` | `d5ec043ebad0d82aec3fc94aff60ff7a5dcf247f569a305730fc9c7788294a08` |
| `web_wallet::DBCT_DERIVE_THE_ADDRESS` | `73261e34ed1bab45a278c866f578ab7e57c7eb5c28abfa42cd5992128ab797b3` |
| `web_wallet::DBCS_LIST_USERS` | `46fe8ce82ec11fa96874bb47b39744e1a6a6d547889337d2f94b609e04eac289` |
| `web_wallet::DBCS_REGISTER_NEW_USER` | `b09a6f52ca9a8a319b4daa1e89537e4f9d77a9212cab0a780f3c9694c2a3b44a` |
| `web_wallet::DBCS_REJECT_USER` | `402ee588fe3bd645b9e0e1ad633cc4cc55527bbf18022972fb46f19a89f17150` |
| `web_wallet::DBCS_WORK_OUT_THE_HANDLE_AND_THE_FINGERPRINTS` | `1e0696e536e576610b24eebe7ab62d4884a09472116ad00562dd18b2b3134db1` |
| `web_mail::DBCS_LIST_INBOX` | `6d2d3557027e512ce960ec439d97a80ccef5061272e9cd98b21fe3be111f3038` |
| `web_mail::DBCS_MARK_MESSAGE` | `30035848f7bfbf979d5f5f0c0a8c11f6cfdd5cd71971fa3cb75aa252f07c45f5` |
| `web_mail::DBCS_OPEN_MESSAGE` | `f584c1196a18fc04e850b6928c153e54dcd68e5e052fe262d59a07c4994bdc94` |
| `web_mail::DBCS_SEND_MESSAGE` | `206ed56fd2987c7d33aac69e4207e95ffc5f12a5d514f938cc87413933d6507f` |
| `web_shop::DBCS_ADD_ITEM` | `0928e3766422bf30b2a0d0add9843d707d3da0e30c4343a82cdd4c78a1259cea` |
| `web_shop::DBCS_ADD_UNIT` | `5274b42f442d9cd4917f76cc9be411734145f1a9f96517fc5ab1520f1aa5e584` |
| `web_shop::DBCS_CANCEL_ORDER` | `3198b16667dd6d5ddb2b2ca62fada4c2e4e99ae9f14d8c8802f7e1e0bff4fcf7` |
| `web_shop::DBCS_PAY_ORDER` | `95e53ee2b1435334cae710195ca3da302d4ad031f8eba41994a90c75c018b355` |
| `web_shop::DBCS_PICK_ORDER` | `324baed58b017ec6b36d81e6ddb4d12ab3b8f916eb5a633dc1cf1c770e1736d2` |
| `web_shop::DBCS_PLACE_ORDER` | `b06a8ecc82fc33b0957d4347e19d4c51136155eedc40b39dd662304be57efe03` |
| `web_shop::DBCS_SHIP_ORDER` | `edeec8fd42e36aa9c1865de290893495749180ccc3103c21b73eee34d38d02d8` |
| `web_shop::DBCS_VIEW_UNIT` | `993cb1d8ef6c42bbb3b6205254cd14204471b641074feecdd867a4d1fca6d504` |

Each component's `rust-toolchain.toml` pins its compiler, so a rebuild gives the same digest.

### Standard

Every constitution restates the standard at revision `06749db`.

### Regression

| Mode | Result |
|---|---|
| `--clean` | 777 of 777 |

The four measures: 39 of 39 laws have a planted defect, 490 of 490 planted defects are refused, 60
of 60 removed rules are noticed, and no defect escapes unplanned.

### Not in this instance

- **Federation.** Projections across domains, manifests and consent wait for slice 3.
- **Runtime scaling.** Partitions, a revision check at commit and leases wait for slice 4.
- **Bounded pages,** a join over two steps in either order, and fuel as a time slice wait for a
  domain that needs them.
- **The independent conformance checker,** `pgc-ri2-conformance`, and standard revision `v2`.

---

## Instance 6

`instance-6`: the platforms `local_unsigned` and `signed_federated`, the domains
`collatz_conjecture`, `address_book`, `book_library`, `web_wallet`, `web_mail` and `web_shop`, and
the federation `regression_suite`.

**A federation of six domains under three authorities.** A sealed manifest composes the domains, and
three events cross between them. The relay copies each subscribed event into the subscriber's
trail, and the subscriber's own listener delivers it under its own constitution. Each manifest
version seals on the one before it. Each member names in its own profile the federations that may
compose it. web_wallet and web_shop are authorities of their own, so the members answer to three
authorities, and the manifest composes a federation, not a composition. An event never carries a
field an operation erases, so no other member ever holds an erasable value. web_wallet forgets a
user's names and email address on request.

### What it holds

| Repository | Holds |
|---|---|
| `pgc-ri2-transformation` | The canonical design in `reference/`: `DESIGN.md` (decisions to D103), papers 00 to 05, the formats and the dossier process. The catalogs, with 47 laws, among them F1 to F6 for manifests and V4 for erasure, and the federation ledger template. The tools by stage, with `build.py` on top, which also builds a federation |
| `pgc-ri2-platforms` | The shared policy registry, with the federation policy lane (`FPNP`, `FPMF`) under `PPAU_FEDERATIONS`, published events, member event paths and the domain authority. `local_unsigned` and `signed_federated`, each with its dossier manifest |
| `pgc-ri2-domains` | Six domains, each generated from its ledger, each with its manifest and scenario, and each accepting `regression_suite`. collatz_conjecture is a chain of three signed CRs, web_shop of three, web_wallet of five and web_mail of six |
| `pgc-ri2-federations` | `regression_suite`: its ledger and decision log, the generated profile and manifest, the cast, the scenario and the planted defects F1 to F6 |
| `pgc-ri2-construction` | Admission, the baseline rules with removal, sealing into one folder per system, signing, acceptance, and a manifest's checks F1 to F6 with its count of authorities |
| `pgc-ri2-snapshot` | The snapshot format with a fourth part, the manifest, the inspector with its Members page, and the condition language |
| `pgc-ri2-execution` | The WebAssembly host with earned fuel, the component checks, run cases end to end, the runtime with the listener, the scheduler, `deliver`, `relay` and the store's `erase`, scenarios with their reports, the mail client, and the web edge |
| `.github` | The architecture, the runbook, the regression in sections with `--domain`, and this manifest |

### Snapshots

Each snapshot seals against the one before it: each system's policy against its baseline, its
behavior against its policy, and its binding against its behavior. Each change request's release
seals on the release before it, and each manifest version on the version before it. A clean rebuild
must give every identity below. `signed_federated`'s snapshots also carry the operator's signature,
which a new key changes and which no identity covers.

| Snapshot | Identity | Leaves |
|---|---|---|
| `local_unsigned.0:policy` | `5af870176171ae31e8d18eb597aa4561ce4339641ad1746928f9a1b88cc49d47` | 85 |
| `local_unsigned.0:behavior` | `6227467ab37d2745dce762b9634a2dd3a7d4a24cef167384c0984627b271763c` | 110 |
| `local_unsigned.0:binding` | `480366bb84a4452156888a86c9bee74f264909a4c54ef2094d6eba39353dd2ff` | 118 |
| `collatz_conjecture.0@local_unsigned.0:policy` | `b5089486c46f49f15a2cb7b48615b3fad3edbe376c860d49cc7924887370ab7b` | 121 |
| `collatz_conjecture.0@local_unsigned.0:behavior` | `60de193491acdd6915df2d1128b78f097a7a733b5aba7a448ffa157e3e438f39` | 131 |
| `collatz_conjecture.0@local_unsigned.0:binding` | `62f7f51100dc923164479f8e35de1d4a40a05ccf160845603de88c3b359c95cf` | 135 |
| `collatz_conjecture.1@local_unsigned.0:behavior` | `3f62c47336c4f3d9b29416619c2d7ac8d6d3ec5bc8d8fec85721709c12bac2cf` | 135 |
| `collatz_conjecture.1@local_unsigned.0:binding` | `2c552ea1634d051c23f1d58782d31e486e5c56d171c97278a3d0df2112feb098` | 135 |
| `collatz_conjecture.2@local_unsigned.0:policy` | `a7ff73775ab5a5ce73f7a1ba739a07d126a703cb3fb97fb7fe1dc36a5f9020c6` | 135 |
| `collatz_conjecture.2@local_unsigned.0:binding` | `ca48f98675f462db9c7400e2d04e5e51463cd286034ab73f0611311a6fda156a` | 135 |
| `address_book.0@local_unsigned.0:policy` | `7e6769a9f7e3c641a9a0bd7d4bd0539f373c8bb60306e1d41fd7d641dd0cb5ff` | 125 |
| `address_book.0@local_unsigned.0:behavior` | `09bfee988246638cc1432fdc00d8448997ee486f2eb6c10082b482d31677634b` | 201 |
| `address_book.0@local_unsigned.0:binding` | `1e7b9da401a1c10f445211c434fc1d2451618e9a870c853019345d12ed6b0f66` | 225 |
| `book_library.0@local_unsigned.0:policy` | `011814106323933f3921c39cec2e47d177e825789aa92cce38af3bd2852c01b9` | 126 |
| `book_library.0@local_unsigned.0:behavior` | `f7ce5472fe275ea5bc28532378cceef8d2e84f46869609f6acd6f410f5dba5a9` | 191 |
| `book_library.0@local_unsigned.0:binding` | `f7da1e3d090c8bf8a76f3fdddb3536628b030f4a194f8bb8240a7357394fc0f3` | 211 |
| `web_wallet.0@local_unsigned.0:policy` | `0973bb1611a90df02f5074ed2653cf500f0d93b78f07750171d840b7bbb0f52a` | 126 |
| `web_wallet.0@local_unsigned.0:behavior` | `998a5ed20f4453976950c3f03395579647e6fd3c9471faac3586987203b82d2c` | 157 |
| `web_wallet.0@local_unsigned.0:binding` | `8e0d1b9cfbeb78df16d1c26d185d1c25e7a8dc978610b5a27e05336923e084cb` | 167 |
| `web_wallet.1@local_unsigned.0:policy` | `6c9a4668be96c21db955e284cb2312dc3dd402acbe801b883c8726a1970cabb1` | 169 |
| `web_wallet.1@local_unsigned.0:behavior` | `ce767b262710dd17136a735fc019a6b7fb918d1395d3d4d48c0fb16aab5d5bb2` | 177 |
| `web_wallet.1@local_unsigned.0:binding` | `00b9a5130edba7d068f3a27fc4893a9edbe6833e16b021ae3e439b5e82aa5088` | 181 |
| `web_wallet.2@local_unsigned.0:policy` | `08822e5ce552eb1db5986bf4f58344fb117e2c4868d695fc5900a7789a99f7ac` | 181 |
| `web_wallet.2@local_unsigned.0:behavior` | `fc1795f5b461c44fd403e7ea4816a32b7374f6c724a04ace1405e6a9f2228794` | 181 |
| `web_wallet.2@local_unsigned.0:binding` | `eaf3176fffec2013745e40f41b3f6b740d3c4172a77a0eb55fa26a7fdd2e959a` | 181 |
| `web_wallet.3@local_unsigned.0:behavior` | `496c97bd8d757ed132dddd59d35e270631339548de0598c47a633f22973d00f8` | 181 |
| `web_wallet.3@local_unsigned.0:binding` | `1e9aa683f6881cd25ad2989825a72c1be346a430c4c534fab58d9024919606b3` | 181 |
| `web_wallet.4@local_unsigned.0:policy` | `c5ad0204ebeed4cedeabdc3046659042dcd3c9b34367efe7b66ca02b431ea25a` | 182 |
| `web_wallet.4@local_unsigned.0:behavior` | `df88115aa48bcb17393ed0892d03c35152033abc8af24a38bcca1c09ebce5338` | 188 |
| `web_wallet.4@local_unsigned.0:binding` | `84d6acae73f78f7125a178ac3719f9a25a20661fd474be58f4d6a0bdb037a0c7` | 190 |
| `web_mail.0@local_unsigned.0:policy` | `94464cc54501ca8be10cdaf91fd086e5d9268c73c87c406639ae32fe52bf64b7` | 121 |
| `web_mail.0@local_unsigned.0:behavior` | `b1084514fa3063761d1bce09a4dcf0d912d3facf2f9c70ad2b9b3380fc5123ad` | 129 |
| `web_mail.0@local_unsigned.0:binding` | `5a4a93ba0a5bcbaa6809edc605d3e8e6063b770e55748169aa27b7930dd277e3` | 131 |
| `web_mail.1@local_unsigned.0:policy` | `62e169b9c0f9e1c8f10de68fd59236ae4b57181d509f1d90e980aa939be6fe55` | 131 |
| `web_mail.1@local_unsigned.0:behavior` | `050b42247d13164015b43c88efde99629d8e21734ef366cb28f4dd30e761910e` | 152 |
| `web_mail.1@local_unsigned.0:binding` | `69984a866c567a4c44ce49e7728ac4b305c6fd12283c8fce698faf28a3785c85` | 158 |
| `web_mail.2@local_unsigned.0:behavior` | `e8a6779a247984ab3a0001bb3ed44d52070c68a7de05bf204e242388d0bab9e5` | 158 |
| `web_mail.2@local_unsigned.0:binding` | `5823e04d2cd1074eb890f34871515d155a6c38ddaccd5114030ed75db5412bde` | 158 |
| `web_mail.3@local_unsigned.0:policy` | `fc6d887c25f37251cce920127659de61d89d8119bad05b264815a9fa137fd4dd` | 158 |
| `web_mail.3@local_unsigned.0:behavior` | `86f6b3e0a43cf25d39133705e467eb734aad811d2897bf2f534c6cabd2f8b66b` | 158 |
| `web_mail.3@local_unsigned.0:binding` | `d37242acb6d1e2d91d3cec8e28ab1e1c8987fd134fef2b9f7913deb27dc140bf` | 158 |
| `web_mail.4@local_unsigned.0:policy` | `b11d3b975795c6c72d7856091a488aedb7f5a5a43f5750bfc00b53906690b9fe` | 158 |
| `web_mail.4@local_unsigned.0:behavior` | `973a88be95e34610bfe7ba7b4d15b48b6b5f3d9dea4687794c63305983f00350` | 158 |
| `web_mail.4@local_unsigned.0:binding` | `7f10cdc82f91ac5d04232ab55f082b6ca08aa3041f14cdb9d8042cc48f6297bd` | 158 |
| `web_mail.5@local_unsigned.0:policy` | `a7f854565f3ce4314e8ce6efa1c396d10c6959c77e5779c0687adf230b95b2f8` | 158 |
| `web_mail.5@local_unsigned.0:binding` | `49215994c80b83de6406c7dfd3e7ca71d6a1d8afe50f9141d4e9239ea34df08c` | 158 |
| `web_shop.0@local_unsigned.0:policy` | `87daceffc2df8a57002d0eacf7d40ce5053cfb589bab912eff0313febf90d888` | 124 |
| `web_shop.0@local_unsigned.0:behavior` | `8d106a6923ec01b69d7eaf47c9335e33af23f841e2fc907477eac1a3e30adf99` | 177 |
| `web_shop.0@local_unsigned.0:binding` | `c8859f4b8d684968f9465db87c868bc73b260526a5c9b54e0444f2f4649cb04b` | 193 |
| `web_shop.1@local_unsigned.0:policy` | `37b7835d89a793b7614bdaa5bd5ca27c6f4f4827c437ef26710e43ef210d5d29` | 194 |
| `web_shop.1@local_unsigned.0:behavior` | `f5f921d78da06991fbfc85cd938577afbf56ea4f4958932641ca466cba65ba79` | 201 |
| `web_shop.1@local_unsigned.0:binding` | `1868f7adda7d1766157acaf193bcbcf50f6bd6d8fad2dee6b1f1ba9ac2cc3358` | 203 |
| `web_shop.2@local_unsigned.0:policy` | `6da3a491da4e000616a66c2ed5ae9499e2ac97eb6a17d857f2ea12d155323f3d` | 204 |
| `web_shop.2@local_unsigned.0:behavior` | `d38b0c1bf7eb58986482a866f46f1183f28843464a6da0e420f98c586f31acb0` | 204 |
| `web_shop.2@local_unsigned.0:binding` | `3a4bf0e6e431997f8ad5e85015c4d6eb5aa26c72a3b61d19f8b52f39578a6bae` | 204 |
| `signed_federated.0:policy` | `ed9bbfa0b032d4854c41ad00e7125892fcc7c3be2ddc6be184946a67bc9ff055` | 85 |
| `signed_federated.0:behavior` | `a69c8c9a123488f44d07454fb45966276cce0387aa647bbb5986422d0eea0646` | 110 |
| `signed_federated.0:binding` | `eeb8e1bbd3bd6c83d86f105f12361c8fcd71e40441ca6d2bce0e34273ac2671a` | 114 |
| `regression_suite.0@local_unsigned.0:manifest` | `52544805d95f144682bd977ffce0394ef7f48f5f16834261de547c3b0c721398` | 120 |

### Components

| Component | Digest |
|---|---|
| `platform::PBCS_KEYED_HASH` | `d881caf43098505a545e3f24357bdbdf4e722d35c8bd6d7bd6c1b1a9aae00db3` |
| `platform::PBCS_MUTATE_EXTERNAL` | `4d8c622ec2c4ade0c7c12f5dfa656d43ef9dc870d51f67f4a3e32cd0c1c923e8` |
| `platform::PBCS_OBSERVE_EXTERNAL` | `2617278e34ab5ed13edee072fcb665d2db04a05beaa6786808e0e74415a7bb3b` |
| `platform::PBCS_STORE_RECORDS` | `8210c24f928d869abfde0fd8fd67b54cebc9099b5975c7fc5034f2074595b285` |
| `collatz_conjecture::DBCS_APPEND_THE_RUN` | `df41baa91434ebe38b08e257ac5731b556ac02c9d36234ba06e74b867148ef50` |
| `collatz_conjecture::DBCT_WORK_OUT_THE_SEQUENCE` | `40c35645816fee421576f7418f6fbafd0a2551e209a8f0389cd1dde24bffcdef` |
| `address_book::DBCS_ADD_CONTACT` | `1d3ad8f28a5ea8e4f70025c576375cbf080297d07a2ef3cdecdbe6c745855995` |
| `address_book::DBCS_ADD_CONTACT_TO_GROUP` | `ba90805797e9377e2fdf69cf4bbaa70f254458f9b5fc1f8b94a61de0344e41c9` |
| `address_book::DBCS_CHANGE_CONTACT` | `a785ca69ac411716dbcdefd64be396fcae6ad0f6f6c74c936503169bc490f0c5` |
| `address_book::DBCS_CREATE_GROUP` | `e1a4fc2d3e6743b400cf5e6c27c275e881cf2a4068816f4e1f7ba9879a4ddba2` |
| `address_book::DBCS_LIST_CONTACTS` | `812a5b1450f51aca7144736600a888ad67d968eebc8e31925b3abcd0c0389539` |
| `address_book::DBCS_LIST_GROUPS` | `855e557adc9e063f7f051590d2bf8e097930cbb7f8abdd3a518ee4918431eb1e` |
| `address_book::DBCS_REMOVE_CONTACT` | `c981c59cac16cb258af1a285b38b4af492c84d0b5eba942d25c429b7da96079b` |
| `address_book::DBCS_REMOVE_CONTACT_FROM_GROUP` | `a878b31990be32c3c3259aedd027c35f9248fa15160db655726478656d102deb` |
| `address_book::DBCS_REMOVE_GROUP` | `0c7ccd7a5bf55b8207f9ca9d2a9b427b2c6549556123eb97eb604ada6cdfef72` |
| `address_book::DBCS_REVIEW_ACTIVITY` | `799800730dcb1b89e41f2f2466fedcc1acce8f5df5390e39f311d73cd1716e7c` |
| `address_book::DBCS_SIGN_IN` | `fc1df6bb7b459c10c23e3e9568dc934943ea16e33c3652661bb6aa111007a0e8` |
| `address_book::DBCS_VIEW_CONTACT` | `4bfaf7f25426c2fb0af3a7881aecd0e50df70e0e9224877103334af3dcc3decf` |
| `book_library::DBCS_REGISTER_ADDITIONAL_EDITION` | `4ea99b541d8eae8af554af1fd9b4e8580222a1e5c0042944cb4bae2f430889d4` |
| `book_library::DBCS_REGISTER_BOOK` | `7013767f55f6d0595e734a8872f120c352ab53f11246b985183e2724b0501cc4` |
| `book_library::DBCS_REGISTER_PHYSICAL_COPY` | `c648b5f28399af03ae722ac0a6305cdcda76fde370a933efa42b64b3fce8e345` |
| `book_library::DBCS_REINSTATE_BOOK_RECORD` | `ae10679159b1a303cd99ebd3e4df2fc4f982d9ef97d725baee0b7f970927a169` |
| `book_library::DBCS_REINSTATE_PHYSICAL_COPY` | `88bb084bfab252f10350545bf9913a4d1f141b3aff5025b42b61bbaea979eeb3` |
| `book_library::DBCS_RETIRE_BOOK_RECORD` | `172c8f7cb81d91db40ca91f1b5ddc0d3628b960507797c49860f908c39fa26f3` |
| `book_library::DBCS_RETIRE_PHYSICAL_COPY` | `d9a7de3c817483ae194fa110d97df82d7748b38f8e4c186ee9c8324bd015e739` |
| `book_library::DBCS_RETRIEVE_BOOK_DETAILS` | `6b19c6b23cd8763c71f1414193b40b0373e5d6d08827a6a1317ceb4a5342715a` |
| `book_library::DBCS_SEARCH_CATALOG` | `82e19766249ac30f4304dc7436436c982805d849c6361e915f3e690fad55d6a1` |
| `book_library::DBCS_UPDATE_BIBLIOGRAPHIC_INFORMATION` | `c629be515ec89b2a4a52aadda4e6023f3d3a3eb32e515d6920464fba03bf3eab` |
| `web_wallet::DBCS_ACCEPT_USER` | `165a74721279ee44405566153fede48d1664125afb8c358c088a1d56108f19bc` |
| `web_wallet::DBCS_CREATE_WALLET` | `d5ec043ebad0d82aec3fc94aff60ff7a5dcf247f569a305730fc9c7788294a08` |
| `web_wallet::DBCS_FORGET_USER` | `a6b36eec031555da092aae581cddcf9f8361081f149e8d7aa2728ed7bb8e0840` |
| `web_wallet::DBCS_LIST_USERS` | `46fe8ce82ec11fa96874bb47b39744e1a6a6d547889337d2f94b609e04eac289` |
| `web_wallet::DBCS_REGISTER_NEW_USER` | `b09a6f52ca9a8a319b4daa1e89537e4f9d77a9212cab0a780f3c9694c2a3b44a` |
| `web_wallet::DBCS_REJECT_USER` | `402ee588fe3bd645b9e0e1ad633cc4cc55527bbf18022972fb46f19a89f17150` |
| `web_wallet::DBCS_WORK_OUT_THE_HANDLE_AND_THE_FINGERPRINTS` | `1e0696e536e576610b24eebe7ab62d4884a09472116ad00562dd18b2b3134db1` |
| `web_wallet::DBCT_DERIVE_THE_ADDRESS` | `73261e34ed1bab45a278c866f578ab7e57c7eb5c28abfa42cd5992128ab797b3` |
| `web_mail::DBCS_LIST_INBOX` | `6d2d3557027e512ce960ec439d97a80ccef5061272e9cd98b21fe3be111f3038` |
| `web_mail::DBCS_MARK_MESSAGE` | `30035848f7bfbf979d5f5f0c0a8c11f6cfdd5cd71971fa3cb75aa252f07c45f5` |
| `web_mail::DBCS_OPEN_MESSAGE` | `f584c1196a18fc04e850b6928c153e54dcd68e5e052fe262d59a07c4994bdc94` |
| `web_mail::DBCS_SEND_MESSAGE` | `206ed56fd2987c7d33aac69e4207e95ffc5f12a5d514f938cc87413933d6507f` |
| `web_shop::DBCS_ADD_ITEM` | `0928e3766422bf30b2a0d0add9843d707d3da0e30c4343a82cdd4c78a1259cea` |
| `web_shop::DBCS_ADD_UNIT` | `5274b42f442d9cd4917f76cc9be411734145f1a9f96517fc5ab1520f1aa5e584` |
| `web_shop::DBCS_CANCEL_ORDER` | `3198b16667dd6d5ddb2b2ca62fada4c2e4e99ae9f14d8c8802f7e1e0bff4fcf7` |
| `web_shop::DBCS_PAY_ORDER` | `95e53ee2b1435334cae710195ca3da302d4ad031f8eba41994a90c75c018b355` |
| `web_shop::DBCS_PICK_ORDER` | `324baed58b017ec6b36d81e6ddb4d12ab3b8f916eb5a633dc1cf1c770e1736d2` |
| `web_shop::DBCS_PLACE_ORDER` | `b06a8ecc82fc33b0957d4347e19d4c51136155eedc40b39dd662304be57efe03` |
| `web_shop::DBCS_RECORD_CUSTOMER` | `22b9b151219b60c38f8e7bad6bd0b213e52db049f29e25802e25f684f817e694` |
| `web_shop::DBCS_SHIP_ORDER` | `edeec8fd42e36aa9c1865de290893495749180ccc3103c21b73eee34d38d02d8` |
| `web_shop::DBCS_VIEW_UNIT` | `993cb1d8ef6c42bbb3b6205254cd14204471b641074feecdd867a4d1fca6d504` |

Each component's `rust-toolchain.toml` pins its compiler, so a rebuild gives the same digest.

### Standard

Every constitution restates the standard at revision `06749db`. `doc/PROPOSED_STANDARD_REVISION.md`
proposes Changes 14 to 18 from this instance for revision `v2`.

### Regression

| Mode | Result |
|---|---|
| `--clean` | 891 of 891 |

The four measures: 47 of 47 laws have a planted defect, 504 of 504 planted defects are refused, 63
of 63 removed rules are noticed, and no defect escapes unplanned.

### Not in this instance

- **A subscriber that acts on a member's forgetting,** such as web_shop retiring a customer. It
  waits for a find by a record's identity fields.
- **Consent, namespaces, service contracts and placement binding** wait in the roadmap's section 5.4.
- **Members on different platforms** stay paper 01's open question 6.
- **Runtime scaling.** Partitions, a revision check at commit and leases wait for slice 4.
- **The independent conformance checker,** `pgc-ri2-conformance`, and standard revision `v2`.

---

## Instance 7

`instance-7` · Unified conformance suite with four federated web domains, governed state workflows, incremental releases, and end-to-end verification

The new `pgc-ri2-conformance` repository brings together the domains and federation
previously maintained in `pgc-ri2-domains` and `pgc-ri2-federations`. The federation
grows from Contacts and Mail to four members under four authorities. Manifest 6 pins
`web_contacts.6`, `web_mail_client.3`, `web_wallet.3` and `web_shop.1` on `local_unsigned.0`.

### What it holds

| Repository | Holds |
|---|---|
| `pgc-ri2-transformation` | Design, catalogs and tools that turn approved change requests into ledgers, artifacts and release packages |
| `pgc-ri2-platforms` | Shared registry and the local_unsigned and signed_federated platform dossiers |
| `pgc-ri2-conformance` | Four domain dossiers, seven federation manifest versions, scenarios, planted defects and the conformance runner |
| `pgc-ri2-construction` | Admission, sealing, signing, acceptance and federation checks |
| `pgc-ri2-snapshot` | Snapshot format, inspector and condition language |
| `pgc-ri2-execution` | Runtime, component checks, federation calls, mail client and web interface |
| `.github` | Architecture, runbook and instance history |

### Snapshots

The clean run writes local and federation identities to `snapshots/names.json`.
It writes the signed platform identities to `signed/snapshots/names.json` under
the reported scratch folder. Each identity covers the corresponding root bytes.

| Snapshot | Identity | Leaves |
|---|---|---|
| `local_unsigned.0:policy` | `b9eda6063da236457bee607906054df1f41c9678202be82773abc021c0500018` | 82 |
| `local_unsigned.0:behavior` | `5c5e0f57fa310fe6d5e1d7a678d88846e60740321cc9b89257f048a10fcd6966` | 114 |
| `local_unsigned.0:binding` | `58727f686cf242084637861870c3bd6238acb05f99d2bbcedfc0177d4daf256e` | 120 |
| `signed_federated.0:policy` | `cf16be26a97aa1c414b97bc586d96b4affdb6349f64687c66145c1942d863b95` | 82 |
| `signed_federated.0:behavior` | `5f57c5a3ba9701864f911c673834fb68d6c60fbc1259540436974b75dc4fc259` | 114 |
| `signed_federated.0:binding` | `c319afa67b20f53d5c81bf6ab124fd5aa1a1823dacf874fe62250764b4379cf8` | 116 |
| `web_contacts.0@local_unsigned.0:policy` | `95ce64a1497c4fab2e071eb5aca709f6482bff6eeb520bcf98549f1c3e7f96f0` | 124 |
| `web_contacts.0@local_unsigned.0:behavior` | `1964eed4482ecc950223c6a5fdf36b964526275c5bbfba102da185e41fc0441d` | 153 |
| `web_contacts.1@local_unsigned.0:policy` | `4185a7cbe6b315034ed9916d86e58db9fdb8a3c96110e868fa70240f2b63e154` | 125 |
| `web_contacts.1@local_unsigned.0:behavior` | `3a6265bfd2bae4ab6ba067af49e3047ce60f953b5c82ed422c76aaed242c8aa2` | 180 |
| `web_contacts.2@local_unsigned.0:policy` | `53b45694cebf4adb42220a46e14a866f0497d01a370a4feeaa5050a1994202db` | 125 |
| `web_contacts.2@local_unsigned.0:behavior` | `80ba89fea0ca16ad49eafb99f46ee8d87fba284f8c9884d9e03e1f9feeebbf6c` | 180 |
| `web_contacts.3@local_unsigned.0:policy` | `b63b3cec86093b1417cbb8de3c74eee9632d35a79dcf7aaac1742ca88e696111` | 125 |
| `web_contacts.3@local_unsigned.0:behavior` | `b68e7ae1fa86046ea0dabe7fd111a487d09a593e9dac9f52202bafbbf35135fa` | 184 |
| `web_contacts.4@local_unsigned.0:policy` | `a78519072253b0b5b1b5a93155449de8afe9e098868cc7f6e6f1e92f55bd7d76` | 125 |
| `web_contacts.4@local_unsigned.0:behavior` | `358716a46fc711bc53d683e74022380bfcea04d8d8a3b33529528af41ff26df7` | 194 |
| `web_contacts.5@local_unsigned.0:policy` | `ac434638218848bc49749e500203d69d8da774fc6dd4adbf7566a0a90d982b40` | 125 |
| `web_contacts.5@local_unsigned.0:behavior` | `e3dd8b32cdc32ce4efed5c8b799bd0963f96d0e1373809ea2a4ac46027df57ca` | 202 |
| `web_contacts.6@local_unsigned.0:policy` | `56e53b23ed84f19084ca3642f955f99f9e1178ce92b1f73c606e7b8f584b641b` | 125 |
| `web_contacts.6@local_unsigned.0:behavior` | `7040e5b93337f801b5cdd81a86959eb1145722bb268466cade40b0cdfaa7d72f` | 208 |
| `web_mail_client.0@local_unsigned.0:policy` | `44529cdb664faff8e3e5dd792f44a298cd63de45102b0e6df5f849365d2a1940` | 123 |
| `web_mail_client.0@local_unsigned.0:behavior` | `7d83e51f870e16595086520cda9a0b360bcf0019a3ab9fb93e11187e7dbfb454` | 152 |
| `web_mail_client.0@local_unsigned.0:binding` | `1c27001efdcac42bb4e5407e9f7f18dede78cd1c71f1e270a4005e635a4ebcd8` | 160 |
| `web_mail_client.1@local_unsigned.0:policy` | `b4855035c5a7ea856d60f498b32873f2486dba2423563c0ee690c494f44b14f0` | 124 |
| `web_mail_client.1@local_unsigned.0:behavior` | `c466b6a0a915f387749e07f86734726fcd2cdf06d4bc682d2836cc5eb67d0232` | 161 |
| `web_mail_client.1@local_unsigned.0:binding` | `1e9a815107eb9880f85dd5e54e816aa5309a3c251e35bc938a61db8958aed586` | 171 |
| `web_mail_client.2@local_unsigned.0:behavior` | `3f8a070392c863f0e3691f3d261473452f38687b95ddb7d5556613cfc7f7633b` | 171 |
| `web_mail_client.2@local_unsigned.0:binding` | `c39d3d2006b79ef457cc2cec33536e92305d559a0704bd24c029731b5991b194` | 171 |
| `web_mail_client.3@local_unsigned.0:policy` | `0033baaf581c9c0f9a3dc7e052b9e171bafe63baf09609ac3f675a3a3543f44b` | 124 |
| `web_mail_client.3@local_unsigned.0:behavior` | `24ab49115fa229f74cad0c6d509e8f0cdd2dc4c32840dd786dc684b8005ca153` | 162 |
| `web_mail_client.3@local_unsigned.0:binding` | `d5968769b38c06db74ced381b9e437b6849bb5c0ad7a2f53507063871ba2d717` | 172 |
| `web_wallet.0@local_unsigned.0:policy` | `624a44ddf3f37f4b0c110d3b52a44b5d2125716be83c746008788a662cfbefdf` | 127 |
| `web_wallet.0@local_unsigned.0:behavior` | `ddf7aa957b289c0f46c0be448f621c0d2119acd9b6864a8677a14ea0bc4fd9a0` | 158 |
| `web_wallet.1@local_unsigned.0:policy` | `a48ee3701457e65e3b0aa852a8fe3f6c26d4e04571964b362d84b1c3a8939a6c` | 127 |
| `web_wallet.1@local_unsigned.0:behavior` | `4897b2923b69dea588666d611c9ac5974905346a529d88fef7f978a0e6605223` | 163 |
| `web_wallet.2@local_unsigned.0:policy` | `bc24d32be47a65daf92c10bab41d43a275dde36690d14c9e2107c7162a1f0cac` | 127 |
| `web_wallet.2@local_unsigned.0:behavior` | `015d14240e826f4d090004cb45ad3190b51930615353645e17e58d09ec22e4c4` | 168 |
| `web_wallet.3@local_unsigned.0:policy` | `ecccb2a25da8c6b88a9862cf0534eef7c6921af57dce3801bb5f2c630aefe4a5` | 127 |
| `web_wallet.3@local_unsigned.0:behavior` | `5ff669aa8bc4ef66589e79cbc4faedc87175d8317448c24cac2cd131aae4531d` | 168 |
| `web_shop.0@local_unsigned.0:policy` | `3027f8704400b3d7e76d0697f4f88d91c159c5cfb9573a63cbb5c178a40c7391` | 127 |
| `web_shop.0@local_unsigned.0:behavior` | `d86381829fe3b95885266b3d9dca454d99b65f7181daa51deaec0e520d4820c6` | 169 |
| `web_shop.1@local_unsigned.0:policy` | `c26617ec6c4adf42bcf5bb1ac6c04ca3179fce5eb126422be002fbcc769af3b4` | 128 |
| `web_shop.1@local_unsigned.0:behavior` | `24caf75cfe5f71dae619fee6316ec7d444e195bd538e82868308ea4c9d0f2e3e` | 181 |
| `conformance.0@local_unsigned.0:manifest` | `4443de43eb1e843aae869da67ea9518342a7152d85180dfde9adf0797a89e448` | 122 |
| `conformance.1@local_unsigned.0:manifest` | `656cf7e1b8f874e5ae7f4223ddb84a96c3f29ebce461a4a85964630a13f8568e` | 122 |
| `conformance.2@local_unsigned.0:manifest` | `a0379aebabe1a2f3331fe1472a5f88e717412596ff5a3bd16f7bea8ee2dd50f4` | 122 |
| `conformance.3@local_unsigned.0:manifest` | `dea3fcb8dafcf38cfdadba45084594a47553844e3cd9aeb13e1f01c5a7976417` | 122 |
| `conformance.4@local_unsigned.0:manifest` | `7ec2b00792ca48d115f909a64756c54d70dc68d5b6b4eb7bde2083c0203704ff` | 122 |
| `conformance.5@local_unsigned.0:manifest` | `2f751932cf479962250b90db383195ae588fe0f99e830bf631b4cb15d0f514e3` | 122 |
| `conformance.6@local_unsigned.0:manifest` | `4b4e5011c33263a15eba102657644a3c908f3b5ca88204eadb8d374cf9fc076f` | 122 |

### Components

| Component | Digest |
|---|---|
| `platform::PBCS_KEYED_HASH` | `d881caf43098505a545e3f24357bdbdf4e722d35c8bd6d7bd6c1b1a9aae00db3` |
| `platform::PBCS_MUTATE_EXTERNAL` | `5794ee1d3684b11f43072a555f7af6d300dc05112622df0b3cb383d2c36453e4` |
| `platform::PBCS_OBSERVE_EXTERNAL` | `2617278e34ab5ed13edee072fcb665d2db04a05beaa6786808e0e74415a7bb3b` |
| `web_mail_client::DBCS_LIST_INBOX` | `7fb40586e846a9af43b2d56b20964ba51c8914cca6cb4f37f4535fa81d7c55ec` |
| `web_mail_client::DBCS_MARK_MESSAGE` | `30035848f7bfbf979d5f5f0c0a8c11f6cfdd5cd71971fa3cb75aa252f07c45f5` |
| `web_mail_client::DBCS_OPEN_MESSAGE` | `4b1d0ff37aa342acd3058a4ec72ec320a39e42181556dfa5716d6d6641dfe163` |
| `web_mail_client::DBCS_SEND_MESSAGE` | `206ed56fd2987c7d33aac69e4207e95ffc5f12a5d514f938cc87413933d6507f` |
| `web_mail_client::DBCS_SEND_NOTICE` | `a3cdf0f59770caa3754c5c2f710ba252504a87b2e51fe64029b7d2ecd92af3f4` |

### Conformance

On 21 December 2026, `conform.sh --clean` passed **116 of 116 checks** in 402 seconds.
The suite exercised both platforms, all four domains, the federation, the web interface
and two release changes on a copy of Contacts.

The measures found explicit defect references for 0 of 47 laws. The Contacts model
predicted detection of 22 of 22 removed rules. Runtime mutants were not exercised.
The reported 49 of 49 aggregate includes federation scenarios and a control.

### Deferred work

The parent and child CR pilot and standalone `web_fun` remain on `cr_pilot` for
development toward instance 8. Runtime scaling follows in slice 3.

---

## Instance 8

`instance-8` · Contract change requests, the security binding, and the web federation in three paths

Every member is now written as contract change requests: a parent, one child contract per
workflow, and a translation, with a permanent name on every binding clause. Each workflow starts
only through a grant in its security binding. The members' later changes fold into one change per
federation path, and the `web` federation composes them in three manifest versions under four
authorities. `web_fun`, the Collatz game, joins as a standalone domain.

### What it holds

| Repository | Holds |
|---|---|
| `pgc-ri2-transformation` | Design, catalogs and tools that turn approved contract change requests into ledgers, artifacts and release packages |
| `pgc-ri2-platforms` | Shared registry, with the security binding's kind contract, and the local_unsigned and signed_federated platform dossiers |
| `pgc-ri2-conformance` | Five domain dossiers, the `web` federation's three manifest versions, scenarios, planted defects, the release test and the conformance runner |
| `pgc-ri2-construction` | Admission, sealing, signing, acceptance, grant resolution and federation checks |
| `pgc-ri2-snapshot` | Snapshot format, inspector and condition language |
| `pgc-ri2-execution` | Runtime, component checks, federation calls, mail client and web interface |
| `.github` | Architecture, runbook and instance history |

### Change requests

| Member | Change requests | Releases |
|---|---|---|
| `web_contacts` | `CR_0`, and one per federation path: `CR_1` mail, `CR_2` wallet, `CR_3` shop | 0 to 3 |
| `web_mail_client` | `CR_0` with both notices, `CR_1` the notice's words | 0 and 1 |
| `web_wallet` | `CR_0`, which folds in its three later changes | 0 |
| `web_shop` | `CR_0`, `CR_1` a wallet holder joins and owns their orders | 0 and 1 |
| `web_fun` | `CR_0`, the Collatz game | 0 |

From this instance on, a published release's change requests never fold (D150).

### Snapshots

The clean run writes local and federation identities to `snapshots/names.json`, and the signed
platform's to `signed/snapshots/names.json` under its scratch folder. Each identity covers its root
bytes. `web_contacts/verification/IDENTITIES.txt` holds the same local names.

| Snapshot | Identity | Leaves |
|---|---|---|
| `local_unsigned.0:policy` | `f91068ddf06f656d16b4e36b3d5de488f56232e60274c01e1ec18febc3e0c702` | 83 |
| `local_unsigned.0:behavior` | `7605a6cff51703dc89b1fb82781e0dc39d3795d263d3c57f4b68ddf8d556939e` | 115 |
| `local_unsigned.0:binding` | `f1002f8df71a511cd068452e5a72e6ebe9f3b63186d65c648a5fd028509d4973` | 121 |
| `signed_federated.0:policy` | `47a06f1109c2127dbbbac19a272664bccd972ab4fb4d230b6869bb043c098f73` | 83 |
| `signed_federated.0:behavior` | `e98e8ae6909a51b82754d04f5c7e9e2073ff06098a931a3b9361e1f03768cde5` | 115 |
| `signed_federated.0:binding` | `d5022d34f3f86c78e5f46e66ef15533db8f0a33ce93996df04a0913b27c676c0` | 117 |
| `web_contacts.0@local_unsigned.0:policy` | `043899d808df56dfb8cba069d929edc54e91eba9f45f487b00ef45c804713626` | 125 |
| `web_contacts.0@local_unsigned.0:behavior` | `3c97767fb4cae3665a34b8df9f8872b27f0211c7bdee52d41f83ce2025d94766` | 154 |
| `web_contacts.0@local_unsigned.0:binding` | `88ea935dfe84596b1ae2105622103b270a2ae4bcb58a80188db2330669d54768` | 160 |
| `web_contacts.1@local_unsigned.0:policy` | `7ad0db2a270c4b30d9baaa2e081a9707e069f5bc0a82ca1649f53cf3d75f1c5c` | 126 |
| `web_contacts.1@local_unsigned.0:behavior` | `3950708fbef68f36f269779241fcf602ff2dceec320a6a78562145334da4e4e1` | 181 |
| `web_contacts.1@local_unsigned.0:binding` | `266abf81027c330dfde7707995efd656926fbcc55758accf18862b4c53e79730` | 193 |
| `web_contacts.2@local_unsigned.0:policy` | `4a735804ff5564b17849c8b5a595fcaf116ee2c1f37a24a8870897a0ec0fc091` | 126 |
| `web_contacts.2@local_unsigned.0:behavior` | `7c9db7d67be399fa22302a37a855a66e47aef14265c327340f0bdc759167c49a` | 203 |
| `web_contacts.2@local_unsigned.0:binding` | `d44a0006c19af154ba6b5245305b8f2b28866834b402e4be27eed3f9a8b9fdf5` | 220 |
| `web_contacts.3@local_unsigned.0:policy` | `a90a8e8caa187267ff35c0f6f914158e86f923548342d6ffcad46e7dc0d260af` | 126 |
| `web_contacts.3@local_unsigned.0:behavior` | `c122db1fcd8f698bbdc1c0cecf8130d5d1bd8f793375883e118d7c7dd3139751` | 209 |
| `web_contacts.3@local_unsigned.0:binding` | `f07e524e9c68605792a6a7e9f5bc4ee359f24cece9f6b2b195bb9d25bdc62f0c` | 227 |
| `web_mail_client.0@local_unsigned.0:policy` | `62cfce6604425318702c0ff9da6125450aeab9bda529387a3a7b27736e8c080b` | 125 |
| `web_mail_client.0@local_unsigned.0:behavior` | `6a60d3fa253056324b3ec75cd1c5ea1daf9505b91616efb14aaf96be453e8949` | 163 |
| `web_mail_client.0@local_unsigned.0:binding` | `62c43b3384b018d581944b19cdfc017a6ff90144597891eb4288c974bac8857b` | 178 |
| `web_mail_client.1@local_unsigned.0:behavior` | `8675c590d7abf5d6f5f07de229f98883b566e8a8bb659c506a7183dee45ae1b8` | 178 |
| `web_mail_client.1@local_unsigned.0:binding` | `13dba998e1e0638364bb2b3615865ecba3582e479fa20b29601dbfa5e64a9e03` | 178 |
| `web_wallet.0@local_unsigned.0:policy` | `4f0fe5314b6618a74a63ad899a11a7d5a9e6d4747e60241d17753d9c34fd3685` | 128 |
| `web_wallet.0@local_unsigned.0:behavior` | `5ffc17f2540de714e539138fb9e21ed188be46a7d241a3b35277ecee33e38901` | 169 |
| `web_wallet.0@local_unsigned.0:binding` | `67b2c3c1d3f162e96f77de0063b9ee96adc0076b08ef8e2fbeee42bcd4a462a2` | 177 |
| `web_shop.0@local_unsigned.0:policy` | `b803d479de3f7cc22b771bc0927c3210d3619f2c1d7d6cf9dd7b51abd889282f` | 128 |
| `web_shop.0@local_unsigned.0:behavior` | `96b60eff9889c7d1c84c4f6f9c8cefc129833ea26343bd83985d7d0d93d6551d` | 170 |
| `web_shop.0@local_unsigned.0:binding` | `b81a9aa4ecc81ac82e467db572a33be4d66f9e99b89dbdb11da177b740f1f5de` | 179 |
| `web_shop.1@local_unsigned.0:policy` | `5c06578dedc5ee5abd83eee8a7b591be1a9b97d2a580c7d516b3fafd38cc8f1f` | 129 |
| `web_shop.1@local_unsigned.0:behavior` | `7c7eb5fa341953fd5ddb734c2b110da3509b03a40e4e121dc2e41edd5efeeb2f` | 182 |
| `web_shop.1@local_unsigned.0:binding` | `9c967892e71fe1d132b51d1c1dc18f08d5558d7db6c77c6245f1159ee82032b2` | 194 |
| `web_fun.0@local_unsigned.0:policy` | `914f3d1844ad4a3e8cf7fe94bcf0648b6f20d0f888657e9f6cba17f253113f98` | 124 |
| `web_fun.0@local_unsigned.0:behavior` | `e9477d6308eaeb890eeb4a74619a175bfee016a326065280084326c01873fab5` | 134 |
| `web_fun.0@local_unsigned.0:binding` | `06806d24667563c8951bc30834ca2f9c42bfb9b800ffa31e09cb748ea8f70370` | 139 |
| `web.0@local_unsigned.0:manifest` | `de60b9f2a63c1af8f3c36c617b52df3c738009777c32eeac9f3bf615c00508eb` | 123 |
| `web.1@local_unsigned.0:manifest` | `a9f277e18ea0facab59f55803610af107c096fa86551c987e8867d1e2651b41a` | 123 |
| `web.2@local_unsigned.0:manifest` | `7ba062c6fa26e6103cf81189a6e9e8dfdd4060ff7455f57b242a822aae0a9b7b` | 123 |

### Components

| Component | Digest |
|---|---|
| `platform::PBCS_KEYED_HASH` | `d881caf43098505a545e3f24357bdbdf4e722d35c8bd6d7bd6c1b1a9aae00db3` |
| `platform::PBCS_MUTATE_EXTERNAL` | `5794ee1d3684b11f43072a555f7af6d300dc05112622df0b3cb383d2c36453e4` |
| `platform::PBCS_OBSERVE_EXTERNAL` | `2617278e34ab5ed13edee072fcb665d2db04a05beaa6786808e0e74415a7bb3b` |
| `web_fun::DBCS_APPEND_THE_RUN` | `6933b76d4f278ec4b15a34ca07b071d94a581d5c1b0880545652d0d6fbd813fd` |
| `web_fun::DBCT_WORK_OUT_THE_SEQUENCE` | `4158e599f5067b487345f475349d0e91f556ec15ef34e48c429b9936ddeaa552` |
| `web_mail_client::DBCS_LIST_INBOX` | `7fb40586e846a9af43b2d56b20964ba51c8914cca6cb4f37f4535fa81d7c55ec` |
| `web_mail_client::DBCS_MARK_MESSAGE` | `30035848f7bfbf979d5f5f0c0a8c11f6cfdd5cd71971fa3cb75aa252f07c45f5` |
| `web_mail_client::DBCS_OPEN_MESSAGE` | `4b1d0ff37aa342acd3058a4ec72ec320a39e42181556dfa5716d6d6641dfe163` |
| `web_mail_client::DBCS_SEND_MESSAGE` | `206ed56fd2987c7d33aac69e4207e95ffc5f12a5d514f938cc87413933d6507f` |
| `web_mail_client::DBCS_SEND_NOTICE` | `a3cdf0f59770caa3754c5c2f710ba252504a87b2e51fe64029b7d2ecd92af3f4` |

### Conformance

`conform.sh --clean` passes **89 of 89 checks**. The suite exercises both platforms, all five
domains with each change chain, the `web` federation over one platform and over the link, the web
interface, and two test change requests on a copy of web_contacts.

It runs 863 behavior cases. Planted defects prove 8 of 50 laws: T3, U1, U2, U3, F1, F3, F5 and F6.
It refuses 28 of 28 planted defects, and a run case notices each of 58 removed rules. Runtime
mutants are not exercised.

### Deferred work

F4's planted defect waits for the first cross-member event. A replay that repeats a list waits for
a member's declared retention rule. The game's graph page waits. Runtime scaling follows in slice 3.

---

## Instance 9

`instance-9` · Principals and roles, sign-in by link, and a store per subdomain

Every run now names who acted and in which role. A person signs in by a link mailed to the address
they give, and acts in each role the domain owner assigned them. Each member declares its actors by
kind, a person, a member or a role, and the platform admits a command by role before it evaluates
the grant's condition. Each subdomain keeps its records in a SQLite database of its own, with its
own trail, revision check and chain of execution records. The interaction binding moves to the
platform binding lane, and `.github` keeps only the organization's shell.

### What it holds

| Repository | Holds |
|---|---|
| `pgc-ri2-transformation` | Design, catalogs and tools; the runbook and the process tools in `doc/` and `tools/release/` |
| `pgc-ri2-platforms` | Shared registry, with the actor kinds, the domain authority's owner and the interaction binding (`PEIB`), and the local_unsigned and signed_federated platform dossiers, each with three seeds |
| `pgc-ri2-conformance` | Five domain dossiers, the `web` federation's five manifest versions, the cast, scenarios, planted defects, the release test and the conformance runner |
| `pgc-ri2-construction` | Admission, sealing, signing, acceptance, grant resolution and federation checks |
| `pgc-ri2-snapshot` | Snapshot format, inspector and condition language |
| `pgc-ri2-execution` | Runtime with a SQLite store per subdomain and admission by role, component checks, the federation scenario runner, mail client and web interface with sign-in by link |
| `.github` | The organization's shell: README, architecture and instance history |

### Change requests

| Member | Change requests | Releases |
|---|---|---|
| `web_contacts` | `CR_0` to `CR_3` as in instance 8, `CR_4` the contacts administrator as a role, `CR_5` contacts found by the current email | 0 to 5 |
| `web_mail_client` | `CR_0`, `CR_1`, `CR_2` the mailbox owner as a role | 0 to 2 |
| `web_wallet` | `CR_0`, `CR_1` the wallet operator as a role | 0 and 1 |
| `web_shop` | `CR_0`, `CR_1`, `CR_2` the shopkeeper and the warehouse as roles kept apart | 0 to 2 |
| `web_fun` | `CR_0`, `CR_1` the collatz user as a role | 0 and 1 |

The federation seals five manifest versions: the mail, wallet and shop paths, each member's roles
release, and contacts found by email.

### Snapshots

The clean run writes local and federation identities to `snapshots/names.json`, and the signed
platform's to `signed/snapshots/names.json` under its scratch folder. Each identity covers its root
bytes. `web_contacts/verification/IDENTITIES.txt` holds the same local names.

| Snapshot | Identity | Leaves |
|---|---|---|
| `local_unsigned.0:behavior` | `6e936c6be5a2e5387f5d426ff1da32c372e5f9554d1d31ad758375f48a1092c1` | 114 |
| `local_unsigned.0:binding` | `13881d98184ca317704b26a827fc0dfafb69a9311c687a83801c20c31da07add` | 121 |
| `local_unsigned.0:policy` | `6f1028022f5ff277741bd94f1f145a2ebdba939b9b7cc3deebb6013a5a28048b` | 83 |
| `signed_federated.0:behavior` | `afc232aca46860cd3f7f05f3ffcf403d703e2c99e774b7da6edabde27a1088e5` | 114 |
| `signed_federated.0:binding` | `6baad827a558d0f29c06fd5e60f3616a99dd962df9a0f5b131c1b51328298bbf` | 117 |
| `signed_federated.0:policy` | `309c3c9fbb7f12664b1fd20b163ad620d47fa9eb56e40dcd05bb8aa3a6e60727` | 83 |
| `web_contacts.0@local_unsigned.0:behavior` | `115a8b7715637ca793f5c1fc8c69aa1f297e4f27ff5e5994fe7769f1ee78b48f` | 154 |
| `web_contacts.0@local_unsigned.0:binding` | `4235513b28008fea2f344ef01410ca2a5ca167ba6afb0387f20695e9b96c4022` | 160 |
| `web_contacts.0@local_unsigned.0:policy` | `7a1b0b8018928983962ce71350b4e0c7785099bc64ea48a2382b410f7876ac3d` | 125 |
| `web_contacts.1@local_unsigned.0:behavior` | `96156c19e63fe66eb141278fba901548a5235c3e45d82411f7afa17d25e39bd7` | 181 |
| `web_contacts.1@local_unsigned.0:binding` | `154d2f3a08fddb5037153f1c26578e7c8e8d9d56023663be8c0aa4ef11039f70` | 193 |
| `web_contacts.1@local_unsigned.0:policy` | `3422b521a2043a1ec4c6be9281978869d25d94ffcd63464640e4d3aa6470b99c` | 126 |
| `web_contacts.2@local_unsigned.0:behavior` | `810e099d2ddb249e140ff02252d4fd7ee647ca04473a265b7aab02350fb51e62` | 203 |
| `web_contacts.2@local_unsigned.0:binding` | `a7da0546001dd2c9fd26d82e997b3592c899fbf618dcae8ebc0161e66c8b6f81` | 220 |
| `web_contacts.2@local_unsigned.0:policy` | `9a64e1ec6595a7404ae8b9a989de354399d8dce683f4ec42ba0d90d21fa4e9a6` | 126 |
| `web_contacts.3@local_unsigned.0:behavior` | `2e1ea490b2878617f138739ed2502bcaa0be5e0ce1f8e189c798d7626398328d` | 209 |
| `web_contacts.3@local_unsigned.0:binding` | `9dc408f632747d4dcb37e4b7e3d29f4b5ae8ca274cfba99dc21f8e94173f779d` | 227 |
| `web_contacts.3@local_unsigned.0:policy` | `ff17f56de4f6a2b078cab9605e537e3a21f2451518457c71c185ad94f4473eff` | 126 |
| `web_contacts.4@local_unsigned.0:behavior` | `f12e095c09717b7715d9eb16b36648c614af5d54857aabb15e9482086610a183` | 209 |
| `web_contacts.4@local_unsigned.0:binding` | `26c68edfecb903a235f6de9db9b1eb8463d3521b74ac4a6fca2a18b0f5bb26a5` | 227 |
| `web_contacts.4@local_unsigned.0:policy` | `e893a913c67b0fe5feba9c14e016a3f971593ea6496f12155348cc6d4be3d589` | 126 |
| `web_contacts.5@local_unsigned.0:behavior` | `680edd40d9c3e5a8d96300f24e333bbd75f8f1052b0396f9093fd8b65e5af0f8` | 209 |
| `web_contacts.5@local_unsigned.0:binding` | `fc6ab6368aa662681768fca7f74d4943e5dc8b45a26d53f27035f176e4991f03` | 227 |
| `web_contacts.5@local_unsigned.0:policy` | `b33ea5dd276afddb116d13ba94a8dbda5c7bfb55428b045daff4b0d8b142ceff` | 126 |
| `web_fun.0@local_unsigned.0:behavior` | `6efe35c42066346d3fdd550d2df604e6907d517706355489d80f8398d8dcaec2` | 134 |
| `web_fun.0@local_unsigned.0:binding` | `535b6dfdee86a9afe68c41ed75c39e16fe0306300d6b39a0ee2e02c1ce64f366` | 139 |
| `web_fun.0@local_unsigned.0:policy` | `222e1d771fde0847b772fcc7af4f77ace114f7d676a8b15bd0b2a8d80f8f9f73` | 124 |
| `web_fun.1@local_unsigned.0:behavior` | `3b078bf6d2211af7b6903190dc2d10297c0076e9c632abc5beeb15978c4a57db` | 135 |
| `web_fun.1@local_unsigned.0:binding` | `da5d75cb40edf7d5a40efb22c9342ee6ccaa7aab5066f0f05692909a494920ab` | 140 |
| `web_fun.1@local_unsigned.0:policy` | `89a1b10e148e84700ad01c2544256e71ba810baac3510465212c9b8fa0a98de9` | 125 |
| `web_mail_client.0@local_unsigned.0:behavior` | `393137d4aba4d667e170293d07808c886f2de1160b570d8937f08c3875d7ba4f` | 163 |
| `web_mail_client.0@local_unsigned.0:binding` | `4c202a87e0424392f04b8d4e733fb67ba0dac97adf9ab44554989b99617d7716` | 178 |
| `web_mail_client.0@local_unsigned.0:policy` | `b98cf9a9188c222cad61bda2f4215bd8f8186a498a7f2ce106a89bc4b73985fb` | 125 |
| `web_mail_client.1@local_unsigned.0:behavior` | `fc7a297d2f5ef28f9429990ca179a8ecf0112dd7572e85c5e20b2d4c1ebe1bac` | 178 |
| `web_mail_client.1@local_unsigned.0:binding` | `d9b0646146a38dfaeec6cf13aed7ac83e9bc98ff2497aebc2cd6d60f6d67dfaf` | 178 |
| `web_mail_client.2@local_unsigned.0:behavior` | `4cf1b8438e32c2857387fef0193f8f44b34435aee4f2437116b2ad9bceec6f0f` | 163 |
| `web_mail_client.2@local_unsigned.0:binding` | `f027e199d8eff3e081efa527a882c4099ae517863dbb5eb4aa09e51051823ba7` | 178 |
| `web_mail_client.2@local_unsigned.0:policy` | `f57cf2208156b06b43b0b584b0f1573cf3eb149853026c2c3fdff48a683b0423` | 125 |
| `web_shop.0@local_unsigned.0:behavior` | `340d1e5c0d3c02ad36f395d3c080bcd226b78e9631b0e8cd2df6f0cbf62f1393` | 170 |
| `web_shop.0@local_unsigned.0:binding` | `dabbedefb1d920746b8874ee02a5eb8f42771290dfe5cb5d3e75d41ab0ae293c` | 179 |
| `web_shop.0@local_unsigned.0:policy` | `9c85bb24bee6e68a74f97066a2feb9a3ebd4eed70c73483b79d4a26b13ab8f48` | 128 |
| `web_shop.1@local_unsigned.0:behavior` | `148f0b8b1ec4b6f4a4ecb5312e0f68476510439d3781bc64f4f883a3acc20336` | 182 |
| `web_shop.1@local_unsigned.0:binding` | `45725b77432ff4ea35652653158e1c942ddf0271f7c3f230c8e16b13d38a1e08` | 194 |
| `web_shop.1@local_unsigned.0:policy` | `3a0abf56a645148ee2caf50c244a0cdc4480881e4690b6444118b6eb8cb3fee6` | 129 |
| `web_shop.2@local_unsigned.0:behavior` | `e232fd6c015a5a6147c7bc217b70e545fdab64c5caaa429dcf8b9271f6e19c87` | 182 |
| `web_shop.2@local_unsigned.0:binding` | `8aff00f9abc9fb721dadfbdec5d21c82e334af09fbc2fa21bead5925738e9184` | 194 |
| `web_shop.2@local_unsigned.0:policy` | `2d1eebb81d1ad47e282ad1b5b3509cfca77fa9aa00021eb15d1f537a3130782c` | 129 |
| `web_wallet.0@local_unsigned.0:behavior` | `3fae79b96cdb753c9faa2f56f78b820a9ecf95be64a41770c9aec0e87a3fb2f1` | 169 |
| `web_wallet.0@local_unsigned.0:binding` | `9e38a246d28631601912edc098c8b1cff056788cbd62e149b207c1fe40bba9a7` | 177 |
| `web_wallet.0@local_unsigned.0:policy` | `ce838664afbc927302d720d64567c75fafc09d209acd5c728b6cda8b13657c3b` | 128 |
| `web_wallet.1@local_unsigned.0:behavior` | `404e0a01c0896372f6e2801f269862107c4758d5dbcd54cf0a4f1fc4ddb02872` | 169 |
| `web_wallet.1@local_unsigned.0:binding` | `23432539f0aa4e6b71e962ea0110a3e5f2a0f089914b947dd9e16a2984db0f33` | 177 |
| `web_wallet.1@local_unsigned.0:policy` | `572a2c30aad88343efd5a446c7529ddcdc3b6b4ef44a58c3d43fb29893316c69` | 128 |
| `web.0@local_unsigned.0:manifest` | `84b736fa684f49290937be0c17873cd35fcb94053c2bf41e09325b152834b377` | 123 |
| `web.1@local_unsigned.0:manifest` | `4a23f429fbdc3fcd32f4b635b27d4c3f5406ed9b8dbbdb694cbfe421658b5bdc` | 123 |
| `web.2@local_unsigned.0:manifest` | `d0afcf83a59abe85f6fa67f5ad44a8cd12961d4de7692c06f52a5a500931f05b` | 123 |
| `web.3@local_unsigned.0:manifest` | `cc30dfa81cc4927820ab355ff766108ef2000ba7ec50648e53efe2feab69c9f8` | 123 |
| `web.4@local_unsigned.0:manifest` | `abd15de6b3cdb06e6e3a210b730dbe1201afc6238e1b59eccbb3816bc4368e78` | 123 |

### Components

| Component | Digest |
|---|---|
| `platform::PBCS_KEYED_HASH` | `d881caf43098505a545e3f24357bdbdf4e722d35c8bd6d7bd6c1b1a9aae00db3` |
| `platform::PBCS_MUTATE_EXTERNAL` | `5794ee1d3684b11f43072a555f7af6d300dc05112622df0b3cb383d2c36453e4` |
| `platform::PBCS_OBSERVE_EXTERNAL` | `2617278e34ab5ed13edee072fcb665d2db04a05beaa6786808e0e74415a7bb3b` |
| `web_fun::DBCS_APPEND_THE_RUN` | `6933b76d4f278ec4b15a34ca07b071d94a581d5c1b0880545652d0d6fbd813fd` |
| `web_fun::DBCT_WORK_OUT_THE_SEQUENCE` | `4158e599f5067b487345f475349d0e91f556ec15ef34e48c429b9936ddeaa552` |
| `web_mail_client::DBCS_LIST_INBOX` | `7fb40586e846a9af43b2d56b20964ba51c8914cca6cb4f37f4535fa81d7c55ec` |
| `web_mail_client::DBCS_MARK_MESSAGE` | `30035848f7bfbf979d5f5f0c0a8c11f6cfdd5cd71971fa3cb75aa252f07c45f5` |
| `web_mail_client::DBCS_OPEN_MESSAGE` | `4b1d0ff37aa342acd3058a4ec72ec320a39e42181556dfa5716d6d6641dfe163` |
| `web_mail_client::DBCS_SEND_MESSAGE` | `206ed56fd2987c7d33aac69e4207e95ffc5f12a5d514f938cc87413933d6507f` |
| `web_mail_client::DBCS_SEND_NOTICE` | `a3cdf0f59770caa3754c5c2f710ba252504a87b2e51fe64029b7d2ecd92af3f4` |

### Conformance

`conform.sh --clean` passes **116 of 116 checks** in about four minutes, one run at a time. The suite
exercises both platforms, all five domains with each change chain, the `web` federation over one
platform and over the link, the web interface with sign-in by link, and two test change requests on
a copy of web_contacts.

It runs 1411 behavior cases. Planted defects prove 8 of 50 laws: T3, U1, U2, U3, F1, F3, F5 and F6.
It refuses 28 of 28 planted defects, and a run case notices each of 58 removed rules. Runtime
mutants are not exercised.

### Deferred work

The owner closed runtime scaling after the store per subdomain: workers, partitions, leases, queued
runs and measures change only the execution engine. No run yet replaces a domain owner. F4's planted
defect waits for the first cross-member event, and law coverage stays at 8 of 50.

---

## Instance 10

`instance-10` · RI-2 follows the standard's `v2`, on one platform that runs on one node or many

RI-2 now realizes the text of the Open PGC Standard's `v2`. Each requirement has one row in a platform constitution, or the
profile leaves it out with a reason. Every domain and the federation run on one platform, `signed_federated`. The operator signs each
snapshot, and each node verifies the signature. One set of snapshots runs on one node or on several, and only a deployment file
changes. RI-2 keeps no design documents of its own: the standard states the general rules.

### What it holds

| Repository | Holds |
|---|---|
| `pgc-ri2-transformation` | The tools, the shared catalogs with the 122 rules of the model, the documents about RI-2, and `proofs/`, the checked uniqueness proof with its premises |
| `pgc-ri2-platforms` | The shared registry, with 57 kinds and 27 constitutions, and the dossiers of `signed_federated` and `local_unsigned`. `local_unsigned` is an example, and nothing runs on it |
| `pgc-ri2-conformance` | Five domain dossiers, the `web` federation's two manifest versions, two deployment files, the cast, scenarios, planted defects, the release test and the conformance runner |
| `pgc-ri2-construction` | Admission, sealing, signing, acceptance and the federation checks |
| `pgc-ri2-snapshot` | The snapshot format, the inspector with its Workflows and Authorization pages, and the condition language |
| `pgc-ri2-execution` | The runtime with a store per subdomain, the component checks, the web interface, the mail client, and the encrypted link between members |
| `.github` | The organization's shell: README, architecture and instance history |

### Change requests

This instance starts each domain's sequence again. Each `CR_0` states the whole domain, so the numbers below do not continue those of
instance 9.

| Member | Change requests | Releases |
|---|---|---|
| `web_contacts` | `CR_0` the mail path, `CR_1` the wallet and shop paths | 0 and 1 |
| `web_mail_client` | `CR_0` | 0 |
| `web_wallet` | `CR_0` | 0 |
| `web_shop` | `CR_0` | 0 |
| `web_fun` | `CR_0` | 0 |

The federation seals two manifest versions. Version 0 joins `web_contacts` and `web_mail_client`. Version 1 joins all four members,
under four authorities. `web_fun` runs on its own.

### Snapshots

The clean run writes each identity to `snapshots/names.json`. An identity covers the bytes of the snapshot's root, which lists the
digest of every leaf. The count takes in leaves and projections.

| Snapshot | Identity | Leaves |
|---|---|---|
| `signed_federated.0:behavior` | `534afc083d18e82934cdca88a659660b5826c0bd615b69f4a7fbb91bb11755c3` | 135 |
| `signed_federated.0:binding` | `b282e99a7f2bf71935785b1f4bc288d079c5fea0424b9db50141357a1a9724bb` | 144 |
| `signed_federated.0:policy` | `ad649286c96e470d1d014b9ed033decb049882b32db2e01994ccee0458670631` | 101 |
| `web_contacts.0@signed_federated.0:behavior` | `8b8a194bc541be10fedd421fc3baf9cd52d0e257be31ab6ea0fbf6d8a1847524` | 205 |
| `web_contacts.0@signed_federated.0:binding` | `f5fb1bb506f08dcf033f4a3bc46833c3e408af26d8cf539b3549eca1824e91ca` | 221 |
| `web_contacts.0@signed_federated.0:policy` | `ef4bde04401fb4d5f15fdb3c1721bc198dec25bc6522c97f6665fe63fb72e7dd` | 149 |
| `web_contacts.1@signed_federated.0:behavior` | `68feef02ac1ceba8c31c85287d4d6867929fb1edee7fb7a6e51047efca0f97a5` | 256 |
| `web_contacts.1@signed_federated.0:binding` | `4ae620fe5cab14ffa5dd428fde94d5877e4d668af0fcce7d701616334d64fc11` | 285 |
| `web_contacts.1@signed_federated.0:policy` | `1c9bce0bf3cae790dc213b35ef4f300daea818f34fba34ef919c6e904abdeb4d` | 150 |
| `web_fun.0@signed_federated.0:behavior` | `4d08f6d78a0e958a9da05de221883a8d7de03bfd4f8d36fea10c41c6be8fd8f7` | 158 |
| `web_fun.0@signed_federated.0:binding` | `f1a3d97a326fb15fa59e3e801d83d1088649d24d6e4fcf134203ea7e25b8bd59` | 164 |
| `web_fun.0@signed_federated.0:policy` | `703d9540d1e265cc6aaa3d4fe194871c38b449d3082fef74867e573ac1e34c8c` | 148 |
| `web_mail_client.0@signed_federated.0:behavior` | `a575155b791515d3e8a05dc28572e07ee3e2aff3c79b8618ba2848ba674f3881` | 186 |
| `web_mail_client.0@signed_federated.0:binding` | `83ae47b408f96774fdde4cd470b07643d4aa60acd7f22b9533d3ccc0ad4b272b` | 203 |
| `web_mail_client.0@signed_federated.0:policy` | `1a5a80a055a6c0763a34671c206b0a9661d3e45fe50a97f57f93ea167e8b6883` | 148 |
| `web_shop.0@signed_federated.0:behavior` | `b992ba0e825ea626ee29905a7099d084e5b0d9bd3e030774a1bfd57254d56f8a` | 211 |
| `web_shop.0@signed_federated.0:binding` | `588f4278ea041d642f306f22fbac13b8dece9bb1c074496526d22283192369f2` | 228 |
| `web_shop.0@signed_federated.0:policy` | `56cdd8be2abf0763db3e7fe28335293d1d68545e5ec25cecbaff0dc19f3f6d24` | 152 |
| `web_wallet.0@signed_federated.0:behavior` | `c16388440431583285747cb2f13462d86d7968daa14f5ccc36be75af6f5912de` | 196 |
| `web_wallet.0@signed_federated.0:binding` | `63c0e38e2a5e60618ea1e2850da96eb7d1d53349028a15ebda96abad1f7361cb` | 208 |
| `web_wallet.0@signed_federated.0:policy` | `062d4989429ed8cde60d509d81d6daa2fecc0b03760e37d1ffe35ae8fa36fad6` | 151 |
| `web.0@signed_federated.0:manifest` | `52b131fbdcc406919f47ba7d0d509bdd1fff86e31f9a159e746d8c0ff5244bd6` | 146 |
| `web.1@signed_federated.0:manifest` | `324b40e9f54da799b78425ac7ed4db1bd1711f6a4e830bfa644e661ca66120f1` | 147 |

### Components

| Component | Digest |
|---|---|
| `platform::PBCS_KEYED_HASH` | `d881caf43098505a545e3f24357bdbdf4e722d35c8bd6d7bd6c1b1a9aae00db3` |
| `platform::PBCS_MUTATE_EXTERNAL` | `5794ee1d3684b11f43072a555f7af6d300dc05112622df0b3cb383d2c36453e4` |
| `platform::PBCS_OBSERVE_EXTERNAL` | `2617278e34ab5ed13edee072fcb665d2db04a05beaa6786808e0e74415a7bb3b` |
| `web_fun::DBCS_APPEND_THE_RUN` | `d89c02281ef98b86bdbc0d353f926683a5e70bf9e92a2374fce76a9c3984757b` |
| `web_fun::DBCT_WORK_OUT_THE_SEQUENCE` | `4158e599f5067b487345f475349d0e91f556ec15ef34e48c429b9936ddeaa552` |
| `web_mail_client::DBCS_LIST_INBOX` | `7fb40586e846a9af43b2d56b20964ba51c8914cca6cb4f37f4535fa81d7c55ec` |
| `web_mail_client::DBCS_MARK_MESSAGE` | `30035848f7bfbf979d5f5f0c0a8c11f6cfdd5cd71971fa3cb75aa252f07c45f5` |
| `web_mail_client::DBCS_OPEN_MESSAGE` | `4b1d0ff37aa342acd3058a4ec72ec320a39e42181556dfa5716d6d6641dfe163` |
| `web_mail_client::DBCS_SEND_MESSAGE` | `206ed56fd2987c7d33aac69e4207e95ffc5f12a5d514f938cc87413933d6507f` |
| `web_mail_client::DBCS_SEND_NOTICE` | `a3cdf0f59770caa3754c5c2f710ba252504a87b2e51fe64029b7d2ecd92af3f4` |

### Standard

The constitutions restate revision `v2` of the Open PGC Standard: the tag `v2` of its repository, archived as
[10.5281/zenodo.25702150](https://doi.org/10.5281/zenodo.25702150).

### Conformance

`conform.sh --clean` passes **114 of 114 checks** in about five minutes. The suite exercises the platform, all five domains, the
`web` federation in one process and over the link, on one node and on two, the web interface with sign-in by link, and two test change
requests on a copy of web_contacts.

It runs 697 behavior cases. Each of the 77 laws refuses at least one planted defect, and RI-2 refuses all 127 planted defects of the
domains and the federation. A run case notices each of 69 removed rules. Runtime mutants are not exercised.

Of the model's 122 rules, 106 hold, 10 hold in part and 6 wait.

### Deferred work

- **Requirements that wait.** 21 rows name what they wait for. Most need a second platform, a second runtime or a feature that no
  domain uses yet. So RI-2 makes no claim of full conformance to `v2`.
- **Two machines.** The regression runs both nodes on one machine. No tool moves a member from one node to another.
- **Pages from another machine.** A node shows its pages on its own machine alone, because they carry no encryption.
- **A governed exit.** No member has left the federation.
- **Proofs.** One rule has a checked proof. Tests alone support the delivery and the order of events.

---

## Instance 11

`instance-11` · The first instance published with a citation. It changes documents only

Instance 11 runs exactly as instance 10 does. Every program, artifact, case and snapshot identity stays the same. The
snapshot, component and conformance tables of instance 10 hold for it, and so does the list of deferred work.

### Archive

Zenodo archives all seven repositories as one record: [10.5281/zenodo.25704753](https://doi.org/10.5281/zenodo.25704753).

### What changed

| Repository | Change |
|---|---|
| `.github` | The organization's front page, `CITATION.cff`, two corrections in `ARCHITECTURE.md`, and this record |
| `pgc-ri2-transformation` | The runbook, the roadmap and the release guide name the current instance and branch |
| The other five | Nothing |

### Standard

The constitutions still restate revision `v2` of the Open PGC Standard, archived as
[10.5281/zenodo.25702150](https://doi.org/10.5281/zenodo.25702150).

### Conformance

A stranger's setup was tested with the commands on the front page: an empty folder, no login and new keys.
`conform.sh --clean` passed **114 of 114 checks**, and all 23 snapshot identities matched instance 10. The test ran on macOS
with Apple silicon. No other system has been tested.

---

## Instance 12

`instance-12` · The source of the PyPI packages, version `12.0.0`

Instance 12 adds what turns RI-2 into packages that pip installs. RI-2 itself runs exactly as instances 10 and 11 do. Every
artifact, case, component and snapshot identity stays the same. The snapshot, component and conformance tables of instance 10
hold for it, and so does the list of deferred work.

### What changed

| Repository | Change |
|---|---|
| `pgc-ri2-transformation` | `install/`, the package `pgc-ri2` with its command; `tools/release/build_packages.py`, which builds all seven packages; `doc/PYPI_PACKAGES.md`; a `pyproject.toml` |
| `pgc-ri2-platforms`, `pgc-ri2-conformance` | A `pyproject.toml` |
| `pgc-ri2-construction`, `pgc-ri2-snapshot`, `pgc-ri2-execution` | A `pyproject.toml`, a `setup.py`, and `python/`, which starts the compiled programs |
| `.github` | The front page shows the installation with pip, and this record |

### Packages

`pip install pgc-ri2` installs all seven packages at one version, the instance number. `pgc-ri2 verify` seals RI-2 again on the
person's machine and compares each identity with the published one. `pgc-ri2 demo` serves the federation `web`. The packages
run on macOS 11 or later, on Apple silicon.

### Standard

The constitutions still restate revision `v2` of the Open PGC Standard, archived as
[10.5281/zenodo.25702150](https://doi.org/10.5281/zenodo.25702150).

### Conformance

`conform.sh --clean` passed **114 of 114 checks** from the committed files, and all 23 snapshot identities matched instance 10. A trial
build of the packages, installed in an empty environment with no Rust, sealed the same 23 identities. Both ran on macOS with
Apple silicon. No other system has been tested.

---

## Instance 13

`instance-13` · Every domain is written as rules, in its change requests

An owner now answers questions in plain words and approves the rules below them. A machine builds the domain from the rules
alone, and works out every test case twice: once from the rules, and once on the engine. RI-2 holds no other way to write a
domain. `pgc-ri2-transformation/doc/WRITING_A_DOMAIN.md` gives the process.

### What changed since instance 12

| Change | Decisions |
|---|---|
| A domain is written as rules, in ten categories, in a parent and one child for each workflow. The contracts, translations and domain ledgers are gone | D214 to D216 |
| A workflow holds everything that belongs to it alone, under reserved codes, and each component has one artifact | D206, D212 |
| The platform declares the format of its stores, JSON files by default | D207 |
| A person proves a new email address before it counts | D209 |
| The platform asks whose record it is first, takes a blank entry as left out, and notices a removed store file | D210, D211 |
| A list keeps the order and the comparison that its change request states | D213 |
| The inspector shows every rule of a domain, and the artifacts that came from it | D215 |

### What it holds

| Repository | Holds |
|---|---|
| `pgc-ri2-transformation` | The generator of every domain, the platform's and the federation's tools, the shared catalogs with the ten categories of rules and the 122 rules of the model, the documents about RI-2, and `proofs/` |
| `pgc-ri2-platforms` | The shared registry, with 52 kinds and 27 constitutions, and the dossiers of `signed_federated` and `local_unsigned`. `local_unsigned` is an example, and nothing runs on it |
| `pgc-ri2-conformance` | Five domains with their change requests, the `web` federation's two manifest versions, two deployment files, the cast, scenarios, planted defects, the release test and the conformance runner |
| `pgc-ri2-construction` | Admission, sealing, signing, acceptance and the federation checks |
| `pgc-ri2-snapshot` | The snapshot format, the inspector and the condition language |
| `pgc-ri2-execution` | The runtime, the component checks, the web interface, the mail client, and the encrypted link between members |
| `.github` | The organization's shell: README, architecture and instance history |

### Change requests

This instance writes each domain's change requests again, as rules (D214). The numbers below do not continue those of instance 12, so
a store that ran an earlier instance starts again.

| Member | Change requests | Releases |
|---|---|---|
| `web_contacts` | `CR_0` the mail path, `CR_1` the wallet and shop paths | 0 and 1 |
| `web_mail_client` | `CR_0` | 0 |
| `web_wallet` | `CR_0` | 0 |
| `web_shop` | `CR_0` | 0 |
| `web_fun` | `CR_0` | 0 |

The federation seals two manifest versions. Version 0 joins `web_contacts` and `web_mail_client`. Version 1 joins all four members,
under four authorities. `web_fun` runs on its own.

### Snapshots

The clean run writes each identity to `snapshots/names.json`. An identity covers the bytes of the snapshot's root, which lists the
digest of every leaf. The count takes in leaves and projections.

| Snapshot | Identity | Leaves |
|---|---|---|
| `signed_federated.0:behavior` | `6ba09802d1957747587f92eb9cdd81f9336bbaed910cf88d6f13dd8e4b153eed` | 130 |
| `signed_federated.0:binding` | `8b710660969e2e63599535acdd06ab5ff76d3af79018ce990b5abac1b9a3858a` | 139 |
| `signed_federated.0:policy` | `d9c24c177ae32be70514290cc432bf16352af043db4a1e269e11ae58395b6040` | 96 |
| `web_contacts.0@signed_federated.0:behavior` | `54a4ddc60d6149933ee039711fd3f72e8134e19c9103a3455115bafc1ea90eb2` | 163 |
| `web_contacts.0@signed_federated.0:binding` | `c1436a5e83cf37ddc56c4794b8b5231056dfa49601efd9c77b48b7317f99bc29` | 167 |
| `web_contacts.0@signed_federated.0:policy` | `9ca050ace7263ff5793b6f4d3b4a6740f0f44615b4b6e498e8138e95367a419c` | 144 |
| `web_contacts.1@signed_federated.0:behavior` | `0620679f8f19c069d7dd2dd74c99806932110da15076127cb7f83e9a16c979a9` | 179 |
| `web_contacts.1@signed_federated.0:binding` | `82a6810130a3a48ae7237fc3fc89a070123a68910959d8dc66d44b5bb402937b` | 185 |
| `web_contacts.1@signed_federated.0:policy` | `7f787b98a864e6f1ddf4a20155905f982033de4081ab764dbea9ae7aa2fc1dd8` | 145 |
| `web_fun.0@signed_federated.0:behavior` | `4b0350e15705619f6cf184185b555a89e1a307ae7ecf848b68165f9a9bf0fe01` | 147 |
| `web_fun.0@signed_federated.0:binding` | `38aa466bec71c0d86098f2eae9d3462c80b2751651a6a3fd38440bd881b2b18e` | 152 |
| `web_fun.0@signed_federated.0:policy` | `f7d5708c7857d1d94540e1348dc296cdb3d93a5eda05dab3afad61945d5ea495` | 143 |
| `web_mail_client.0@signed_federated.0:behavior` | `8eb7e8a8f51993db7ccf26c1cd64e61eaa69714d4a7bcfc1dbb0cc5ae4a07e43` | 157 |
| `web_mail_client.0@signed_federated.0:binding` | `c13c586598e79223e0078985d359c875503c70fe5927d14599548359c1eb4fe9` | 169 |
| `web_mail_client.0@signed_federated.0:policy` | `0b0fac4bc43176867065904b3b24c54a88e926fc507ed4adca7aaa9db35fc834` | 143 |
| `web_shop.0@signed_federated.0:behavior` | `8cf6ed67965bde966565af2cfadb943578f5cdcd5bfd9539a1cbeb4f0da74306` | 165 |
| `web_shop.0@signed_federated.0:binding` | `f651ebca4f38dcbe2cf2c0a1b3e0c274fbcb659e799c2246500f50331bdd6197` | 169 |
| `web_shop.0@signed_federated.0:policy` | `813c0c4ff507c0443626c7a5a7425fa6b3b7b9fe0e774847e38401d394f2524a` | 147 |
| `web_wallet.0@signed_federated.0:behavior` | `b5131a678db2cbc3a56a437104d1e12978aa54bbe56b3a5188a5155b616110bc` | 160 |
| `web_wallet.0@signed_federated.0:binding` | `5c2c7458b42afc3bdc5082367ee52167680bead367a8ff3b1a8cc47facea4027` | 163 |
| `web_wallet.0@signed_federated.0:policy` | `3296d7a9284e7701bcd97764e0b4ebcc8d5243faed352bd465a7b676b3a3c8e3` | 146 |
| `web.0@signed_federated.0:manifest` | `eb0b06df9b17540cf14f60d33e6b44153b606a19be78f139cd22b44bcee75519` | 141 |
| `web.1@signed_federated.0:manifest` | `cdf3f3c6188e7fba16ea7c40cd54144bb73552a81908bfe2fb64d7c631f6dfcf` | 142 |

### Components

| Component | Digest |
|---|---|
| `platform::PBCS_KEYED_HASH` | `d881caf43098505a545e3f24357bdbdf4e722d35c8bd6d7bd6c1b1a9aae00db3` |
| `platform::PBCS_MUTATE_EXTERNAL` | `5794ee1d3684b11f43072a555f7af6d300dc05112622df0b3cb383d2c36453e4` |
| `platform::PBCS_OBSERVE_EXTERNAL` | `2617278e34ab5ed13edee072fcb665d2db04a05beaa6786808e0e74415a7bb3b` |
| `web_fun::DBCS_COMPUTE_SEQUENCE` | `5307db8d66c4051ad39325369ce4dfdaaaa64d79d8a6f5e147158573e7a1e331` |
| `web_fun::DBCT_SEQUENCE` | `d3a93a0af31b6a6695b2262eca447f0851ce7905a3104d17baaf4be88a70473d` |
| `web_mail_client::DBCS_LIST_INBOX` | `55a6c45a414044f4c227874d26695313aa4c21e2ed9e06eb1647b06ea273fb69` |
| `web_mail_client::DBCS_MARK_MESSAGE` | `8d9930e22f0d84d09e4150cd86cc84de101659a57c02dc34b32c778e7f3e210f` |
| `web_mail_client::DBCS_OPEN_MESSAGE` | `e44e86fea363a69ce5d1f58748dc71bb19ae259540242e9126b357f9e4dde347` |
| `web_mail_client::DBCS_SEND_MESSAGE` | `21ae2007496b4f75df0f9e258c42fa847786ab453b1f7aa6daeaee1421212c27` |
| `web_mail_client::DBCS_SEND_NOTICE` | `02ad9cea208f58f9f5dc055b2fbce71fc3bbaf191d91a0224f7ac4a59cbce020` |

### Packages

Instance 13 has no PyPI packages. `pip install pgc-ri2` installs instance 12.

### Standard

The constitutions still restate revision `v2` of the Open PGC Standard, archived as
[10.5281/zenodo.25702150](https://doi.org/10.5281/zenodo.25702150).

### Conformance

`conform.sh --clean` passes **126 of 126 checks** in about five minutes, on macOS with Apple silicon. No other system has been tested.

It runs 730 behavior cases. Each of the 78 laws refuses at least one planted defect, and RI-2 notices all 309 planted defects of the
domains and the federation. Runtime mutants are not exercised.

Of the model's 122 rules, 106 hold, 10 hold in part and 6 wait.

### Deferred work

The list of instance 10 still holds. Instance 13 adds two items:

- **Who began a run, across members.** When another member's request or reply starts a run, the event it announces leaves out who began
  it and its correlation. The regression counts these events.
- **Taking a rule away.** A later change request can add or replace a rule, and cannot remove one.

---

## Instance 14

`instance-14` · A platform you can read, and rules whose approval you can check

Seven questions about a run now organize the platform, and it declares only what a program obeys or what somebody relies on. Each
authority names the role that accepts for it. The owner signs who approves a domain's rules, and that person signs the rules, so
anyone who has the owner's public key can check both.

### What changed since instance 13

| Change | Decisions |
|---|---|
| Seven concerns organize the platform. A generated map and a page of the inspector show them | D225, D229 |
| One artifact says how the platform runs, in place of nine kinds | D226 |
| The platform and its profile declare only what RI-2 keeps, and a check refuses a false promise | D227, D228 |
| One plain sentence and one refused example explain each condition of the platform | D222 |
| Each authority names the role that accepts for it. The platform keeps who holds the role, and no seal names a person | D230, D232 |
| The owner signs which key approves a domain's rules, and that key signs each change's rules | D233, D234 |
| The inspector shows who may change the rules, on a page of its own | D231 |
| A domain's shared rule stands once, similar workflows share one text, and every business decision stands in the rules | D217 to D219 |
| The information model comes first, and states each record's moves | D224 |
| Every event names who began its run, across members too | D220 |
| The generator knows no algorithm and no outside system. Somebody writes an algorithm beside the change request | D221 |
| The web page draws a list of whole numbers as a graph | D223 |

### What it holds

| Repository | Holds |
|---|---|
| `pgc-ri2-transformation` | The generator of every domain, the signed approvals, the platform's and the federation's tools, the shared catalogs with the ten categories of rules, the seven concerns and the 122 rules of the model, the documents about RI-2, and `proofs/` |
| `pgc-ri2-platforms` | The shared registry, with 44 kinds and 27 constitutions, the owner's public key, the platform map, the explanation of each condition, and the dossiers of `signed_federated` and `local_unsigned`. `local_unsigned` is an example, and nothing runs on it |
| `pgc-ri2-conformance` | Five domains with their change requests and signed approvals, the `web` federation's two manifest versions, two deployment files, the cast, scenarios, planted defects, the release test and the conformance runner |
| `pgc-ri2-construction` | Admission, sealing, signing, acceptance and the federation checks |
| `pgc-ri2-snapshot` | The snapshot format, the inspector with its Concerns, Authorization and Authority pages, and the condition language |
| `pgc-ri2-execution` | The runtime, the record of who holds each accepting role, the component checks, the web interface, the mail client, and the encrypted link between members |
| `.github` | The organization's shell: README, architecture and instance history |

### Change requests

| Member | Change requests | Releases |
|---|---|---|
| `web_contacts` | `CR_0` the mail path, `CR_1` the wallet and shop paths | 0 and 1 |
| `web_mail_client` | `CR_0` | 0 |
| `web_wallet` | `CR_0` | 0 |
| `web_shop` | `CR_0` | 0 |
| `web_fun` | `CR_0` | 0 |

The numbers stay those of instance 13. The platform's genesis changed, so every release has a new identity, and a store that ran
instance 13 starts again.

### Snapshots

The clean run writes each identity to `snapshots/names.json`. An identity covers the bytes of the snapshot's root, which lists the
digest of every leaf. The count takes in leaves and projections.

| Snapshot | Identity | Leaves |
|---|---|---|
| `signed_federated.0:behavior` | `946178bc3d5b650cf9a82b18bd55711d45c2148f89353f92fa33399ec3b4b63b` | 114 |
| `signed_federated.0:binding` | `f36b64ae7b7090b8998eaf7c61add80d823540547af849c2399c24e4d192b4d4` | 123 |
| `signed_federated.0:policy` | `c60e4695b4faec54d01d454a7a493815f001c85b05ec0fde38499868305813f2` | 88 |
| `web_contacts.0@signed_federated.0:behavior` | `771a6e7ba5cd09a0288372f5179243cf9a2b5b9f31f527880421579b8785e008` | 147 |
| `web_contacts.0@signed_federated.0:binding` | `af479f46d0cc864b97af60b142d301e3ee8bca3609c775ac219ade5aeee336d6` | 151 |
| `web_contacts.0@signed_federated.0:policy` | `5f0d5bbfc38ceaa4cfa37ca7e0fb42c224b7940ddbb8210216cfb81260b5f94a` | 128 |
| `web_contacts.1@signed_federated.0:behavior` | `df5da49a2117a3ae425579fc46dca4124671e7492c3e02cba4fe70db15cde0a9` | 163 |
| `web_contacts.1@signed_federated.0:binding` | `7cc1071c55e5f0a9ead54eca1c4581bc0647a78e52dcac2cb65d1764b07b7626` | 169 |
| `web_contacts.1@signed_federated.0:policy` | `3d89344ba2e64b47af7d38589f4b68990eb969e0e148ca111a7613e5919d3ca7` | 129 |
| `web_fun.0@signed_federated.0:behavior` | `35b90b031e0082d8dcf3fd203e9c189135847acf22a918d75deb4d43c4b03c7b` | 131 |
| `web_fun.0@signed_federated.0:binding` | `036dcae2f6bc588f0cf72890e3c49a241fc7e6acd37625a4e406fe973544c627` | 136 |
| `web_fun.0@signed_federated.0:policy` | `e5b5e01a1b6cd927040779ec2e715f6896b1db6ed4d7cbbb383d6145e60de5f8` | 127 |
| `web_mail_client.0@signed_federated.0:behavior` | `70a3ff6661acb897662e19293dcfd29ffd5fa6c1850b8783d1e7cdb5390125e4` | 141 |
| `web_mail_client.0@signed_federated.0:binding` | `c0e2bde3c6a64f135b27b0118f4ba9c2a00b0747a02d98a57692b1cb139e7cde` | 153 |
| `web_mail_client.0@signed_federated.0:policy` | `0138b141943008977e32d2858e0ec8345ffae6fa54ebc51d81979ae9b17662f9` | 127 |
| `web_shop.0@signed_federated.0:behavior` | `bca9fc4e5e83915c51c17d65ebf29f1d3b1bdb71457c831872eab3e01e21d451` | 149 |
| `web_shop.0@signed_federated.0:binding` | `a2d25f75b87068aef85c2038fae42bb260e2f75ab33076dfb007b3c485087eab` | 153 |
| `web_shop.0@signed_federated.0:policy` | `ef08fecfa07ca55a09fed2cc6d67706008a967381580ef88fe4e94b104394f4b` | 131 |
| `web_wallet.0@signed_federated.0:behavior` | `7e2bb81405549efd922b90825e5333a20bf6bcdb5974118395a71ee0ba7d8e70` | 144 |
| `web_wallet.0@signed_federated.0:binding` | `9579f67a713df2025262f18f8609c6bc2aed580ab69769207ed8c6dea563bf8d` | 147 |
| `web_wallet.0@signed_federated.0:policy` | `d787180110ece109324e3370e45f53c0a3daf6aa2989e5f6b9b7b2582ea23286` | 130 |
| `web.0@signed_federated.0:manifest` | `2f637af74183cea027fdc65978a34afb1d94a18b1b0dc25a448d79034769d8e5` | 125 |
| `web.1@signed_federated.0:manifest` | `02bf80508c39252764d6ea63e0a014f44215c938e8fe07b2f44f37ef3db6017e` | 126 |

### Components

| Component | Digest |
|---|---|
| `platform::PBCS_KEYED_HASH` | `d881caf43098505a545e3f24357bdbdf4e722d35c8bd6d7bd6c1b1a9aae00db3` |
| `platform::PBCS_MUTATE_EXTERNAL` | `5794ee1d3684b11f43072a555f7af6d300dc05112622df0b3cb383d2c36453e4` |
| `platform::PBCS_OBSERVE_EXTERNAL` | `2617278e34ab5ed13edee072fcb665d2db04a05beaa6786808e0e74415a7bb3b` |
| `web_fun::DBCS_COMPUTE_SEQUENCE` | `5307db8d66c4051ad39325369ce4dfdaaaa64d79d8a6f5e147158573e7a1e331` |
| `web_fun::DBCT_SEQUENCE` | `86fad427ccb13a496693cd6de1732c2197a6894747386d7fd52e6ea06c5a26ba` |
| `web_mail_client::DBCS_LIST_INBOX` | `55a6c45a414044f4c227874d26695313aa4c21e2ed9e06eb1647b06ea273fb69` |
| `web_mail_client::DBCS_MARK_MESSAGE` | `8d9930e22f0d84d09e4150cd86cc84de101659a57c02dc34b32c778e7f3e210f` |
| `web_mail_client::DBCS_OPEN_MESSAGE` | `e44e86fea363a69ce5d1f58748dc71bb19ae259540242e9126b357f9e4dde347` |
| `web_mail_client::DBCS_SEND_MESSAGE` | `21ae2007496b4f75df0f9e258c42fa847786ab453b1f7aa6daeaee1421212c27` |
| `web_mail_client::DBCS_SEND_NOTICE` | `02ad9cea208f58f9f5dc055b2fbce71fc3bbaf191d91a0224f7ac4a59cbce020` |

### Packages

Instance 14 has no PyPI packages. `pip install pgc-ri2` installs instance 12.

### Standard

The constitutions still restate revision `v2` of the Open PGC Standard, archived as
[10.5281/zenodo.25702150](https://doi.org/10.5281/zenodo.25702150).

### Conformance

`conform.sh --clean` passes **134 of 134 checks** in about five minutes, on macOS with Apple silicon. No other system has been tested.

It runs 730 behavior cases. Each of the 79 laws refuses at least one planted defect, and RI-2 notices all 336 planted defects of the
domains and the federation. Runtime mutants are not exercised.

Of the model's 122 rules, 106 hold, 10 hold in part and 6 wait.

### Deferred work

The list of instance 10 still holds, and a later change request still cannot take a rule away. Instance 14 adds three items:

- **Signatures beyond a domain's rules.** No change to a platform or a federation carries one, and nobody signs a sealed release as
  its acceptor. That waits until a second person holds a role.
- **One person, two records.** Nothing compares the holder of the key that approves a domain's rules with the person whom the platform
  keeps in that role.
- **The life of a key.** Replacing the owner's key, withdrawing a key before its successor, and keys in hardware belong to a
  production system.
