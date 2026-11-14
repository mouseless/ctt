# Plan

The item in progress, from the language maturization milestone of
[ROADMAP.md](ROADMAP.md).

**Pick up here:** the findings, the item's last task.

## ctt: Rename to CTT

The project's name becomes CTT: Cihan's Tricky Translator, CSS-like Tree
Transformer, Convention-based Typed Transducer and Cascading Two-pass Traverser,
every reading meant. Everything that carries the name today changes with it: the
repo, the docs' few mentions of it, the tool and its binary, `cttt` (CTT Tool);
the library, the project's, as its shard `ctt` and module `Ctt`
(`tool/src/ctt/`), and the variables (`CTT_*`); the language, `cttl` (CTT
Language); and sheets take `.ctts` (CTT Sheets), the entry sheet `main.ctts`.
The default `out-dir`, `.baked`, becomes `.ctt`, as tools name their output
folder after themselves (`.next`).

### Tasks

- [ ] Findings, refactors left out of the rename, each to weigh after it:
      - `Help#command_for` treats any doc ending in `/README.md` as a folder
        index, meant for `lang/README.md`; `lang/examples/README.md` matches too
        since the move, so under an agent a link to it would print `'cttt help
        <topic>'`. No agent doc links there yet.
      - Code lines over 120 columns, from before the rename:
        `bench/list_bench.cr:67`, `output/document.cr:13`,
        `spec/agent_docs_spec.cr:15`, `help.cr:117`, `transforming/refs.cr:53`,
        `parsing/rule_parser.cr:27`.
      - `docs/README.md`'s agents table is 108 columns: its long inline links
        could become reference links, as the two tables above it did, once
        `Help` resolves reference links (it reads inline ones only, and keeps
        only rows whose link becomes a command).

---

milestone: language maturization

---
