# .github

**RI-2 — what applies to every repository.**

This repository holds the runbook for the whole of RI-2. The regression is `pgc-ri2-conformance/conform.sh`. It holds no content and
no code that ships. [ARCHITECTURE.md](ARCHITECTURE.md) describes how the repositories compose.

```
the ledgers · the authored registry · the component source
        → conform.sh → every machine built, every proposal sealed, every case run
```

## Contents

| Path | Holds |
|---|---|
| `ARCHITECTURE.md` | How RI-2's repositories compose, and the rules every one of them follows |
| `INSTANCES.md` | Each instance: what it holds, its snapshot identities, its module digests and its regression result |
| `process/RUNBOOK.md` | Every command: set up, build, check, look inside, run, release and cut an instance |
| `process/ri2_sloc.py` | How much of RI-2 is declared behavior and how much is code, per repository and layer |

## Use

```sh
cd ~/protocol-governed-computing-ri2
bash pgc-ri2-conformance/conform.sh
bash pgc-ri2-conformance/conform.sh --clean
python3 -I .github/process/ri2_sloc.py
```

| Mode | Seals into | Use it |
|---|---|---|
| none | A scratch folder | Any time. It changes no live file |
| `--live` | The live `snapshots/` and `evidence/` | To prove the committed proposals seal to the identities already there |
| `--clean` | The live set, rebuilt from nothing | After a platform or domain change. It regenerates every generated file and compares it with its old bytes |

Each prints one line per check and exits 1 when any check fails.

## The repositories

| Repository | Role |
|---|---|
| `pgc-ri2-transformation` | ledgers → artifacts and releases: the tools, the shared catalogs and the design documents |
| `pgc-ri2-platforms` | every platform: its dossier, registry, components and proposals |
| `pgc-ri2-conformance` | the regression, every domain and the conformance federation: dossier, generated registry, components and proposals |
| `pgc-ri2-construction` | proposal → admitted, refused or sealed snapshot |
| `pgc-ri2-snapshot` | the snapshot format, the inspector and the condition language |
| `pgc-ri2-execution` | sealed snapshot → checked components and governed runs |

Each repository's `README.md` says how to build and use it, and its `ARCHITECTURE.md` says what it
owns. `pgc-ri2-transformation/design/DESIGN.md` holds the whole design, with every decision and its
reason, and `pgc-ri2-transformation/doc/ROADMAP.md` the open work.

## Branches and instances

Development happens on `dev/<N>` in every repository. When an instance is cut, `main` receives one
commit with the tree of `dev/<N>`, tagged `instance-<N>`, and development continues on `dev/<N+1>`.
