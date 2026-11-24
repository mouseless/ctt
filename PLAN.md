# Plan

This week's items, in order: the target tree, before the rest of
[ROADMAP.md](ROADMAP.md); the first is next, the rest planned when they start.

**Pick up here:** ctt: Target Schemas, the Target Schema and Tree spec task.
No grammar probe at the last parking: the refactor kept behaviour, and the one
change, a rule answer no longer showing `··INIT··` for an attribute the rule
didn't touch, reaches only `inspect` on a rule's location.

## ctt: Target Schemas

The target's schema and tree, `target-id` included, as
[schema.md](lang/schema.md) and [tree.md](lang/tree.md#target-tree) have them;
no rules yet.

### Target Schema and Tree

The process as always: spec prose, then cases, then code, each stopping for
review.

- [ ] **Spec:** read the target's parts of [schema.md](lang/schema.md),
  [tree.md](lang/tree.md#target-tree), [import.md](lang/import.md) and
  [config.md](lang/config.md) (`target-id`) against what the source built, and
  settle what differs before cases: a target node written in place or imported
  has no source, and how the two trees' names and IDs keep apart.
- [ ] **Parse:** `@target schema`, `@target tree`, `@import target` and the
  `target-id` setting, today warned `not-supported` and skipped
  (schema_parser.cr:13, tree_parser.cr:16, trees_parser.cr:22,
  rules_parser.cr:12), parsed as the source's are.
- [ ] **Load:** a target `Schemas::Schema` and `Trees::Tree`, through what loads
  the source (`Imports::Sources`), keyed by tree name, not hard-wired to the
  source: the same checks (types, `duplicate-id`, file defaults, `generated-id`,
  `cttl { ... }`), `target-id` naming its ID as `source-id` does.
- [ ] **Project and inspect:** a project holds both trees; `cttt inspect target`
  answers on the loaded target tree, its nodes and the values it was given,
  no rules yet ([inspect.md](docs/inspect.md)).
  - first, a result per tree: `tree`, `history`, `replay`, `inspect` and
    `export` move from `Result` into it, `Result` handing a question to the tree
    named; `Project`'s `Prepared` and the hints (`NoHitError` in
    rules/errors.cr, `RequiredMissingError` in attributes/errors.cr,
    `Result::PASS_SOURCE`) take the tree
- [ ] **Cases:** target ones in the groups the concepts give: `02-schema`,
  `01-tree`, `12-import` and `16-config`; `99-not-supported` and
  `00-sheet/001-entry-sheet` narrowed to what still waits (map rules, target
  rules, the target's export). The source's cases' target versions wait for
  ctt: Map and Target Cases.
- [ ] **Docs:** the pages' "not built yet" notes, `lang/agents/unbuilt.md` and
  `language.md`, [architecture.md](docs/architecture.md) for the second tree.

### Closing

- [ ] **Gate probes:** the iteration's gate per
  [specific.md](.agents/specific.md)'s Parking, read-only agent probes, each on
  a few groups of pages in [lang/](lang/README.md) and their cases in
  `lang/specs/`: a case contradicting the spec, a decision a case relies on
  that the spec doesn't state, and a rule of the pages that no case checks,
  with bug probes beside them; findings reported first and discussed, fixes
  after, as specs, then code.
- [ ] **Grammar probe:** a run per
  [its README](misc/evals/grammar-probe/README.md), on Opus, Sonnet and Haiku,
  its tasks first reaching the target schema and tree (B3 asking about them, C
  going further); its gaps proposed for this item, its answer key brought up to
  date.
- [ ] **Bench run:** `make bench`, every bench, its row and a note in
  [speed.md](docs/speed.md) against the last full run on its machine
  (B-2026-11-24), the refactors between them.

## ctt: Map Rules

Map rules and the depth-first target build, on ctt: Target Schemas, as
[target.md](lang/target.md#map-rules) and
[transformation.md](lang/transformation.md) have them.

- `Program` per node, part of this build, not a refactor before it, as nothing
  could test "unchanged" without a target to run: it runs one list of steps
  sorted by `{key, sequence}` (compiler.cr:122), the key `Matrix#value(order,
  phase)` (layers/ordering.cr:60-69): tier, then phase (`Custom`, `Build`,
  `Configure`), then level and offset, so within a tier the tree builds before
  it configures; a global order's key is its offset alone, outside tiers and
  phases. The target builds depth-first, each node, its subtree, then configures
  it ([transformation.md](lang/transformation.md#target-tree)), keeping tiers
  and `!global max` (transformation.md:36-37, 43-44): settle first whether each
  tier is a whole depth-first pass, and where globals run. The source keeps its
  order, as [layer.md](lang/layer.md) states.
  - traps: `state.earlier`, which lets `attr()` read values as they were before
    the rule (attr.cr:108, content.cr:36), clears when the running rule and key
    change (program.cr:44-48), so going node by node would clear it at each
    node; `Hits` records each step over all its hits (program.cr:52-56);
    `history.snapshot` fires once per rule before its first step, for replayed
    misses (history.cr:44-49); `History#reach` ranks and `OrderWarnings`'
    reads-later read the flat order; `index.candidates(step.rule)` matches
    each step over the whole tree, which the next bullet's automaton replaces
- found in the code, each done when its first case forces it:
  - a node's source, at the first map case: `Node#source` (nil on the
    source) and one `tested` (its source, else itself); `Compound#matches?`
    and `failed_simple_selector` hand `tested` to every simple selector but
    the type, root and item ones; `NodeIndex` files names by it; `Context`
    gains a `source` that `attr()` and `select()` read, `var()` walking
    `node`; `RunState` takes the root and index from the tree it reads
    ([selector.md](lang/selector.md#on-a-target))
  - with it, a second `SelectorChecker` on the target schema, `Checking`
    holding one for its calls, the same object on the source
  - a reached place, at `80-locale`'s map case: one record (node,
    attribute, key or index, value) that `Ending` yields for list values as
    `each_entry` does for entries, `Functions::Entry`, `Output::Entry` and
    `each_entry`'s triple folding into it, so a map rule knows each value's
    position
  - at the first depth-first case, `Program#execute`'s "apply one step to
    its hits" (program.cr:46-58) a method of its own, the flat and the
    depth-first loops calling it; `earlier` keyed by node, or cleared per
    rule and node
- built in the shape the speed work needs ([speed.md](docs/speed.md)): selectors
  matched top-down through one automaton, each node's context state and key
  known on entering it, even before a cache uses them
- done with their trace, as for relations, per rule and node, and `inspect map`
  reading it, headed as [inspect.md](docs/inspect.md#the-target) shows, the
  source line's parentheses gray on a terminal
- a map rule attaches what `select()` reaches, a position per node, value or
  entry ([target.md](lang/target.md#hashes)), and target rules build each one;
  it never gives data, so `ValueChecker`
  (`attributes/value_checker.cr`) gets a map check of its own, never the
  source's data check: `texts: select(:root ::l)` in `80-locale` attaches each
  `l` entry to `texts`, where the source's check would refuse a list in a hash

## ctt: Target Rules

Target rules, `content` and `::x` ending a selector, as
[target.md](lang/target.md#target-rules) and
[declaration.md](lang/declaration.md#content) have them, on what ctt: Calls
built for the source.

- their trace, and `inspect target` reading it, as `inspect map` does
- settle then: the error a target rule's `remove(select(...))` gives, since only
  source and map rules take it
- `fill-outside-map` for a target rule giving found nodes to a child node list,
  its case beside ctt: Calls' source one
- last, the target tree's export ([export.md](lang/export.md)),
  `@export target` written as the source's is; the UI sheet's real runs come
  later (ctt: UI Sheet Runs)

## ctt: Map and Target Cases

The corpus cases written for the source get their map and target versions, so
what's built for the source is checked on the target too:

- cases on the schema and tree that hold for any tree: a target version
- cases on what all rules share, not on the source alone: an `@map` and an
  `@target` version
- export cases and CLI specs: a target version
- the baked coverage check ([its README](misc/evals/baked-coverage/README.md)):
  every map rule, target rule and target export the sheets wait for that now
  runs goes live, hitting a member of its model; the rest keep their
  `waits for` up to date, the UI questions' counts too

### Design

Object design and architecture changes, each behaviour unchanged, `make test`
green after each. 23 folder pairs still depend on each other both ways (a
`Folder::` count over `tool/src/ctt`), most of them the concept folders and
`transforming/`. Each task names the types it invents for confirmation first.

- **Step contract down:** `Step`, the run state a step needs and `Action` in
  `declarations/`, so that the concept folders depend on it and only
  `transforming/` sits above. The run state as methods (report an error,
  request an attribute, record a change, build or drop a node, a function
  context), its fields private. The history's "start, compare, edit, record"
  written once in `AttributeStep`; an order object (sort key, name, tier,
  phase) for the 12-field constructor, `name` and `name_id` derived,
  `function` pushed down to `ValueStep`.
- **Attribute kinds:** one object per attribute type (Abstract Factory) giving
  the checker, the step and the phase, chosen once per declaration; the ref
  checker picked there, not inside `ValueChecker`; one abstract `check`. A
  compile context (schema, custom attributes, warnings) built whole, replacing
  `SelectorChecker` as the carrier and its `customs` setter;
  `Functions::Checking` on it. The kind answers the `ref?`/`node_type?`/`mark?`
  tests elsewhere (about 35, 15 folders); `Attribute#child_type(schema)` for
  the child lookup copied in `TreeExport`, `Sources` and `TreeTypeCheck`.
- **Values:** subclasses per value form (literal, call, entry, block), each call
  bound to its function once at compile, each with `check`, `given` and
  `evaluate`; `Declarations::Value` and its `.syntax` unwraps go, and the run
  no longer looks a function up by name per node. The step's value source
  (auto, empty, computed, literal) chosen at compile (Strategy), not a nil
  `value` decoded per node; `ValueStep#give` and `action` split by it. Entry
  evaluation written once (three steps); data types passed as `DataType`s,
  names only in messages, `items` and the `nodes:` flag replaced.
- **Selectors:** `Selector`, `Compound` and the combinators in `selectors/`,
  `syntax/` keeping records (syntax <-> selectors); the combinators carrying
  their own `miss`, `unmatched`, `reached`, `owner?`; the simple selectors
  their schema check and reads, no `is_a?` switches in `SelectorChecker`,
  `OrderWarnings`, `NodeIndex`. `Ending` split: a `Search` in `selectors/` that
  `Program`, `Ending` and `Result#nodes` share (functions <-> selectors), the
  typing on the compile context, `places`/`placed_owner` with the content
  rewrite in its own class out of `Compiler`.
- **Inspect out of the core:** an inspection class taking a `Result` (the
  question's selector parsed, ref IDs, hints, the explainer), `Result` keeping
  tree, history, replay and checks (output <-> transforming); the question as
  plain data in `diagnostics/`, only Output wording a hint, errors carrying the
  tree name (diagnostics <-> output). `History`'s miss snapshots and rank
  tables extracted for the replay only.
- **Tree owns its index:** `Tree` updates `NodeIndex` on build, remove and an
  ID edit, or notifies it (Observer); the steps' five hand syncs gone, node
  JSON edited only through `Node` methods.
- **The smaller ones:** the merge as `Trees::Merge` out of `Sources`;
  references (link, unreference, write IDs, resolve) in `cross_links/` with
  `Node` delegating; `AttributeDeclaration` inlined, `SchemaBlocks` building
  the `Attribute`; each `DataType` owning its name (attributes <-> schemas);
  `String#naming` split into interning, case forms and hints; a `Schema`
  always present, empty when none; the `Custom` phase dropped for the sort
  key, as layer.md gives a custom attribute no phase; `glob?` below parsing
  and sheets (parsing <-> sheets); `RunState#requested` and `earlier` as
  objects with an owner.
- **Tests per type:** contract tests for `Step` and collaboration tests per
  step and checker, once each can be built alone.

---

milestone: target tree

---

## ctt: Defaults

`!default` on a declaration, editing only if still empty
([declaration.md](lang/declaration.md)).

- the parser already reads it (`TokenNonterminals#read_suffix`) and raises "not
  supported"; the run skips a value, a mark or a child node that's already
  there, in the places `auto` does, the history showing `unchanged`
- settle "still empty" first: missing only, as `auto` reads it, so a tree's `""`
  stays (the lean), or `""`, `0` and `[]` too
- a misplaced `!default` on an at-rule or a rule points at the rule's start
  (`14-layer/906-order-syntax-errors`), while every other error points at its
  token: point it at the `!default` then
- `!default` on a custom attribute waits for custom attributes, from ctt: Calls
  in [PLAN.md](PLAN.md)

## ctt: Declared Errors

`@error "message";` in a rule's block ([rule.md](lang/rule.md#error)): every
node the rule matches fails the build with the message, code `declared-error`,
once every rule of its pass has run; for baked's build-time checks, such as a
GET action with a body.

## ctt: Locations in JSON

A value's error inside a schema or tree file points at its line and column, and
one inside a tree written in place at its `{` ([errors.md](lang/errors.md));
invalid JSON points at where it breaks, in a file or in place.

## ctt: Unions and Enums

Unions of types and enums of strings (`size: number | "auto";`,
`severity: "low" | "high";`, [attribute.md](lang/attribute.md#values)),
an enum's value given as a string checked against the list, so a typo still
fails; a schema file's `anyOf` and `enum`.

---

milestone: language implementation

---
