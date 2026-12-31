# .github

**RI-2 — what applies to every repository.**

This repository holds what describes RI-2 as a whole: how its repositories compose, and each instance
it has cut. It holds no content, no tool and no code that ships. The regression is
`pgc-ri2-conformance/conform.sh`, and the runbook is `pgc-ri2-transformation/doc/RUNBOOK.md`. [ARCHITECTURE.md](ARCHITECTURE.md) describes how the repositories compose.

```
the change requests and ledgers · the authored registry · the component source
        → conform.sh → every machine built, every proposal sealed, every case run
```

## Contents

| Path | Holds |
|---|---|
| `ARCHITECTURE.md` | How RI-2's repositories compose, and the rules every one of them follows |
| `INSTANCES.md` | Each instance: what it holds, its snapshot identities, its module digests and its regression result |
| `profile/README.md` | The organization's front page |
| `CITATION.cff` | How to cite RI-2: one citation for all seven repositories |

## Use

```sh
cd ~/protocol-governed-computing-ri2
bash pgc-ri2-conformance/conform.sh
bash pgc-ri2-conformance/conform.sh --clean
python3 -I pgc-ri2-transformation/tools/evidence/ri2_sloc.py
```

| Mode | Seals into | Use it |
|---|---|---|
| none | A scratch folder | Any time. It changes no live file |
| `--clean` | The live set, rebuilt from nothing | After a platform or domain change. It regenerates every generated file and compares it with its old bytes |

Each prints one line per section and exits 1 when any check fails.

## The repositories

| Repository | Role |
|---|---|
| `pgc-ri2-transformation` | rules and ledgers → artifacts and releases: the tools, the shared catalogs and the documents about RI-2 |
| `pgc-ri2-platforms` | every platform: its dossier, registry, components and proposals |
| `pgc-ri2-conformance` | the regression, every domain and the conformance federation: dossier, generated registry, components and proposals |
| `pgc-ri2-construction` | proposal → admitted, refused or sealed snapshot |
| `pgc-ri2-snapshot` | the snapshot format, the inspector and the condition language |
| `pgc-ri2-execution` | sealed snapshot → checked components and governed runs |

Each repository's `README.md` says how to build and use it, and its `ARCHITECTURE.md` says what it
owns. `pgc-ri2-transformation/doc/DECISIONS.md` holds every decision and its
reason, and `pgc-ri2-transformation/doc/ROADMAP.md` the open work.

## Branches and instances

Development happens on `dev/<N>` in every repository. When an instance is cut, `main` receives one
commit with the tree of `dev/<N>`, tagged `instance-<N>`, and development continues on `dev/<N+1>`.

## Licence

Apache-2.0. See [LICENSE](LICENSE) and [NOTICE](NOTICE).
