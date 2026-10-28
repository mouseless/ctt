# bake

Project conventions; general ones are in [.agents/generic.md](generic.md).

## Project

bake: Baked Rule Sheets (`.bake`), a CSS-like language compiled at build time
into a code generator's conventions, replacing C# conventions; C# only registers
helpers. This repo holds the spec and the one implementation, in Crystal. It
never loads C#: sheets plus a JSON model in, JSON out.

Doc ownership, in precedence order:

- [docs/specs.md](../docs/specs.md): behaviour, over this file. Don't restate it
  here.
- [docs/bake.ebnf](../docs/bake.ebnf): syntax, in plain W3C EBNF (railroad tools
  read it). Syntax changes edit it first; it and `specs.md` never restate each
  other.
- [docs/symbols.md](../docs/symbols.md): the tokenizer's symbols, apart so a new
  symbol doesn't churn the architecture doc.
- [docs/architecture.md](../docs/architecture.md): how it's built.

Settle a spec ambiguity in its owning doc with the code change; don't patch
around it.

**Cold start:** [PLAN.md](../PLAN.md), then
[docs/architecture.md](../docs/architecture.md). No PRs or canonical repo yet.

## Stack

Crystal 1.22, no dependencies. `cli/` is a self-contained shard: `src/bake.cr`
is the library, `src/bake/` its types, `src/cli.cr` the binary, `spec/` the
tests, `bench/` the benchmark. `packages/dotnet/` and `packages/npm/` will only
wrap its binary. `specs/` stays at the root as the language's contract. The root
`Makefile` runs everything.

### The `/specs` corpus

The acceptance contract. Don't edit a fixture to pass; fix a wrong one
deliberately and say why. If a fixture needs disproportionate code, check
whether its sheet is awkward first.

Each case is a folder, laid out and run like a real project:

```text
specs/00-basics/001-plain-page/
  main.bake               the entry sheet; may import others
  model.json               the default model; {} when missing
  out/orders.page.json     exactly the files the run must emit
  why                      optional --why / --why-not transcript

specs/00-basics/901-unclosed-rule/
  main.bake
  error                    the expected Bake::Error message
```

- A case has `out/` or `error`, not both. An opt-in file in `out/`
  (`model.baked.json`, `slots.baked.json`, `trace.json`) makes the runner ask
  for it, so cases before `05-config` need no `config`.
- A case runs as a bare `bake` in its folder.
- Groups, in teaching order: `00-basics`, `01-annotations`, `02-relations`,
  `03-slots`, `04-components`, `05-config`, `06-import`, `07-orders`.
- `why`: `$ bake --why <selector>` lines, each followed by its expected plain
  output (ASCII, no colour, strikethrough as `~~…~~`).
- JSON is compared as values (key order ignored, array order not); `why` line by
  line.

**The model** is a tree of members with C# names. Sheet names match them
case-insensitively, dashes dropped (`#customer` finds `Customer`, `#id` finds
`id`); `add` writes PascalCase (`entity` adds `Entity`). Output writes every
key.

```json
{
  "types": [
    {
      "name": "Customer",
      "annotations": [{ "name": "Entity" }],
      "properties": [{ "name": "Name", "annotations": [] }],
      "methods": [
        {
          "name": "Delete",
          "annotations": [],
          "parameters": [{ "name": "id", "annotations": [] }]
        }
      ]
    }
  ]
}
```

Annotation properties, relations, slots and `.page.json` get their shapes from
the fixtures that need them, recorded here.

The corpus is a teaching order: a fixture MUST NOT use syntax no earlier group
introduced; a case needing a later feature moves to that group. Folder numbers
are for sorting; refer to fixtures by name. New groups take the next free
number; gaps stay. Errors live with the feature they break, `9xx-` prefixed.

## Working on this repo

- `make test` runs the suite, one spec per case, named by its path.
- `make run` rebuilds `cli/bin/bake` if needed and runs it in `sample/`; flags
  go in `ARGS` (`make run ARGS="--why ':method#cancel'"`). The sample is for
  trying things by hand; grow it with every feature.
- `evals/` holds AI evaluations of bake from its docs alone. Each `README.md`
  says how to run and score it and keeps a table of runs; every run adds its
  spec gaps to [PLAN.md](../PLAN.md).
- `IGNORED_FIXTURES` in `cli/spec/fixtures_spec.cr` marks cases pending; remove
  a name once it's green.
- Work group by group, simplest first; confirm `make test` turns exactly that
  group green.
- `make init` (alias `make fix-owners`) runs a setup script from
  `cihandeniz/config-files` with `sudo`, pinned by commit and SHA256. Bump both
  together.

## Parking

See [.agents/generic.md](generic.md). Here: `make test`, `make format`,
[PLAN.md](../PLAN.md), [docs/architecture.md](../docs/architecture.md), this
file.
