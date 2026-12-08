# Plan

This week's items, in order, up to two milestones: the language's
implementation, then the target's specifics. The rest is in
[ROADMAP.md](ROADMAP.md). The first is next, the rest planned when they start.

**Pick up here:** ctt: Node Unions, planned whole, its tasks checked against
its gaps, every gap settled. Spec Gaps is next, on Opus: each gap written into
the page it names, a task at a time, What a union holds first.

## ctt: Node Unions

A union holding a node type: one of several node types, `content: data-table |
data-panel;`, a value or a child node, `title: string | label;`, and JSON or a
child node, `data: json | button;`. The node is given with its type, as a `node`
attribute takes one ([extension.md](lang/extension.md#child-nodes)), and the
tree's object says it with `"$type"`. `json | node` and `json | data` come after
it, with ctt: Any Child Nodes and ctt: Families.

A case's unions are `either: string | child`, `held: child | other` and `data:
json | child` on the source, and the same on the target with `inner` for
`child`, declared in the case's own schema block. A write is twinned on the
target, a read in a map rule's and a target rule's selector. An existing case
only gains lines. The `99-not-supported` lines leaving are named under Read as
built, for the user's go at the corpus stop.

### Spec Gaps (14)

Every gap is settled with the user, or confirmed by them where it follows from
a page's rule or from the item's own words. Each task is one settlement, written
into the page it names exactly as said, nothing around it reworded. A message is
a proposal, final when it's built.

- [ ] **What a union holds:** settled 2026-12-08, the item's own words.
  [union.md](lang/data-types/union.md)'s warning, its Description's first
  paragraph and its Errors, [cttl.ebnf.md](lang/cttl.ebnf.md)'s comment on
  `union`, and two bullets in [errors.md](lang/errors.md#invalid-type). A union
  holds node types, alone or beside its values: `content: data-table |
  data-panel;`, `title: string | label;`, `data: json | button;`.
  On the source it holds a mark too, as A mark in a union has it. `node` and a
  family among its types stay [`not-supported`](lang/errors.md#not-supported),
  and a ref, a relation and `any` an `invalid-type`.
  - a node type twice is an `invalid-type`, as any type twice is
  - an enum's name that is also one of the union's node types, `enum(label) |
    label`, is an `invalid-type`: a rule's bare `label` would name both
  - an ID typed with one is the page's `invalid-type` already
- [ ] **A node given with its type:** settled 2026-12-08, the item's own
  words.
  [union.md](lang/data-types/union.md)'s Description, a paragraph and a sample
  before the family's, which then says only that a family's member is given the
  same way; three bullets with a sample line each in
  [errors.md](lang/errors.md#type-mismatch). A rule names the node's type, as on
  a `node` attribute: `title: label;`, `title: label { text: "x"; }`, `title:
  "main" label { text: "x"; }`. That holds where the union has one node type
  too.
  - a block that names no type is a `type-mismatch`: `'title' takes a string or
    a label, not a block; write label { ... }`. So is `auto { ... }`
  - a text alone is a value, never a node's key. Where the union takes no text,
    `number | label` given `"main"`, it's the union's `type-mismatch`
  - a node type outside the union: `'title' takes a string or a label, not a
    badge`
  - a key goes to a node type declaring an ID, else it's
    [`generated-id`](lang/errors.md#generated-id), as on any child node
- [ ] **A tree's `"$type"`:** settled 2026-12-08: always carried.
  [union.md](lang/data-types/union.md), a section In a tree after In a schema
  file, with the Examples' tree gaining a node;
  [extension.md](lang/extension.md#child-nodes)'s closing sentence and
  [export.md](lang/export.md#type-key)'s first each gain "a union", and
  [errors.md](lang/errors.md#type-mismatch) a bullet. A tree's
  object in a union is a node, and carries `"$type"`, PascalCased: `"title": {
  "$type": "Label", "text": "Orders" }`. The export writes it. It's carried
  where the union holds one node type too, as a rule names the type there.
  - an object with no `"$type"`, or one naming a type outside the union, is a
    `type-mismatch` as the trees load: `'title' takes a string or a label, not
    an object with no "$type"`
- [ ] **`json` beside a node type:** settled 2026-12-08: naming the type
  decides, and a node that doesn't fit fails.
  [union.md](lang/data-types/union.md)'s note on `json`, a paragraph and a
  sample line. In a rule `json()` gives JSON and a node is given with its type,
  so each goes to its own. In a tree an object whose `"$type"` names one of the
  union's node types is that node, and its errors are the node's. Any other
  object is JSON. A call reading the attribute gives JSON or a node.
  - the node is read as any node is: a key its type doesn't declare is never
    read in ([tree.md](lang/tree.md)), and a declared one of another type is
    its `type-mismatch` as the trees load. A required one left out is no load
    error: it's `required-missing` at the end, where no rule gave it
  - not the fallback [extension.md](lang/extension.md#child-nodes) has for
    `any`, "the rest fits it", which goes with ctt: Any Child Nodes: an object
    that names the type and doesn't fit it fails, it isn't read as JSON
- [ ] **The two phases:** settled 2026-12-08.
  [declaration.md](lang/declaration.md#phases), a paragraph and a sample after
  its own, and a line each under [layer.md](lang/layer.md#phases)'s Build and
  Configure. A declaration on a union holding a node type is split in two, as
  `{ ... }` is. Every declaration competes in the build, where the cascade picks
  one winner: a node builds or renews the node, and a value marks the slot as
  holding one. A winning value is computed in the configure, so `attr(caption)`
  reads what a `string`'s would. Values that lost the build never configure.
  - confirmed 2026-12-08: `none` is a build, removing a node or a value
  - confirmed 2026-12-08, from run order: within a tier the later declaration
    wins, a value over a node too. The node is dropped in the build and the
    value given in the configure. Between the two the attribute is missing, so
    a custom attribute reading it [warns](lang/errors.md#reads-later), as it
    does on anything its tier builds or configures
  - settled 2026-12-08: a node of the type held renews it, as
    [a single child node](lang/declaration.md#a-single-child-node) has it. A
    node of another type takes its place and keeps the ID, unless a key gives
    one, as a renewal does. A type declaring no ID takes a generated one, the
    same as before from the same place. A ref to the node dropped is unset, as
    to any dropped node. A sentence in
    [a single child node](lang/declaration.md#a-single-child-node) too
  - confirmed 2026-12-08, from [`!default`](lang/declaration.md#default), "read
    as the declaration runs": it's judged in the build. A node or a value held
    makes it skip, and so does a value that won earlier in that build
- [ ] **`auto`, `none` and `empty`:** settled 2026-12-08: on any union `auto`
  gives a schema file's default, else only makes it required.
  [declaration.md](lang/declaration.md#auto-none-and-empty)'s row for a union
  stands as it is, and Building child nodes' sentence on `auto { ... }` gains
  "a union". `auto` never picks a member: it builds no node, where the union
  holds one node type too, and gives no `true` for a `mark` in one. So `auto {
  ... }` is a `type-mismatch` on every union holding a node type, and the type
  is always named. `none` removes it. `empty` is an error, a union having no
  empty value.
  - a schema file's `default` on one is a value's, an object being a
    `type-mismatch` unless the union holds `json`
  - what a missing one is at the end is On the target's
- [ ] **Selecting on it:** confirmed 2026-12-08.
  [selectors/attr.md](lang/selectors/attr.md), a sentence each in Extension
  selector and in Selectors on the node it holds, and
  [union.md](lang/data-types/union.md#matchers)'s last sentence.
  - `[title]` is truthy on a node, as on any child node, and on a truthy value
  - a matcher is judged against the union's value types. A node fails it, as a
    value of another type does
  - `.title` is `[title]`, the union holding a node being an extension. It's
    [`extension-selector`](lang/errors.md#extension-selector) only on a union
    of values
  - selectors after it, `[title[text]]` and `.title(#main)`, test the node. A
    value fails them, and
    [`selector-on-value`](lang/errors.md#selector-on-value) isn't raised. They
    are checked against each node type the union holds, an
    [`unknown-attribute`](lang/errors.md#unknown-attribute) only where none has
    it, as a matcher fails only where no type can match
  - `page > label` and `page::title > label` step into the node, as into any
    child node
- [ ] **Reading it in a call:** confirmed 2026-12-08, from
  [mixed-type](lang/errors.md#mixed-type). A bullet there, and a line in
  [union.md](lang/data-types/union.md)'s paragraph on a read. `attr(title)`
  gives a value or a node, so wherever it goes only one of the two fits. It's
  the `mixed-type` warning as the rules compile, and the run judges each node.
  - given to a `string`: a node there is a `type-mismatch` as the rule runs
  - given to another such union: its value fits, and a node read is
    [`fill-outside-map`](lang/errors.md#fill-outside-map) as the rule runs, a
    rule never taking an existing node
  - where a node goes, `attr(text of attr(title))` and a ref: a value there is
    the `type-mismatch` as the rule runs
- [ ] **On the target:** settled 2026-12-08.
  [transformation.md](lang/transformation.md#child-nodes)'s table gains a row
  and the page a section after An optional `node`, and
  [target.md](lang/target.md#auto) a line. A union holding a node type is built
  as an optional `node` is: only when a target rule gives it one of its node
  types. A value is configured as a primitive is. The node stands on its
  parent's source unless a map rule maps another, so a map rule on it is no
  [`value-in-map`](lang/errors.md#value-in-map). Where it holds a value the map
  rule is skipped, a map rule working on lists, hashes and nodes alone.
  - `auto` is never implied. Written, it asks for one and builds nothing
  - with no rule an optional one stays missing
  - the error at the end: `missing-node-type` only where a node is the one
    thing possible and its type isn't known. That's a union of node types
    alone, `table | panel`, required and given by no rule, or asked by `auto`
    and named by no rule. A union a value fills too, `string | label`, is
    `required-missing`. A `none` after the `auto` cancels the ask, and nothing
    fails. [errors.md](lang/errors.md#missing-node-type) gains the union beside
    `node`
  - confirmed 2026-12-08: on the source both are `required-missing`, as a
    required child node's is, `missing-node-type` being a target rule's error
- [ ] **A list and a hash:** settled 2026-12-08: built here, the user's word,
  never left `not-supported`. [union.md](lang/data-types/union.md)'s
  sentence on `?`, `*` and `#`, and a section in
  [collection.md](lang/collection.md#child-nodes) after Child nodes' Hash. An
  item of `titles: string | label*;` is a value or a node: `titles: "a",
  label { text: "x"; }, "sale" label;`.
  - the syntax, settled 2026-12-08, as A node given with its type has a
    single one. A list's item is a value, written as the value is, or a node
    naming its type: `label`, `label { ... }`, `"main" label`, `"main" label {
    ... }`. So
    `"main"` alone is a text, never a node's key. A hash's entry is `"k" "v"`,
    a value, or `"k" label { ... }`, a node whose ID is `k`; `label { ... }`
    with no key takes a generated one, and a value with no key is the hash's
    error. A call alone gives values, and one before a type gives a node per
    key, `split("a.b", ".") label`. `{ ... }` and `"main" { ... }` name no
    type, a `type-mismatch`
  - a write, settled 2026-12-08: it adds to the list and never replaces it,
    as a list of child nodes takes it, "since it contains a child node".
    `titles: "a";` then `titles: "b";` gives `["a", "b"]`. A keyed node renews
    the one of that key, and a value or a node with no key is added each time.
    `empty` clears it
  - `!default` and an order, settled 2026-12-08: "each item its own", as a
    list of nodes has each node's. A value's go after it, a node's after its
    key and type: `titles: "a", "main" label !default { ... }, "b" !default;`
    gives `"b"` alone the flag. So in the hash, an entry's after its value.
    Nothing changes outside such a union, confirmed: a list of values and a
    hash's entries keep one of each for the declaration, a flag in the middle
    of one staying the `syntax-error` it is.
    [declaration.md](lang/declaration.md#default), a sentence and a sample
    line after "On nodes", and [cttl.ebnf.md](lang/cttl.ebnf.md)'s
    `declaration` gains the list's production, `values` and `nodes` being
    apart today
  - confirmed 2026-12-08, from a write: `!default` on a value or on a node with
    no key gives it where the list holds nothing, and on a keyed node where the
    list lacks that key, as [`!default`](lang/declaration.md#default) has a
    list of nodes
  - confirmed 2026-12-08: a hash's keys are one namespace, its JSON being one
    object, `{ "k": "v", "m": { "$type": "Label" } }`. A key written again
    takes the place of what holds it, a value or a node
  - confirmed 2026-12-08, from The two phases: each item takes its place in
    the build, in the order written. A node is built there and a value computed
    in the configure, in the place it took. A call giving several values fills
    its one place with them, in order
  - confirmed 2026-12-08, from [`remove()`](lang/functions/remove.md):
    `remove("a")` takes out the text, and `remove(#main)` the node of that ID
    or the hash's entry of that key. The reordering calls take it as a list of
    child nodes. `append()` and `insert()` take values, a write adding nodes
  - a call's phase, settled 2026-12-08: "by what it names". One naming nodes,
    `remove(#main)` and `move(#main, first)`, runs in the build, as on a list
    of nodes, so a node appears or goes only in a build. One naming values,
    `remove("a")`, `move("a", first)`, `append()` and `insert()`, runs in the
    configure, once they're computed. `sort()` runs in the configure, its key
    reading them. [collection.md](lang/collection.md)'s new section, and a
    line in each call's Description
  - following: an argument that's a call goes by the type `cttt check` shows
    it gives, nodes or values. `sort()`'s key is read per item, a text or a
    node, and keys that aren't all texts or all numbers are its `call-failed`
  - confirmed 2026-12-08: `page > label` reaches its nodes, `[titles~="a"]`
    matches a value among its items, and a position, `::titles(:first-child)`,
    counts every item, a value or a node
  - confirmed 2026-12-08: a tree's list is one array of values and objects,
    and its hash one object. Each object carries `"$type"`, one with none being
    a `type-mismatch` unless the union holds `json`. The export writes the same
  - on the target, settled 2026-12-08: a map rule gives an attachment per
    source. A target rule fills each with a node type, `content: label;`, or a
    value, `content: content();`. `auto`, implied, fills only a value its type
    fits. An attachment no rule fills is left out, "as a value's attachment",
    never an error
  - a written `auto`, settled 2026-12-08: `page::titles { content: auto; }`, or
    `auto` on the attribute, asks for each attachment it names, so an item is
    required there, in a list and in a hash
    ([target.md](lang/target.md#values)). It fills a value its type fits. On a
    node's attachment it only asks, a rule naming the type. One still unfilled
    is the end's error, as On the target has a single one's
- [ ] **A mark in a union:** settled 2026-12-08: `mark(string) | button` on the
  source, as marks are the source's alone, and `mark | string` by the same
  split. `mark(string) | mark(number)` takes the place of a union inside
  `mark()`. [extension.md](lang/extension.md#marks), a paragraph and a sample
  after "A mark holds a primitive, an enum or JSON",
  [union.md](lang/data-types/union.md)'s Description, and two bullets in
  [errors.md](lang/errors.md#invalid-type).
  - the phases, settled 2026-12-08: the split is only for a union holding a
    value that's configured, `string | button`. There a value given takes the
    slot in the build without setting it, the configure applies it, and a
    button overriding it cancels that configure. On `mark(string) | button`
    "they all happen at build as mark(string) alone", a call too, so a
    configure of its tier selects `.x`. So does `mark(string) | mark(number)`
  - on `mark | string`, which holds both kinds, settled 2026-12-08: a value
    the mark takes is given in the build, and a text by the split. A call goes
    by the type `cttt check` shows it gives, and one that may give either is
    split, a `true` it gives marking from the next tier on
  - confirmed 2026-12-08, from "a union takes no literal": each mark member is
    typed, `mark` alone being the boolean one, and a literal inside its
    parentheses is an `invalid-type`
  - confirmed 2026-12-08, from "a type twice": a value goes to the member whose
    type takes it, so two members taking one type are an `invalid-type`,
    `mark(string) | string` and `mark | boolean`
  - confirmed 2026-12-08: a union of marks alone takes `*` and `#` as a mark
    does. One beside a node type, `mark(string) | button*`, is A list and a
    hash's list, all of it in the build
  - `auto` asks, as on any union: `mark` gives no `true` there
  - confirmed 2026-12-08: `.x` is `[x]`, truthy on a mark's value and on a
    node
  - on a target it's
    [`source-only-attribute`](lang/errors.md#source-only-attribute), as a mark
    alone is
- [ ] **A schema file's shapes:** confirmed 2026-12-08.
  [union.md](lang/data-types/union.md#in-a-schema-file)'s bullets and its
  sample.
  - an `anyOf` member `{ "$ref": "#/$defs/Label" }` is a node type, and one
    `{ "$ref": "#/$defs/$Mark", "type": "string" }` a mark, on the source
  - in `items` and `additionalProperties` the same shapes make a list and a
    hash
  - `not-supported`: a `$ref` to `$Node` or to a family's `$def`
  - `invalid-type`: a `$ref` to `$Ref`, `$Rel` or `$Any` among them
- [ ] **The trace:** settled 2026-12-08: two lines, "it's truer", an earlier
  "one line" taken back. [inspect.md](docs/inspect.md), a paragraph and a
  sample after "A build shows the child node it built". A value given on such
  a union shows both its phases: its build, `M±`, which took the slot, and
  under the same rule its configure, `M~`, which gave the value. A value that
  lost shows its build alone, struck under the winner, as it never configures.
  A node shows as any build does, its ID then its type.
  - a value's build line, settled 2026-12-08: it shows `<value>` in place of
    the value, the build giving none, and the configure line shows what was
    given. It's the pages' own placeholder, and no text, enum's value or node
    type can be it. On a terminal it's gray, as a generated ID is
  - a list's declaration, settled 2026-12-08: two groups, by phase. Its nodes
    show under the build's line, `M±`, and its values under the configure's,
    `M~`, each group a line per item as any list's is
  - following from the two lines: a list's value shows in the build's group
    too, as `<value>`, in its place among the nodes, so that group reads in
    the order written
- [ ] **Read as built:** the pages say what this item builds as built.
  - [union.md](lang/data-types/union.md)'s warning keeps `node` and a family.
    [schema.md](lang/schema.md)'s warning loses "a union holding a node type"
  - `99-not-supported/030-attribute-read` loses lines 9 and 11, `string |
    child` and `string | mark`, with the user's go. Its line 10, `string |
    node`, stays
  - `99-not-supported/031-attribute-load` loses `titled: string | outer`, and
    its CASE line "a union holding a node type", with the user's go. It gains
    an `anyOf` holding a `$ref` to `$Node`, which stays `not-supported`

### The Types

- [ ] **Node types, not a node type:** stepping back first, before any case.
  Today an attribute names one node type and is data or a node, never both:
  `Attribute#node_type` and `attribute_type`, `Schema#node_type(attribute)`,
  `held_keyword`, `item_types`. A union holds several node types beside its
  data types. `Attribute` says both, and each reader asks for them:
  `ChildNodeChecker#held`, `TreeTypeCheck#check_held`, `TreeReader#held`,
  `SelectorChecker`'s steps, `NodeIndex`, `Program#build_required` and
  `Compiler#phase`. Nothing built changes: the suite as it stands is its check.
- [ ] **A node type in a schema block:** `UnionMembers` takes a node type's
  name, where `refuse_unbuilt` stops it today, and still refuses `node`.
  `DeclareAttribute` declares it, single; its list and hash are Lists and
  Hashes'.
  - a case in `04-extension/` after `114-required-given-later`: `either`,
    `held` and `data`, one of them optional, on both schemas, each holding a
    node on one tree node and a value on another; `level: enum(low, high) |
    child`, an enum beside a node type
  - lines in `03-attribute/910-block-type-errors`: a node type twice, and an
    enum's name that's one of the node types
  - a line in `02-schema/933-id-not-string` for an ID typed with one
  - `99-not-supported/030-attribute-read`'s lines, as Read as built has them
- [ ] **A schema file's node unions:** `FileUnion#any_of` reads a `$ref`
  member, where `refuse_ref` stops it today.
  - a case in `04-extension/` beside `106-file-child-node`: the block case's
    three attributes from a file, a `{ "type": "null" }` making one optional
  - lines in `02-schema/935-schema-file-shapes`: a `$ref` to `$Ref`, `$Rel` and
    `$Any` in `anyOf`
  - a line in `03-attribute/906-file-defaults`: an object as the default of
    `either`, a `type-mismatch`, and of `data`, taken as JSON
  - `99-not-supported/031-attribute-load`'s lines, as Read as built has them,
    and a line gained: an `anyOf` holding a `$ref` to `$Node`

### Trees

- [ ] **A tree's node:** `TreeReader` and `TreeTypeCheck` read an object in a
  union by its `"$type"`, and a value by the union's value types. The node gets
  its ID, its ref ID and its parent as any child node does.
  - in the block case and the file case: a node of each type, a value, and on
    `data` an object with no `"$type"`, read as JSON; twinned in `@target
    tree`, a loaded node
  - in them, on `data`: an object whose `"$type"` names no node type of the
    union, kept as JSON with its `"$type"`; a node carrying a key its type
    doesn't declare, the key never read in
  - lines in `01-tree/903-tree-type-mismatch`: an object with no `"$type"`, a
    `"$type"` outside the union, one naming no node type, a number where the
    union takes a text, and on `data` a node whose own attribute doesn't fit,
    which is the node's error and never JSON
  - a line in `03-attribute/901-required-missing`: a node on `data` lacking an
    attribute its type requires, reported at the end
  - a line in `01-tree/103-generated-id` and in `201-parent`: a node in a
    union, its ID generated from its place, its parent set
  - a line in `05-cross-link/001-ref` and in `020-relations`: a ref and a
    relation reaching a node a union holds
- [ ] **The export:** `TreeExport` writes `"$type"` on a node in a union.
  - a line in `13-export/001-export-tree`: a loaded node and one a rule built,
    a two-word type written `DataTable`, and a value written as it is

### Writing

- [ ] **A node given:** `ChildNodeChecker` takes a type's name among the
  union's, where it takes the attribute's one type today, and the run builds
  that type.
  - a case in `04-extension/` after the block case: a name alone, a name and a
    block, a key before them; renewed by the same type; replaced by another
    type, the first node's children gone, its given ID kept, and a ref to it
    unset; replaced by a type declaring no ID; `none`; `!default` skipped on a
    node and on a value; twinned on the target, where the node stands on its
    parent's source
  - in it, on `data`: `json({ ... })` giving JSON and `child { ... }` a node;
    on `level`, a bare `low` giving the enum's value and `child` the node
  - lines in `04-extension/912-block-errors`: a block naming no type, `auto {
    ... }`, a type outside the union, a text alone on `number | child`; in
    `913-block-ids`, a key on a type declaring no ID
- [ ] **A value given:** `Compiler` compiles a value's declaration on such a
  union twice, a build that wins or loses the slot and a configure that
  computes the winner.
  - a case in `04-extension/` after `107-block-phases`: a value over a tree's
    node and a node over a tree's value; both orders in one tier; both orders
    across tiers; a lost value's call never run, its read of a missing item no
    error; a winning value reading what its own tier configured; `none` after
    a value in one tier, the value never given; twinned on the target
  - lines in `03-attribute/902-declaration-errors`: a value no type takes, and
    `empty`; in `007-auto`, `auto` asking on `either` and building no node, a
    file's default given, and `none` after an `auto`; in
    `09-declaration/005-default`, `!default` after a value that won in the same
    build
  - a line in `03-attribute/901-required-missing`: a required one never given,
    on both trees
  - lines in `03-attribute/003-typeless-rule`: a rule naming no type, its
    attribute a union on one type and a text on another, each given in its own
    phase
  - a line in `14-layer/015-reads-later-attr`: a custom attribute reading one
    its tier gives
- [ ] **A call's value:** `Functions::Given` carries a value or a node for a
  read of one, and each checker judges it as Reading it in a call says.
  - lines in `10-function/110-attr`: one read into a text and into its own
    kind, each under `!allow-mixed-type`, on nodes holding a value; `data`
    read into a `json`; in `111-attr-of`, `attr(id of attr(either))` on one
    holding a node, and one read into a ref
  - a line in `07-rule/204-allow-one-warning`: the `mixed-type` warning on a
    text
  - lines in `10-function/914-attr-of-run-errors` and in
    `11-target/922-target-run-errors`: a node read where a text goes, a node
    read into its own kind, and a value read where `of` and where a ref take a
    node

### Reading

- [ ] **Selectors:** `SelectorChecker` steps into each node type a union holds
  and checks what follows against each.
  - lines in `08-selector/121-attribute-truthiness`: a node, a text, `""` and
    missing; in `120-attribute-selectors`, `[either="x"]` failing on a node;
    in `127-attr-pseudo-extension`, `.either` matching what `[either]` does
  - lines in `126-nested-selectors`: `[either[id]]` and `.either(#x)`, a value
    failing them, and on `held` an attribute only one type has
  - lines in `160-child-combinator` and `501-attribute-step`: `parent > child`
    and `parent::either > child` reaching the union's node
  - lines in `150-source-walks-on-target`: each of them in a map rule's and a
    target rule's selector
  - a line in `911-unknown-selector-attribute`: an attribute no type of the
    union has
- [ ] **The trace:** the history shows a value's two phases, its build and its
  configure.
  - `inspect.yml` in the two Writing cases: a winning value's two lines, its
    build's showing `<value>` and its configure's the value; a value that lost
    to a node, its build alone, struck; a node that lost to a value; and the
    node's type
  - `inspect.yml` in the list's write case: one declaration's items under its
    build's line in the order written, and its values under its configure's
  - a line in `98-output/005-child-node-notes`: the text people read for each,
    and in its `inspect.styled.txt` the placeholder gray

### The Target

- [ ] **Built by a target rule:** `Program#build_required` leaves a union
  alone, and the end's check reports a required one as missing.
  `missing-node-type` has a page and no code: it's built here for a union of
  node types alone, and ctt: Any Child Nodes widens it to `node`.
  - a case in `15-transformation/` after `301-required-node`: a node a target
    rule gives, on its parent's source; one a map rule maps to another source;
    a value configured, its map rule skipped; an optional one left missing;
    `auto` in one tier and its node or its value in a later one
  - a line in `11-target/101-map-rule`: a map rule on one, no `value-in-map`
  - a line in `15-transformation/931-nothing-built`: a node given under a
    loaded node
  - a new error case in `15-transformation/` after it: `held` required and
    given by no rule, and one `auto` asked that no rule named, each
    `missing-node-type`; `either` required and given by no rule,
    `required-missing`
  - in the case above: `none` after `auto` on `held`, nothing failing

### Lists and Hashes

A case's are `eithers: string | child*` and `named: string | child#`, with
`inner` for `child` on the target.

- [ ] **An item, a value or a node:** stepping back first, before any case.
  Today a node holds a list as values or as nodes, never both
  (`Trees::NodeValue`), and each reader takes one kind: `Node#items` and
  `children_of`, `order_items`, `TreeReader#held`, `TreeTypeCheck`,
  `TreeExport#exported_value`. A union's list holds both in one order. Nothing
  built changes: the suite as it stands is its check.
- [ ] **Declared, loaded and exported:** `DeclareAttribute` declares the list
  and the hash, `FileUnion` reads them from `items` and
  `additionalProperties`, and the tree's array and object are read and written
  item by item.
  - a case in `06-collection/` after `026-auto-child-nodes`: `eithers` and
    `named` on both schemas, from a block and from a file; the tree giving
    texts and nodes mixed, each object with its `"$type"`; the export writing
    them as given, the hash as one object; `datas: json | child*`, an item
    with no `"$type"` read as JSON beside a node
  - lines in `01-tree/903-tree-type-mismatch`: an item that's an object with no
    `"$type"`, and a number among the items
  - a line in `01-tree/912-hash-key-generated-id`: a hash's node of a type
    declaring no ID
- [ ] **A write:** `ChildNodeDeclaration`'s list takes a value among its
  entries, and adds each as it adds a node.
  - a case beside it: every shape of an item and of an entry; a second write
    adding; a keyed node renewed; a text given twice, kept twice; `empty` and
    `none`; a call alone giving texts, and one before a type giving a node per
    key; in the hash, a key written again, a node over a value and a value over
    a node; twinned on the target, a list no map rule names
  - lines in `09-declaration/005-default` and `006-default-keys`: `!default` on
    a value, on a node with no key, and on a keyed node; one declaration
    flagging one of its two texts, and one of its two entries in the hash
  - in the case beside: two items of one declaration, each in its own tier by
    its own order
  - a line in `09-declaration/910-default-syntax`: `!default` twice after one
    item
  - lines in `04-extension/912-block-errors`: `{ ... }` and `"main" { ... }` in
    the list; in `06-collection/902-hash-entries`, a text with no key in the
    hash
  - in A value given's case: a text between two nodes, computed in the
    configure and kept in its place, and a call's texts between them, in order
- [ ] **Calls:** `remove()` and the reordering calls take the list's values and
  nodes alike, one naming nodes compiled to a build and one naming values to a
  configure.
  - in the write's case: `remove(#x)` on a node its own tier built, gone before
    that tier's configure selects; `remove("a")` on a text its own tier gave
  - lines in `10-function/200-remove` and `204-remove-nodes`: `remove("a")`
    taking the text and `remove(#main)` the node, and on the hash the entry of
    that key
  - lines in `180-move` and `230-sort`: a text and a node moved past each
    other, and a sort key that reads a text from an item of either kind; in
    `942-sort-run-errors`, a key that's a node on one item and a text on
    another
  - a line in `100-append` and in `480-insert`: a text appended after a node
    and inserted between two
  - lines in `510-keys`, `260-value` and `470-first`: `keys()` over the hash's
    values and nodes, and `value()` of an entry and `first()` of the list each
    giving a value or a node, under `!allow-mixed-type`
- [ ] **Selectors:** a step, a matcher and a position each read the list's two
  kinds of item.
  - lines in `08-selector/161-list-items` and `122-list-contains`: `parent >
    child` reaching the nodes, `[eithers~="a"]` a text
  - a line in `200-positions`: `:first-child` and `:nth-child()` counting a
    text and a node
  - a line in `502-any-entry`: `::named > #k` on a value's entry and on a node
- [ ] **Attachments:** a target rule fills each attachment with a node type or
  a value, and one left unfilled gives no item.
  - a case in `11-target/` after `104-auto`: nodes attached, some given
    `content: inner;`, one given a text, the rest left out; texts attached,
    filled by `auto`; the hash keyed by each source
  - in it, a written `auto`: `outer::eithers { content: auto; }` filling each
    fitting text and asking on each node's attachment, a later rule naming its
    type, in the list and in the hash; `auto` on the attribute doing the same
  - lines in the missing node type's error case: `::helds { content: auto; }`
    on a list of `child | other`, each attachment no rule names
    `missing-node-type`; on `eithers`, a node's attachment no rule names and an
    attached number, each `required-missing`
  - a line in `11-target/103-hashes`: an entry attached, its key kept on a node

### Marks

- [ ] **A mark in a schema's union:** `UnionMembers` and `FileUnion` take a
  mark member, on the source.
  - a case in `04-extension/` after `006-json-marks`: `mark | string`,
    `mark(string) | child` and `mark(string) | mark(number)`, the last as a
    list and as a hash too, and `mark(string) | child*`, from a block and from
    a file; the tree giving each a value
  - lines in `04-extension/906-mark-type-syntax`: a literal inside the mark,
    and two members taking one type
  - a line in `05-cross-link/907-source-only-attribute`: one on a target
  - `99-not-supported/030-attribute-read`'s line 11, as Read as built has it
- [ ] **A mark given:** a union whose values are all marks' compiles to a
  build alone, as a mark does, and `mark | string` splits only what its text
  takes.
  - in the case above: on `mark(string) | child`, a literal and a call each
    marking in the build, `.marked` selecting both from a configure of their
    tier; a node over a mark and a mark over a node, in one build; on `mark |
    string`, `true` given in the build, a text by the split, and a call reading
    another `mark | string`, split, its `true` selected from the next tier
  - in it: a text and a number given on `mark(string) | mark(number)`, each
    selected from a configure of its tier; `auto` on `mark | string`, asking
    and giving no `true`; on `mark(string) | child*`, a text and a node added
    in one build; `[marked="x"]` failing on a node and `.marked(#x)` on a text
  - a line in `04-extension/002-mark-selector`: `.marked` on a truthy text and
    on a node

### Coverage

- [ ] **Real combinations:** lines in the cases above, each as a coverage sheet
  writes it. Their unions all hold the `data` family, so a node type stands in
  for it here, and the sheets go live in ctt: Rules Go Live - I.
  - `value: context !default { key: "parent"; }`: a node with `!default`, its
    type and a block, after a rule's value, as `ux/data-table-defaults.ctts`
    gives a value
  - `options: inline;` and `data: remote;`: a type alone, in a target rule
  - `title: context { ... }` in a later tier than a text `title`
  - `headers: json | data?` on `remote`: a union inside a node that itself
    sits in a union
  - required and optional, on `string`, `boolean`, `number` and `json`, as
    `components.ctts` declares them

### Closing

- [ ] **Editor:** `misc/editors/nvim/syntax/ctts.vim` colours `|` between an
  attribute's types already; it's checked on the item's samples, a node type
  in a union and a node given with its type, and gains a line only where one
  isn't coloured.
- [ ] **Architecture:** [architecture.md](docs/architecture.md)'s Prepare says
  a union may hold a node type, and its Run that a declaration on one is split
  in two, a build and a configure, the build's winner deciding which runs.
- [ ] **Agent docs gap:** a union holding a node type in the agents' pages
  (`cttt help language`, `selector`, `target`), with a tree's `"$type"` and a
  rule giving a node its type, and `unbuilt` narrowed to what a union doesn't
  hold yet, as the last items did.
- [ ] **Grammar probe:** a run per [its
  README](misc/evals/grammar-probe/README.md), on Opus, Sonnet and Haiku, its
  tasks reaching a union that holds a node type; its gaps proposed for this
  item, its answer key brought up to date.

## ctt: Any Child Nodes

`node` and `any` on both trees, and `ref(node)` and `rel(node, role)` on the
source, as
[extension.md](lang/extension.md#child-nodes) and
[cross-link.md](lang/cross-link.md#references) have them. On the target: a
schema's `node` attributes, a tree's `"$type"`, as [tree.md](lang/tree.md)'s and
[target.md](lang/target.md)'s samples write it, and a target rule giving a node
its type, a required, an optional or a listed one
([transformation.md](lang/transformation.md#child-nodes)), with
[`missing-node-type`](lang/errors.md#missing-node-type).

- `auto` and `auto { ... }` on a `node` are a `type-mismatch`, as
  [declaration.md](lang/declaration.md#building-child-nodes) says: no type to
  build. A line in that error's case.
- `node` in a union, `json | node` among them, on what ctt: Node Unions built.
- `any` is any value type, settled with the user on 2026-12-08: a literal or
  JSON, never a node, a mark, a ref or a relation. `mark(any)` takes it, and
  `ref(any)` is an `invalid-type`, as `any` in a union is with ctt: Unions and
  Enums.
  [extension.md](lang/extension.md)'s `any`,
  [union.md](lang/data-types/union.md) and [cttl.ebnf.md](lang/cttl.ebnf.md)
  change with it.

### To plan w/ Fable

- refused today by `SchemaBlockParser::UNBUILT_TYPES` (`node`, `any`), its
  `parse_ref` (`ref(node)`), and `DefReader` (`$Any`, a `$Ref` with no
  `$type`). After ctt: Build Relations, `rel(node, role)` and a `$Rel` with no
  `$type` are refused beside them.
- it frees `040-extension-read`, `050-cross-link-read` and
  `051-cross-link-load` whole, and `031-attribute-load`'s `$Any`.
- `rel(node, role)`: its role lands on every node type, so ctt: Build
  Relations' far end task gains "every node type" as a far end, and
  `role-conflict` is judged on each. `opposite()` on it stays not supported
  ([cross-link.md](lang/cross-link.md#relations)'s warning).
- calls know "any node" already: `Given::NODE`, and `Given#check_ref`'s
  `concrete`. A `ref(node)` never gets a `wrong-node-type`.
- `"$type"` has two uses: `Schema::REF_NODE_TYPE` is a schema file's key for a
  ref's type, and a tree writes a node's own type with it.
- a node as an operand (`[x=current()]`) on a `ref(node)`: a line in that
  case.

## ctt: Families

Families, in target and source schemas alike, as
[schema.md](lang/schema.md#family), [selector.md](lang/selector.md),
[cross-link.md](lang/cross-link.md),
[extension.md](lang/extension.md#child-nodes) and
[union.md](lang/data-types/union.md) have them. Cases in `02-schema`'s
`2xx`; `lang/specs/82-families` passes with it.

- `auto` and `auto { ... }` on a family are a `type-mismatch`, as on a `node`
  ([declaration.md](lang/declaration.md#building-child-nodes)). A line in that
  error's case.
- a family in a union, baked's `json | data?` among them
  ([union.md](lang/data-types/union.md)), on what ctt: Node Unions built.

### To plan w/ Fable

- refused today by `SchemaBlockParser`'s `refuse_family`, and by `DefReader`'s
  for a `$def` holding a `oneOf`. It frees `020-schema-read` whole and
  `031-attribute-load`'s `Panel`, that case's last line.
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
