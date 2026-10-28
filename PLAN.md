# Plan

Prototyping; no PRs yet.

**Strategy.** The spec isn't finished; that's known.

1. **Prototype all four targets** (`annotations`, `relations`, `slots`,
   `components`) with only what the spec settles, enough for the AI benchmark.
2. **Finish the spec** from baked's real C# conventions, settling the spec gaps.
3. **Implement the rest.**

Every eval run adds its agent's spec gaps to the list below.

**Pick up here:** orders, the redesign's last part: `07-orders` fixtures first,
then code. `relations` waits for it.

## Next

- [ ] Redesign: sheets are the only input ([docs/specs.md](docs/specs.md):
  Sheet structure, Imports, Config, Order). Entry sheet, `config` and `import`
  are done. Left: orders, with `define layer`, the two runs, add before edit
  per tier, and order names in `--why` and the trace; fixtures in `07-orders`
- [ ] Undecided: the metamodel in sheets (kinds, ownership, references; other
  JSON passes through); the rule index and evaluation order per run (every
  annotation indexed, live during add phases, frozen for edits and the UI run)
- [ ] Targets, in order, each with fixtures and its output shape recorded in
  [.agents/specific.md](.agents/specific.md):
  1. `relations`, into `model.baked.json`
  2. `slots`, into `slots.baked.json`
  3. `components` and pages, one `.page.json` per page
- [ ] Spec gaps, settled in phase 2 in [docs/specs.md](docs/specs.md). From
  `evals/grammar-probe`, 2026-10-28 (its order gaps are settled by the
  redesign):
  1. name matching (case-insensitive, dashes dropped; `#note` finds `note`):
     decided in `.agents/specific.md`, missing from the spec
  2. brackets nest through a pseudo (`[method:has([type#order])]`); nested
     brackets are a build error in the spec but a parse error in the grammar
  3. `.title` without parentheses on text
  4. `l"…"` as one token (longest match); `compound` can be empty in the
     production
- [ ] `:is()` in full and orders parsed onto rules and declarations (the probe's
  agent used both at once)
- [ ] Parser: grows fixture by fixture per [docs/bake.ebnf](docs/bake.ebnf);
  unsupported syntax says "not supported yet"
- [ ] Trace: per rule and node, hit or the first failing part; per declaration,
  won or lost to which rule, with file:line, order and reason. Annotations done
- [ ] Review the `--why` layout; show only the matching selector of a list
- [ ] `--mode dev|prod` and per-mode `config` values
- [ ] Model from several files (list or glob), merged by type name
- [ ] Text conversions: `.kebab()`, `.snake()`, `.constant()`, `.camel()`,
  `.pascal()`, `.title()`, `.sentence()`, `.upper()`, `.lower()` (specified)
- [ ] Localization: `--locales <file|folder>`, one JSON per language; each
  `l(…)` hit emits its key and writes it, with each language's text, to one
  output locale file per language
- [ ] Performance: any run under 100 ms on the reference machine (i9-11900H, 8
  cores / 16 threads, 32 GB) for a mid-size project (size to pin down).
  `make bench` parses at about 4 µs per rule, linear; baking and emitting join
  it as they grow
- [ ] Incremental evaluation: a node whose member, reaching rules and owners'
  results are unchanged reuses its result and skips its subtree
- [ ] Converters: a per-file command for inputs and outputs (see below)
- [ ] `emit: definitions`: `annotations.json`, `relations.json`,
  `components.json`
- [ ] Move the tooling design below into its own doc once the CLI settles

## Tooling (draft)

CSS's debugging story, for agents first: text in, text out, nothing running.

**A run.**

```text
bake [<entry.bake>] [--mode dev|prod] [--why <selector>] [--why-not <selector>]
```

- The entry sheet defaults to `main.bake` in the current folder and imports
  the rest; everything else comes from `config`.
- Output goes to `.baked/` where `bake` runs, or `config`'s `out`. Pages by
  default; `emit` adds `model.baked.json`, `slots.baked.json`, `trace.json`.
- Stdout is data only (`wrote …`, `--why` answers), deterministic. A summary
  goes to stderr: `baked 3 sheets into 1 file in 1.1 ms`, or why nothing was
  emitted.

```css
config {
  model: "obj/model.json";
  out: "out/";
  emit: model;
}
```

**Converters (draft).** A command run once per file, on each input before
reading and each output before writing; named on `import` or in `config`,
syntax open. It reads stdin and writes stdout; `BAKE_FILE` holds the source
path for diagnostics. A failing command stops the run.

**why / why-not.** `--why <selector>` and `--why-not <selector>`, repeatable;
the run writes no files. `--why` shows each value's history like devtools:
winner first, overridden values struck, each with file:line, selector, order and
reason; a skipped `!default` is struck too. `--why-not` lists missing rules with
the failing part and what the member has. ASCII only: ANSI on a terminal,
`~~…~~` in plain output and `why` fixtures.

```text
$ bake --why 'button:method#delete'
button <- method Customer.Delete
  variant
    "primary"          rules/theme.bake:118  ::actions button             +TBE+4989
    ~~"danger"~~       rules/base.bake:42    :method.dangerous            +TBE+0000
  label
    "Delete"           rules/base.bake:31    ::actions(:method.updater)   +TBE+0000
    ~~"Remove"~~       rules/base.bake:70    button:method.updater        +BBE+0000 !default (skipped: already set)
```

**For agents:** `--json` everywhere with meaningful exit codes; deterministic,
diffable output; one diagnostic format, `file:line:col: severity: message`, with
"did you mean" hints; `--query <selector>`; `--lint` (unmatched rules, always-
losing declarations, `!override` overuse); a diff between two rule sets; comment
reasons in every message.

**Decided.**

- Day one: `--why`, `--why-not`, `--json`, diagnostics, `config`.
- Locale files are JSON only; other formats via converters. A missing key warns
  and writes the key as its value; prod can fail. `--why` on a localized value
  shows every language's text.
- `l(…)` for computed keys, `l"…"` for `l("…")`; `$` is only the run context.
- Converted output names use `{name}`: `"{name}.page.kdl"`.
- Definitions: `annotations.json`, `relations.json`, `components.json`. Slots
  belong to components, so no `slots.json`; `slots.baked.json` is a run result.
- **Dev and prod:** every warning (missing translation, required slot with no
  component, a layer placed after nothing) is an error in `--mode prod`. Any
  `config` setting can be per mode (syntax open).

## AI benchmark (draft)

Does an AI build UI better writing rules baked into `.page.json`, or writing
`.vue` directly? Same agent, same requirements, once pages exist.

- **Arms.** Rules: `docs/` in, sheets out, bake emits pages. Direct: the
  component library in, `.vue` out.
- **Tasks.** First build of a few pages; cross-cutting changes ("every dangerous
  action confirms"); local changes; a model change.
- **Measures.** Tokens, tool calls, time; correctness against a reference;
  consistency across pages; lines touched per change.
- **Expectation.** Rules cost more up front (about 10,000 tokens to learn) and
  less per cross-cutting or model change.
- Lives in `evals/`; `grammar-probe/` is its first half.

## Later

- [ ] Crystal style rules in [.agents/generic.md](.agents/generic.md) as decided
- [ ] Canonical GitHub repo in [.agents/specific.md](.agents/specific.md)
- [ ] CI (guillemets' is .NET-specific); coverage via `kcov`
- [ ] `--query`, `--lint`, rule-set diff
- [ ] `--watch`: rerun on any sheet or model change
- [ ] `packages/dotnet/` and `packages/npm/`: wrappers shipping `cli/`'s binary
- [ ] Wireframe, inspector panel, language server

## Outside this repo

- [ ] `setup-claudedev-sandbox.sh` (`cihandeniz/config-files`) never makes
  top-level files group-writable, and its check only looks at folders
