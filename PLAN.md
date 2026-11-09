# Plan

The item in progress, from the language maturization milestone of
[ROADMAP.md](ROADMAP.md).

**Pick up here:** [language/config.md](docs/language/config.md), then the
checklist below, transformation.md after the rest. Settled points go into the
docs; [redesign/](redesign/) keeps only what they don't say yet. No grammar
probe while only docs change; the wrap-up runs one.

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
`@define schema`, `@import`, `@source` with flags and owned nodes, orders and
the source export. `@map`, `@target`, `rel()`, expressions and the locale and
target exports stay "not supported yet", an unbuilt block warned and skipped as
now. No dual syntax: the parser switches at the first migrated case, the old
keywords then syntax errors. The roadmap's items after this one build the rest.

### Docs

Every doc in `docs/` but [architecture.md](docs/architecture.md) and the agent
docs is in the new syntax, all that's settled. A passage a gap holds back
carries a GitHub alert in markdown, `> [!NOTE]`, a `>` line, then
`> **Gap: <title>.** ...` (`[!IMPORTANT]` for a key concept, `[!WARNING]` where
the text around it guesses or keeps old syntax), or a `/* gap: <title> */`
comment in the grammar, saying what it waits for. The language docs are one file
per concept, linked from the README's concept table.

Each file is revised with the user, section by section, as the README was:

- [x] [language/README.md](docs/language/README.md)
- [x] [language/sheet.md](docs/language/sheet.md)
- [x] [language/tree.md](docs/language/tree.md)
- [x] [language/schema.md](docs/language/schema.md)
- [x] [language/attribute.md](docs/language/attribute.md)
- [x] [language/extension.md](docs/language/extension.md)
- [x] [language/cross-link.md](docs/language/cross-link.md)
- [x] [language/import.md](docs/language/import.md)
- [x] [language/rule.md](docs/language/rule.md)
- [x] [language/selector.md](docs/language/selector.md)
- [x] [language/declaration.md](docs/language/declaration.md)
- [x] [language/function.md](docs/language/function.md)
- [x] [language/target.md](docs/language/target.md)
- [x] [language/export.md](docs/language/export.md)
- [x] [language/layer.md](docs/language/layer.md)
- [ ] [language/transformation.md](docs/language/transformation.md), new: the
      source tree built first, then the target depth first over it; the
      depth-first build moves here from [target.md](docs/language/target.md),
      with its intro's sentence about it, so target.md no longer points ahead
- [ ] [language/config.md](docs/language/config.md)
- [ ] [language/errors.md](docs/language/errors.md): a section per error, as
      `baked.mouseless.codes/errors` has, headed by its code: when it occurs and
      how to fix it, each with a sample; every doc then links the error's
      section, `errors.md#...`, never the page
- [x] [bake.ebnf](docs/bake.ebnf)
- [ ] [cli.md](docs/cli.md)
- [ ] [inspect.md](docs/inspect.md)
- [ ] [examples.md](docs/examples.md)
- [ ] [plugins.md](docs/plugins.md)
- [ ] [packages.md](docs/packages.md)

### Gaps

Found by migrating the docs; each stands as a quote or comment in the files
named. Each is settled with the user, fixed in the docs where it stands, and
dropped from here; in settling order:

- [ ] **Depth-first build:** how map and target rules apply to a node as it's
      built, how orders sort them there, and the implementation plan, weighing
      the speed work [architecture.md](docs/architecture.md) lists
      ([transformation.md](docs/language/transformation.md))
- [ ] **Default orders:** whether `@config`'s per at-rule `order` goes, or
      `order` altogether, now that the passes keep rule kinds apart
      ([transformation.md](docs/language/transformation.md),
      [layer.md](docs/language/layer.md), [config.md](docs/language/config.md))
- [ ] **Sourceless target nodes:** what an export rule reads on a target node
      with no source, such as the target locale's languages built by
      `localize()` ([export.md](docs/language/export.md),
      [function.md](docs/language/function.md))
- [ ] **Inspect:** its `<property>` argument, words and marks now that rules
      give attributes; its `<target>` is `source`, `map` or `target`
      ([cli.md](docs/cli.md), [inspect.md](docs/inspect.md))
- [ ] **`:has()` on a target:** with `:source()` gone, whether `:has()` on a
      target node reads its source, as `#x`, `.x` and `[x]` do, or stays a
      build error with no stand-in ([selector.md](docs/language/selector.md))
- [ ] **Scope in computed filters:** in `#(...)` and a computed operand,
      `[route=(attr(route))]`, whether `:scope` is the node being tested or the
      rule's node; inside `select()` it's the rule's
      ([selector.md](docs/language/selector.md))
- [ ] **Lists through text functions:** a text function given a list applies to
      each item; whether `words()` or `split()` given a list flattens the
      result ([function.md](docs/language/function.md))
- [ ] [ROADMAP.md](ROADMAP.md) and the coverage check's gaps
      ([evals/baked-coverage/](evals/baked-coverage/README.md#gaps)): each item
      in the new terms, dropping what the redesign settles (likely "Any JSON
      Schema" and "Flat Model Export")

### Corpus and code

Together, case by case, TDD: rewrite a case in the new syntax, see it red, make
it pass, refactor, then the next. The first case switches the parser: every case
not yet rewritten, and `evals/baked-coverage/`, goes pending until its turn, and
`agent_docs_spec.cr` until the agent docs move. Expected order, revised as it
goes, by concept:

- [ ] reorganize `specs/` first, in today's syntax: a group per concept, in the
      README's order, each case moved to the concept it's about, every case
      still green
- [ ] the smallest slice (today's `00-basics/001-add-annotation`):
      `@import source schema`, a mark in `@source schema`, `@source` giving
      `auto`, the mark stored on the node
- [ ] the rest of the sheet and config cases: `@require`, `@config`, syntax
      errors, unbuilt `@map` and `@target` warned and skipped
- [ ] tree, schema and import cases: schema files, inline trees, merging,
      kinds, `ref()`, attributes
- [ ] attribute and rule cases: marks, child nodes, their lists, `none`, values,
      filters
- [ ] layer cases: `@layer`, orders on at-rules, a level's positions
      from -5000 to +5000 (`OrderParser::SLOT`), `!default` only before an order
- [ ] export cases: `@export`'s source side, in any sheet, each its own,
      the last one writing a file winning, paths inside `@config`'s `out-dir`
- [ ] error codes: every error and warning carries its code from
      [errors.md](docs/language/errors.md), in the output and in the corpus's
      diagnostics
- [ ] `10-output` and the CLI specs: `inspect source` and the output's words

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
      `context(`, `get(`, `:first`) and for `Gap:` alerts and `gap:` comments,
      and cross-check [ROADMAP.md](ROADMAP.md)
- [ ] `sample/`, `evals/baked-coverage/` and the evals' setups in the new
      syntax; `README.md`'s sample and its real output rerun
- [ ] `editors/nvim/syntax/bake.vim` for the new keywords and symbols
- [ ] [docs/architecture.md](docs/architecture.md) for any structural change,
      and [.agents/specific.md](.agents/specific.md)'s corpus and sheet style
      sections
- [ ] a grammar probe run, its gaps added to the roadmap
