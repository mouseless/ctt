# Plan

The item in progress, from the language maturization milestone of
[ROADMAP.md](ROADMAP.md).

**Pick up here:** the corpus migration below, at settling the spec gaps:
today's decisions into the docs and the open questions answered; then IDs,
lists, `>` and nested rules, child nodes on IDs and lists, and cross-link, in
bulks of at most five, each case with literal names.
[redesign/](redesign/) keeps only what the docs don't say yet. No grammar
probe at this parking: the migration is halfway, and old-syntax tasks would only
report the switch; the wrap-up runs one.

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
- [ ] settle the spec gaps before the code: every decision below goes into
      [docs/language/](docs/language/README.md) and
      [inspect.md](docs/inspect.md) first, and the open questions get settled:
      IDs (tree.md's ID section, inspect.md's headings and its `tag[0].label`
      sample, declaration.md's "an ID left out generated"); lists (`none`
      removing, `empty` replacing `[]`, `auto` on a removed list; open: an
      empty list in a filter, what a list of marks is); `.x` on a ref (open);
      and any other gap found on the way
- [ ] IDs (decided 2026-11-10), cases in `01-tree`: every node has an ID. An
      explicit one exists only where the schema declares `id`: only there can
      the tree or a rule give one, and only those are exported, matched by
      `#name` and joined into ref IDs. Every other node gets a generated ID,
      never shown, inspect included, and free to change between runs, for refs
      and relations to work; an exported ref to such a node exports the
      generated ID on both sides, the ref's value and the node's `id`, when
      both are exported. In inspect, a node with an explicit ID is headed
      by its kind and ref ID (`tag Order.sale`), and one without by its owner
      and place: a single child node `type Order::ui-route`, a list item
      `type Order::tags[0]`, its attributes under it, not under its owner as
      [inspect.md](docs/inspect.md#more)'s `tag[0].label` sample has them
- [ ] lists on attributes ([attribute.md](docs/language/attribute.md#lists)):
      list values (`aliases: string*`), comma values, a set, `exclude()`,
      `select()`, `{ ... }`, `empty` and the rest of lists. Decided
      2026-11-10: `none` always removes an attribute, a list too; a new
      reserved word, `empty`, gives an empty list, replacing the `[]` literal
      (`--locale-keys: empty !default;` in
      [config.md](docs/language/config.md),
      [function.md](docs/language/function.md#add) and
      [bake.ebnf](docs/bake.ebnf)), and attribute.md's "`none` empties the
      list" changes; `auto` on a removed list gives an empty one. A rule
      writing a list replaces `ChildrenFieldError` ("holds the member's
      children and can't be set"). To settle
      first: whether an empty list passes a filter (`[]` is truthy, so
      `[aliases]` matches it)
- [ ] lists on marks. To settle first: what a list of marks is
      (`tags: mark(string)*`?), and whether `.tags` passes on an empty one
- [ ] `>` and nested rules ([rule.md](docs/language/rule.md#nested-rules)):
      the `>` combinator, `parent { child { } }`, `> child`, and `&` in any
      compound, once, a kind before it narrowing it (`type&`)
      ([selector.md](docs/language/selector.md#scope)); they replace the old
      `&::name { ... }` part, so a child node is edited nested,
      `type#order { > entity { rank: 1; } }`, as
      `specs/04-extension/006-edit-instances` at commit `231bb00` did
- [ ] child nodes on IDs and lists: a single child node gets its generated ID.
      The first part built it without one: the object under its owner's key,
      its `Node` knowing that key (`Node#attribute`), `name` `""`, known as
      `Edited::child`, which clashes with `bake inspect --id`, reading
      `Order::child` as node `Order` and its attribute `child`, so no child
      node is reachable by `--id`; and nothing needing a generated ID (a ref
      to it, a list item with no `id`) has one. Then lists of child nodes
      ([declaration.md](docs/language/declaration.md#a-list-of-child-nodes):
      each `{ ... }` an item, `duplicate-id`, items edited by selecting them,
      `.x(filters)` passing on one item). The old syntax built these as
      multiple annotations, so its cases come back from commit `231bb00`, in
      the old syntax under `specs/04-extension/` (`git show
      231bb00:specs/04-extension/006-edit-instances/main.bake`):
      `005-child-node`'s list half (the old `004-multiple-annotation`),
      `007-child-node-filter` (the old `005-annotation-instance`) and
      `006-edit-instances`, its `inspect.txt` too (an item's lines together, a
      miss on an add, a removal that changed nothing, the tree's value and a
      struck edit on the same item).
      `::x(filters)` on positions isn't one of them: it fills positions, for
      map and target rules
- [ ] cross-link on IDs: `ref()`, a ref naming a node by its ID; the
      `05-cross-link` cases, `002-annotation-in-reference` merging into
      `002-nested-ref`; `04-extension/902-several-errors` back with them
- [ ] import: schema and tree files
- [ ] rule, selector, declaration and function: `none`, values, filters; their
      parsers split by the parser rule in
      [docs/architecture.md](docs/architecture.md) (`SelectorParser`,
      `FilterParser`, `DeclarationParser`, `ValueParser`), counted over the
      whole grammar; `09-declaration/904-misplaced-declarations` drops its `id`
      line, now `01-tree/902-id-edited`; `.x` only on a mark or a child node,
      and maybe a ref (settle it then), any other attribute an error with a
      case: `MarkFilter` takes any attribute today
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
- [ ] config
- [ ] `16-output` and the CLI specs: `inspect source` and the output's words:
      "member" becomes "node" (the answer's `members` and `member`,
      `Compiler::ANY_KIND`, the ref and children errors' messages); the CLI's
      `<property>` argument now names an attribute, as `::x` does, so it goes
      or stays as a short form (settle it then); and whether `::x` on a node
      whose kind lacks `x` lists the rules giving it, as it does today, or
      says the kind has no `x`

### Before closing

After the corpus and code, before the wrap-up: go over every page of
[docs/language/](docs/language/README.md) and do what can be done before closing
this item, refactorings and structure changes included, e.g. the build and
configure separation ([declaration.md](docs/language/declaration.md#phases)),
as the target's per-node phases need it
([transformation.md](docs/language/transformation.md#target-tree)).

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
- [ ] remove [redesign/](redesign/) once all of it lives in the spec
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
