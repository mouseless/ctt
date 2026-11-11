# Plan

The item in progress, from the language maturization milestone of
[ROADMAP.md](ROADMAP.md).

**Pick up here:** the corpus migration below, at lists of child nodes; then
cross-link. No grammar probe at this parking: the migration is halfway, and
old-syntax tasks would only report the switch; the wrap-up runs one.

## bake: CSS-ify Schema Syntax

The source and target redesign (2026-11-05), now in the docs but for the points
under Before closing; its sketches are in git history:
`git show 5e0ceff:redesign/next.bake`.

The code moves what it builds to the new syntax, with no dual syntax; `@map`,
`@target`, `rel()`, most expressions and the target exports stay unbuilt blocks,
warned and skipped, for the roadmap's later items.

### Corpus and code

Case by case, TDD, at most five a bulk, each reviewed, in the docs' page order,
each case built on the earlier ones and with literal names. Cases not yet
rewritten (in `IGNORED_FIXTURES`), `evals/baked-coverage/`, `agent_docs_spec.cr`
and the specs tagged `# TEMP: until its case migrates` stay pending until their
turn. An expected error or warning carries its
[errors.md](docs/language/errors.md) code and wording:

- [x] done: `specs/` regrouped by concept; sheet, tree, schema and attribute;
      literal names; extension's marks, a single child node and lists of child
      nodes declared in a block; the spec gaps settled; IDs; lists on
      attributes; lists of marks; `>` and nested rules, `::x` as a step to a
      child node, a node's block a rule of its own, orders through nesting; the
      gaps from the review of marks and lists; `99-not-supported`; `CASE:` lines
      across the corpus; inspect's `<property>` dropped; `sample/`, `README.md`
      and `make run` in the new syntax; the iteration's gate, its findings and
      three decisions (an untyped property is `json`, a file's `enum` refused
      until built, a renewed child node keeps its ID); a second gate, its
      findings and eight decisions; a third gate, its two contradictions (an
      attribute declared again takes its latest declaration whole)
- [ ] lists of child nodes
      ([declaration.md](docs/language/declaration.md#a-list-of-child-nodes):
      each `{ ... }` an item, `duplicate-id`, items edited by selecting them,
      `.x(filters)` passing on one item), each list numbering its items as
      they're loaded or added and never reusing a number until it's emptied
      ([tree.md](docs/language/tree.md#id)), so a removal changes no other
      item's generated ID. The old syntax built these as multiple annotations,
      so its cases come back from commit `231bb00`, in the old syntax under
      `specs/04-extension/` (`git show
      231bb00:specs/04-extension/006-edit-instances/main.bake`):
      `005-child-node`'s list half (the old `004-multiple-annotation`),
      `007-child-node-filter` (the old `005-annotation-instance`) and
      `006-edit-instances`, its `inspect.txt` too (an item's lines together, a
      miss on an add, a removal that changed nothing, the tree's value and a
      struck edit on the same item). `::x(filters)` on positions isn't one of
      them: it fills positions, for map and target rules; `empty` on a child
      node giving `{}` ([attribute.md](docs/language/attribute.md#values)); `::x
      > *` and a space through a list of child nodes, as on a single one
      (selector.md)
- [ ] cross-link on IDs: `ref()`, a ref naming a node by its ID, read from a
      schema file as `"$ref": "#/$defs/$Ref", "$kind": ...`
      ([cross-link.md](docs/language/cross-link.md)) instead of today's `x-ref`
      (`Schema::X_REF`, `UnknownRefKindError`, the comments naming it,
      [docs/architecture.md](docs/architecture.md)); the `05-cross-link` cases,
      `002-annotation-in-reference` merging into `002-nested-ref`;
      `04-extension/902-several-errors` back with them; an exported ref to a
      node with a generated ID writing it as its value, and as the node's ID
      when the node is exported too ([tree.md](docs/language/tree.md#id))
- [ ] import: schema and tree files; `MissingSourceFileError`'s message saying
      `define`; the grouped form, `@import { source { ... } target { ... } }`,
      and a comma list of files; a tree merged across required sheets, in
      require order, and whether order within one sheet counts
- [ ] rule, selector, declaration and function: `none`, values, filters; their
      parsers split by the parser rule in
      [docs/architecture.md](docs/architecture.md) (`SelectorParser`,
      `FilterParser`, `DeclarationParser`, `ValueParser`), counted over the
      whole grammar; `09-declaration/904-misplaced-declarations` drops its `id`
      line, now `01-tree/902-id-edited`; `.x` only on a mark, a child node or a
      ref, primitive data (a primitive, a list of them, `json`), a relation, or
      filters on a list of marks (`.tags(...)`) `dot-filter` with a case:
      `MarkFilter` takes any attribute today; calls beyond `exclude()` (built on
      a list of values: one or more values, `DeclarationParser::FUNCTIONS`),
      `exclude(select(...))` with `select()`; with the second function, one
      place for the standard library, a `Function` per function holding its
      name, arguments and what it does, which the parser asks for names
      (`DeclarationParser::FUNCTIONS`) and the run for behaviour, replacing
      `Step::EXCLUDE` (TEMP)
- [ ] target: unbuilt `@map` and `@target` warned and skipped
- [ ] export: `@export`'s source side, in any sheet, each its own, the last one
      writing a file winning, paths inside `@config`'s `out-dir`; `write-failed`
      pointing at the `@export`'s path in the sheet, as errors.md shows, not at
      the file
- [ ] layer: `LayerParser` and `OrderParser` by the parser rule; `@layer`,
      orders on at-rules, a level's offsets from -5000 to +5000
      (`OrderParser::SLOT`, renamed after offsets), `!default` only before an
      order, no `order` in `@config`: an at-rule's default is `main base`; cases
      for what the deleted `layer_parser_spec.cr` checked: an entry with no
      index going last (`005-define-layer`), an unknown axis and an unknown
      index (`904-layer-placement`)
- [ ] config: `source-id` and `target-id` naming the ID attribute
      ([tree.md](docs/language/tree.md#id)); the code reads
      `Domain::Node::ID_ATTRIBUTE`, always `id`, today
- [ ] `16-output` and the CLI specs: `inspect source` and the output's words:
      `inspect`'s missing-target errors naming `annotations` (`errors.cr`);
      "member" becomes "node" (the answer's `members` and `member`,
      `SelectorChecker::ANY_KIND`, the ref and children errors' messages); and
      whether `::x` on a node whose kind lacks `x` lists the rules giving it, as
      it does today, or says the kind has no `x`; a transcript, plain and
      styled, with generated IDs shown short (`ui-route Order.x23fd9a`), in
      headings and a ref's value alike, one sibling's grown past 6 digits by a
      clash, while JSON and YAML keep them whole; a list's lines in text:
      `empty` printed as `[]` and `none` as `~~~ null` today, to settle; an
      `exclude()` line printed as `---` without the value it took out

### Before closing

- [ ] go over every page of [docs/language/](docs/language/README.md) and do
      what can be done before closing this item, refactorings and structure
      changes included
- [ ] the settled points not in the docs yet: in
      [cross-link.md](docs/language/cross-link.md#roles), a far end's attribute
      merging with a role's of the same type (role-conflict covers only another
      type), and a rule's `label: none` on a reached far end sorting with the
      relation's write, the last winning
- [ ] which of the design's reasons the docs give a reader, as plain facts: the
      target built whole, as an export's rules select on the built tree; only a
      relation has an opposite; `~` on the source side only, for performance, no
      re-matching keeping the target build a single pass (revisit if a sheet
      truly needs the target's own structure); inline data free-form JSON;
      inline kinds (`data-table--column`), as baked has such pairs, with no
      better name without magic; numbers and operators waiting for a sheet
      needing them

### Wrap up

- [ ] revisit `error:` ([declaration.md](docs/language/declaration.md#error)),
      settled 2026-11-10 for G15 but not sure: a reserved declaration name that
      fails the build, its code `declared-error`
- [ ] the unit specs: only what the corpus can't observe stays, in the new
      vocabulary; the rest becomes cases
- [ ] `evals/baked-coverage/` and the evals' setups in the new syntax;
      `sample/`'s commented-out parts back in as they're built. The coverage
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
- [ ] the agent docs, [language.md](docs/agents/language.md),
      [cli.md](docs/agents/cli.md) and [inspect.md](docs/agents/inspect.md), in
      the new syntax, from the settled human docs
- [ ] add a `--human` flag to cancel `--agent` or make sure it's human mode even
      if in an agent environment
- [ ] every keyword of [bake.ebnf](docs/bake.ebnf) has its ASCII railroad in
      its concept's file in [docs/language/](docs/language/README.md)
- [ ] the full ASCII railroad of the grammar, every named railroad together,
      next to [bake.ebnf](docs/bake.ebnf)
- [ ] `editors/nvim/syntax/bake.vim` for the new keywords and symbols
- [ ] [docs/architecture.md](docs/architecture.md) for any structural change,
      and [.agents/specific.md](.agents/specific.md)'s corpus and sheet style
      sections
- [ ] audit for leftovers: grep the repo for the old syntax (`define`,
      `annotations {`, `c(`, `..query` as a relation, `source(`, `sibling(`,
      `context(`, `get(`, `:first`, `localize`, `#("`) and for `Gap:` alerts and
      `gap:` comments, and cross-check [ROADMAP.md](ROADMAP.md)
- [ ] the last spec versus corpus check, on the whole corpus, as each
      iteration's gate runs it ([.agents/specific.md](.agents/specific.md)), by
      agent probes reading only [docs/language/](docs/language/README.md) and
      `specs/`: every case respects the spec, and every decision a case relies
      on, worth a reader knowing, is in the spec; each finding fixed in the case
      or the doc
- [ ] a three persona inconcistency probe run
- [ ] a grammar probe run, its gaps added to the roadmap
- [ ] a perf test: `make bench` (`cli/bench/`) in the new syntax, on a tree of
      thousands of nodes without given IDs in long lists, compared with the run
      before this item: the load's type check and dropping of undeclared
      attributes, generated IDs hashed per node (`Node#id`, memoized), `#x` that
      may be a generated prefix narrowing by kind instead of the name index
      (`NodeIndex`), and inspect's short IDs comparing each node with all its
      siblings (`Id#shown`, quadratic in a list's length); a slowdown fixed or
      recorded in [docs/speed.md](docs/speed.md)
