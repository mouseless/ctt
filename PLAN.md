# Plan

The item in progress, from the language maturization milestone of
[ROADMAP.md](ROADMAP.md).

**Pick up here:** the first task, a move: the pure renames first.

## bake: Rename to CTT

The project's name becomes CTT: Cihan's Tricky Translator, CSS-like Tree
Transformer, Convention-based Typed Transducer and Cascading Two-pass Traverser,
every reading meant. Everything that carries the name today changes with it: the
repo, the docs' few mentions of it, the tool, `cttt` (CTT Tool), its binary,
shard, module (`Cttt`, `cli/src/cttt/`) and variables (`CTT_*`); the language,
`cttl`; and sheets take `.ctts`, the entry sheet `main.ctts`. The default
`out-dir`, `.baked`, becomes `.ctt`, as tools name their output folder after
themselves (`.next`).

### Tasks

Each task ends built and green. A move is pure renames, stopped for staging,
then the rewrite of what names the moved files, as one task.

- [ ] Sheets to `.ctts`, with the YAML naming them, in `specs/04-extension`
      through `07-rule`.
- [ ] The same in `specs/08-selector` through `15-config`, with the shared
      `layers.bake`.
- [ ] The same in `specs/98-output` and `99-not-supported`, with the
      transcripts naming them.
- [ ] The same in `sample/`, with the `Makefile`'s shows.
- [ ] The same in `evals/baked-coverage/` and the probe's `debug/`,
      `reference/` and `reference-e/`, with their READMEs and
      `BAKED_COVERAGE`; the probe's `runs/` stay as history.
- [ ] The CLI specs' sheets and `cli/spec/help/` samples to `.ctts`.
- [ ] Docs name `.ctts`: every `main.bake` and `.bake` in `docs/`.
- [ ] Drop `.bake`: `Project::ENTRIES` and `Bundle::EXTENSIONS` go,
      `Project::ENTRY` becomes `main.ctts` and the extension `.ctts`; the CLI's
      messages name `main.ctts`.
- [ ] Commands: `cttt`. Specs: docs' `bake ...` commands, `98-output`'s
      transcripts, the CLI specs' hints and the summary's verb, `baked 3
      sheets`. Code: `Output::NextStepText`, `Help`, the binary in
      `cli/shard.yml`, the `Makefile` and CI.
- [ ] Variables: `BAKE_*` to `CTT_*`, in code, specs, docs and the `Makefile`.
- [ ] Module: `cli/src/bake.cr` and `cli/src/bake/` to `cttt`, then `Bake` to
      `Cttt`, the shard `cttt`. Touches every source and spec file,
      mechanically.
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
