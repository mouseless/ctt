# Plan

The item in progress, from the language maturization milestone of
[ROADMAP.md](ROADMAP.md).

**Pick up here:** the first task, a move: the pure renames first.

## ctt: Rename to CTT

The project's name becomes CTT: Cihan's Tricky Translator, CSS-like Tree
Transformer, Convention-based Typed Transducer and Cascading Two-pass Traverser,
every reading meant. Everything that carries the name today changes with it: the
repo, the docs' few mentions of it, the tool and its binary, `cttt` (CTT Tool);
the library, the project's, as its shard `ctt` and module `Ctt`
(`cli/src/ctt/`), and the variables (`CTT_*`); the language, `cttl`; and sheets
take `.ctts`, the entry sheet `main.ctts`. The default `out-dir`, `.baked`,
becomes `.ctt`, as tools name their output folder after themselves (`.next`).

### Tasks

Each task ends built and green. A move is pure renames, stopped for staging,
then the rewrite of what names the moved files, as one task.

- [ ] Layout, `lang/examples/`: `sample/` into it, `docs/examples.md` as its
      `README.md`; then the `Makefile`'s `SAMPLE`, `Help`, the links.
- [ ] Layout, `lang/specs/`: `specs/` into it, `98-output` included; then the
      runner's roots, the links, the notes.
- [ ] Layout, `lang/`: `docs/language/` and `docs/cttl.ebnf.md` into it,
      `docs/agents/language.md`, `unbuilt.md` and `examples.md` into
      `lang/agents/`; the tool's `cli.md` and `inspect.md` stay in
      `docs/agents/`. Then `Help`'s `read_file`, `agent_docs_spec`, the links.
- [ ] Layout, `tool/`: `cli/` into it; then the `Makefile`'s `IMPL`, CI, the
      docs and notes naming `cli/`.
- [ ] Findings, refactors left out of the rename, each to weigh after it:
      - `parsing/errors.cr`: `UnexpectedCharacterError` sits after the
        `Unknown...` errors, out of alphabetical order.

---

milestone: language maturization

---
