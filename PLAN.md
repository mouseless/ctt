# Plan

The item in progress, from the language maturization milestone of
[ROADMAP.md](ROADMAP.md).

**Pick up here:** the corpus migration below, at `>` and nested rules; then
lists of child nodes, and cross-link, in bulks of at most five, each case with
literal names. No grammar probe at this parking: the migration is halfway, and
old-syntax tasks would only report the switch; the wrap-up runs one.

## bake: CSS-ify Schema Syntax

The source and target redesign (2026-11-05), settled and in the docs but for the
points under Before closing. The sheets it was sketched in, the target sheet
`next.bake`, the sheet it started from, `current.bake`, and a sheet per relation
shape, are in git history: `git show 5e0ceff:redesign/next.bake`.

Scope: the spec is rewritten whole, as it specifies the whole language today;
the code moves only what it builds today to the new syntax: at-rules,
`@source schema`, `@import`, `@source` with flags and owned nodes, orders and
the source export. `@map`, `@target`, `rel()`, expressions and the locale and
target exports stay "not supported yet", an unbuilt block warned and skipped as
now. No dual syntax: the parser switches at the first migrated case, the old
keywords then syntax errors. The roadmap's items after this one build the rest.

### Corpus and code

Together, case by case, TDD: rewrite a case in the new syntax, see it red, make
it pass, refactor, then the next; at most 5 cases a bulk, each reviewed. The
first case switches the parser: every case not yet rewritten, and
`evals/baked-coverage/`, goes pending until its turn, and `agent_docs_spec.cr`
until the agent docs move. The cases build up in the language docs' flow, page
by page, each case rewritten on what the earlier ones built. Each error or
warning a case expects carries its code from
[errors.md](docs/language/errors.md), given to its error class (`code:` in the
error macros) as the case comes back, and its message as errors.md words it:

- [x] reorganize `specs/` first, in today's syntax: a group per concept, in the
      README's order, each case moved to the concept it's about, every case
      still green
- [x] the switch, `00-sheet/001-entry-sheet`: sheet.md's typical entry sheet,
      every at-rule and its comments, a required sheet exporting the source tree
      unchanged, the target side warned and skipped, `inspect source` on it.
      Left for later cases: `MIGRATED` in `fixtures_spec.cr` lists the cases
      that run; the other specs that still use the old syntax are `pending`,
      tagged `# TEMP: until its case migrates`; the CLI's help and messages
      still say `annotations`, `import` and `src`; two loading errors still
      say `define`, until their tree and import cases; the benches
      (`cli/bench/`) write old sheets, until marks are built
- [x] the rest of sheet: requires in depth, paths, comments as reasons,
      syntax errors, unknown at-rules; names go with tree's IDs
- [x] tree, schema and attribute: tree's, schema's and attribute's cases done,
      each page checked against them; `@source schema` reads kinds, primitive
      attributes and defaults
- [x] literal names, as [.agents/specific.md](.agents/specific.md)'s corpus
      section says, in every case migrated before `04-extension`'s marks
- [x] extension, first part: marks, a single child node, lists of child nodes
      declared in a block (`properties: property*`), and a schema written
      whole, its root holding the nodes (`02-schema/005-node-lists`);
      `003-mark-across-sheets` split from sheet's old `import-sheet`
- [x] settle the spec gaps before the code: IDs, lists, `empty`, lists of marks
      and `.x` on a ref, all in the docs
- [x] IDs, as [tree.md](docs/language/tree.md#id) says: `01-tree`'s cases and
      `02-schema/907-id-not-string`; the rest of IDs goes with lists of child
      nodes (numbering), cross-link (exported generated IDs), the target and
      `16-output` (the shown prefix growing on a clash)
- [x] lists on attributes: `03-attribute`'s `008-list-values`, `009-empty`,
      `904-too-many-values` and `902-declaration-errors`' `empty` on a boolean.
      `exclude()` and `select()` go with functions, `empty` on a child node with
      lists of child nodes
- [x] lists of marks: `04-extension/009-mark-list` (given in the build phase,
      `.tags` failing on an empty list) and `903-bare-mark-list`
- [ ] `>` and nested rules ([rule.md](docs/language/rule.md#nested-rules)):
      the `>` combinator, `parent { child { } }`, `> child`, and `&` in any
      compound, once, a kind before it narrowing it (`type&`)
      ([selector.md](docs/language/selector.md#scope)); they replace the old
      `&::name { ... }` part, so a child node is edited nested,
      `type#order { > entity { rank: 1; } }`, as
      `specs/04-extension/006-edit-instances` at commit `231bb00` did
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
      node giving `{}` ([attribute.md](docs/language/attribute.md#values))
- [ ] cross-link on IDs: `ref()`, a ref naming a node by its ID, read from a
      schema file as `"$ref": "#/$defs/$Ref", "$kind": ...`
      ([cross-link.md](docs/language/cross-link.md)) instead of today's `x-ref`
      (`Schema::X_REF`, `UnknownRefKindError`, the comments naming it,
      [docs/architecture.md](docs/architecture.md)); the `05-cross-link` cases,
      `002-annotation-in-reference` merging into `002-nested-ref`;
      `04-extension/902-several-errors` back with them; an exported ref to a
      node with a generated ID writing it as its value, and as the node's ID
      when the node is exported too ([tree.md](docs/language/tree.md#id))
- [ ] import: schema and tree files
- [ ] rule, selector, declaration and function: `none`, values, filters; their
      parsers split by the parser rule in
      [docs/architecture.md](docs/architecture.md) (`SelectorParser`,
      `FilterParser`, `DeclarationParser`, `ValueParser`), counted over the
      whole grammar; `09-declaration/904-misplaced-declarations` drops its `id`
      line, now `01-tree/902-id-edited`; `.x` only on a mark, a child node or a
      ref, primitive data (a primitive, a list of them, `json`), a relation, or
      filters on a list of marks (`.tags(...)`) `dot-filter` with a case:
      `MarkFilter` takes any attribute today; calls beyond `exclude()` (built on
      a list of values: one argument, `DeclarationParser::FUNCTIONS`),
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
      "member" becomes "node" (the answer's `members` and `member`,
      `SelectorChecker::ANY_KIND`, the ref and children errors' messages); the
      CLI's `<property>` argument now names an attribute, as `::x` does, so it
      goes or stays as a short form (settle it then); and whether `::x` on a
      node whose kind lacks `x` lists the rules giving it, as it does today, or
      says the kind has no `x`; a transcript, plain and styled, with generated
      IDs shown short (`ui-route Order.x23fd9a`), in headings and a ref's value
      alike, one sibling's grown past 6 digits by a clash, while JSON and YAML
      keep them whole; a list's lines in text: `empty` printed as `[]` and
      `none` as `~~~ null` today, to settle; an `exclude()` line printed as
      `---` without the value it took out

### Before closing

- [ ] go over every page of [docs/language/](docs/language/README.md) and do
      what can be done before closing this item, refactorings and structure
      changes included
- [ ] the settled points not in the docs yet: how a `$def`'s key names its kind,
      kebab-cased (`Type` is `type`, `DataTable/$defs/Column` is
      `data-table--column`), in
      [schema.md](docs/language/schema.md#json-schema), only its samples show it
      today; in [cross-link.md](docs/language/cross-link.md#roles), a far end's
      attribute merging with a role's of the same type (role-conflict covers
      only another type), and a rule's `label: none` on a reached far end
      sorting with the relation's write, the last winning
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
- [ ] a spec versus corpus check, by agent probes reading only
      [docs/language/](docs/language/README.md) and `specs/`: every case
      respects the spec, and every decision a case relies on, worth a reader
      knowing, is in the spec; each finding fixed in the case or the doc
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
