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
- [docs/architecture.md](../docs/architecture.md) — how the implementation is
  built. See [.agents/generic.md](generic.md) for what belongs there.

Resolve a spec ambiguity in the owning doc alongside the code change; don't
patch around it.

**Cold start**: read [PLAN.md](../PLAN.md), then
[docs/architecture.md](../docs/architecture.md). The project is at the
prototyping stage, so there are no PRs yet; the canonical GitHub repo is not
decided.

## Stack

Crystal (1.22), no shard dependencies yet. `src/bake.cr` is the library entry
point, with its types under `src/bake/`; `src/cli.cr` is the `bake` binary
declared in `shard.yml`. Specs use Crystal's built-in `spec`.

### The `/specs` corpus

The acceptance contract. Don't edit a fixture to make a spec pass; if one looks
wrong, fix it deliberately and say why. If satisfying a fixture demands
disproportionate implementation complexity, check whether its *sheet* is shaped
awkwardly before adding permanent special-casing.

Each case is a flat file group sharing a basename inside a numbered folder:

- `.bake` — the sheet.
- `.model.json` — the input domain model; omit it and the case runs against
  `{}`.
- `.baked.json` — the expected output, or
- `.error` — the expected `Bake::SheetError` message.

Outputs are compared as JSON values, so key order doesn't matter but array order
does. The JSON shapes of the model and of the baked output are not decided yet;
the first fixtures settle them, and they get written down here.

Several cases share one sheet by giving it just the group number and suffixing
each case with a letter (`005-slots.bake` + `005a-...`/`005b-...`);
`spec/fixtures_spec.cr` matches by leading digits.

The corpus reads front to back as a teaching order, so a fixture MUST NOT use
syntax no earlier group has introduced. When a case needs a later feature, it
moves to that feature's group. Folders are numbered for sort order only — refer
to fixtures by name in prose. Groups run from `00-` up; a new group appends at
the next free number, and gaps stay. Errors live with the feature they break,
`9xx-` prefixed so they sort last within their group.

## Working on this repo

- `make test` runs the suite; each fixture becomes one spec named by its path
  under `/specs`. `make format` and `make build` cover the rest.
- `IGNORED_FIXTURES` in `spec/fixtures_spec.cr` is the concrete mechanism for
  the redesign-checkpoint and no-failing-specs rules: a listed fixture runs as
  pending. Remove a name once it's green.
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
