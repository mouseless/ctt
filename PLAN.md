# Plan

The item in progress, from the language maturization milestone of
[ROADMAP.md](ROADMAP.md).

**Pick up here:** the corpus and code below, the docs' gaps all settled.
[redesign/](redesign/) keeps only what the docs don't say yet. No grammar probe
while only docs change; the wrap-up runs one.

## bake: CSS-ify Schema Syntax

The source and target redesign, sketched in
[redesign/next.bake](redesign/next.bake) (2026-11-05);
[redesign/current.bake](redesign/current.bake) is the sheet it started from, in
today's syntax; `next.bake` adds a locale source exported per language and pages
in their namespace's folder.

The design is settled and lives in the docs;
[redesign/next.bake](redesign/next.bake) and
[redesign/relations/](redesign/relations/) open with what's settled but not in
the docs yet.

Scope: the spec is rewritten whole, as it specifies the whole language today;
the code moves only what it builds today to the new syntax: at-rules,
`@source schema`, `@import`, `@source` with flags and owned nodes, orders and
the source export. `@map`, `@target`, `rel()`, expressions and the locale and
target exports stay "not supported yet", an unbuilt block warned and skipped as
now. No dual syntax: the parser switches at the first migrated case, the old
keywords then syntax errors. The roadmap's items after this one build the rest.

### Corpus and code

Together, case by case, TDD: rewrite a case in the new syntax, see it red, make
it pass, refactor, then the next. The first case switches the parser: every case
not yet rewritten, and `evals/baked-coverage/`, goes pending until its turn, and
`agent_docs_spec.cr` until the agent docs move. Expected order, revised as it
goes, by concept:

- [x] reorganize `specs/` first, in today's syntax: a group per concept, in the
      README's order, each case moved to the concept it's about, every case
      still green
- [ ] the smallest slice (today's `04-extension/001-add-annotation`):
      `@import source schema`, a mark in `@source schema`, `@source` giving
      `auto`, the mark stored on the node
- [ ] the rest of the sheet and config cases: `@require`, `@config`, syntax
      errors, unbuilt `@map` and `@target` warned and skipped
- [ ] tree, schema and import cases: schema files, inline trees, merging,
      kinds, `ref()`, attributes
- [ ] attribute and rule cases: marks, child nodes, their lists, `none`, values,
      filters
- [ ] layer cases: `@layer`, orders on at-rules, a level's offsets
      from -5000 to +5000 (`OrderParser::SLOT`, renamed after offsets), `!default`
      only before an order,
      no `order` in `@config`: an at-rule's default is `main base`
- [ ] export cases: `@export`'s source side, in any sheet, each its own,
      the last one writing a file winning, paths inside `@config`'s `out-dir`
- [ ] error codes: every error and warning carries its code from
      [errors.md](docs/language/errors.md), in the output and in the corpus's
      diagnostics
- [ ] `16-output` and the CLI specs: `inspect source` and the output's words

### Wrap up

- [ ] the agent docs, [language.md](docs/agents/language.md),
      [cli.md](docs/agents/cli.md) and [inspect.md](docs/agents/inspect.md), in
      the new syntax, from the settled human docs
- [ ] every keyword of [bake.ebnf](docs/bake.ebnf) has its ASCII railroad in
      its concept's file in [docs/language/](docs/language/README.md)
- [ ] the full ASCII railroad of the grammar, every named railroad together,
      next to [bake.ebnf](docs/bake.ebnf)
- [ ] remove [redesign/](redesign/) once all of it lives in the spec
- [ ] audit for leftovers: grep the repo for the old syntax (`define`,
      `annotations {`, `c(`, `..query` as a relation, `source(`, `sibling(`,
      `context(`, `get(`, `:first`, `localize`, `#("`) and for `Gap:` alerts and
      `gap:` comments, and cross-check [ROADMAP.md](ROADMAP.md)
- [ ] `sample/`, `evals/baked-coverage/` and the evals' setups in the new
      syntax; `README.md`'s sample and its real output rerun. The coverage
      sheets' rules take the answers settled 2026-11-09/10, whose numbers they
      no longer cite: ref lists `ref(type)*` (G2); `attr()` in a filter reading
      the rule's node (G4); every `$def` a kind, so plain data is child nodes
      (G5); `:nth-child(n of S)` and `:nth-last-child(n of S)` for counts, not
      `:count()` (G10, U7); API values as API target nodes (G11, in the
      roadmap's More Targets); calls in a target kind, not in JSON (G6's rest);
      `error:` for assertions (G15); edits skipping kinds without the attribute
      (U1); target values never read, so written from the members (U3); data
      kinds as target schema kinds (U9); `add(--locale-keys, ...)` for `l(...)`
      and runtime lookup keys (U14); backticks for exact names, `` #`int?` ``
      (Q3)
- [ ] `editors/nvim/syntax/bake.vim` for the new keywords and symbols
- [ ] [docs/architecture.md](docs/architecture.md) for any structural change,
      and [.agents/specific.md](.agents/specific.md)'s corpus and sheet style
      sections
- [ ] revisit `error:` ([declaration.md](docs/language/declaration.md#error)),
      settled 2026-11-10 for G15 but not sure: a reserved declaration name that
      fails the build, its code `declared-error`
- [ ] a grammar probe run, its gaps added to the roadmap
