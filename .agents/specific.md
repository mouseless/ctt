# bake

Project-specific conventions. General Crystal style and working habits are in
[.agents/generic.md](generic.md) — read both.

## Project

bake — Baked Rule Sheets (`.bake`), a CSS-like language that compiles at build
time into a code generator's conventions, replacing C# conventions; C# only
registers helper functions. This repo holds the language's formal spec and a
full reference implementation in Crystal.

The Crystal implementation never loads C#. A sheet is applied to a domain model
given as JSON, and the result is JSON: model JSON + sheet → baked JSON.

Doc ownership, in precedence order:

- [docs/specs.md](../docs/specs.md) — the source of truth for behaviour,
  authoritative over this file. Runtime-agnostic. Read it before changing
  behaviour, and don't restate it here.
- [docs/bake.ebnf](../docs/bake.ebnf) — the source of truth for syntax, in W3C
  EBNF; meaning stays in [specs.md](../docs/specs.md), and neither restates the
  other. A syntax change edits this file first. It is plain W3C EBNF, so
  railroad-diagram tools read it as is.
- [docs/symbols.md](../docs/symbols.md) — the tokenizer's symbol table. Lives
  apart from `architecture.md` so adding a symbol doesn't churn that doc.
- [docs/architecture.md](../docs/architecture.md) — how the implementation is
  built. See [.agents/generic.md](generic.md) for what belongs there.

Resolve a spec ambiguity in the owning doc alongside the code change; don't
patch around it.

**Cold start**: read [PLAN.md](../PLAN.md), then
[docs/architecture.md](../docs/architecture.md). The project is at the
prototyping stage, so there are no PRs yet; the canonical GitHub repo is not
decided.

## Stack

Crystal (1.22), no shard dependencies yet. bake has one implementation, the
Crystal CLI in `cli/`, a self-contained shard. The `dotnet tool` and the npm
package will be thin wrappers that ship and call its binary, under
`packages/dotnet/` and `packages/npm/`; they never reimplement bake. `specs/`
stays at the root as the language's contract. In `cli/`, `src/bake.cr` is the
library entry point, with its types under `src/bake/`; `src/cli.cr` is the
`bake` binary declared in `shard.yml`; `spec/` holds Crystal's built-in `spec`
tests and `bench/` the benchmark. Run everything through the root `Makefile`,
which `cd`s into `cli/`.

### The `/specs` corpus

The acceptance contract. Don't edit a fixture to make a spec pass; if one looks
wrong, fix it deliberately and say why. If satisfying a fixture demands
disproportionate implementation complexity, check whether its *sheet* is shaped
awkwardly before adding permanent special-casing.

Each case is a folder inside a numbered group folder, laid out like a real
project, and run the way the `bake` command runs one:

```text
specs/00-basics/001-plain-page/
  rules/base.bake          any number of sheets, nested folders allowed
  model.json               the input model; omit it and the case runs on {}
  Bakefile.yml             optional project defaults, as a user's project has
  out/orders.page.json     the exact set of files the run must emit
  why                      optional transcript of --why / --why-not runs

specs/00-basics/901-unclosed-rule/
  rules/base.bake
  error                    the expected Bake::Error message
```

- `out/` holds every file the run emits and nothing else. Pages are emitted by
  default; an opt-in file in `out/` (`model.baked.json`, `slots.baked.json`,
  `trace.json`) makes the runner ask for it, so the set stays exact.
- A case has either `out/` or `error`, never both.
- A case without a `Bakefile.yml` runs as `bake rules/ --model model.json`; a
  case with one runs as a bare `bake` inside its folder, so the corpus also pins
  how a `Bakefile.yml` is found, how its paths resolve and how arguments
  override it.
- `why` is a transcript: one or more `$ bake --why <selector>` /
  `$ bake --why-not <selector>` lines, each followed by its expected plain
  output, run against the case's rules and model.
- Emitted files are compared as JSON values, so key order doesn't matter but
  array order does; `why` output is compared as text, line by line.
- Output is ASCII only. Plain output, which is what `why` pins, has no colour
  and writes strikethrough as `~~…~~`.

**The model** (`model.json`, and `model.baked.json` with the run applied) is a
tree of members. Names are C# names; a sheet's kebab names match them
case-insensitively once dashes are dropped (`#customer` finds `Customer`, `#id`
finds `id`), and `add` writes PascalCase (`entity` adds `Entity`).
`model.baked.json` always writes every key, so empty lists show as `[]`.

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

Annotation properties, relations, slots and the shape of `.page.json` are not
decided yet; the fixtures that need them settle them, and they get written down
here.

The corpus reads front to back as a teaching order, so a fixture MUST NOT use
syntax no earlier group has introduced. When a case needs a later feature, it
moves to that feature's group. Folders are numbered for sort order only — refer
to fixtures by name in prose. Groups run from `00-` up; a new group appends at
the next free number, and gaps stay. Errors live with the feature they break,
`9xx-` prefixed so they sort last within their group.

## Working on this repo

- `make test` runs the suite; each case folder becomes one spec named by its
  path under `/specs`. `make format` and `make build` cover the rest.
- `make run` builds `cli/bin/bake` when a source changed and runs it in
  `sample/`, a small realistic project with its own `Bakefile.yml`; pass flags
  with `ARGS`, as in `make run ARGS="--why ':method#cancel'"`. The sample is for
  trying things by hand, not a fixture: nothing checks its output. Grow it
  whenever a feature lands, so it always shows everything bake can do.
- `IGNORED_FIXTURES` in `cli/spec/fixtures_spec.cr` is the concrete mechanism
  for the redesign-checkpoint and no-failing-specs rules: a listed fixture runs
  as pending. Remove a name once it's green.
- Work fixture-group by fixture-group, simplest first: implement one group's
  mechanic, confirm `make test` flips exactly that group green, move on.
- `make init` (alias `make fix-owners`) downloads a setup script from
  `cihandeniz/config-files`, pinned by commit and verified against a SHA256, and
  runs it with `sudo`. Bumping the pin means updating both Makefile variables —
  the checksum exists to catch a pin bumped without review.

## Parking

The general checklist is in [.agents/generic.md](generic.md). Here: `make test`,
`make format`, [PLAN.md](../PLAN.md),
[docs/architecture.md](../docs/architecture.md), and this file.
