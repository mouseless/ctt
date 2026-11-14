# Plan

The item in progress, from the language maturization milestone of
[ROADMAP.md](ROADMAP.md).

**Pick up here:** the first task, specs.

## bake: Rename to CTT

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

- [ ] The same in `98-output`'s transcripts, their `$` lines; the runner then
      reads `cttt` only.
- [ ] Output: the run's own words say `cttt`. Specs: `98-output`'s transcripts
      and the CLI specs (hints, usage, `bake help` topics, the summary's verb,
      `baked 3 sheets`). Code: `Output::NextStepText`, `Help`, `CLI`.
- [ ] Docs: their commands and output say `cttt`, in `docs/` and the README.
- [ ] Binary: `cttt`, in `cli/shard.yml`, the `Makefile` and CI.
- [ ] Variables: `BAKE_*` to `CTT_*`, in code, specs, docs and the `Makefile`.
- [ ] Module: `cli/src/bake.cr` and `cli/src/bake/` to `ctt`, then `Bake` to
      `Ctt`, the shard `ctt`, its binary target `cttt`. Touches every source
      and spec file, mechanically.
- [ ] Grammar and editor: `docs/bake.ebnf.md` to `docs/cttl.ebnf.md`, sheets
      fenced ```` ```cttl ```` (`agent_docs_spec`, `Help`'s conversion and its
      samples), `editors/nvim/*/bake.*` and its filetype to `ctts`.
- [ ] Leftovers: grep `bake` outside `baked` and the probe's runs; once the user
      renames the repo, its URL in `.agents/specific.md` and
      `editors/nvim/README.md`.
- [ ] Layout by product: `cli/` to `tool/`, `docs/language/` to `language/` with
      the grammar, `docs/agents/language.md` and `unbuilt.md` to
      `language/agents/`; `docs/` keeps the tool's docs. Each a pure move, then
      the paths, `Help`'s `read_file` among them. To discuss again before
      starting.
- [ ] Findings, refactors left out of the rename, each to weigh after it:
      - `parsing/errors.cr`: `UnexpectedCharacterError` sits after the
        `Unknown...` errors, out of alphabetical order.

---

milestone: language maturization

---
