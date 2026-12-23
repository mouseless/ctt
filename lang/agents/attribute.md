# Attribute

Data types in brief; more in `cttt help language`.

## `string` `number` `boolean` `literal`

- A rule gives a literal, `auto`, `none` or `empty`.

## `json`

- Free-form JSON: `json(...)`, an `attr()`/`var()` holding JSON, `none`,
  `empty` (`{}`). A bare literal, another type's call, or `json()` on another
  type, `copy: json("x");` on a `string`, is `type-mismatch`; `json(attr(x))`
  converts. Bare `{ ... }` is a `syntax-error`. A tree's `null` is
  `json(null)`; `none` removes.
- `json*`, `json+`, `json#`, `mark(json)`: one `json()` per item,
  `json([1, 2])` one, two `json(1), json(2)`. JSON has no order: `sort()` or
  `to-sorted()` on it is `call-failed`.

## `any`

- `string | number | boolean | json`: a literal, `json(...)`, a call giving
  one, an enum name (as text), `none`, `auto`. A bare word is `unquoted-text`;
  a node or `empty`, `type-mismatch`. A tree's object is JSON.
- Read where one type goes, it warns `mixed-type`; into `any` or `json`, not.
- `mark(any)`, `any | node` are built; beside a value type, an enum or a mark,
  `invalid-type`.

## `enum`

- `enum(low, high)`: a bare name, `severity: high;`, matched by kebab case;
  backticks match exactly and allow keywords, ``enum(`auto`)``. A non-kebab
  bare name is `unexpected-character`; an unlisted or quoted name or `empty`,
  `type-mismatch`; one matching two, `ambiguous-name`.
- A text never gives a name (`type-mismatch`); `enum(attr(x))` reads it as one.
  A name goes where a text goes, as text: `copy: attr(kind);`.

## `union`

- `number | enum(unset)`: any member's value; `?`, `*`, `+`, `#` apply to the
  whole.
  `invalid-type`: a literal member, `mark("a")`, `mark(string) | string`.
  A text is no name: on `number | enum(unset)`, `size: "unset";` is
  `type-mismatch`. Beside `string`, as in `string | enum(low, high)`, `low` and
  `"low"` are one value, a matcher's `[level="low"]` matching `low`.
- `title: string | label`: give `label { ... }` or `label`, its ID generated.
  A key before it, `"main" label`, is its ID: where `label` declares none, as
  `label { text: string?; }`, an error, `generated-id`. Text alone is a value;
  a tree's object without `"$type"`, an unheld type, `{ ... }`,
  `auto { ... }`: `type-mismatch`. `auto label { ... }` builds a label with
  its defaults. `caption: auto;` alone is `required-missing` even if optional,
  on the target too, as a value fills it; `missing-node-type` on a target
  union of node types alone.
- A node of another type replaces the held one. Existing nodes (from
  `select()`) are `fill-outside-map`.
- Mixed: the later declaration wins, a node dropping a value and vice versa,
  in one rule too: `caption: "y"; caption: label;` holds the label. A value
  set wins the build, so `caption: "y"; caption: label !default;` holds `"y"`.
- `titles: string | label*`: values and nodes; each write adds.
- A read where only some types fit warns `mixed-type`.

## `node`

- `node`, `node?`, `node*`, `node+`, `node#`: a child of any type, given
  `holder: child { ... }` or `holder: child;`. A text is `type-mismatch`; a
  bare word no node type has, `unknown-name`.
- `holder: auto;` leaves the type to a later rule or tier; never typed,
  `required-missing` (`missing-node-type` on the target).
- `node | child` is `invalid-type`. `ref(node)`, `rel(node, role)` (no
  `opposite()`) reach any node.

## `family`

- `panel family { data-panel; data-container; }`: `content: panel?;`,
  `panel*`, `string | panel`, `ref(panel)` hold any member. A rule gives one
  with its type, `content: data-panel { ... };`, a tree with `"$type"`; a type
  outside the family is `type-mismatch`, the family's own name `unknown-name`.
- `content: auto;` asks a later rule or tier for a member and builds none;
  `auto { ... }` is `type-mismatch`; `auto data-panel { ... }` builds a member
  with its defaults. Never given, `required-missing` (`missing-node-type` on the
  target).
- `rel(panel, role)` declares the role on every member; `opposite()` on it is
  `invalid-type`.

## `rel`

- `rel(type, role)`: a ref whose far end gets `role` (a mark, or a child node
  if a node type is so named) from the relation, no rule giving it: one that
  does marks others too. `opposite(back, role)` adds a to-one way back:
  `parts: rel(class, part) opposite(part-of, whole)*;`, the class getting
  `part-of`. Writing either end binds both and unbinds the old far end:
  `class { part-of: first(...); }` adds the class to that node's `parts`; a
  role a rule gave stays when the relation goes. A
  to-one given several nodes, `select()` unwrapped, is `too-many-nodes`. The
  relation is its holder's: `property:rel(display)` is `unknown-attribute`.
- A rule gives a ref, `display: first(select(> property));`; `rel()`,
  `opposite()`, `ref()`, `mark()` in a rule are `unknown-name`.
