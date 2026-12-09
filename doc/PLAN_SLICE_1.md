# Plan: Slice 1 — Atoms and Modules Inside a Domain

Working plan. Delete it when slice 1 closes.

## 1. Goal

- Modules, laws M1 to M6, declared reads, references, owned members and D-77 work in RI-2.
- `collatz_conjecture` proves the plumbing with one module.
- `web_wallet` proves two modules: identity and wallet, aligned with Ethereum.
- `crypto_wallet` is deleted after its regression coverage moves to `web_wallet`.
- `address_book` and `book_library` meet D-77.

**Done when:**
- `regression.sh --clean` passes;
- each new law has a planted defect that is refused;
- `web_wallet` runs every case as two modules.

## 2. Steps

| # | Step | Repositories |
|---|---|---|
| 1 | Platform: module kind `DPMD`, `module` fields, laws M1 to M6, `reads`, reference fields, owned-members rule. One genesis reseal (D19) | platforms, transformation, construction, snapshot, execution |
| 2 | Tools: ledger module question with a one-module default; generators write modules and `reads`; inspector atom view | transformation, snapshot |
| 3 | `collatz_conjecture`: regenerate with its default module. Proves the plumbing | domains |
| 4 | `web_wallet` CR_0 redesign: the identity module (section 3) | domains |
| 5 | `web_wallet` CR_1: the wallet module. First cross-module read | domains |
| 6 | Move `crypto_wallet`'s coverage to `web_wallet` (section 4) | .github, domains |
| 7 | Delete `crypto_wallet`: folder, regression, runbook, docs | domains, .github, transformation |
| 8 | `address_book`: one event per operation. `book_library`: one event for its three-event atom | domains |
| 9 | Turn on the D-77 law, with its planted defect | platforms, transformation |
| 10 | Docs: D-numbers in the design, runbook, architecture files | all |

Steps 1 to 3 run first. The D-77 law waits for step 9, so `crypto_wallet`, `address_book` and
`book_library` keep building until then.

## 3. web_wallet: proposed design

### 3.1 Modules

| Module | Record types | Atoms | CR |
|---|---|---|---|
| identity | `user`, `email_fingerprint`, `issued_handle`; links `claims`, `holds_handle` | `register_user` | CR_0 |
| wallet | `wallet`, `eth_account`; link `holds_account` | `create_wallet`, `derive_account` | CR_1 |

### 3.2 Ethereum alignment

| Concept | Ethereum | web_wallet |
|---|---|---|
| Person | Not on chain | `identity::user`. Assigned id, names, email, handle |
| Wallet | Keys held by a wallet app (BIP-32/39/44) | `wallet::wallet`. One per user. References its `user` |
| Account | Address from the public key: last 20 bytes of keccak-256, EIP-55 checksum | `wallet::eth_account`. Address, derivation index `m/44'/60'/0'/0/i` |
| Balance, nonce, transactions | On chain | Out of scope. A later chain module |

### 3.3 What changes from today

- Today's `account` mixes identity and wallet: it is a user identified by an Ethereum-style address.
- The split renames it `user`, identified by an assigned id.
- The Ethereum address moves to `eth_account` in the wallet module.
- `create_wallet` reads `identity::user`. This is the first cross-module read.
- `wallet` references `user`, unique within the service: one wallet per user.

### 3.4 Owner decisions (agreed)

| # | Decision |
|---|---|
| D1 | The user supplies a public key. Business custody waits for a platform key door |
| D2 | No KYC before a wallet in slice 1. KYC is its own CR later |
| D3 | `account` becomes `user`. "Account" means an Ethereum address |
| D4 | One wallet per user. Many accounts per wallet |
| D5 | CR_0 changes in place. The owner re-signs it |

## 4. Coverage that moves from crypto_wallet

| Check today (crypto_wallet) | New home (web_wallet) |
|---|---|
| First release, then a CR built on it | CR_0, then CR_1 |
| A transform a developer wrote, checked against run cases | `derive_account`'s address transform (keccak-256, EIP-55) |
| Planted transform modules caught at run time | Planted defects of the address transform |
| Rebase of a CR onto its predecessor | CR_1 rebase |
| A CR that removes an event, and the refused removals | A CR_2 test copy that removes an event |
| Release tag; one successor per chain | The CR_1 release |
| Promotion to the signed platform | CR_0 promoted to `signed_federated` |
| Ledger defects: computations, finds, one-to-one links, patterns | `web_wallet` ledger defects |

Each check keeps its meaning. Its counts change to `web_wallet`'s.

## 5. Risks

| Risk | Control |
|---|---|
| A coverage gap while checks move | Delete `crypto_wallet` only after step 6 passes |
| Two genesis reseals in one slice | Step 9's law joins step 1's batch if steps 4 to 8 finish first |
| The owner's signed CRs | The owner signs `web_wallet` CR_0 and CR_1. The worker drafts them |
