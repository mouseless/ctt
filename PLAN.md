# Plan

This week's items, in order: the target tree, before the rest of
[ROADMAP.md](ROADMAP.md); the first is next, the rest planned when they start.

**Pick up here:** ctt: Target Schemas is planned; start its first task, Entry
sheet, corpus first. No grammar probe at this parking: no behaviour changed,
only plans, case renames and page prose.

## ctt: Target Schemas

The target's schema and tree, `target-id` included, as
[schema.md](lang/schema.md) and [tree.md](lang/tree.md#target-tree) have them,
and its required check: a target tree passes it with every required value given
in place or by a schema default. No rules and no inspect yet.

### Target Schema and Tree

- [ ] **Entry sheet:** 00-sheet/001-entry-sheet imports the target as it does
  the source, as [sheet.md](lang/sheet.md)'s sample does: an `@import target`
  block naming `../../target.schema.json` and `./target.json`. Its target import
  and `@target schema` load, their warnings gone.
  `lang/specs/target.schema.json` is shared as `source.schema.json` is, its
  shape copied, and the case's `target.json` holds an `Unchanged` node, which
  its tree.yml shows under `target`. The target import's side comment is `/* the
  target tree's shape and data */`, as the source's.
- [ ] **Require:** 00-sheet/101-require's `base.ctts` imports the target beside
  its source import, so a required sheet's target import joins the entry sheet's
  as its source one does. Its `target.json` holds the two nodes `source.json`
  holds, shown under `target` in tree.yml.
- [ ] **Require order:** 00-sheet's 102-later-sheet-wins, 103-folder-glob,
  104-nested-glob, 105-required-once, 106-nested-require and
  107-require-in-place show the order sheets are required in by which rule wins,
  so this item only sets them up: each imports the target in `main.ctts` beside
  the source, from a `target.json` holding the nodes its `source.json` holds,
  shown under `target` in tree.yml. The order shows on the target once their
  sheets hold map and target rules.
- [ ] **Empty glob:** 00-sheet/201-empty-glob imports the target schema and a
  target tree whose glob, `./none/*.json`, matches no file: it takes nothing
  without failing, as the source's does, and tree.yml shows `target: {}`.
- [ ] **Nested import:** 00-sheet/202-nested-import's `sheets/data.ctts` imports
  the target too, from `sheets/target.json` beside `source.json`; its schema and
  tree paths are relative to `sheets/`, and tree.yml shows the target's node, so
  the paths resolved from the required sheet.
- [ ] **Line comment:** 00-sheet/301-line-comment imports the target as
  001-entry-sheet does, its block followed by `// after an at-rule` as the
  source's is, from a `target.json` of its own holding the six nodes
  `source.json` holds, for the map and target rules to run on later; its
  tree.yml shows them under `target`.
- [ ] **Names:** 00-sheet/401-names writes a `@target schema` block with the
  names its source one has (`h1-level3`, `any`) and a `@target tree` with the
  same three nodes; its tree.yml shows them under `target`.
- [ ] **Backtick names:** 00-sheet/402-backtick-names imports the target as
  001-entry-sheet does, from a `target.json` holding the three nodes
  `source.json` holds, their IDs' symbols and case as written (`List<T>`,
  `OrderLine`), shown under `target` in tree.yml. Setup only: a backticked name
  matching them shows once map and target rules select them.
- [ ] **Sheet errors:** 00-sheet/901-sheet-errors gains `@target tree nodes;`
  beside its `@source tree nodes;`, as a target tree is JSON too: the same
  `syntax-error`, "expected a tree as JSON, found 'nodes'", reported with the
  sheet's other errors.
- [ ] **Unclosed blocks:** 00-sheet's 902-unclosed-rule, 903-unclosed-string and
  931-unclosed-comment each gain a target twin, unclosed in a `@target schema`
  block. Each error ends its sheet, so the twin sits in a sheet of its own,
  required beside the source's.
- [ ] **Invalid names:** 00-sheet/941-invalid-names's
  `sheets/attribute-dashes.ctts` gains a `@target schema` block declaring
  `title--text`, beside its `@source schema` one: the same `syntax-error`, an
  attribute name joining its words with one `-`, at its line.
- [ ] **Undeclared data:** 01-tree/001-undeclared-data writes a `@target tree`
  with the nodes its source one has, on the shared target schema: the load drops
  `undeclared` and reads the `null` flag as missing on the target too, as
  tree.yml shows.
- [ ] **Dropped and missing IDs:** 01-tree's 103-generated-id and 104-missing-id
  each gain a target twin of their tree, on a target schema of the case's own.
  tree.yml shows, on the target too, an `id` dropped on a type declaring none
  (103), and a node missing its declared ID kept without one, its default not
  filled in (104).
- [ ] **ID cases, set up:** 01-tree's 101-id, 102-ref-id, 105-id-prefix,
  106-shadow-id, 107-nested-generated-id, 108-shared-id-prefix and
  109-generated-id-clash check IDs through selectors and inspect, so this item
  only sets them up: each gains a target twin of its tree, on a target schema of
  its own where it has a source one, shown under `target` where the case has a
  tree.yml. 108 imports its thousand-child `source.json` as the target tree too,
  not a copy.
- [ ] **Parent cases, set up:** 01-tree's 201-parent and 202-inline-parent check
  parents through selectors, so this item only sets them up: 201's schema block
  and tree as `@target schema` and `@target tree`, 202's schema file, nested
  `$defs` and all, as its target schema with a twin of its tree; tree.yml shows
  both under `target`.
- [ ] **Target tree:** a new part in 01-tree, `3xx`, for
  [tree.md](lang/tree.md#target-tree)'s Target tree section, starting with
  301-target-tree: a target tree written in place and imported, loaded beside
  the source, both shown in tree.yml.
- [ ] **Merging:** 01-tree/401-merging gains target twins of its trees, in place
  and imported, and tree.yml shows them merged on the target as on the source:
  deeply, in order, by ID, key or count. 402-merge-across-sheets gains a
  `@target tree` in `base.ctts` and in `main.ctts`, merged in require order.
- [ ] **Tree errors:** each 01-tree error case gains its target twin, reported
  with the source's:
  - 901-missing-schema: a target tree, imported and in place, with no target
    schema: "the target tree has no schema", once, where it first comes
  - 902-root-not-object: a target tree file whose root is a list,
    `type-mismatch` on `:root`
  - 903-tree-type-mismatch: its mistyped nodes in a `@target tree` and a target
    file, each `type-mismatch` pointing at the target's tree
  - 904-missing-tree-file: a missing target tree file, reported with a mistyped
    `@target tree`
  - 905-invalid-json: a `@target tree` that isn't strict JSON, `invalid-json`
  - 912-hash-key-generated-id: its schema, placed import and in-place tree on
    the target, a key on a type without ID failing in each, `generated-id`
- [ ] **Schema blocks:** 02-schema's block cases each gain a target twin, shown
  by what a `@target tree` loads through it:
  - 001-schema-block: a `@target schema` block adding an attribute to the shared
    target schema's `parent`, and a `@target tree` giving it: tree.yml shows it
    kept, and an attribute only the source's block declares dropped, each schema
    holding its own names
  - 002-written-schema: a `@target schema` block alone, with no file, loads
  - 003-declared-anywhere: a `@target schema` block in a sheet required after
    the `@target tree` that gives its attribute, which tree.yml shows kept
  - 004-redeclared-attribute: its redeclarations as `@target schema` blocks, in
    `main.ctts` and its sheets: a `@target tree` node holding the later types'
    numbers loads, and one without them passes the required check, as they're
    optional now
  - 005-import-after-block: a target schema file imported after a `@target
    schema` block wins over it, the tree's `note` loading as the file's string
- [ ] **Node lists and node types:** each of these 02-schema cases' schema and
  tree gain target twins, tree.yml showing what loads through them:
  - 101-node-lists: the listed nodes of a `@target schema` block, a bare type's
    too
  - 102-keyword-names: backticked `string`, `none` and `cttl` as node types of a
    `@target schema`, a tree holding a node of each
  - 301-node-types: a target schema file's `$defs` as node types, nested in a
    tree, their defaults filled in
  - 302-multi-word-names: kebab-cased and backticked names in a target schema
    file and block, the tree's keys (`dataTables`, `uiTitle`, `Odd Key`) loading
    through them
  - 303-capital-runs: `@target schema` blocks adding to a file's `UIData`,
    `XMLParser` and `OrderV2`, a tree giving their attributes, kept
- [ ] **Schema errors:** each 02-schema error case gains its target twin,
  reported with the source's:
  - 901-missing-semicolon: its entries in a `@target schema` block, the same
    `syntax-error`s
  - 902-redeclared-default: its redeclaration and tree on the target,
    `required-missing`: the required check failing on a target tree written in
    place
  - 914-root-block: `cttl { ... }` in a `@target schema` block, the same
    `syntax-error`
  - 932-external-ref: a target schema file's outside `$ref`, reported with a
    `@target schema` block's unknown type
  - 933-id-not-string: an ID declared as a number in a target schema file and
    block, `invalid-type`
- [ ] **Unknown node types, set up:** 02-schema's 911-unknown-node-type,
  912-misspelled-node-type, 913-many-node-types, 931-own-defs and
  934-inline-short-name fail through a rule naming a node type, so this item
  only sets them up: each gains its schema as the target's too, its error
  unchanged.
- [ ] **Target cross-links:** a new error case in 05-cross-link: a `@target
  schema` declaring a `ref()` fails, as [cross-link.md](lang/cross-link.md)
  keeps references and relations to the source. Settle its code and message
  first, then its section in [errors.md](lang/errors.md).
- [ ] **Imports:** 12-import's cases each gain a target twin, tree.yml showing
  the target beside the source:
  - 001-import-files: target tree files in one list and in a second import,
    merged in written order
  - 002-grouped-import: its `target` block's schema, a missing
    `pages.schema.json` today, becomes the shared target schema with a tree
    beside it, its warning gone
  - 003-nested-glob: a `**` target tree import, taking every file below its
    folder
  - 004-placed-files: its schema as a `@target schema` block and each placed
    import on the target: wildcard keys of a hash and of a list, a `**` match
    keeping its `/`, an entry of values, and single child nodes at any depth
  - 005-nth-wildcard: `match(n)` keying a target import's levels, in the block
    form
- [ ] **Import errors:** each 12-import error case gains its target twin,
  reported with the source's:
  - 901-missing-schema-file: a missing target schema file, `missing-file` at its
    path
  - 902-invalid-tree-file: an invalid JSON target tree file, `invalid-json`
    where it breaks
  - 907-empty-schema-glob: a target schema glob matching no file, `missing-file`
  - 908-import-errors: its faulty imports repeated with `target`, the same
    `syntax-error`s
  - 909-missing-wildcard: `match()` naming a wildcard a target import's pattern
    lacks, `missing-wildcard`
- [ ] **Target ID:** `target-id` in 16-config, shown by what a target tree's
  load does with its ID:
  - 001-source-id: `target-id` names another attribute than `source-id` does,
    the required sheet overriding it as it does `source-id`; two `@target tree`s
    merge by that attribute, as tree.yml shows, while the source keeps its own,
    and its CASE line widens to both
  - 905-setting-values: `target-id` unquoted, and given a boolean, the same
    errors as `source-id`'s
- [ ] **Use cases:** `80-locale`, `81-tabs` and `82-families` stay pending, as
  each needs map and target rules. Run each on the binary once this item's code
  is in: 80-locale's two `@target schema` blocks load, merged by key, its
  `locale` a node type of both schemas, and 81-tabs's one loads; both runs then
  warn only on `@map`, `@target` and `@export target`. 82-families's `@target
  schema` blocks are read now, and fail on what ctt: Families builds: `family`,
  the union and `any`.
- [ ] **Output:** 98-output/901-error-hint gains a target tree missing a
  required value: its `required-missing` prints as the source's does, text and
  styled, but with no hint, as one naming `inspect source` would point at the
  wrong tree and `inspect target` isn't built yet.
- [ ] **Not supported:** 99-not-supported narrows to what still waits, and
  mirrors the unbuilt parts a target schema now reads:
  - 110-target-read: its `@import target schema`, `@target schema` and `@target
    tree` lines go, built now; it keeps `@map`, `@target` and `@export target`,
    each still skipped with its warning, its CASE line narrowed to them
  - 160-config-read: its `target-id` line goes, built now, its CASE line keeping
    `!default` and JSON values
  - 020-schema-read, 021-schema-load, 030-attribute-read and 040-extension-read:
    each unbuilt schema part repeated in a `@target schema` block, and
    031-attribute-load's in a target schema file, the same `not-supported`
- [ ] **CLI specs:** `tool/spec/cli/check_spec.cr`: `check` checks the target
  schema as it does the source's and imports no target tree, so a faulty target
  schema fails it and a missing target tree file doesn't. `SHARED_FILES` gains
  `target.schema.json`, so a spec copying a case copies it along.
- [ ] **Docs:** what the pages and docs say isn't built, as each part's code
  lands:
  - the "Not built yet" warnings narrow: [tree.md](lang/tree.md) (a target tree
    written in place or imported, `target-id`), [schema.md](lang/schema.md)
    (target schemas), [import.md](lang/import.md) (target trees and schemas),
    [config.md](lang/config.md) (`target-id`)
  - [errors.md](lang/errors.md#not-supported): "a target schema or tree,
    `@import target`" leaves the list of parts skipped with a warning
  - [lang/README.md](lang/README.md)'s opening warning drops them the same way
  - [architecture.md](docs/architecture.md): the second tree, in its opening
    ("the target side ... is skipped"), Prepare's diagram and the `imports/` row
  - lang/examples: the README's Full sheet gets its `@import target schema` and
    `@target schema` back, a `pages.schema.json` beside them; its agent version
    goes with the Agent docs gap task
  - [specific.md](.agents/specific.md)'s corpus section: the shared
    `target.schema.json` beside the source's, a case's target files named
    `target.json` and `target.schema.json`, and a target twin melting into its
    source's case

### Closing

- [ ] **Agent docs gap:** [unbuilt.md](lang/agents/unbuilt.md)'s "Target schemas
  and trees" moves to [language.md](lang/agents/language.md), each construct
  this item built with a ```` ```cttl ```` sample, so
  `tool/spec/agent_docs_spec.cr` runs it: `@target schema`, `@target tree`,
  `@import target`, `target-id`, and with them references and relations
  source-only (a target schema declaring one an error), and the target built in
  every run. The spec runs on the examples' source schema only
  (`AGENT_DOCS_SCHEMA`), so it may need a target schema beside it. Also check
  each page changed in this item against its agent version, the docs/agents/
  ones included.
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
  - 00-sheet/901-sheet-errors: its three rule syntax errors repeated in an
    `@map` block, reported with the rest
  - 00-sheet/902-unclosed-rule, 903-unclosed-string and 931-unclosed-comment: a
    twin unclosed in an `@map` block, in a sheet of its own
  - 00-sheet/941-invalid-names: `attribute-dashes.ctts`'s rule lines repeated in
    an `@map` block, each `--` name the same error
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
  - 00-sheet/901-sheet-errors: its three rule syntax errors repeated in an
    `@target` block, reported with the rest
  - 00-sheet/902-unclosed-rule, 903-unclosed-string and 931-unclosed-comment: a
    twin unclosed in an `@target` block, in a sheet of its own
  - 00-sheet/941-invalid-names: `attribute-dashes.ctts`'s rule lines repeated in
    an `@target` block, each `--` name the same error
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
  every map rule, target rule and target export the sheets wait for that now
  runs goes live, hitting a member of its model; the rest keep their `waits for`
  up to date, the UI questions' counts too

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
