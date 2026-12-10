# Plan

This week's items, in order, up to two milestones: the language's
implementation, then the target's specifics. The rest is in
[ROADMAP.md](ROADMAP.md). The first is next, the rest planned when they start.

**Pick up here:** ctt: Any Child Nodes, planned whole on 2026-12-10, its tasks
checked against the code. Its Bug Fixes are built, and its Spec Gaps are
settled. Design Hardening is on: the Union gate probe ran, its findings in four
tasks, the JCs first for the user. Then, with the user's go, as ctt: Node Unions
went: each gap written into the page it names, a task at a time, and a stop for
review; the corpus, every case the sections name written pending, and a stop;
then a section at a time, code and refactor per case, and a stop for code
review. No grammar probe at this parking: the target's child lists changed
only what a target rule may do there, and Closing runs one.

## ctt: Any Child Nodes

`node` and `any` on both trees, and `ref(node)` and `rel(node, role)` on the
source, as [extension.md](lang/extension.md#child-nodes) and
[cross-link.md](lang/cross-link.md#references) have them. On the target: a
schema's `node` attributes, a tree's `"$type"`, as [tree.md](lang/tree.md)'s and
[target.md](lang/target.md)'s samples write it, and a target rule giving a node
its type, a required, an optional or a listed one
([transformation.md](lang/transformation.md#child-nodes)), with
[`missing-node-type`](lang/errors.md#missing-node-type).

- `auto` on a `node` asks for a type and builds none, and `auto { ... }` is a
  `type-mismatch`, as [declaration.md](lang/declaration.md#building-child-nodes)
  says: no type to build. A line in that error's case.
- `node` in a union, `json | node` among them, on what ctt: Node Unions built.
- `any` is any value type, settled with the user on 2026-12-08: a literal or
  JSON, never a node, a mark, a ref or a relation. `mark(any)` takes it, and
  `ref(any)` is an `invalid-type`. In a union it stands beside node types alone,
  `any | node`, settled 2026-12-10. [extension.md](lang/extension.md)'s `any`,
  [union.md](lang/data-types/union.md) and [cttl.ebnf.md](lang/cttl.ebnf.md)
  change with it.

A `node` is a union of every node type its schema has, and rides on what ctt:
Node Unions built for one: a rule naming the type, a tree's `"$type"`, the
export writing it, a list's items, `missing-node-type`. So an attribute says
"every node type" where a union lists some, and whatever asks a union for its
node types asks a `node` the same. The set closes once every sheet is read, as a
later sheet adds node types. ctt: Families puts a named set between the two.

`any` is a data type, as a union of values is: it holds what `string | number |
boolean | json` holds, and nothing built for nodes knows it. A `ref(node)` and a
`rel(node, role)` are a ref and a relation whose far end is every node type.
Calls know that already (`Given::NODE`), so only the schema and the role's
set-up are new.

A case's are `holder: node?`, `holders: node*`, `keyed: node#`, `anything:
any?`, `owner: ref(node)?` and `related: rel(node, relative)*`, as the
`99-not-supported` cases name them, with `inner` for `child` on the target,
declared in the case's own schema block. A write is twinned on the target, a
read in a map rule's and a target rule's selector. A ref and a relation are the
source's alone, so theirs has no target twin. An existing case only gains lines.
The `99-not-supported` lines leaving are named under Read as built, for the
user's go at the corpus stop.

### Design Hardening

The bugs above came of design: a rule written in two readers, a walk written
five times, a value that doesn't know its kind. After Bug Fixes, such issues
are looked for before they show as bugs.

- [x] **Union gate probe, w/ Opus:** a gate probe on unions alone
  ([specific.md](.agents/specific.md#parking)), to spot the bugs still left.
- [ ] **Union probe: bugs:** each run again and confirmed; a line in the case
  named, then the fix:
  - a whole read of a union list or hash holding a node type gives nothing,
    silently: `a: attr(others);` and `join(attr(others), ",")` on `string |
    label*` leave `a` and the join missing, on both trees, where union.md
    says the values come and a node fails as the rule runs
    (06-collection/027-union-items)
  - `content: none` on one item of a mixed list or hash drops the whole
    attribute: `::eithers(:first-child)` and `::named > #k` on `string |
    label*` and `string | label#`, where `string | number*` drops the one item
    (06-collection/027-union-items)
  - `select(::one > label)` on `string | label?` is typed a value at check:
    `first(select(::one > label))` into `ref(label)?` is a `type-mismatch`,
    where `remove(select(...))` and a rule selector take it
    (05-cross-link/001-ref)
  - `one: "a", label;` on `string | label?` is an `unquoted-text`, where
    `label, "a"` is a `too-many-values` (04-extension/913-block-ids)
  - a text alone on an extension union builds a node of its first type, keyed
    by the text, on both trees: `ext(#a) { content: "text"; }` on `inner |
    other*` gives an Inner `text`, where union.md says a text is never a
    node's key: a `type-mismatch` (04-extension/913-block-ids,
    11-target/921-target-check-errors)
  - a target value written to a union list or hash holding a node type is
    added, loaded or not: `fresh: "z";` on `string | inner*` gives `["z"]`
    where collection.md says `nothing-built`, and a loaded one gains it where
    the settlement says a target rule never adds items
    (15-transformation/931-nothing-built,
    11-target/926-loaded-child-list-run-errors)
  - `content: none` on an attachment doesn't cancel a written `auto` on a
    union list: `::each { content: auto; } ::each(#a) { content: none; }` on
    `string | inner*` is a `required-missing`, on `inner | other*` a
    `missing-node-type`, where a `number*` list's is cancelled; the second's
    message names the root `cttl ''`, the first's `cttl`
    (15-transformation/932-union-unbuilt)
  - a `::x(...)` filter on a value attachment builds the node but drops its
    block: `::l2([id="a"]) { content: inner { text: "p"; } }` on `inner*`,
    attached a's tags, gives `[{}]`, as the configure doesn't match what the
    build did; on a node attachment it holds (11-target/203-attachment-blocks)
  - `content: content();` on a union list holding a node type, attached
    nodes, passes `cttt check` and fails as the rule runs; on `inner*` it
    fails at check (11-target/921-target-check-errors)
  - `move(1, first)` on `number*` never finds the 1: a `missing-item`, on both
    trees and on `number | enum(unset)*`, where `remove(1)` finds it
    (10-function/180-move)
  - a tree's `"$type": "orderLine"` says `'held' takes an order-line or an
    other, not an order-line`, naming the type it refuses as one it takes
    (01-tree/903-tree-type-mismatch)
- [ ] **Union probe: pages:** where a page and the corpus or the tool differ,
  the page fixed:
  - [target.md](lang/target.md#values): a value of another type, no rule
    filling it, is left out, as its own list and hash paragraph and
    [collection.md](lang/collection.md#a-union) say, not `required-missing`
  - [target.md](lang/target.md#auto): a written `auto` on a mixed union asks
    for a node type or a value, as
    [transformation.md](lang/transformation.md#a-union) and
    15-transformation/302-union-node have it
  - [target.md](lang/target.md#auto): a hash holding child nodes takes the
    list's rule, as the tool does already: `move()` fails at check, `none` on
    a loaded one as the rule runs; and `insert()` is named beside `append()`,
    in errors.md's `fill-outside-map` too
  - [union.md](lang/data-types/union.md#extension-union): the renewal sample's
    `title: badge;` stands on `string | label`, which holds no badge, as
    04-extension/913-block-ids pins; it gets its own union of node types
  - [union.md](lang/data-types/union.md#errors)'s Errors list names what the
    corpus pins: `type-mismatch` for a block naming no type, `auto { ... }`, a
    type it doesn't hold and a tree's object; `invalid-type` for a literal
    mark and two members taking one type; `generated-id`,
    `source-only-attribute`, `missing-node-type`, `required-missing` and
    `fill-outside-map`
  - [union.md](lang/data-types/union.md#mixed-union) and
    [errors.md](lang/errors.md#mixed-type): a mixed read given to `of` is a
    `call-failed`, as 10-function/914-attr-of-run-errors pins, not a type
    mismatch
  - [errors.md](lang/errors.md#type-mismatch)'s `badge[size="unset"]` message
    ends `; write unset`, as the tool says
- [ ] **Union probe: cases:** behaviour right, no case pinning it:
  - a union hash's value entry taken out by key and moved:
    `names: remove(#k);` and `moved: move(#c, first);` on `string | label#`
    (10-function/204-remove-nodes)
  - `none` and `empty` on a mapped `string | inner*`, its attachments kept
    (11-target/106-cleared-child-lists)
  - an enum's name in a list function on a union list: `sizes: remove(unset);`
    on `number | enum(unset)*` (06-collection/027-union-items)
  - a block naming no type as a union list's item, a `type-mismatch`:
    `titles: { ... };` on `string | label*` (04-extension/913-block-ids)
- [ ] **Union probe: JCs:** the user's to settle:
  - `string | enum(low)`: the tool takes `"low"` and `low` as one, in a
    matcher, `remove()` and a tree; the pages say a value fits a union when it
    fits one type, not when it fits two: an `invalid-type`, as for a mark's
    two members, or one member first
  - a node built from a value attachment in a hash: `string | inner#` keys it
    by the value, `inner#` gives a generated key; target.md's table says the
    value goes unplaced
  - what a `::x(...)` filter reads on a value attachment: today `:parent` and
    `[id="a"]` read the value's owner, `#a` matches none of a's values, and
    `#t1` matches the value `"t1"`

### Revise the Plan w/ Fable

Once Bug Fixes and Design Hardening are built, the sections below are read
again against the code they left, before Spec Gaps are written into the pages.

- [ ] **The tasks, on the code as refactored:** known so far:
  - Every node type, not a list of them: its readers, a tree's being one walk
    by then
  - A schema file's `$Node`, and The type under `any`: they name `FileUnion`
    and `Attribute#holds_json?`, changed or gone by then
  - A tree's node: it names `TreeReader` and `TreeTypeCheck`, on the one walk
    by then

### Spec Gaps (14)

A gap marked settled was decided with the user on its date. One marked following
from follows from a page's rule or from what an earlier item settled, and asks
nothing. One marked open carries a proposal and waits for the user. The tasks in
the sections below follow them. Each task is one settlement, written into the
page it names exactly as said, nothing around it reworded. A message is a
proposal, final when it's built.

- [ ] **`auto` on a `node`:** settled 2026-12-10: the pages stand, the item's
  bullet having misquoted them.
  [declaration.md](lang/declaration.md#auto-none-and-empty)'s table and
  [transformation.md](lang/transformation.md#an-optional-node) say it already,
  so no page changes. `auto` asks for a node and builds none, and only `auto {
  ... }` is the `type-mismatch`. A `none` after it cancels the ask.
  - following from a union of node types alone: one still asked at the end is
    `required-missing` on the source and `missing-node-type` on the target
- [ ] **A `node` list's item no rule names:** settled 2026-12-10: left out, as a
  union's list leaves it. `missing-node-type` is a single required `node`'s, or
  what an `auto` asked for. A map rule attaches three methods, and a target rule
  types one of them:

  ```css
  @target schema {
    toolbar { actions: node*; }   /* or: button | link* */
    button { label: string?; }
    link { text: string?; }
  }

  @map { toolbar { actions: select(method); } }   /* Create, Cancel, Delete */

  @target {
    toolbar::actions(:method.initializer) { content: button; } /* Create */
    button { label: attr(id); }
  }
  ```

  Cancel and Delete give no item and nothing fails, on `node*` as on `button |
  link*` today ([collection.md](lang/collection.md#a-union)):

  ```json
  { "toolbar": { "actions": [{ "$type": "Button", "label": "Create" }] } }
  ```

  `content: auto;`, or `auto` on the attribute, asks for each, and one no rule
  names is then a `missing-node-type`, as `15-transformation/932-union-unbuilt`
  has `inner | other*`.
  [transformation.md](lang/transformation.md#a-list-of-node)'s section, its
  table's row and its closing alert, and
  [errors.md](lang/errors.md#missing-node-type)'s opening, say "an item of a
  list of `node`" needs its type, 2026-11-22's words. They say "one an `auto`
  asks for" in its place.
- [ ] **What `any` holds:** settled 2026-12-08: any value type, never a node.
  The pages are behind it, still saying "`any` takes any value: a literal, JSON,
  or a node of any type", so they're rewritten:
  [extension.md](lang/extension.md#child-nodes)'s paragraph on `any`, its sample
  and its closing alert, [cttl.ebnf.md](lang/cttl.ebnf.md)'s comment on
  `extension`, and [export.md](lang/export.md#type-key)'s first sentence, which
  loses `any`. Nothing is asked: the bullets below follow from it and from a
  union's rules. `any` holds what `string | number | boolean | json` holds:
  `anything: 10;`, `"x"`, `true` and `json({ ... })`, each held as its own type,
  as a union holds JSON apart from a text:

  ```css
  @source schema {
    inline { value: any?; note: string?; }
    badge { text: string?; }
  }

  @source tree {
    "inlines": [
      { "id": "A", "value": "x" },                               /* a text */
      { "id": "B", "value": { "$type": "Badge", "text": "x" } }  /* JSON */
    ]
  }

  @source {
    inline#c { value: 10; }                      /* a number */
    inline#d { value: json({ "rows": 10 }); }    /* JSON */
    inline#e { value: badge { text: "x"; } }     /* type-mismatch: a node */
    inline#f { value: high; }                    /* unquoted-text */
    inline { note: attr(value); }                /* mixed-type */
    inline[value="x"] { note: "A alone"; }       /* a matcher, as on a union */
  }
  ```

  - a tree's text, number and boolean read as themselves, an object and an array
    as JSON. An object carrying `"$type"` is JSON too, its `"$type"` a key as
    any. So the alert on an object that "maps to" a node leaves the page
  - a node given, `anything: child { ... }`, is a `type-mismatch`: `'anything'
    takes any value, not a node`. A bare word is `unquoted-text`, `any` listing
    no names
  - a union's rules hold. `auto` gives a schema file's default, else asks.
    `empty` is a `type-mismatch`. A read is the `mixed-type` warning where only
    one type goes, and none into another `any`. A call's enum's name is given as
    text
  - `[anything]` is truthiness. A matcher is judged as on a union, a
    `type-mismatch` only where none of the four can match. `.anything` is
    `extension-selector`
  - a schema file's `$Any` takes a `default`, a value's or JSON
  - `ref(any)` and `rel(any, role)` are an `invalid-type`
  - on the target it's configured. A list of them takes what a list of values
    takes, the implied `auto` filling every value attached, as each fits
- [ ] **An enum on `any`:** settled 2026-12-10: none, an enum's names being
  listed on its attribute alone and `any` listing none. An enum's name is a text
  underneath. On `size: enum(low, high) | string`, a rule's bare `high` is
  matched by `[size="high"]` today, and exported as `"high"`. An `any` lists no
  names, so:

  ```css
  /* level: enum(low, high); anything: any?; */
  badge { anything: attr(level); }     /* a read of an enum */
  badge { anything: high; }            /* a bare name */
  badge[anything=high] { }             /* a bare name in a matcher */
  badge { anything: enum("HIGH"); }    /* enum(), with no list to look in */
  ```

  So an enum's name reaches an `any` by a read, whole and with no warning, and
  is held as the text it is, so `[anything="high"]` matches it. A bare name
  stays `unquoted-text`, in a value and in a matcher: `any` lists none, and
  beside a node a bare word is a node type's name. `enum()` there is the
  `call-failed` "no enum goes there". `any | enum(low)` is the `invalid-type` a
  type twice is.
- [ ] **A tree's `null` beside `json`:** settled 2026-12-10: `json` among the
  types decides. On `json`, on a union holding it and on `any`, a tree's `null`
  is `json(null)`, held and exported, as a list's item and a hash's entry too.
  On any other attribute it stays `none`, and an item's an error. A sentence in
  [tree.md](lang/tree.md) after the `json` paragraph, and a line in
  [union.md](lang/data-types/union.md)'s note on `json`. Found probing, where
  today a union reads otherwise:

  ```css
  @source schema {
    parent { plain: json?; data: json | string?; datas: json | string*; }
  }

  @source tree {
    "parents": [{ "id": "A", "plain": null, "data": null, "datas": [null] }]
  }
  ```

  ```text
  plain   json(null), exported as null
  data    none
  datas   error: 'datas' takes JSON or a string, not null [type-mismatch]
  ```

  A rule gives both today, `data: json(null); datas: json(null), "a";`, and the
  export writes `"data": null, "datas": [null, "a"]`. So the file reads back as
  written. It changes what ctt: Unions and Enums built, lines in
  `03-attribute/013-unions`.
- [ ] **`mark(any)`:** settled 2026-12-08 in a block, 2026-12-10 in a file.
  [extension.md](lang/extension.md#marks): a mark holds a primitive, an enum,
  JSON or `any`. `mark(any)` takes what `any` takes, and selects while it's
  truthy. As a union's member it's typed, so `mark(any) | string` is the
  `invalid-type` two members taking one type are:

  ```css
  @source schema { class { note: mark(any)?; } }

  @source {
    class#order { note: "sale"; }                  /* a text */
    class#audit { note: json({ "rows": 10 }); }    /* JSON */
    class.note { title: "Noted"; }                 /* both selected */
  }
  ```

  A schema file has no shape for it. A mark is a `$ref` to `$Mark` with a `type`
  beside it, an `any` attribute a `$ref` to `$Any`, and a property takes one
  `$ref`:

  ```text
  "route": { "$ref": "#/$defs/$Mark", "type": "string" }          mark(string)
  "data":  { "$ref": "#/$defs/$Mark", "type": [all six types] }   mark(json)
  "value": { "$ref": "#/$defs/$Any" }                             any
  "note":  ?                                                      mark(any)
  ```

  JSON Schema's own keywords can't tell `any` from `json`, both taking every
  JSON value: only the language types a text apart from JSON. So the shape needs
  a word of the language's, as `$type`, `$role` and `$opposite` are beside a
  `$Ref` and a `$Rel`. Settled 2026-12-10, here and not in ctt: Schema Exports,
  the user's word:

  ```json
  "note": { "$ref": "#/$defs/$Mark", "$type": "$Any" }
  ```

  `$type` beside a `$Mark` names the `$` type it holds, as beside a `$Ref` it
  names the node type pointed at. [extension.md](lang/extension.md#marks)'s JSON
  Schema details, a sentence and a line in its sample. Its sentence "A mark
  holds a primitive, an enum or JSON" gains `any`, and so does
  [cttl.ebnf.md](lang/cttl.ebnf.md)'s `mark` rule.
  - following from it: any other `$type` beside a `$Mark`, or a `type` beside
    that one, is an `invalid-type`, a line in `02-schema/935-schema-file-shapes`
- [ ] **`node` in a union:** following from the item's own words and from
  [union.md](lang/data-types/union.md)'s rules, `node` standing for every node
  type: nothing is asked. [union.md](lang/data-types/union.md)'s warning, its
  Errors and its Extension union, and [errors.md](lang/errors.md#invalid-type)'s
  bullets. `string | node`, `json | node` and, on the source, `mark(string) |
  node` hold what a union of every node type would, extension or mixed by the
  same rule:

  ```css
  @source schema {
    panel {
      body: string | node?;            /* a text, or a node of any type */
      data: json | node?;              /* JSON, or a node of any type */
      wrong: badge | node?;            /* invalid-type: a badge twice */
      level: enum(low, badge) | node?; /* invalid-type: badge is a type */
    }
    badge { text: string?; }
  }

  @source tree {
    "panels": [
      { "id": "A", "data": { "$type": "Badge", "text": "x" } },   /* a badge */
      { "id": "B", "data": { "$type": "Nope", "text": "x" } },    /* JSON */
      { "id": "C", "data": { "rows": 10 } }                       /* JSON */
    ]
  }

  @source {
    panel#d { body: "plain"; }
    panel#e { body: badge { text: "x"; } }
  }
  ```

  - `child | node` is an `invalid-type`, `node` taking a child already, as two
    members taking one type are. `node | node` is a type twice
  - an enum beside it, `enum(low, high) | node`: a name that is also a node type
    of the schema is the `invalid-type` `enum(label) | label` is. It's judged
    once every sheet is read, as a later sheet adds node types
  - in a tree, on `json | node`, an object whose `"$type"` names a node type is
    that node, its errors the node's. Any other object is JSON. That's the
    page's "In a tree" as it stands, "one of the union's node types" being any
  - a schema file's `anyOf` takes `{ "$ref": "#/$defs/$Node" }`
- [ ] **`any` beside a node:** settled 2026-12-10: a mixed union. Today `any` in
  a union is an `invalid-type`, [union.md](lang/data-types/union.md) saying it
  "already takes every value". It took a node too then. Now it holds values
  alone, so a node beside it adds something: `any | node` is what `any` was, any
  value or a node of any type.

  ```css
  @source schema {
    inline {
      value: any | node?;     /* any value, or a node of any type */
      shown: any | badge?;    /* any value, or a badge */
      wrong: any | string?;   /* invalid-type: any takes a string already */
      worse: mark | any?;     /* invalid-type: any takes a boolean already */
    }
    badge { text: string?; }
  }

  @source tree {
    "inlines": [
      { "id": "A", "value": { "$type": "Badge", "text": "x" } },  /* a badge */
      { "id": "B", "value": { "$type": "Nope" } },                /* JSON */
      { "id": "C", "value": "x" }                                 /* a text */
    ]
  }

  @source {
    inline#d { value: 10; }
    inline#e { value: json({ "rows": 10 }); }
    inline#f { value: badge { text: "x"; } }
  }
  ```

  So `any` joins a union beside node types alone, `node` among them, a mixed
  union read and written as `json | node` is. Beside a value type, an enum or a
  mark it's the `invalid-type` a type twice is, `any` taking theirs already. A
  schema file's `anyOf` takes `{ "$ref": "#/$defs/$Any" }` beside a node type's
  `$ref` or `$Node`'s. `ref(any)` stays an `invalid-type`.
  [union.md](lang/data-types/union.md)'s Errors, its sentence on `any` and its
  Mixed union say so, and [errors.md](lang/errors.md#invalid-type)'s two bullets
  naming `any`.
- [ ] **A node given with its type:** following from a union's, settled
  2026-12-08. [extension.md](lang/extension.md#child-nodes)'s paragraph on what
  a `node` takes, and bullets with a sample line each in
  [errors.md](lang/errors.md#type-mismatch). A rule names the type: `holder:
  child;`, `holder: child { ... }`, `holder: "main" child { ... }`.
  - `{ ... }`, `"main"` and `"main" { ... }` name no type, a `type-mismatch`:
    `'holder' takes a node, not a block; write its type, as child { ... }`. A
    text alone is no value there either
  - a name no node type has is an [`unknown-name`](lang/errors.md#unknown-name),
    with its did-you-mean. The root's `cttl` is no type to give, a
    `type-mismatch`: `'holder' takes a node, not the root`
  - a node of the type held renews it. One of another type takes its place, its
    ID kept, as on a union
  - a key goes to a type declaring an ID, else it's `generated-id`, a hash's key
    in a tree too
  - a tree's object carries `"$type"`. With none, or one naming no node type,
    it's a `type-mismatch` as the trees load: `'holder' takes a node, not an
    object with no "$type"`. Two trees giving one ID two types: the later one
    takes the place, as a union's does today
  - `empty` is a `type-mismatch`, as
    [declaration.md](lang/declaration.md#auto-none-and-empty)'s row has it
- [ ] **Reading a `node`:** following from a call that knows no type, as built.
  [selectors/attr.md](lang/selectors/attr.md#selectors-on-the-node-it-holds)'s
  last paragraph and [attr.md](lang/functions/attr.md)'s Errors gain "a `node`".
  What follows it, `[holder[text]]`, `.holder(#x)` and `attr(text of
  attr(holder))`, is checked against every node type, an `unknown-attribute`
  only where none has it, as `attr(x of first(select(> *)))` is today. On a node
  whose type lacks it, a selector fails and `attr()` gives none.
  - `attr(holder)` gives a node whose type only the run knows. Given to a typed
    ref it's judged running, a `wrong-node-type`. Given to a `ref(node)`, any
    fits
  - a node under a `node` holds its parent under the parent's type's name, as
    any node does ([tree.md](lang/tree.md#parent)). So every node type may test
    it, `child[parent#a]`
- [ ] **The root as a far end:** settled 2026-12-10: refused. A typed ref never
  takes the root, as today's build has it. A `ref(node)` is the first that
  could:

  ```css
  @source schema {
    parent { owner: ref(parent)?; any-owner: ref(node)?; }
  }

  @source {
    parent { owner: first(select(:root)); }     /* takes a parent, not a cttl */
    parent { any-owner: first(select(:root)); } /* takes a node, not the root */
  }
  ```

  A ref is stored as its node's ref ID, and the root's is empty. So the export
  would write `"anyOwner": ""`, and read back that's none. So the root is no
  node a `node` takes. It's `'any-owner' takes a node, not the root`, a
  `type-mismatch` where the schema shows it and a `wrong-node-type` where only
  the run does. A `rel(node, role)`'s role lands on every node type and never on
  the root. A sentence in [cross-link.md](lang/cross-link.md#references).
- [ ] **A role on every node type:** following from
  [cross-link.md](lang/cross-link.md#roles). A sentence there, and a sample line
  in [errors.md](lang/errors.md#role-conflict). `rel(node, role)` declares its
  role on every node type of the source schema, a later sheet's too. It's a
  mark, or a child node where a node type is named after it, on that type's own
  nodes too.
  - `role-conflict` is judged on each: a node type declaring the role's name
    with another type. One declaring it with the role's own type holds one
    attribute
  - a relation named as its role, `owner: rel(node, owner)?`, is always the
    conflict, its own node type being among them
  - `rel(node)` names no role and declares nothing
  - `opposite()` on it stays `not-supported`, ctt: Richer Cross-links'
- [ ] **A node type named `node` or `any`:** following from "a word is a keyword
  only where the grammar expects one" ([sheet.md](lang/sheet.md#names)). A line
  there. In a schema block `node` and `any` are the keywords. A node type so
  named, a file's `$defs` `Node` among them, takes backticks: `` held: `node`?;
  `` and `` ref(`node`) ``, which is refused as `ref(node)` today. A rule's
  value expects no keyword there, so `holder: node;` gives a node of the node
  type `node`, an `unknown-name` where the schema has none.
- [ ] **Read as built:** the pages say what this item builds as built.
  - [extension.md](lang/extension.md)'s warning loses `node` and `any`, and
    [cross-link.md](lang/cross-link.md)'s `rel(node, role)` and `ref(node)`.
    [schema.md](lang/schema.md)'s loses "`node` and `any`",
    [attribute.md](lang/attribute.md)'s its `$` types, and
    [declaration.md](lang/declaration.md)'s "`content` giving a `node` its type
    on the target". [union.md](lang/data-types/union.md)'s,
    [transformation.md](lang/transformation.md)'s and
    [target.md](lang/target.md)'s keep a family
  - `99-not-supported/040-extension-read` goes whole, and so does
    `030-attribute-read`, its one line being `string | node`, with the user's go
  - `99-not-supported/031-attribute-load` loses `$Any` and `anything: string |
    node`, keeping `panel: oneOf`, with the user's go
  - `99-not-supported/050-cross-link-read` and `051-cross-link-load` each keep
    one line, a `rel(node, role)` with an `opposite()`, and lose the rest, with
    the user's go

### The Types

- [ ] **Every node type, not a list of them:** stepping back first, before any
  case. Today an attribute lists the node types it holds
  (`Attribute#node_types`, `UnionType#node_types`), and each reader takes the
  list: `Schema#node_types(attribute)`, `held_type` and `parents`,
  `ChildNodeChecker`, `TreeTypeCheck#check_union`, `TreeReader`,
  `SelectorChecker`'s steps, `NodeIndex`, `UnionKind` and `UnionType#shown`. A
  `node` holds every node type of its schema, a set closed only once every sheet
  is read, where `DeclareRelations` runs today. The attribute says which it
  holds, the listed ones or every one, and each reader asks it. A message says
  "a node" where it would list them. ctt: Families adds a third answer, a
  family's members. Nothing built changes: the suite as it stands is its check.
- [ ] **`node` in a schema block:** `SchemaBlockParser::UNBUILT_TYPES` loses
  `node`, and `UnionMembers` takes it where `refuse_unbuilt` stops it.
  `DeclareAttribute` declares it single, as a list and as a hash, alone and in a
  union. `UnionMembers#refuse_enum_node` judges an enum's name beside `node`
  against every node type. Each is defined before any attribute is declared, a
  later sheet's too, so it's judged once.
  - a case in `04-extension/` after `116-file-node-unions`: `holder`, `holders`
    and `keyed`, with `either: string | node?` and `data: json | node?`, on both
    schemas, and `flagged: mark(string) | node?` on the source, the tree giving
    each a node of two types
  - lines in `03-attribute/910-block-type-errors`: `child | node`, `node |
    node`, and an enum's name that a node type has, one of them a later sheet's
  - lines in `02-schema/102-keyword-names`: a node type `` `node` `` beside a
    `node` attribute, held by `` `node`? `` and pointed at by `` ref(`node`) ``,
    and a rule's `held: node;` giving one; a node type `` `any` `` the same,
    held by `` `any`? ``
  - a line in `02-schema/933-id-not-string` for an ID typed `node`
  - the `99-not-supported` lines, as Read as built has them
- [ ] **A schema file's `$Node`:** `DefReader#unbuilt` stops reporting `$Node`
  as an `UnbuiltTypeError`, and `DefReader` reads a `$ref` to it, in `items` and
  `additionalProperties` too, and `FileUnion#any_of` one among its members,
  where `unbuilt?` stops it.
  - a case beside the block's: its attributes from a file, `either` and `data`
    each an `anyOf` holding `$Node`, a `{ "type": "null" }` making one optional,
    and a `$def` named `Node`, a node type
  - a line in `03-attribute/906-file-defaults`: an object as the default of
    `holder`, a `type-mismatch`, as on a union
  - a line in `02-schema/935-schema-file-shapes`: an `anyOf` holding `$Node`
    beside a node type's `$ref`, a type twice

### Trees

- [ ] **A tree's node:** `TreeReader` and `TreeTypeCheck` read an object on a
  `node` by its `"$type"`, as on a union.
  - in the block case and the file case: a node of each type, single, listed and
    keyed; on `data`, an object naming a node type read as the node, any other
    as JSON, and a `null` held as `json(null)`; twinned in `@target tree`, a
    loaded node
  - lines in `01-tree/903-tree-type-mismatch`: an object with no `"$type"`, one
    naming no node type, a text where the node goes, and on `data` a node whose
    own attribute doesn't fit
  - a line in `01-tree/401-merging`: two trees giving one ID two types
  - a line in `01-tree/103-generated-id` and in `201-parent`: a node under
    `holder`, its ID from its place, and its parent tested from two node types
  - a line in `01-tree/912-hash-key-generated-id`: `keyed` holding a type that
    declares no ID
  - a line in `05-cross-link/001-ref`: a typed ref reaching a node a `node`
    holds
- [ ] **The export:** `TreeExport` writes `"$type"` on a node a `node` holds.
  - a line in `13-export/001-export-tree`: a loaded node and one a rule built,
    and one in `keyed`, its key outside and its `"$type"` inside

### Writing

- [ ] **A node given:** `ChildNodeChecker` takes any node type's name on a
  `node`, and the run builds that type.
  - a case in `04-extension/` after the block case: a name alone, a name and a
    block, a key before them; renewed by the same type; replaced by another, its
    ID kept and a ref to it unset; `none`; `!default` skipped on a node held; in
    `holders` and `keyed`, entries of two types, a keyed one renewed, and a call
    before a type giving a node per key; on `either`, a text and a node by the
    split, and on `data`, `json({ ... })` and `child { ... }`; twinned on the
    target, where the node stands on its parent's source
  - lines in `04-extension/912-block-errors`: `{ ... }`, `"main"`, `"main" { ...
    }` and `auto { ... }` on `holder`, `{ ... }` in `holders`, a name no node
    type has, and `cttl { ... }`, the root's type; in `913-block-ids`, a key on
    a type declaring no ID
  - lines in `03-attribute/007-auto`: `auto` asking on `holder` and building
    none, and `none` after it; in `009-empty`, `empty` on it; in
    `901-required-missing`, a required one never given and an asked one never
    named, on the source
  - a line in `03-attribute/003-typeless-rule`: a rule naming no type, its
    attribute a `node` on one type and a child node on another
  - a line in `09-declaration/005-default` and in `006-default-keys`: `!default`
    on a `node`, and on a keyed entry of `holders`
- [ ] **A call's node:** `Functions::Given` says a node of any type for a read
  of a `node`, and each checker judges it.
  - lines in `10-function/110-attr` and `111-attr-of`: `attr(holder)` read into
    a `ref(node)`, and `attr(text of attr(holder))` on nodes of two types, none
    where the type lacks it
  - lines in `10-function/913-attr-errors`: `of` naming an attribute no node
    type has, and `attr(holder)` where a text goes
  - a line in `10-function/914-attr-of-run-errors` and in
    `11-target/922-target-run-errors`: `attr(holder)` given to a typed ref, on a
    node of another type

### Reading

- [ ] **Selectors:** `SelectorChecker` steps from a `node` into every node type,
  and checks what follows against each.
  - lines in `08-selector/121-attribute-truthiness` and
    `127-attr-pseudo-extension`: `[holder]` and `.holder`, on a node and on none
  - lines in `126-nested-selectors`: `[holder[text]]` and `.holder(#x)`, failing
    on a node whose type lacks `text`
  - lines in `160-child-combinator`, `161-list-items` and `501-attribute-step`:
    `parent > child`, `parent::holders > other` and `parent::holder > *`
  - a line in `200-positions`: a position over `holders`, its items of two types
  - lines in `150-source-walks-on-target`: each of them in a map rule's and a
    target rule's selector
  - a line in `911-unknown-selector-attribute`: an attribute no node type has,
    after `holder`
- [ ] **The trace:** the history shows a `node`'s build as any build, its ID
  then its type.
  - `inspect.yml` in the Writing case: a node built, one that took another
    type's place, and an `auto`'s ask beside the rule that named its type
  - a line in `98-output/005-child-node-notes`: the text people read for each

### Cross-links

- [ ] **`ref(node)`:** `SchemaBlockParser#far_type` takes `node`, and reads a
  backticked name as the node type it names. `DefReader#reference` reads a
  `$Ref` with no `$type`. A ref to every node type checks no type, in a tree or
  by a rule.
  - a case in `05-cross-link/` after `011-ref-dropped-below`: `owner` and
    `owners: ref(node)*`, from a block and from a file; the tree naming nodes of
    two types by ref ID, and one naming none, its warning; a rule giving
    `first(select(...))` of each type, and a `select()` naming none; `::owner ->
    child` and `::owner -> *`; `[owner[id^="A"]]` and `[owner=current()]`;
    `attr(id of attr(owner))`; a ref dropped with its node; each read in a map
    rule's and a target rule's selector
  - lines in `05-cross-link/903-ref-values` and `905-ref-nodes`: a text given,
    and the root, by `select(:root)` and by a `select()` only the run resolves,
    to `owner` and to `related`
  - a line in `05-cross-link/907-source-only-attribute`: one on a target
  - lines in `03-attribute/910-block-type-errors`: `ref(any)` and `rel(any,
    relative)`
  - a line in `13-export/003-generated-id-refs`: a `ref(node)` to a node whose
    ID is generated
- [ ] **`rel(node, role)`:** `DeclareRelations` declares the role on every node
  type, and `DefReader` reads a `$Rel` with no `$type`.
  - a case in `05-cross-link/` after `023-relation-by-rule`: `related`, a to-one
    beside it, and a `rel(node)` with no role, from a block and from a file; the
    tree and a rule each reaching nodes of two types, each `.relative`; another
    role named after a node type, built on each node it reaches; the role given
    by a rule with no relation; a node type declaring `relative: mark?` itself,
    holding the one attribute; a later sheet's node type taking the role;
    `..related`, `::related -> *` and `[related[id]]`; `*.relative` in a map
    rule's and a target rule's selector
  - lines in `05-cross-link/911-role-conflict`: a node type declaring `relative`
    as a text, and a relation named as its own role
  - a line in `98-output/021-relation-far-end`: the far end's note on a node of
    each type
  - `99-not-supported/050-cross-link-read` and `051-cross-link-load`, as Read as
    built has them

### The Target

- [ ] **A node type given:** `Program#build_required` leaves a `node` as it
  leaves a union, and the end's check reports `missing-node-type` on one.
  - a case in `15-transformation/` after `302-union-node`: a required `holder`
    given `inner`, on its parent's source, `inner`'s own rules configuring it;
    one a map rule maps to another source; an optional one a rule gives, and one
    no rule does, left missing; `auto` in one tier and its type in a later one;
    a later tier giving another type, what the first gave gone; a loaded node
    keeping its `"$type"`
  - lines in `15-transformation/932-union-unbuilt`: a required `node` no rule
    gives, and one `auto` asks for that no rule names, each `missing-node-type`;
    `none` after the `auto`, nothing failing
  - a line in `15-transformation/931-nothing-built`: a type given under a loaded
    node
  - a line in `11-target/101-map-rule`: a map rule on a single `node`, a source
    and no node yet
- [ ] **A list's items:** a target rule's `content:` names each attachment's
  type, on a list and a hash of `node`.
  - a case in `11-target/` after `105-union-attachments`: nodes attached,
    `::holders(:child) { content: inner; }` and another type for the rest; a
    block and a key with the type; `keyed`, each item keyed by its source; a
    value attached, its node built and the value unplaced; on `eithers: string |
    node*`, a value attached filled by the implied `auto` beside a node given
    its type; one no rule names, left out; a written `auto` asking on each, a
    later rule naming its type
  - lines in `09-declaration/004-node-content`: `content: inner;` and `content:
    "k" inner { ... }`
  - lines in `15-transformation/932-union-unbuilt`: `::holders { content: auto;
    }` and `holders: auto;`, each attachment no rule names a `missing-node-type`

### `any`

- [ ] **The type:** `Attributes::DataType` gains `any`, holding what `string`,
  `number`, `boolean` and `json` hold. `UNBUILT_TYPES` loses it, and
  `SchemaBlockParser#parse_held` takes it in `mark()`. `DefReader#unbuilt` stops
  reporting `$Any`, a property's `$ref` to it gives the type, and a `$Mark`
  reads `"$type": "$Any"` beside it (`JsonShape.mark_def?`). A tree's `null` is
  held on an `any` and on a union holding `json`, single, as an item and as an
  entry: `TreeReader`, `Merge` and `TreeTypeCheck#item_taken?` ask a `json`
  attribute alone today, by `Attribute#holds_json?`.
  - a case in `03-attribute/` after `014-file-unions-enums`: `anything`,
    `anythings: any*` and `named: any#`, from a block and from a file with a
    `default`; the tree giving a text, a number, a boolean, an array, and an
    object carrying `"$type"`, kept as JSON; a `null` held, single, as an item
    and as a hash's entry; the export writing each as given; twinned on the
    target
  - lines in `03-attribute/013-unions`: `json | string` holding a tree's `null`,
    single and as an item, and `number | string` reading one as none; in
    `13-export/001-export-tree`, a rule's `json(null)` on each and on
    `anything`, written as `null`
  - lines in `04-extension/006-json-marks`: `mark(any)` given a text and JSON,
    by a tree and by a rule, selected while truthy; in `005-file-marks`, a
    `$Mark` whose `$type` is `$Any`; in `906-mark-type-syntax`, `mark(any) |
    string`
  - a line in `02-schema/935-schema-file-shapes`: another `$type` beside a
    `$Mark`, and a `type` beside `$Any`'s
  - a line in `02-schema/933-id-not-string` for an ID typed `any`, and in
    `01-tree/401-merging`: an `anything`'s JSON replaced whole by a later tree
  - the `99-not-supported` lines, as Read as built has them
- [ ] **A value given:** `ValueChecker` takes a literal, `json()` and a call of
  any value type.
  - in the case: a text, a number, `true` and `json({ ... })`; `none`; `auto`
    giving the file's default, and asking where there's none; a call's enum's
    name given as text, with no warning, and matched by `[anything="high"]`; a
    list's items of several types, and `remove()` of one
  - lines in `03-attribute/902-declaration-errors`: a node given, a bare word,
    and `empty`; in `901-required-missing`, a required one never given, on both
    trees
  - a line in `10-function/919-conversion-check-errors`: `enum("HIGH")` on
    `anything`, where no enum goes
  - lines in `11-target/102-values`: values of several types attached to
    `anythings`, each filled by the implied `auto`
- [ ] **Read and matched:** a read of one gives any of its types, and a matcher
  is judged against each.
  - lines in `10-function/110-attr`: one read into a text under
    `!allow-mixed-type`, into another `any` with no warning, and into a `json`
  - a line in `07-rule/204-allow-one-warning`: the `mixed-type` warning on a
    text
  - lines in `08-selector/120-attribute-selectors` and
    `121-attribute-truthiness`: `[anything="x"]`, `[anything>3]`, and
    `[anything]` on each type; in `128-json-matchers`, `[anything=json({ ...
    })]`
  - lines in `08-selector/912-selectors-on-values`: `.anything`,
    `[anything[id]]`, `[anything=current()]`, which never matches a node, and a
    bare name, `[anything=high]`
- [ ] **`any` beside a node:** `UnionMembers#refuse_alone` lets `any` stand
  beside node types and `node`, and refuses it beside a value type, an enum or a
  mark as a type twice (`UnionTwiceError`). `FileUnion#any_of` takes a `$ref` to
  `$Any` the same way. The union is mixed (`UnionKind`), its values what `any`
  holds.
  - in the case: `value: any | node?`, `shown: any | child?` and `values: any |
    node*`, from a block and from a file; the tree giving a text, an object
    naming a node type, read as the node, and any other, kept as JSON; a `null`
    held; a rule giving `10`, `json({ ... })` and `child { ... }`, a value and a
    node by the split; the export writing each; twinned on the target, a value
    attached filled by the implied `auto` and a node given its type
  - lines in `03-attribute/910-block-type-errors`: `any | string`, `any | json`,
    `any | enum(low)`, `mark | any` and `any | any`; in
    `02-schema/935-schema-file-shapes`, an `anyOf` holding `$Any` beside a
    `type`
  - a line in `03-attribute/902-declaration-errors`: a bare word no node type
    has on `value`, as on `either`
  - lines in `10-function/110-attr` and `08-selector/126-nested-selectors`:
    `attr(value)` giving a value or a node, and `[value[text]]`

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
