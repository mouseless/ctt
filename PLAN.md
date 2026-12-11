# Plan

This week's items, in order. The rest is in [ROADMAP.md](ROADMAP.md).

**Pick up here:** ctt: Any Child Nodes, at Cross-links `ref(node)`: its lines
first, in `05-cross-link/001-ref`.

## ctt: Any Child Nodes

`node`, `any`, `ref(node)` and `rel(node, role)`, as the pages have them:
[extension.md](lang/extension.md#child-nodes),
[any.md](lang/data-types/any.md), [union.md](lang/data-types/union.md),
[cross-link.md](lang/cross-link.md#references), and on the target
[transformation.md](lang/transformation.md#child-nodes).

`node` is a union of every node type, and `any` the union `string | number |
boolean | json`. So both build on ctt: Node Unions. A task changes where the
type is declared or read, and its lines go into the case that holds the concept
already ([specific.md](.agents/specific.md)), the union's mostly. A line that
passes with no code shows the reuse holds. One that fails names the code to fix.

Each task is its lines first, then the code to green, then a stop. A line's
attribute is `anything: any?`, `owner: ref(node)?` or `related: rel(node,
relative)*`, with `inner` for `child` on the target, under another name where
the case has it taken. A write is twinned on the target, a read in a map rule's
and a target rule's selector. A ref and a relation have no twin. An existing
case only gains lines. No grammar probe before Closing.

### Cross-links

A ref and a relation are no unions, so these two are their own code.

- [ ] **`ref(node)`:** `SchemaBlockParser#far_type` takes `node`, and reads a
  backticked name as the node type it names. `ShapeReader#pointing` reads a
  `$Ref` with no `$type` as `node` already, and
  `DeclareAttribute#refuse_any_node` stops refusing it. Its `Attribute#pointed`
  is none, so each reader of it checks no type there, in a tree or by a rule,
  but refuses the root. Calls know such a far end already (`Given::NODE`).
  - `05-cross-link/001-ref`: `owner` and `owners: ref(node)*`, the tree naming
    nodes of two types by ref ID, and one naming none, its warning.
    `[owner[id^="A"]]` and `[owner=current()]`, each in a map rule's and a
    target rule's selector too. In `005-file-ref`, the same from a file
  - `05-cross-link/008-ref-by-rule`: a rule giving `first(select(...))` of each
    type, and a `select()` naming none. In `006-ref-walk`, `::owner -> child`
    and `::owner -> *`. In `011-ref-dropped-below`, one dropped with its node
  - `10-function/110-attr` and `111-attr-of`: `attr(holder)` read into `owner`,
    and `attr(id of attr(owner))`
  - `05-cross-link/903-ref-values` and `905-ref-nodes`: a text given, and the
    root, by `select(:root)` and by a `select()` only the run resolves, to
    `owner` and to `related`
  - `05-cross-link/907-source-only-attribute`: one on a target
  - `03-attribute/910-block-type-errors`: `ref(any)` and `rel(any, relative)`
  - `13-export/003-generated-id-refs`: one to a node whose ID is generated
- [ ] **`rel(node, role)`:** `DeclareRelations` declares the role on every node
  type, where it declares it on one today. `ShapeReader#pointing` reads a `$Rel`
  with no `$type` as `node` already.
  - `05-cross-link/020-relations`: `related`, a to-one beside it, and a
    `rel(node)` with no role, the tree reaching nodes of two types, each
    `.relative`. `..related`, `::related -> *` and `[related[id]]`, and
    `*.relative` in a map rule's and a target rule's selector. In
    `022-relation-file`, the same from a file
  - `05-cross-link/021-relation-roles`: another role named after a node type,
    built on each node it reaches. A node type declaring `relative: mark?`
    itself, holding the one attribute. A later sheet's node type taking the role
  - `05-cross-link/023-relation-by-rule`: a rule reaching nodes of two types,
    and the role given by a rule with no relation
  - `05-cross-link/911-role-conflict`: a node type declaring `relative` as a
    text, and a relation named as its own role
  - `98-output/021-relation-far-end`: the far end's note on a node of each type
  - `99-not-supported/050-cross-link-read` and `051-cross-link-load` each keep
    one line, a `rel(node, role)` with an `opposite()`, and lose the rest, with
    the user's go

### `any`

- [ ] **Declared:** `UNBUILT_TYPES` loses `any`, and `DeclareAttribute` declares
  it as the union of `string`, `number`, `boolean` and `json`, marked so it
  shows "any". `BlockReader#unbuilt` stops reporting `$Any`, which
  `ShapeReader#referred` reads already (`ANY_DEF`).
  - `03-attribute/013-unions`: `anything`, `anythings: any*` and `named: any#`,
    the tree giving a text, a number, a boolean, an array, and an object
    carrying `"$type"`, kept as JSON. The export writing each as given. Twinned
    on the target
  - `03-attribute/014-file-unions-enums`: the same from a file, with a `default`
  - `04-extension/117-union-combinations`: a sheet for `any`, as its sheets are
  - `02-schema/933-id-not-string`: an ID typed `any`
  - `01-tree/401-merging`: an `anything`'s JSON replaced whole by a later tree
- [ ] **A tree's `null` beside `json`:** a union holding `json` holds a tree's
  `null` as `json(null)`, single, as an item and as an entry. Today `TreeReader`
  and `Merge` ask `Attribute#takes_null?`, a single `json` alone, and
  `TreeTypeCheck#item_taken?` asks a list's types. `Attribute#takes_json?` and
  `held_item` know a union holding `json` already.
  - `013-unions`: `json | string` and `anything` each holding a `null`, single,
    as an item and as an entry, and `number | string` reading one as none
  - `115` and `116`: a `null` on the `json | node?`
  - `13-export/001-export-tree`: a rule's `json(null)` on each, written `null`
- [ ] **A value given:** no code expected. `ValueChecker` takes a literal,
  `json()` and a call of any of a union's value types.
  - `013-unions`: a text, a number, `true` and `json({ ... })`. `none`. `auto`
    giving the file's default in `014`, and asking where there's none. A call's
    enum's name given as text, with no warning, and matched by
    `[anything="high"]`. A list's items of several types, and `remove()` of one
  - `03-attribute/902-declaration-errors`: a node given, a bare word, and
    `empty`. In `901-required-missing`, a required one never given, on both
    trees
  - `10-function/919-conversion-check-errors`: `enum("HIGH")` on `anything`,
    where no enum goes
  - `11-target/102-values`: values of several types attached to `anythings`,
    each filled by the implied `auto`
- [ ] **Read and matched:** no code expected. A read gives any of its types, and
  a matcher is judged against each.
  - `10-function/110-attr`: one read into a text under `!allow-mixed-type`, into
    another `any` with no warning, and into a `json`
  - `07-rule/204-allow-one-warning`: the `mixed-type` warning on a text
  - `08-selector/120-attribute-selectors` and `121-attribute-truthiness`:
    `[anything="x"]`, `[anything>3]`, and `[anything]` on each type. In
    `128-json-matchers`, `[anything=json({ ... })]`
  - `08-selector/912-selectors-on-values`: `.anything`, `[anything[id]]`,
    `[anything=current()]`, which never matches a node, and a bare name,
    `[anything=high]`
- [ ] **In a mark:** `SchemaBlockParser#parse_held` takes `any` in `mark()`, and
  `ShapeReader#mark_typed` reads `"$type": "$Any"` beside a `$Mark`
  (`JsonSchema.mark_def?`).
  - `04-extension/006-json-marks`: `mark(any)` given a text and JSON, by a tree
    and by a rule, selected while truthy. In `005-file-marks`, a `$Mark` whose
    `$type` is `$Any`. In `906-mark-type-syntax`, `mark(any) | string`
  - `02-schema/935-schema-file-shapes`: another `$type` beside a `$Mark`, and a
    `type` beside `$Any`'s
  - `99-not-supported/031-attribute-load` loses `$Any` and `anything: string |
    node`, keeping `panel: oneOf`, with the user's go
- [ ] **Beside a node:** `UnionMembers#refuse_alone` lets `any` stand beside
  node types and `node`, and refuses it beside a value type, an enum or a mark
  as a type twice (`UnionTwiceError`). `ShapeReader#any_of` takes a `$ref` to
  `$Any` the same way. The union is mixed (`UnionKind`), its values what `any`
  holds.
  - `115` and `116`: `value: any | node?`, `shown: any | child?` and `values:
    any | node*`. The tree giving a text, an object naming a node type, read as
    the node, and any other, kept as JSON. A `null` held. A rule giving `10`,
    `json({ ... })` and `child { ... }`, a value and a node by the split. The
    export writing each. In `117`, a sheet for `any` beside a node
  - `11-target/105-union-attachments`: on `values`, a value attached filled by
    the implied `auto` and a node given its type
  - `03-attribute/910-block-type-errors`: `any | string`, `any | json`, `any |
    enum(low)`, `mark | any` and `any | any`. In
    `02-schema/935-schema-file-shapes`, an `anyOf` holding `$Any` beside a
    `type`
  - `03-attribute/902-declaration-errors`: a bare word no node type has on
    `value`, as on a `string | node?`
  - `10-function/110-attr` and `08-selector/126-nested-selectors`: `attr(value)`
    giving a value or a node, and `[value[text]]`

### Coverage

- [ ] **Real combinations:** lines in the cases above, each as a coverage sheet
  or a page writes it. The sheets' `node` and `any` sit in families, so none
  goes live before ctt: Rules Go Live - I.
  - `content: inline { value: 42; }`: an `any` on a node itself given with its
    type, as `data.ctts` and `82-families` write it
  - `page { component: query-page; }` beside `query-page { title:
    plural(attr(id)); }`, its required `table` built by itself under the type
    given, as the [README](lang/README.md)'s sheet has it
  - `page.query { aside: auto; }` and `aside: badge !derived;`, as
    [transformation.md](lang/transformation.md#an-optional-node) has it
  - `toolbar::actions(:method.initializer) { content: button; }` and
    `:not(.initializer)` a `link`, as
    [transformation.md](lang/transformation.md#a-list-of-node) has it

### Closing

- [ ] **Editor:** `misc/editors/nvim/syntax/ctts.vim` has `node` and `any` among
  its types already. It's checked on the item's samples, a type's name after a
  key and `content: inner;`, and gains a line only where one isn't coloured.
- [ ] **Architecture:** [architecture.md](docs/architecture.md)'s Prepare says
  an attribute holds the node types it lists or every one, the set closed once
  every sheet is read, and that `any` is a data type.
- [ ] **Examples:** the Full sheet in [examples](lang/examples/README.md) and in
  the agents' `examples` loses its two `// waits for:` lines, and the page's
  opening says what still waits. The spec running the pages' sheets is its
  check.
- [ ] **Agent docs gap:** `node`, `any`, `ref(node)` and `rel(node, role)` in
  the agents' pages (`cttt help language`, `attribute`, `selector`, `target`),
  with a target rule giving a `node` its type, and `unbuilt` narrowed to what a
  family still holds back, as the last items did.
- [ ] **Grammar probe:** a run per [its
  README](misc/evals/grammar-probe/README.md), on Opus, Sonnet and Haiku, its
  tasks reaching a `node` given its type on the target and an `any`; its gaps
  proposed for this item, its answer key brought up to date.

## ctt: Families

Families, in target and source schemas alike, as
[schema.md](lang/schema.md#family), [selector.md](lang/selector.md),
[cross-link.md](lang/cross-link.md),
[extension.md](lang/extension.md#child-nodes) and
[union.md](lang/data-types/union.md) have them. Cases in `02-schema`'s
`2xx`; `lang/specs/82-families` passes with it.

- `auto` on a family asks for a member and builds none, and `auto { ... }` is a
  `type-mismatch`, as on a `node`
  ([declaration.md](lang/declaration.md#building-child-nodes)). A line in that
  error's case.
- a family in a union, baked's `json | data?` among them
  ([union.md](lang/data-types/union.md)), on what ctt: Node Unions built.
- note: the docs on unions gain a family wherever they name node types.
  [union.md](lang/data-types/union.md)'s Mixed union says `any` stands beside
  node types alone, `node` among them, and so do its Errors,
  [errors.md](lang/errors.md#invalid-type)'s bullet and
  [cttl.ebnf.md](lang/cttl.ebnf.md)'s comment: a family joins them, as in `any |
  data?`.

### To plan w/ Fable

- refused today by `SchemaBlockParser`'s `refuse_family`, and by `DefReader`'s
  for a `$def` holding a `oneOf`. It frees `020-schema-read` whole and
  `031-attribute-load`'s `Panel`, that case's last line. `FileUnion`'s
  `unbuilt?` refuses a `$ref` to a family in `anyOf`, with no case yet.
- it comes after ctt: Node Unions and ctt: Any Child Nodes, so a family
  attribute rides on what they built: a tree's `"$type"`, a rule giving a node
  its type, `missing-node-type` and a union's split. New here: the type given
  is judged against the members, a `type-mismatch` outside them
  ([extension.md](lang/extension.md#child-nodes)).
- a member family's members count too, and a later sheet adds members. So
  membership is known once every sheet is read, where `empty-family` is judged.
  `family-conflict` is judged as a name is declared, whichever kind comes
  first. Neither error has a case.
- a ref and a relation to a family
  ([cross-link.md](lang/cross-link.md#references)): calls know one type or
  "any node" (`Given::NODE`, `Given#check_ref`'s `concrete`), and a family
  sits between the two. A node outside it is a `type-mismatch` where the
  schema shows it, a `wrong-node-type` where only the run does. A relation's
  role lands on every member, as `rel(node, role)`'s does on every type.
  `opposite()` on it stays ROADMAP's, ctt: Richer Cross-links.
- a family as a type selector, `:is()` of its members
  ([selector.md](lang/selector.md)). A compound's type selector gives one
  node type today: `SelectorChecker` checks the compound's attributes on it,
  `NodeIndex` finds its nodes, and `TypeSelector` matches one keyword. A
  family gives each several.
- on a target a type selector matches the target node's own type already. So
  a family there needs no `:target-is()`, and this item stays before ctt:
  Target Selectors.
- two parts of [schema.md](lang/schema.md#family) wait for ctt: Schema Blocks:
  a member's block inside a block, "as in `data-table--column`", and families
  merging across imported schema files. One family's blocks in several sheets
  merge here, as a node type's do today.
- `82-families` leaves `IGNORED_FIXTURES` here. It also needs ctt: Any Child
  Nodes' `any` and a node given with its type and a block, and ctt: Node
  Unions' split for `string | data`.
- the coverage sheets declare their families in `components.ctts`,
  `data.ctts`, `actions.ctts` and `reactions.ctts`. No rule goes live here:
  ctt: Rules Go Live - I takes them.

## ctt: Target Selectors

`:target-is()` and `:target-not()`, as
[selector.md](lang/selector.md#pseudo-extensions-target-only) has them.

### To plan w/ Fable

- refused today by `SubtypeSelectorParser::NOT_BUILT`; it frees
  `080-selector-read` whole.
- the target's automaton matches top-down, and no selector reads back up the
  tree ([architecture.md](docs/architecture.md#run)). The walk keeps each
  built node's situation on its path, its type and its source among them. So
  an argument's paths are matched on that path, the node at its end, and
  nothing is read from the tree.
- on each ancestor a type selector reads the target node's type and a subtype
  selector its source, as on the node itself
  ([target-is.md](lang/selectors/target-is.md)). An item built from a value's
  attachment has no source node (`TreeName::Target#match_node_of`).
- an argument is checked on the target schema, as any target selector is, and
  warns per source type the same way.
- `target-only-selector` has a page and no code: on a source rule, and inside
  `select()` on any rule. `SelectorChecker` raises its twin,
  `SourceOnlySelectorError`, for `->` and `~` on a target.
- a map rule takes it, its node's ancestors being built before it.
- `inspect --misses` says why one doesn't match, as `IsSelector#failure` does.
- no twin, being a target's alone. The error's case is on `@source` and in a
  `select()`.
- the coverage sheets use them in five commented blocks: three in
  `theme/default.ctts`, one each in `ux/actions-as-buttons.ctts` and
  `ux/enum-parameter-is-select.ctts`. They go live in ctt: Rules Go Live - I.

## ctt: Rules Go Live - I

The coverage check's rules that ctt: Node Unions through ctt: Target Selectors
freed run, tested with real runs. The sheets catch up here, before the next
items build on:

- the gate probes ([specific.md](.agents/specific.md#parking)), with bug probes
  beside them, on what ctt: Build Relations through ctt: Target Selectors
  built; findings reported first, fixes as specs, then code
- the schema sheets, uncommented whole: `components.ctts`, `data.ctts`,
  `actions.ctts` and `reactions.ctts`, which every UI rule builds on
- the coverage check's rules that then run uncommented, in
  [misc/evals/baked-coverage/](misc/evals/baked-coverage/README.md): each hits a
  node of its `model.json`, its `// waits for:` line narrowed to what still
  waits, and its `tree.yml` extended
- the gaps met between a rule and its page: reported first, fixes as specs,
  then code
- a bench run, `make bench`, its row and a note in [speed.md](docs/speed.md),
  with:
  - B's `inspect source 'method'`: a bench run on B, as B-2026-12-05 read 9 ms
    against 3 at B-2026-12-02-2; on A it was noise ([speed.md](docs/speed.md))
  - inspect on A: `inspect source 'method'` read 10 ms in A-2026-12-06-2,
    against 4 in A-2026-11-30-2; it reads 4 or 10 to 12 at any commit since, so
    trace it ([speed.md](docs/speed.md))
  - a relation's role taken back: `Roles#reached_as?` scans every referrer of
    the far end, so a node many refs reach pays that on each unbind; time one
    reached by thousands, and key the role's givers by attribute ID if it
    shows
  - ctt: Node Unions' loops made linear on 2026-12-09, by reading the code,
    nothing timed: a list rewritten in one pass (`Items#substitute`),
    attachments found by hash (`place_attached`, `fill_attached`,
    `build_attached`), keys through `KeyedChildren`, an item's position cached
    (`Items#place_of`), inspect's build lines in one pass (`built_end`). And
    a `mark | string` call now runs twice, in the build and the configure
  - no bench has those shapes, so each gains a row: a map rule attaching
    thousands of values to a `string | child*` list, call-given keys, as
    `split(...) label`, by the thousand, a position selector over a long item
    list, a `mark | string` call on many nodes, single and listed, and
    `inspect` on a long split list
  - ctt: Any Child Nodes' `select` of a mixed list or hash: each value is placed
    after the node before it, by walking that node's last children down
    (`Ending#each_placed`), a cost added on 2026-12-11, nothing timed; a row
    for a long mixed list of deep nodes, and walk only when a value follows a
    node if it shows

### To plan w/ Fable

- 129 `// waits for:` lines today, 114 of them naming `components.ctts` or
  families. Most also name what was built since they were written (`:not()`,
  `:has()`, `rel()`, the text functions), so each is read again.
- 16 of those wait for where the `l` texts live, "as baked gives a text only
  with its component". ctt: UI Sheet Runs settles it, so they stay commented.
- 8 name the API target and stay commented until ctt: More Targets. `TestPage`
  and `RequireUser` wait for `model.json` to grow.
- the playground's pages are what a rule is read against, baked's
  `ui/playground/.baked/`. `model.json` is a slice, so `tree.yml` grows by
  what the slice builds.

## ctt: Schema Blocks

The rest of a `@source schema` block ([schema.md](lang/schema.md)): inline JSON
Schema, a node type written inside another, named `data-table--column`, and
every imported schema merging by key in require order, the last one winning
today; a single child node in several trees merging key by key
([tree.md](lang/tree.md#merging)).

- lists of values and refs across trees: the merge replaces one whole
  (`names: ["a","b"]` then `["b","c"]` gives `["b","c"]`), while tree.md reads
  as if items merge, "an item with no ID given is added as new". Settle it,
  say it in tree.md, and give it a case.

### To plan w/ Fable

- refused today by `SchemaBlocks` (`inner { ... }` and `bare;` inside a type);
  it frees `021-schema-load` whole. A schema file's nested `$defs` get a name
  already (`Schema::NAME_NESTED`, `--`), so a block's nested type takes that
  path.
- today an attribute declared again takes its latest declaration whole
  (`02-schema/004-redeclared-attribute`). A relation's far end attributes are
  declared once every block is read, so the merge by key runs first, and
  `role-conflict` judges what it gives.
- the tree merge: a relation's list and a pair's two ends across trees, with
  `relation-conflict` judged after the merge. Lines in its case.
- [schema.md](lang/schema.md)'s warning also lists a `$ref` into another file
  and `items` as a list of schemas: ROADMAP's, not this item's.

## ctt: Declared Errors

`@error "message";` in a rule's block ([rule.md](lang/rule.md#error)): every
node the rule matches fails the build with the message, code `declared-error`,
once every rule of its pass has run; for baked's build-time checks, such as a
GET action with a body.

### To plan w/ Fable

- refused today by `BlockParser` (`error_ahead?`); it frees
  `090-declaration-read`'s second line, the case going whole with ctt: JSON
  Values' line.
- "as its pass leaves it" ([rule.md](lang/rule.md#error)): the source pass is
  `Program#execute`, run by declaration; the target pass walks by node
  (`execute_by_node`), so its check runs after the whole walk. A map rule's
  `@error` isn't on the page.
- the rule matches as any does, so its misses, `no-hit` and `!allow` apply.
  How `inspect` shows it on the node it failed isn't in
  [inspect.md](docs/inspect.md).
- twinned on `@source` and `@target`, and in a node's `{ ... }` block.

## ctt: Locations in JSON

A value's error inside a schema or tree file points at its line and column, and
one inside a tree written in place at its `{` ([errors.md](lang/errors.md));
invalid JSON points at where it breaks, in a file or in place.

- a tree written in place points its errors at the first such tree's `{`, not
  its own: `05-cross-link/906-tree-ref-type`'s `related` is at line 27 and
  expects 16 until this item.
- a JSON object in a file or a tree is "a hash" in a `type-mismatch`, as in
  `'name' takes a string, not a hash`. The user finds it odd (2026-12-09):
  "an object" there is a gap for the user.

### To plan w/ Fable

- today a schema file's error carries its file alone, as `DefReader`'s
  `UnbuiltTypeError` does, and 12 expectation files hold `line: null`. A
  tree's dangling ref has a place already (`DanglingRefWarning.at` in
  `TreeInputs`): find what gives it before building another way.
- `TreeReader` reads the JSON into nodes once and keeps nothing, so a place
  per value costs load time and memory: the Trees row of
  [speed.md](docs/speed.md) before and after, in the plan.
- every tree error gains its place, ctt: Build Relations' `relation-conflict`
  and a tree's `wrong-node-type` among them. Those files' `line: null`
  change, each needing the user's go.
- an error inside `json()` points at its call, as a tree written in place points
  at its `{`: it gains its own place here.

## ctt: Export Rules

A tree's export by rules ([export.md](lang/export.md#tree)): `file` per node,
its path made with `concat()` and `attr()`. `<options>` and `<tree-rules>` each
get a parser of their own, as two rules of [cttl.ebnf.md](lang/cttl.ebnf.md)
read each; `ExportParser` skips their blocks until then. Specced, built here:
`::x` writes what it holds, its key left out, a list as an array, a hash as an
object (export.md's File), `locale::texts` a locale's file.

### To plan w/ Fable

- refused today by `ExportParser`; it frees `130-export-read`'s three `tree {
  ... }` lines.
- a rule's `file:` path is a call on a node (`concat()`, `attr()`), so it
  takes the functions' `evaluate` and its checks as a declaration's value
  does.
- a ref or a relation to a node that lands in another file still writes its
  ref ID ([export.md](lang/export.md)); `TreeExport` caches a node's ref ID,
  which per-node files share.
- two exports naming one file: the tree read last wins today
  (`tool/cli/spec/cli/run_spec.cr`); with a file per node the same holds per
  path.

## ctt: Schema Exports

Schema exports, as [export.md](lang/export.md#schema) has them, families
included ([export.md](lang/export.md#type-key)).

- a case for two exports writing one file, the one read last winning
  ([export.md](lang/export.md)), as only these can write it differently

### To plan w/ Fable

- refused today by `ExportParser`; it frees `130-export-read`'s four schema
  lines, the case going whole.
- it writes what `DefReader` reads, so the round trip is its check: `$Mark`,
  `$Ref` and `$Rel` with `$type`, `$role` and `$opposite`, nested names and
  defaults.
- a relation's far end: [export.md](lang/export.md) doesn't say whether the
  role and the way back are written as the far type's properties. Reading the
  file back must give one attribute, never a `role-conflict`. A gap for the
  user.
- families are included, ctt: Families being built before this one. A member
  requires its type key ([export.md](lang/export.md#type-key)).
- a `json` attribute writes one of the three shapes `DefReader` reads: which,
  per dialect, isn't on [export.md](lang/export.md).

## ctt: Rules Go Live - II

The iteration's close, on what ctt: Rules Go Live - I left:

- the iteration's gate probes ([specific.md](.agents/specific.md#parking)), with
  bug probes beside them, on what ctt: Schema Blocks through ctt: Schema
  Exports built, ctt: Rules Go Live - I having taken the items before;
  findings reported first, fixes as specs, then code
- the coverage check's rules that ctt: Schema Blocks through ctt: Schema
  Exports freed, run uncommented as in ctt: Rules Go Live - I
- the grammar probe's cost, from 2026-12-07-4, where Haiku took 70 requests and
  94K output tokens against Opus's 25 and 22K, mostly in retries:
  - the selector page gains a far-end test,
    `type:has(::display -> [name="Name"])`, which Haiku reached after five
    tries
  - Run stats gain requests and output tokens per run, as Net misses the
    reasoning that drives price and time
  - an option for a shorter YAML answer from `inspect`, for later: text output
    is smaller but costs more to parse, so it stays YAML
- a bench run, `make bench`, its row and a note in [speed.md](docs/speed.md)

### To plan w/ Fable

- few rules wait for these five items: one `// waits for:` line names an
  `@error`, a GET action with a body in `theme/default.ctts`, and none an
  export or a schema block. So this item is mostly its probes and its bench.
- the coverage folder has no `@export` yet: whether its sheets write the
  playground's files here or in ctt: UI Sheet Runs is open.
- the rules waiting for the API target (a Locate action, API parameters that
  aren't members) wait past this item too, for ctt: More Targets.

---

milestone: language implementation

---

## ctt: More Targets

UI is the first target schema; an API one (controllers, actions, parameters) and
a database one follow with no new mechanism, as the target is the sheet's own
node types and exports. The UI reads API facts through pipelined runs (decided
2026-11-23): the .NET run, baked's .NET tool with cttt in guest mode, exports
the enriched source schema and tree, and the API target for the REST code; the
UI run, baked's npm tool with cttt in guest mode, imports the source schema and
tree. baked's two passes, attribute conventions then the rest, both happen in
the .NET run: `!global min` stands in for the attribute pass while that pass
only builds, and should it ever need its own phases, the .NET side splits into
two runs too. Open:

- .NET-specific API details (binding, route constraints): plain attributes the
  generator interprets
- API values that aren't source nodes, the coverage check's former G11: an
  action's parameters hold entries no method parameter backs (LocateViaId's
  target id, `throwNotFound`, a locatable `child` renamed `childId`), built by
  source rules as source child nodes, which map rules then map, as the target
  never builds without a source

### To plan w/ Fable

- a run holds one source and one target (`TreeContainer`, `TreeName.all`), and
  the pipeline keeps it so: a target more is a run more. Whether the database
  target is a third run, or shares the .NET run's target schema with the API
  one, isn't decided. A gap for the user.
- ctt: Guest Mode is ROADMAP's, after this item. So the two runs here are two
  plain `cttt` runs, the second importing the first's files.
- the UI run reads what the .NET run wrote. So the round trip is this item's
  check: a source tree's marks, refs and relations by rule, exported and
  imported again, beside ctt: Schema Exports' schema.
- a custom attribute is never exported ([export.md](lang/export.md)). What the
  .NET run keeps in one doesn't reach the UI run.
- the coverage sheets hold REST facts as source attributes
  (`binding/rest.ctts`) and have no API target schema: it's written here. 8
  `// waits for:` lines name the API target, the item's first rules.
- baked's KDL exports in the playground's `.baked/` check REST and data
  access ([README.md](misc/evals/baked-coverage/README.md#scope)): baked
  writes them from cttt's JSON, so this item's check is that JSON's content.
- `!global min` stands in for the attribute pass
  ([layer.md](lang/layer.md)): built, so no code is expected for it.

## ctt: UI Sheet Runs

The UI sheet tested with real runs, as for the source: the exports write the
playground's `*.page.json` and `locale.*.json` (baked's
`ui/playground/.baked/`), in baked's new shape, on the built `@export target
tree`.

- make `lang/specs/80-locale` pass, the locale as baked writes it, and take it
  out of `IGNORED_FIXTURES`: the last item it needs
- settle where the `l` texts live. Baked gives a text only where it builds the
  component. The coverage sheets give them on the source, to every member, so
  111 of 144 aren't in `locale.en.json`. A source rule can't see the target.
  So either target rules give them on the component node, or the locale export
  takes only the texts a built component reads. No new syntax either way.
  Two more wait on the same: `ux/data-table-defaults.ctts` renames an action's
  event, and baked does it only in a table's actions. `ux/actions-as-buttons.ctts`
  gives a `back` alias, for a form page's title only.

### To plan w/ Fable

- `80-locale` stops today at its `@export target tree { ... }`, ctt: Export
  Rules'. With that line out it stops at `#(content())` in the rule ending at
  `locale::texts`: `'#(...)' takes a string, not a node`. A bug or a page gap,
  to read first.
- 16 commented rules wait for where the `l` texts live, "as baked gives a text
  only with its component". They go live with what's settled.
- the playground's `.baked/` holds `app.json`, `default.layout.json`,
  `locale.en.json` with 251 keys, and a `*.page.json` per page, some in
  folders (`entities/[id].page.json`). So the exports need a path per node
  with a folder in it, and files that aren't pages. `components.js` is
  baked's own.
- "baked's new shape" isn't in the baked checkout the coverage check reads,
  v1.10.1. Where it's written is a question for the user.
- `model.json` is a slice, so its pages are a few of the playground's. Either
  the slice grows to the full dump or the check compares only its pages. The
  full dump also gives [speed.md](docs/speed.md) its playground figure,
  guessed at 30 to 70 ms.
- the check is content, not shape
  ([README.md](misc/evals/baked-coverage/README.md#scope)), until the new
  shape is the one compared.

## ctt: Heavy Probe

The AI benchmark drafted in [misc/evals/README.md](misc/evals/README.md).

### To plan w/ Fable

Notes from the grammar probe's runs, not a plan:

- one run says little. Sonnet's B3 went 100%, 97%, 100% over 2026-12-08's
  three runs, its misses on lines no fix had touched. An arm's figure needs
  several runs before two arms are compared.
- an agent reads whatever it can reach. Each grammar probe transcript is
  checked for reads outside its run folder. Here each arm's folder holds only
  its own input: no sheet in the direct arm, no `.vue` in the rules one.
- cost is requests and output tokens, not net tokens: on 2026-12-07-4 Haiku
  took 70 requests and 94K output tokens against Opus's 25 and 22K, mostly in
  retries. ctt: Rules Go Live - II adds both to Run stats.
- what works for scoring: a reference built once, and a script comparing the
  baked JSON with it (`score/cmp.py`), by-hand keys only where no file says
  it. The rules arm scores that way on its `.page.json`. How the direct arm's
  `.vue` is compared with the same reference is the hard part.
- the agent pages are about 40K characters, near the draft's "about 10,000
  tokens to learn". The grammar probe's agents read `cttt --agent help`, while
  the draft's rules arm takes `docs/` and `lang/`.
- an agent finds a wrong value with `inspect --misses`, and its retries fall
  where a page names no code or no sample. The direct arm has no such tool, so
  time and requests per fix are worth a column.
- it needs ctt: UI Sheet Runs' exports, a backend that stays fixed, baked's
  playground being the one at hand, and the component library's own docs for
  the direct arm.
- ROADMAP's ctt: Skills names its second skill as this probe's "with cttt"
  arm, and ctt: Infer Schema From Tree may move up to right after it. Both
  are after this item today.

---

milestone: target specifics

---
