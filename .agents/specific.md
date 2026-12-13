# ctt

Project conventions; general ones are in [.agents/generic.md](generic.md),
Crystal's in [.agents/crystal.md](crystal.md).

## Project

CTT: Cascading Tree Transformer (`ctts` sheets, `cttl` language, `cttt` tool).
Sheets and a JSON source tree in, JSON out. The repo holds the spec and the one
implementation, in Crystal. It's `github.com/cihandeniz/ctt`, private. Cold
start adds [docs/architecture.md](../docs/architecture.md) after PLAN.

Docs, in precedence order:

- [lang/](../lang/README.md): behaviour, a page per concept.
- [lang/cttl.ebnf.md](../lang/cttl.ebnf.md): syntax, edited first. The ASCII
  railroads in the pages are drawn from it and change with it.
- [docs/tool.md](../docs/tool.md), [docs/inspect.md](../docs/inspect.md),
  [docs/utils.md](../docs/utils.md): the command line, answers, utilities.
- [lang/agents/](../lang/agents/) and [docs/agents/](../docs/agents/): agent
  versions, changed with their human docs.
- [docs/architecture.md](../docs/architecture.md) and
  [docs/speed.md](../docs/speed.md).

**Never edit the spec in bulk or on your own:** make the one edit asked for;
anything else noticed goes to PLAN.

Docs prose says "the language" and "the run", never "cttt"; "ID" and "ref ID".
A construct takes CSS's word, else JavaScript's; tree counterparts are
`pseudo-node`, `pseudo-extension`, `subtype selector`.

Pages: each stands alone, opens with what isn't built yet, ends with
`**Related:**`. Paragraphs under 5 lines, a sample for every rule, ASCII
diagrams, alerts for what must not be missed, sheets fenced ```` ```css ````,
tables fit 80 columns, no bold lead-in on a paragraph or a bullet: a heading, a
table or a sample instead. A function's page reads as MDN's: Syntax, Parameters,
Return value, Errors, Description, Examples. [errors.md](../lang/errors.md) has
a section per code, sorted, one sample each: faulty code, messages, fix.

What [ROADMAP.md](../ROADMAP.md) puts in a later milestone isn't "not built":
the pages drop it, and the build fails it with an error saying what to write
instead. Only ROADMAP keeps it.

A message quotes every name from the sheet or tree; a node type stays bare; the
root is `cttl`.

## Stack

`lang/` the language, `tool/` the shards, `docs/` the tool's docs, `misc/` the
rest. Crystal 1.22, no dependencies. A shard per stage, `parse/`, `prepare/`,
`run/`, `write/`, `cli/`, each naming the one below by `path:`; a lower one
never names a later one. Utilities in `utils/` (`ctt_wording`), benched by
`make bench-utils`. `plural` and `singular` are ported from Humanizer 3.0.10.

A member lives in the lowest stage using it; later stages reopen the type.
`cttt help` compiles `docs/` and `lang/` in, so a docs change needs
`make build`.

### The corpus, `lang/specs/`

The language's acceptance contract. Never edit a fixture to pass.

- A failing case is fixed one at a time, the pages read first: the fix and its
  why, from the pages, never "to make it pass". A line breaking the pages gets
  the valid form that keeps its intent; no line is dropped to go green.

- A case is a folder with `main.ctts` and `tree.yml` or `error.yml`; optional
  `inspect.yml` and `warnings.yml`. Shared schemas at the root, reached by
  `../../`.
- `main.ctts` opens with `/* CASE: ... */`, at most 10 words. Side notes go
  beside the line they're about. Names are literal (`parent`, `child`).
- A new check melts into the case about its concept; a new case only when none
  is. A target or map twin melts in too; a case without one says why in a NOTE.
- Groups follow [lang/README.md](../lang/README.md)'s Key Concepts. Errors are
  `9xx`; a stage with errors hides the later ones, so each stage gets its case.
  `97-regression`, `98-output` (layout), `99-not-supported` come last.
- `10-function` and `08-selector` give each function or selector a band of ten,
  in its overview page's table order: `append` 100 to `without` 550, `id` 110 to
  `target-not` 320. Spanning cases sit after: text functions `80x`, list
  functions `81x`, selectors' general `00x` and `::x` steps `50x`. A move
  renames only and is staged apart.
- `expected` is a subset unless `match: exact`. YAML is block style; selectors
  quoted.
- Sheet style: schema, tree, rules; one declaration a line; every declaration
  ends with `;`. One-line rules sit together; a multi-line rule, or a comment
  line heading a rule, gets a blank line before and after, but first and last.

## Working on this repo

- Errors come through `ErrorMacros` (`sheet_error`, `located_error`,
  `plain_error`); the code is the class name in kebab case without `Error`.
- The library never names a command; a hint is `Diagnostics::NextStep` data.
- Unit specs cover only what the corpus can't see; utilities are unit-specced.
- `tool/cli/spec/cli/` covers the command line only, on its own sheets in
  `tool/cli/spec/sheets.cr`, never the corpus's. Contract specs cross every enum
  value of two places that must agree.
- `make test` runs everything; `IGNORED_FIXTURES` pends a case. `make build`,
  `make format`, `make build EACH=1` before an item is done.
- Under an agent cttt prints YAML; `CTT_AGENT=0` shows what people see.
- One-off scripts go in `tool/.tmp/`, deleted after.
- `misc/evals/baked-coverage/` runs as a case; a live rule hits a node of its
  `model.json`; the rest is commented with what it waits for.
- `make init` runs a sudo setup script; never run it.

## Parking

Per [generic.md](generic.md), with `make test` and `make format`. When built
behaviour changed, run a [grammar probe](../misc/evals/grammar-probe/README.md),
or say in PLAN why not. An iteration closes with a gate: read-only agent probes
comparing the pages with the cases, reporting only what a user would hit.
