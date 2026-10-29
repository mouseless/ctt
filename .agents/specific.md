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
specs/00-basics/001-plain-page/
  main.bake                  the entry sheet; may import others
  model.json                 the default model; {} when missing
  out/orders.page.json       exactly the files the run must emit
  why, why.styled            optional --why / --why-not transcript
  warnings, warnings.styled  optional; the run's warnings, one per line

specs/00-basics/901-unclosed-rule/
  main.bake
  error, error.styled        the expected Bake::Error message
```

- A case has `out/` or `error`, not both. An opt-in file in `out/`
  (`model.baked.json`, `slots.baked.json`, `trace.json`) makes the runner ask
  for it, so cases before `05-config` need no `config`.
- `why`: `$ bake --why <selector>` or `$ bake --why-not <selector> <name>` (or
  `--show-every-miss` for the name) lines, each followed by its plain output
  (ASCII, no colour, strikethrough as `~~…~~`).
- A `.styled` twin holds the same text in markup (`[red bold]error:[/]`, `[[`
  for a literal `[`, `link` for a location's hyperlink), rendered to ANSI and
  compared with `--color always`.
- JSON is compared as values (key order ignored, array order not); `why` line by
  line.
- Groups, in teaching order: `00-basics`, `01-annotations`, `02-relations`,
  `03-slots`, `04-components`, `05-config`, `06-import`, `07-orders`. A fixture
  MUST NOT use syntax no earlier group introduced; a case needing a later
  feature moves to that group. New groups take the next free number; gaps
  stay. Refer to fixtures by name. Errors live with the feature they break,
  `9xx-` prefixed.

**The model**, until the metamodel replaces it: `types`, each with
`properties` and `methods`, methods with `parameters`; every member has a
`name` (a C# name, matched as the spec's Overview says) and `annotations`
(`[{ "name": "Entity" }]`). Output writes every key. Shapes still to come
(annotation properties, relations, pages) are recorded here as fixtures need
them.

## Working on this repo

- `make test` runs the suite, one spec per case, named by its path.
  `IGNORED_FIXTURES` in `cli/spec/fixtures_spec.cr` marks cases pending; remove
  a name once it's green. Work group by group, simplest first; confirm
  `make test` turns exactly that group green.
- `make run` rebuilds `cli/bin/bake` if needed and runs it once in `sample/`:
  on a terminal, a menu of behaviours (`bake`, `why`, `why-not`,
  `why-not-every-miss`, `error`, `warning`; the last two in `sample/showcase/`),
  styled or plain; otherwise `make run SHOW=why COLOR=never ARGS=…`, or a plain
  bake. Grow the sample with every feature.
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
file.
