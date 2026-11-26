# Plan

This week's items, in order: the target tree, before the rest of
[ROADMAP.md](ROADMAP.md); the first is next, the rest planned when they start.

**Pick up here:** ctt: Target Schemas, Closing's Grammar probe.

## ctt: Target Schemas

The target's schema and tree, `target-id` included, as
[schema.md](lang/schema.md) and [tree.md](lang/tree.md#target-tree) have them,
and its required check: a target tree passes it with every required value given
in place or by a schema default. No rules and no inspect yet.

### Closing

- [ ] **Grammar probe:** a run per
  [its README](misc/evals/grammar-probe/README.md), on Opus, Sonnet and Haiku,
  its tasks first reaching the target schema and tree (B3 asking about them, C
  going further); its gaps proposed for this item, its answer key brought up to
  date.
  - B3 asks four more, each valid or not, with its code: `owner: ref(page)?;`
    in a `@target schema` (no, `source-only-attribute`); a `@target tree` with
    no target schema (no, `missing-schema`); `@config { target-id: "route"; }`
    (yes, target nodes found by `route`); `"locales": { "en": { "id": "tr" } }`
    in a tree, `locales: locale#` (no, `id-mismatch`)
  - C goes further: it declares the target schema its pages need in a
    `@target schema` block, buttons with a label and a variant, where it
    invented or commented one before; the run accepts it, its target rules
    still skipped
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
- the cases below run on the target trees ctt: Target Schemas loaded, whose
  nodes have no source, so `#x` and every other test on the source never match
  them
  ([transformation.md](lang/transformation.md#in-place-and-imported-nodes)):
  each case's first map rule maps them to their source twins, merged by ID, and
  its other rules select them by that source
- done with their trace, as for relations, per rule and node, and `inspect map`
  reading it, headed as [inspect.md](docs/inspect.md#the-target) shows, the
  source line's parentheses gray on a terminal
  - 00-sheet/101-require: a map rule in `base.ctts`, beside its source rule,
    `inspect map` showing its file
  - 00-sheet/102-later-sheet-wins: a map rule in each sheet, on the same node,
    `inspect map` showing the later sheet's winning
  - 00-sheet/301-line-comment: its source rules' comments on map rules, `inspect
    map` showing each reason
  - 00-sheet/402-backtick-names: its backticked selectors on map rules, `inspect
    map` showing each as written
  - 01-tree's ID cases (101-id, 102-ref-id, 103-generated-id, 105-id-prefix,
    106-shadow-id, 107-nested-generated-id, 108-shared-id-prefix): their ID
    selectors on map rules, on the target trees ctt: Target Schemas set up,
    `inspect map` answering where the case asks
  - 01-tree/201-parent and 202-inline-parent: their parent selectors on map
    rules
  - 98-output: a layout case for `inspect map`'s answer, as
    [inspect.md](docs/inspect.md#the-target) shows it, text, styled and every
    field
- a map rule attaches what `select()` reaches, a position per node, value or
  entry ([target.md](lang/target.md#hashes)), and target rules build each one;
  it never gives data, so `ValueChecker`
  (`attributes/value_checker.cr`) gets a map check of its own, never the
  source's data check: `texts: select(:root ::l)` in `80-locale` attaches each
  `l` entry to `texts`, where the source's check would refuse a list in a hash
- the existing cases, map rules melted into them:
  - 00-sheet/001-entry-sheet: `@map {}` read, its warning gone
  - 00-sheet/103-folder-glob: a map rule in each sheet, tree.yml showing the
    folder's two ran in path order and the nested one didn't
  - 00-sheet/104-nested-glob: a map rule in each sheet, tree.yml showing the
    subfolder's ran before `z-last.ctts`'s, paths sorted as text
  - 00-sheet/105-required-once: a map rule in `base.ctts` and in `cleanup.ctts`,
    tree.yml showing base's ran once
  - 00-sheet/106-nested-require: a map rule in `common.ctts` and in `base.ctts`,
    tree.yml showing common's ran before base's
  - 00-sheet/107-require-in-place: a map rule before the require, one in
    `later.ctts` and one after it, tree.yml showing the sheet applied where its
    require stands
  - 00-sheet/401-names: its names on map rules, digits, `any` and escapes,
    tree.yml showing each hit
  - 00-sheet/901-sheet-errors: one of its three rule syntax errors moved into
    an `@map` block, not repeated: syntax errors roll between rule kinds, so
    once Target Rules is in, each of the three sits in its own, `@source`,
    `@map` and `@target`
  - 00-sheet/902-unclosed-rule: its unclosed rule block an `@map` one, rolling
    as 901's do (931-unclosed-comment's goes to `@target` with Target Rules,
    903-unclosed-string staying in its `@target schema`)
  - 00-sheet/941-invalid-names: some of `attribute-dashes.ctts`'s `--` rule
    lines moved into an `@map` block, rolling as 901's do
  - 01-tree/921-parent-only: its parent selectors in an `@map` block, the same
    `unknown-attribute`
  - 01-tree's `3xx`, the Target tree section's map cases: a map rule attaching
    each target node to its source, a single child taking its parent's source, a
    list empty until a map rule fills it, and a node written in place merging by
    ID with what a map rule builds
  - 02-schema/101-node-lists: a map rule filling its node list on the target
    twin
  - 02-schema's unknown node types (911, 912, 913, 931-own-defs,
    934-inline-short-name): a rule naming one in an `@map` block, the message
    listing the target schema's node types, not the source's
  - 99-not-supported/110-target-read: its `@map` goes, built now

## ctt: Target Rules

Target rules, `content` and `::x` ending a selector, as
[target.md](lang/target.md#target-rules) and
[declaration.md](lang/declaration.md#content) have them, on what ctt: Calls
built for the source.

- in the cases below, a target rule finds a loaded node by the source its case's
  map rules attached (ctt: Map Rules); one no map rule reached has no source,
  and only its node type selects it
- their trace, and `inspect target` reading it, as `inspect map` does
  - 00-sheet/001-entry-sheet: inspect.yml asks about the target's `Unchanged`
    node too, beside the source's
  - 00-sheet/101-require: a target rule in `base.ctts`, beside its source rule,
    `inspect target` showing its file
  - 00-sheet/102-later-sheet-wins: a target rule in each sheet, on the same
    node, `inspect target` showing the later sheet's winning
  - 00-sheet/301-line-comment: its source rules' comments on target rules,
    `inspect target` showing each reason
  - 00-sheet/402-backtick-names: its backticked selectors on target rules,
    `inspect target` showing each as written
  - 01-tree's ID cases (101-id, 102-ref-id, 103-generated-id, 105-id-prefix,
    106-shadow-id, 107-nested-generated-id, 108-shared-id-prefix): their ID
    selectors on target rules, on the target trees ctt: Target Schemas set up,
    `inspect target` answering where the case asks, and for the nodes
    104-missing-id, 109-generated-id-clash and 401-merging ask about
  - 01-tree/201-parent and 202-inline-parent: their parent selectors on target
    rules
  - 02-schema/301-node-types: `inspect target` showing a node's type, as the
    source's answer does
  - 98-output: a layout case for `inspect target`'s answer, as
    [inspect.md](docs/inspect.md#the-target) shows it, text, styled and every
    field
  - 98-output/901-error-hint: the target's `required-missing` gains its hint,
    `cttt inspect target ...`
- settle then: the error a target rule's `remove(select(...))` gives, since only
  source and map rules take it
- `fill-outside-map` for a target rule giving found nodes to a child node list,
  its case beside ctt: Calls' source one
- last, the target tree's export ([export.md](lang/export.md)),
  `@export target` written as the source's is; the UI sheet's real runs come
  later (ctt: UI Sheet Runs)
  - 00-sheet/001-entry-sheet: base.ctts's commented `@export target tree` comes
    back, beside the source's
  - two exports naming one file, a source and a target one: the one read last
    wins ([export.md](lang/export.md)), checked in `tool/spec/cli/run_spec.cr`
    as only the CLI sees written files
  - 00-sheet/001-entry-sheet: `@export target {}` read, its warning gone
- the existing cases, target rules melted into them:
  - 00-sheet/001-entry-sheet: `@target {}` read, its warning gone
  - 00-sheet/103-folder-glob: a target rule in each sheet, tree.yml showing the
    folder's two ran in path order and the nested one didn't
  - 00-sheet/104-nested-glob: a target rule in each sheet, tree.yml showing the
    subfolder's ran before `z-last.ctts`'s, paths sorted as text
  - 00-sheet/105-required-once: a target rule in `base.ctts` and in
    `cleanup.ctts`, tree.yml showing base's ran once
  - 00-sheet/106-nested-require: a target rule in `common.ctts` and in
    `base.ctts`, tree.yml showing common's ran before base's
  - 00-sheet/107-require-in-place: a target rule before the require, one in
    `later.ctts` and one after it, tree.yml showing the sheet applied where its
    require stands
  - 00-sheet/401-names: its names on target rules, digits, `any` and escapes,
    tree.yml showing each hit
  - 00-sheet/901-sheet-errors: another of its three rule syntax errors moved
    into an `@target` block, so the three sit in `@source`, `@map` and
    `@target`, one each
  - 00-sheet/931-unclosed-comment: its unclosed rule block an `@target` one,
    so 902, 903 and 931 roll across `@map`, `@target schema` and `@target`
  - 00-sheet/941-invalid-names: some of `attribute-dashes.ctts`'s `--` rule
    lines moved into an `@target` block, so its rule lines roll across
    `@source`, `@map` and `@target`
  - 01-tree/911-id-edited: a target rule giving a node its ID, `id-edited`
  - 01-tree/921-parent-only: its lines in an `@target` block, the same
    `unknown-attribute`s
  - 01-tree's `3xx`, the Target tree section's target cases: selectors and
    `attr()` reading a node's source, and a node written in place, with no
    source, never matched by a selector testing one
  - 02-schema's cases 001 to 004, 101, 102 and 301 to 303: their rules as target
    rules on the target twins, giving what the target schema declares
  - 02-schema's unknown node types (911, 912, 913, 931-own-defs,
    934-inline-short-name): a rule naming one in an `@target` block, the message
    listing the target schema's node types, not the source's
  - 99-not-supported/110-target-read goes, its `@target` and `@export target`
    built now, and 111-target-syntax with it, its check living in
    00-sheet/901-sheet-errors's `@target` twin
  - 16-config/904-source-id-edited: a target rule giving the attribute
    `target-id` names, `id-edited`

## ctt: Map and Target Cases

The corpus groups ctt: Target Schemas left out, `03-attribute` to `10-function`,
`13-export` and `14-layer`, get their target, map and target-rule versions,
melted into their cases as `00-sheet`'s, `01-tree`'s and `02-schema`'s were,
whose rule versions ctt: Map Rules and ctt: Target Rules hold:

- cases on a schema or a tree: a target twin
- cases on what all rules share, not on the source alone: an `@map` and an
  `@target` version
- export cases and CLI specs: a target version
- the baked coverage check ([its README](misc/evals/baked-coverage/README.md)):
  whatever map rules, target rules and the target export left waiting, as each
  of those items makes its part live when it lands

### Design

Object design and architecture changes, each behaviour unchanged, `make test`
green after each. 23 folder pairs still depend on each other both ways (a
`Folder::` count over `tool/src/ctt`), most of them the concept folders and
`transforming/`. Each task names the types it invents whose name or place the
conventions don't settle, for confirmation first.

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
  the child lookup copied in `TreeExport`, `TreeInputs` and `TreeTypeCheck`.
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
- **The smaller ones:** the merge as `Trees::Merge` out of `TreeInputs`;
  references (link, unreference, write IDs, resolve) in `cross_links/` with
  `Node` delegating; `AttributeDeclaration` inlined, `SchemaBlocks` building
  the `Attribute`; each `DataType` owning its name (attributes <-> schemas);
  `String#naming` split into interning, case forms and hints; a `Schema`
  always present, empty when none; the `Custom` phase dropped for the sort
  key, as layer.md gives a custom attribute no phase; `glob?` below parsing
  and sheets (parsing <-> sheets); `RunState#requested` and `earlier` as
  objects with an owner.
- **Layers as shards:** `tool/` split into local shards, each naming those below
  it by `path:` in its `shard.yml`, so a knot between them no longer compiles;
  the release build still gives the one `cttt` binary. The layers are settled
  first. Knots this item found on the way: `trees` and `config`, from
  `Trees::TreeName#id_key(settings)` (pass the ID instead), and `config/`
  holding custom attributes, whose step runs on nodes (moved out, `config/`
  keeping settings only).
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
