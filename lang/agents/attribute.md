# Attribute

Data types, in short; `cttt help language` has the rest, `cttt help attribute
<name>` one section, the names of one heading sharing it.

## `string` `number` `boolean` `literal`

- `string`, `number`, `boolean`: a value; a rule gives a literal, `auto`,
  `none`, `empty`.

## `json`

- `json`: free-form JSON, a value no selector walks into; a rule gives
  `json(...)`, an `attr()` or `var()` holding JSON, `none`, or `empty`, `{}`. A
  bare literal or a call giving another type is `type-mismatch`;
  `json(attr(name))` makes it JSON. `json()` where another type goes is
  `type-mismatch` too: `copy: json("x");` on a `string`.
- Bare braces are no JSON: a `{` after `:` opens a node's block, so
  `settings: { "rows": 10 };` is a `syntax-error`.
- A tree's `null` on `json` is held, as `json(null)` gives; `none` removes.
- `json*`, `json#` and `mark(json)` take one `json()` per item.
  `json([1, 2])` is one item, an array; two items are `json(1), json(2)`.

## `enum`

- `enum(low, high)`: an enum; a rule gives a name bare, `severity: high;`,
  found by its kebab case, so `get` finds `GET`; backticks match exactly, and
  write a keyword, ``size: enum(`auto`, fill);``. A bare name is kebab-case
  itself: `Report` outside backticks is `unexpected-character`. A name outside
  the list, a quoted `"high"` or `empty` is `type-mismatch`; a name two of the
  list's kebab-case to is `ambiguous-name`. A schema file's `enum` of strings is
  one.

## `union`

- `number | enum(unset)`: a union, taking a value of any of its types; `?`,
  `*` and `#` follow the whole union. A literal in it, `number | "unset"`, is
  `invalid-type`: a fixed value is an enum's name, `enum(unset)`.
- `title: string | label`, `tag: mark(string) | label`: a union holding node
  types, and marks on the source. A rule gives a node with its type,
  `title: label { text: "x"; }`, and a tree's object carries `"$type"`, else
  `type-mismatch`. A value union is configured, an extension union built, and a
  mixed one split in two.
  A key before the type is the node's ID, `"main" label`; on a type declaring
  no ID it's an error, `generated-id`. A text alone is a value. `{ ... }` and
  `auto { ... }` name no type, `type-mismatch`; `auto` builds no node and gives
  no mark, so alone, `caption: auto;`, it's an error even on an optional
  union, `required-missing`.
- On a mixed union, a later node drops a value and a later value a node. A
  value takes its place in the build, given in the configure, so a later
  `!default` node skips: `caption: "y"; caption: label !default;` holds `"y"`.
  On `mark | string`, a call that may give either runs in both phases, a `true`
  marking until the configure's result wins.
- `titles: string | label*`: values and nodes side by side, a write adding to
  the list: `titles: "a", label { text: "x"; }, "main" label;`. Each item takes
  its place in the build, a value computed there in the configure. A write of
  values alone adds too: `titles: "a";`, then `titles: "b";`, holds both.
- A read given where only some of its types or names fit, `width: attr(size);`
  on a `number`, warns `mixed-type`, and the run judges each node.
