# Plan: Slice 1 — Atoms and Subdomains Inside a Domain

Working plan. Delete it when slice 1 closes.

## 1. Goal

- Subdomains, laws M1 to M6, declared reads, references, owned members and D-77 work in RI-2.
- `collatz_conjecture` proves the plumbing with one subdomain.
- `web_wallet` proves two subdomains: identity and wallet, aligned with Ethereum.
- `crypto_wallet` is deleted after its regression coverage moves to `web_wallet`.
- `address_book` and `book_library` meet D-77.

**Done when:**
- `regression.sh --clean` passes;
- each new law has a planted defect that is refused;
- `web_wallet` runs every case as two subdomains.

## 2. Steps

| # | Step | Repositories |
|---|---|---|
| 1 | Platform: subdomain kind `DPSD`, `subdomain` fields, laws M1 to M6, `reads`, reference fields, owned-members rule. One genesis reseal (D19) | platforms, transformation, construction, snapshot, execution |
| 2 | Tools: ledger subdomain question with a one-subdomain default; generators write subdomains and `reads`; inspector atom view | transformation, snapshot |
| 3 | `collatz_conjecture`: regenerate with its default subdomain. Proves the plumbing | domains |
| 3b | Rename `state/` to `data/`. Each domain gets sample requests in `verification/`, and `regression.sh --live` and `--clean` replay them into `data/<domain>/`, so its records stay on disk | execution, transformation, .github, domains |
| 4 | `web_wallet` CR_0 redesign: the identity subdomain (section 3) | domains |
| 5 | `web_wallet` CR_1: the wallet subdomain, `create_wallet`. First cross-subdomain read | domains |
| 6 | Move `crypto_wallet`'s coverage to `web_wallet` (section 4) | .github, domains |
| 7 | Delete `crypto_wallet`: folder, regression, runbook, docs | domains, .github, transformation |
| 8 | `address_book`: one event per operation. `book_library`: one event for its three-event atom | domains |
| 9 | Turn on the D-77 law, with its planted defect | platforms, transformation |
| 10 | Rename the WebAssembly unit from module to component. Docs: D-numbers in the design, runbook, architecture files | all |

Steps 1 to 3 land as one batch, with one genesis reseal. The D-77 law waits for step 9, so `crypto_wallet`, `address_book` and
`book_library` keep building until then.

## 3. web_wallet: proposed design

### 3.1 Subdomains

| Subdomain | Record types | Atoms | CR |
|---|---|---|---|
| identity | `user`, `email_fingerprint`, `issued_handle`; links `claims`, `holds_handle` | `register_user`, `accept_user`, `reject_user`, `list_users` | CR_0 |
| wallet | `wallet`, `eth_account`; link `holds_account` | `create_wallet` | CR_1 |

This keeps `crypto_wallet`'s shape: four identity atoms and one wallet atom.

### 3.2 KYC, lightweight

- A new user starts `registered`. A compliance officer signs off KYC: `accept_user` moves the user to
  `accepted`, and `reject_user` to `rejected`, with grounds.
- The sign-off is a ceremony for now. It checks only that the registration holds together: the
  user is `registered`, and a rejection gives grounds. A fuller KYC process is a later CR.
- `list_users` lets the officer see who waits for a sign-off.
- `create_wallet` reads `identity::user` and refuses unless the user is `accepted`. This is the
  first cross-subdomain read.

### 3.3 Ethereum alignment

| Concept | Ethereum | web_wallet |
|---|---|---|
| Person | Not on chain | `identity::user`. Assigned id, names, email, handle |
| Wallet | Keys held by a wallet app (BIP-32/39/44) | `wallet::wallet`. One per user. References its `user` |
| Account | Address from the public key: last 20 bytes of keccak-256, EIP-55 checksum | `wallet::eth_account`. Address, derivation index `m/44'/60'/0'/0/i` |
| Balance, nonce, transactions | On chain | Out of scope. A later chain subdomain |

### 3.4 What changes from today

- Today's `account` mixes identity and wallet: it is a user identified by an Ethereum-style address.
- The split renames it `user`, identified by an assigned id.
- The Ethereum address moves to `eth_account` in the wallet subdomain.
- `wallet` references `user`, unique within the service: one wallet per user.
- `create_wallet` also creates the wallet's first `eth_account`, index 0. A transform works out its
  address (keccak-256, EIP-55). More accounts per wallet wait for a later CR.

### 3.5 Owner decisions (agreed)

| # | Decision |
|---|---|
| D1 | The user supplies a public key. Business custody waits for a platform key door |
| D2 | Lightweight KYC in CR_0: a ceremonial sign-off that checks the registration holds together. A wallet needs an accepted user. Fuller KYC is a later CR |
| D3 | `account` becomes `user`. "Account" means an Ethereum address |
| D4 | One wallet per user. CR_1 creates its first account; more accounts wait |
| D5 | CR_0 changes in place. The owner re-signs it |

## 4. Coverage that moves from crypto_wallet

| Check today (crypto_wallet) | New home (web_wallet) |
|---|---|
| First release, then a CR built on it | CR_0, then CR_1 |
| A transform a developer wrote, checked against run cases | `create_wallet`'s address transform (keccak-256, EIP-55) |
| Planted transform modules caught at run time | Planted defects of the address transform |
| Rebase of a CR onto its predecessor | CR_1 rebase |
| A CR that removes an event, and the refused removals | A CR_2 test copy that removes the user-rejected event |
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
