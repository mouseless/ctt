# Plan

The item in progress, from the language maturization milestone of
[ROADMAP.md](ROADMAP.md).

**Pick up here:** the docs, at [language/schema.md](docs/language/schema.md),
revised with the user section by section as the README, `sheet.md` and
`tree.md` were, per the docs conventions in
[.agents/specific.md](.agents/specific.md); a gap the user settles on the way
goes into `next.bake` and the docs at once. The redesign is settled in
[redesign/next.bake](redesign/next.bake), whose opening comment lists what's
settled; relations are settled in [redesign/relations/](redesign/relations/),
each file opening with what's settled for its relation. No grammar probe: no
built behaviour changed.

## bake: CSS-ify Schema Syntax

The source and target redesign, sketched in
[redesign/next.bake](redesign/next.bake) (2026-11-05);
[redesign/current.bake](redesign/current.bake) is the sheet it started from, in
today's syntax; `next.bake` adds a locale source exported per language and pages
in their namespace's folder.

The design is settled: [redesign/next.bake](redesign/next.bake) and each file in
[redesign/relations/](redesign/relations/) open with what's settled.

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
- [ ] [language/schema.md](docs/language/schema.md)
- [ ] [language/import.md](docs/language/import.md)
- [ ] [language/node.md](docs/language/node.md)
- [ ] [language/attribute.md](docs/language/attribute.md)
- [ ] [language/rule.md](docs/language/rule.md)
- [ ] [language/layer.md](docs/language/layer.md): its mermaid diagram in ASCII
- [ ] [language/export.md](docs/language/export.md)
- [ ] [language/config.md](docs/language/config.md)
- [ ] [language/errors.md](docs/language/errors.md)
- [x] [bake.ebnf](docs/bake.ebnf)
- [ ] [cli.md](docs/cli.md)
- [ ] [inspect.md](docs/inspect.md)
- [ ] [examples.md](docs/examples.md)
- [ ] [plugins.md](docs/plugins.md)
- [ ] [packages.md](docs/packages.md)

### Gaps

Found by migrating the docs; each stands as a quote or comment in the files
named. Each is settled in [redesign/](redesign/), then fixed in the docs where
it stands, and dropped from here; in settling order:

- [ ] **Kinds without `$annotations`:** what makes a `$defs` entry of a schema
      file a kind, and the JSON Schema that `mark()`, `ref()`, `rel()`, `*` as a
      key, `opposite()`, `any`, `?`, `*` and enums write
      ([schema.md](docs/language/schema.md))
- [ ] **Ids:** which attribute is a kind's id, always `name` today, and how a
      child node without one (`ui-data`) is identified: its full id, `--id`
      path, and what `#x` matches on it; the id attribute likely named in
      `@config` ([node.md](docs/language/node.md))
- [ ] **Storage:** key casing (camelCase today), and how `@import` merges child
      nodes and lists without ids ([attribute.md](docs/language/attribute.md),
      [tree.md](docs/language/tree.md))
- [ ] **Writable fields:** what stays read-only beside `name` and the id, now
      that rules build the tree's own children too
      ([attribute.md](docs/language/attribute.md))
- [ ] **Owned node lists:** whether each `{ ... }` adds an item to `tag: tag*`,
      what counts as given twice, how a rule edits or removes some items, and
      whether a second `owner: { ... }` on a single node configures it or
      replaces it ([inspect.md](docs/inspect.md),
      [attribute.md](docs/language/attribute.md))
- [ ] **Fields a kind lacks:** giving an attribute to a node whose kind lacks
      it, skipped or an error, as an annotation's `target:` skipped it
      ([attribute.md](docs/language/attribute.md),
      [errors.md](docs/language/errors.md))
- [ ] **Inspect:** its `<property>` argument, words and marks now that rules
      give attributes; its `<target>` is `source`, `map` or `target`
      ([cli.md](docs/cli.md), [inspect.md](docs/inspect.md))
- [ ] **Functions and expressions:** `map`, `filter` and `c(item)`, the
      comparisons ([rule.md](docs/language/rule.md),
      [bake.ebnf](docs/bake.ebnf))
- [ ] **Kind names in output:** `"$type": "data-table"` against PascalCase node
      names (`DataTable`) ([export.md](docs/language/export.md))
- [ ] **Nested kinds:** an inline kind's scope, and whether `data-table--column`
      stays ([schema.md](docs/language/schema.md))
- [ ] **Ids on target nodes:** whether `#x` on a target node reads its source's
      name, as `.x` and `[x]` do ([node.md](docs/language/node.md))
- [ ] **A required node left empty:** an error, as to-one says, or a warning
      with a placeholder ([errors.md](docs/language/errors.md),
      [rule.md](docs/language/rule.md))
- [ ] **Roots:** `page` and `layout`, always there, against `:root`'s
      `pages: page*` filled by a map ([node.md](docs/language/node.md))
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
- [ ] layer cases: `@layer`, orders on at-rules
- [ ] export cases: `@export`'s source side
- [ ] `10-output` and the CLI specs: `inspect source` and the output's words

### Wrap up

- [ ] the agent docs, [language.md](docs/agents/language.md),
      [cli.md](docs/agents/cli.md) and [inspect.md](docs/agents/inspect.md), in
      the new syntax, from the settled human docs
- [ ] every keyword of [bake.ebnf](docs/bake.ebnf) has its ASCII railroad in
      its concept's file in [docs/language/](docs/language/README.md)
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
