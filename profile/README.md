# RI-2: a reference realization of the Open PGC Standard

RI-2 shows, end to end, how a system runs only what people declared and accepted, and leaves a record of every
decision it makes. It follows revision `v2` of the
[Open Protocol-Governed Computing Standard](https://github.com/protocol-governed-computing-standards/standards).

> First write down what must be done, in artifacts people can read. Then build the machines that compile and run it.

## How it works

1. **People declare.** An owner approves rules that state what a domain must do, and signs the approval. Tools turn the
   rules into artifacts that people can read.
2. **Construction judges.** It admits or refuses the artifacts, and seals what it admits into a snapshot. The same
   artifacts always give the same snapshot identity.
3. **The runtime executes.** It runs only what the sealed snapshot declares, and records each run, refusals included.

RI-2 proves this on five small domains. Four of them, contacts, mail, wallet and shop, work together as a federation
under four separate authorities.

## Start here

| To | Read |
|---|---|
| Meet the idea through one small shop | [A Gentle Introduction](https://github.com/protocol-governed-computing-standards/standards/blob/main/spec/0b_gentle_introduction.md), in the standard |
| See how the repositories fit together | [Architecture](https://github.com/protocol-governed-computing-ri2/.github/blob/main/ARCHITECTURE.md) |
| See the whole platform on one page | [Platform map](https://github.com/protocol-governed-computing-ri2/pgc-ri2-platforms/blob/main/PLATFORM_MAP.md) |
| Run every command | [Runbook](https://github.com/protocol-governed-computing-ri2/pgc-ri2-transformation/blob/main/doc/RUNBOOK.md) |
| Check your result against the published identities | [Instances](https://github.com/protocol-governed-computing-ri2/.github/blob/main/INSTANCES.md) |

## Try it

On a Mac with Apple silicon and Python 3.10 or later, install RI-2 with pip:

```sh
pip install pgc-ri2
pgc-ri2 verify
pgc-ri2 demo
```

`verify` seals RI-2 again on your machine and compares every snapshot identity with the published one. `demo` serves the four
domains at `http://127.0.0.1:7879/` for your browser. The packages hold instance 12. The repositories hold the newest instance,
and it has no packages yet.

## Build it from source

You need [Rust through rustup](https://rustup.rs) and Python 3.12. RI-2 has been tested on macOS with Apple silicon only.

```sh
mkdir -p ~/protocol-governed-computing-ri2 && cd ~/protocol-governed-computing-ri2
for r in .github pgc-ri2-transformation pgc-ri2-platforms pgc-ri2-conformance pgc-ri2-construction pgc-ri2-snapshot pgc-ri2-execution; do
  git clone https://github.com/protocol-governed-computing-ri2/$r.git
done
mkdir -p snapshots evidence component_cache data
python3.12 -m venv .venv && source .venv/bin/activate
bash pgc-ri2-conformance/conform.sh --clean
```

The last command builds everything and runs every check. After it passes, `bash pgc-ri2-conformance/testdrive.sh`
serves the four domains at `http://127.0.0.1:7879/` for your browser.

## The repositories

| Repository | Role |
|---|---|
| [`pgc-ri2-transformation`](https://github.com/protocol-governed-computing-ri2/pgc-ri2-transformation) | The tools that turn approved rules into artifacts, and the documents about RI-2 |
| [`pgc-ri2-platforms`](https://github.com/protocol-governed-computing-ri2/pgc-ri2-platforms) | The platform that every domain runs on |
| [`pgc-ri2-conformance`](https://github.com/protocol-governed-computing-ri2/pgc-ri2-conformance) | The five domains, the federation, and the regression |
| [`pgc-ri2-construction`](https://github.com/protocol-governed-computing-ri2/pgc-ri2-construction) | The program that admits, refuses and seals |
| [`pgc-ri2-snapshot`](https://github.com/protocol-governed-computing-ri2/pgc-ri2-snapshot) | The snapshot format, and the inspector that reads a snapshot |
| [`pgc-ri2-execution`](https://github.com/protocol-governed-computing-ri2/pgc-ri2-execution) | The runtime and the web interface |

## What RI-2 does not claim

- **RI-2 is not a product.** It is a small, complete system for research.
- **RI-2 makes no claim of full conformance to `v2`.** The instance record lists what still waits.
- **No run has used two machines.** The regression runs two nodes on one machine.

## Cite

Cite the instance you used. Zenodo archives instance 11 as [10.5281/zenodo.25704753](https://doi.org/10.5281/zenodo.25704753).
[`CITATION.cff`](https://github.com/protocol-governed-computing-ri2/.github/blob/main/CITATION.cff)
covers all seven repositories.

Apache-2.0.
