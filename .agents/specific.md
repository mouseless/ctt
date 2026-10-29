# bake

Project conventions; general ones are in [.agents/generic.md](generic.md).

## Project

bake: Baked Rule Sheets (`.bake`), a CSS-like language compiled at build time
into a code generator's conventions, replacing C# conventions. This repo holds
the spec and the one implementation, in Crystal: sheets plus a JSON model in,
JSON out; it never loads C#.

Docs, each owning one kind of fact, in precedence order:

- [docs/specs.md](../docs/specs.md): behaviour, over this file.
- [docs/bake.ebnf](../docs/bake.ebnf): syntax, in W3C EBNF (railroad tools read
  it). Syntax changes edit it first; it and `specs.md` never restate each other.
- [docs/symbols.md](../docs/symbols.md): the tokenizer's symbols.
- [docs/cli.md](../docs/cli.md): the command line and its output.
- [docs/architecture.md](../docs/architecture.md): how it's built.

Settle a spec ambiguity in its owning doc with the code change; don't patch
around it.

**Cold start:** [PLAN.md](../PLAN.md), then
[docs/architecture.md](../docs/architecture.md). The repo is
`github.com/cihandeniz/bake`, private; no PRs yet.

## Stack

Crystal 1.22, no dependencies. `cli/` is a self-contained shard: `src/bake.cr`
the library, `src/bake/` its types (one folder and namespace per concern, with
`CLI`, `Project`, `Position` and `Error` at the root), `src/cli.cr` the binary,
`spec/` the tests, `bench/` the benchmark. `specs/` at the root is the
language's contract. The root `Makefile` runs everything.

### The `/specs` corpus

The acceptance contract. Don't edit a fixture to pass; fix a wrong one
deliberately and say why. If a fixture needs disproportionate code, check
whether its sheet is awkward first.

Each case is a folder, run as a bare `bake` in it, like a real project:

```text
specs/model.schema.json      the C#-shaped metamodel most cases share
specs/layers.bake            the tiers and levels the order cases share
specs/00-basics/001-plain-page/
  main.bake                  the entry sheet; defines the model, metamodel
  model.json                 the model it defines
  out/pages/orders.page.json exactly what the run exports, by export name
  why, why.styled            optional --why / --why-not transcript
  warnings, warnings.styled  optional; the run's warnings, one per line

specs/00-basics/901-unclosed-rule/
  main.bake
  error, error.styled        the expected Bake::Error message
```

- A case has `out/` or `error`, not both. `out/` holds what the run exports,
  compared with its in-memory result whatever paths the sheet's `export` names:
  `out/model.json`, `out/pages/<name>.page.json`, `out/locale.json`. So a case
  needs no `export` block; writing to export paths has its own cases and CLI
  specs.
- Shared files sit at the corpus root, reached with `../../`: the metamodel
  through `define metamodel { src: "../../model.schema.json"; }`, sheets
  through `import "../../layers";`. A CLI spec copying a case copies them
  along (`SHARED_FILES`). Cases in `08-model` use their own, unrelated
  metamodels, so nothing about the C# shape gets hard-coded.
- `why`: `$ bake --why <selector>` or `$ bake --why-not <selector> <name>` (or
  `--show-every-miss` for the name) lines, each followed by its plain output
  (ASCII, no colour, strikethrough as `~~…~~`).
- A `.styled` twin holds the same text in markup (`[red bold]error:[/]`, `[[`
  for a literal `[`, `link` for a location's hyperlink), rendered to ANSI and
  compared with `--color always`.
- JSON is compared as values (key order ignored, array order not); `why` line by
  line.
- Groups, in teaching order: `00-basics`, `01-annotations`, `02-relations`,
  `03-slots`, `04-components`, `05-config`, `06-import`, `07-orders`,
  `08-model`, `09-export`. `00-basics` introduces a plain import, so any case
  can share sheets; `06-import` covers the details. A fixture MUST NOT use
  syntax no earlier group introduced; a case needing a later feature moves to
  that group. New groups take the next free number; gaps stay. Refer to
  fixtures by name. Errors live with the feature they break, `9xx-` prefixed.

**Sheet style**, in fixtures, the sample and the docs' examples: a block with
more than one declaration puts each on its own line, as CSS does; a block with
one stays on one line (`entity { target: type; }`). Every setting and
declaration ends with `;`, the last one too. Lists are comma-separated.

Shapes still to come (relations, pages) are recorded here as fixtures need
them.

## Working on this repo

- `make test` runs the suite, one spec per case, named by its path.
  `IGNORED_FIXTURES` in `cli/spec/fixtures_spec.cr` marks cases pending; remove
  a name once it's green. Work group by group, simplest first; confirm
  `make test` turns exactly that group green.
- `make run` rebuilds `cli/bin/bake` if needed and runs it once in `sample/`:
  on a terminal, a menu of behaviours (`bake`, `why`, `why-not`,
  `why-not-every-miss`, `why-property`, `why-not-property`, `error`,
  `warning`; the last two in `sample/showcase/`), styled or plain; otherwise
  `make run SHOW=why COLOR=never ARGS=…`, or a plain bake. Grow the sample with
  every feature.
- `.github/workflows/regular-checks.yml`, on pushes and pull requests to
  `main`: Build (format check, release build), Test (the specs as one binary
  under kcov) and Coverage (job summary; fails below `MIN_COVERAGE`, 95).
- `evals/` holds AI evaluations of bake from its docs alone; each `README.md`
  says how to run and score it and keeps a table of runs. Every run adds its
  spec gaps to [PLAN.md](../PLAN.md).
- `make init` (alias `make fix-owners`) runs a setup script from
  `cihandeniz/config-files` with `sudo`, pinned by commit and SHA256; bump both
  together.

## Parking

See [.agents/generic.md](generic.md). Here: `make test`, `make format`,
[PLAN.md](../PLAN.md), [docs/architecture.md](../docs/architecture.md), this
file, and a run of the grammar probe (`evals/grammar-probe/README.md`): first
bring its setup up to date with the syntax, then give each task to a fresh
agent as its own turn, recording tokens, tool calls and time per task, and add
its gaps to [PLAN.md](../PLAN.md).
