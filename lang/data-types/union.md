# Union

A union holds what any of its types holds, as TypeScript's union does.
Below, `NAME` is a node type's or a [family](../schema.md#family)'s
[name](../sheet.md#names).

## Syntax

```text
<union> =
──┬─┬─ <primitive> ──┬─┬──▶
  ▲ ├─ json ─────────┤ ▼
  │ ├─ <enum> ───────┤ │
  │ ├─ <mark> ───────┤ │
  │ ├─ NAME ─────────┤ │
  │ ╰─ node ─────────╯ │
  ╰─────── | ──────────╯
```

| Nonterminal    | Defined in                          |
| -------------- | ----------------------------------- |
| `<primitive>`  | [Attribute](../attribute.md#values) |
| `<enum>`       | [`enum()`](enum.md)                 |
| `<mark>`       | [Extension](../extension.md#marks)  |

```css
@source schema {
  badge {
    size: number | enum(unset);  /* a union */
  }
}
```

<details>
<summary>JSON Schema</summary>

```json
"size": { "anyOf": [{ "type": "number" }, { "enum": ["unset"] }] }
```

</details>

## Errors

- [invalid-type](../errors.md#invalid-type): a literal, a ref or a relation
  among its types, a type twice, a second `enum()`, or an enum's name that is
  also one of its node types, as in `enum(label) | label`, a family's member's
  too.
- [invalid-type](../errors.md#invalid-type): `any` beside a value type, an enum
  or a mark, and `node` beside a node type or a family, each a type twice. A
  literal mark, as `mark("a")`, or a mark taking a type the union holds beside
  it, as `mark(string) | string`.
- [invalid-type](../errors.md#invalid-type): a family beside its member, or
  beside a family sharing a member, a type twice.
- [invalid-type](../errors.md#invalid-type), in a schema file: `array` or
  `object` in a `type` list that isn't all six, `anyOf` inside `anyOf`, or a
  `$ref` to `$Ref` or `$Rel` in `anyOf`. So is one to `$Any` beside anything
  but node types and families, and a family's beside its member's.
- [type-mismatch](../errors.md#type-mismatch): `empty`, as a union has no empty
  value. A block naming no type, `auto { ... }` and a node type the union
  doesn't hold fail too. So does a tree's object with no `"$type"`, or one
  naming a type the union doesn't hold.
- [mixed-type](../errors.md#mixed-type): a read where only some of its types
  fit.
- [fill-outside-map](../errors.md#fill-outside-map): a rule giving existing
  nodes to a union holding a node type. On its list, a target rule adding,
  taking out or reordering items fails too.
- [generated-id](../errors.md#generated-id): a key on a node type declaring no
  ID.
- [missing-node-type](../errors.md#missing-node-type): on the target, a union of
  node types alone, required or asked for with `auto`, that no rule gives a
  node.
- [required-missing](../errors.md#required-missing): the same on a union a value
  fills too, and on the source either one.
- [source-only-attribute](../errors.md#source-only-attribute): a mark among its
  types on the target.

## Description

`|` joins types into a union. What its types hold gives a union its kind. It's
a [value union](#value-union), an [extension union](#extension-union) or a
[mixed union](#mixed-union).

A union never holds a ref or a relation. It holds [`any`](any.md) beside node
types alone ([Mixed union](#mixed-union)).

A union starts missing, as a block declares no default for it. A schema file's
`default` gives one, a value's. `auto` gives its default, else asks for one.
`none` removes it. `empty` is an error, as a union has no empty value
([Declaration](../declaration.md#auto-none-and-empty)).

`auto` never picks one of a union's types. So it builds no node, even where the
union holds one node type, and gives no `true` to a mark.

`auto { ... }` is a [type mismatch](../errors.md#type-mismatch) on a union
holding a node type. Write the type, as in `label { ... }`, or
`auto label { ... }` to build it with its defaults.

`?`, `*`, `+` and `#` follow the whole union. So `number | enum(unset)?` is
optional, and `number | enum(unset)*` is a list whose items are either. A list or a hash
of a union holding a node type holds values and nodes side by side
([Collection](../collection.md#a-union)).

A type twice, as in `string | string`, is an
[invalid type](../errors.md#invalid-type), as an enum's name twice is. So is a
second `enum()`, whose names belong in the first.

### Value union

A value union holds values alone: primitives, enums and `json`, as in
`size: number | enum(unset);`. It's configured, as a primitive is
([Phases](../declaration.md#phases)).

A value fits a union when it fits one of its types. So
`enum(low, high) | number` takes `low` and `3`.

An enum's name is its text in a tree. So beside `string`, as in
`string | enum(low, high)`, the name `low` and the text `"low"` are one value.
The enum only lets the name go unquoted. Each matches the other, in a matcher,
in [`remove()`](../functions/remove.md) and in a tree.

A read of a union may give any of its types. Where its attribute takes only
some, the run judges each node. `!allow-mixed-type` on the rule says every node
holds one that fits ([Allowed codes](../rule.md#allowed-codes)):

```css
badge !allow-mixed-type { width: attr(size); }   /* each badge's size is a number */
```

> [!TIP]
>
> `!allow-mixed-type` silences the warning alone. The run still checks each
> node, so one holding a type that doesn't fit is a
> [type mismatch](../errors.md#type-mismatch) as the rule runs.

A union joins types, never a [literal](literal.md). A literal is a default, and
a union takes none. A fixed value is an enum's name instead:

```css
@source schema {
  badge {
    size: number | enum(unset);   /* a number, or the name unset */
    width: number | "unset";      /* invalid-type: a literal is a default */
  }
}

@source {
  badge { size: unset; }   /* "unset" */
  badge { size: 3; }
}
```

> [!TIP]
>
> A name spelled as a keyword, as `auto`, takes backticks, in the list and in a
> rule ([`enum()`](enum.md)): ``size: number | enum(`auto`);`` is given
> ``size: `auto`;``.

> [!NOTE]
>
> [`json`](json.md) takes `json()` alone. So on `settings: json | string;`,
> `json("compact")` is JSON and `"compact"` a string. A tree's literal there,
> `null` included, takes the type it fits beside `json`, else it's JSON
> ([Tree](../tree.md)): `null` fits none, so it's `json(null)`.

### Extension union

An extension union holds [extensions](../extension.md) alone: node types, and
marks on the source:

```css
@source schema {
  page {
    content: data-table | data-panel;   /* one of two node types */
    tag: mark(string) | label;          /* a mark, or a label */
  }
}
```

#### `node`

[`node`](../extension.md#child-nodes) stands for every node type of the schema.
A union holding it holds what a union of every node type would. It's an
extension union or a mixed one by the same rule.

Beside a node type or a family, `node` holds it already, a type twice. An enum's
name beside it is judged against every node type, once every sheet is read:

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
```

#### Giving a node

A rule gives a node with its type, as a `node` attribute takes one
([Extension](../extension.md#child-nodes)). That holds where the union has one
node type too. A key before the type gives the node its ID. On a node type
declaring no ID, a key is a [`generated-id`](../errors.md#generated-id):

```css
@source {
  page { title: "Orders"; }                     /* a text */
  page { title: label; }                        /* an empty label */
  page { title: label { text: "x"; } }          /* a label, given its text */
  page { title: "main" label { text: "x"; } }   /* the same, its ID main */
  page { title: auto label; }                   /* a label, with its defaults */
}
```

A text alone is a value, never a node's key. A block that names no type is a
[type mismatch](../errors.md#type-mismatch), and so is `auto { ... }`. So is a
node type the union doesn't hold.

#### Building

An extension union is built, as a child node is
([Phases](../declaration.md#phases)). A node of the type already held renews it,
as [a single child node](../declaration.md#a-single-child-node) is renewed.

A node of another type takes its place. It keeps the ID, unless a key gives one,
as a renewal does. A type declaring no ID takes a generated one, the same as
before, from the same place. A ref to the node dropped is unset, as to any
dropped node:

```css
page { heading: label { text: "x"; } }   /* heading: label | badge; builds a label */
page { heading: label { text: "y"; } }   /* renews it */
page { heading: badge; }                 /* a badge in its place, its ID kept */
```

#### Marks

A mark joins a union as [Extension](../extension.md#marks) has it.

One holding a mark is built whole, a call too, as a mark alone is. So a
configure of its tier already selects it, as `.tag` or `[tag="sale"]`. A list
of one, as `mark(string) | button*`, is built whole too:

```css
page { tag: "sale"; }                    /* tag: mark(string) | label; a build */
page[tag="sale"] { title: "On sale"; }   /* a configure of the same tier selects it */
```

#### Families

A union may hold a [family](../schema.md#family) too. It holds each member, a
member family's included, as if each were written in its place. So a member is
given the same way, by its type:

```css
@source schema {
  page {
    title: string | data?;      /* a text, or a member of the data family */
    body: json | data?;         /* JSON, or a member */
    value: any | data?;         /* any value, or a member */
  }
  data family { remote; merged; }
  remote { url: string?; }
  merged;
}

@source {
  page { title: remote { url: "/orders"; } }   /* a member, by its type */
}
```

Its members count once every sheet is read, as `node`'s do. So a type twice is
judged on them then.

A family beside its member, beside `node`, or beside a family sharing a member
holds a type twice, an [invalid type](../errors.md#invalid-type). An enum's name
that a member has is one too, as in `enum(label) | label`:

```css
@source schema {
  page {
    wrong: remote | data?;              /* invalid-type: remote twice */
    worse: data | node?;                /* invalid-type: node holds data */
    level: enum(low, merged) | data?;   /* invalid-type: merged is a member */
  }
}
```

### Mixed union

A mixed union holds both values and extensions:

```css
@source schema {
  page {
    title: string | label;   /* a text, or a label */
    data: json | button;     /* JSON, or a button */
  }
}
```

Beside a node type, `json()` gives JSON and a node is given with its type. So
each goes to its own:

```css
page { data: json({ "rows": 10 }); }   /* JSON */
page { data: button { label: "x"; } }  /* a button */
```

[`any`](any.md) joins a union beside node types alone, `node` and families among
them. It takes every value already. So beside a value type, an enum or a mark
it's a type twice, an [invalid type](../errors.md#invalid-type).

`any | node` holds any value, or a node of any type. It's read and written as
`json | node` is:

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
```

A declaration on a mixed union is split in two, as `{ ... }` is
([Building child nodes](../declaration.md#building-child-nodes)). Every
declaration competes in the build, and the cascade picks one winner:

- a node builds the node, or renews it, as in an extension union
- a value marks the slot as holding one

A winning value is given in the configure. So `attr(caption)` reads what a
`string`'s would. A value that lost the build never configures. `none` is a
build, and removes a node or a value:

```css
page { title: label { text: "x"; } }   /* a build: a label */
page { title: attr(caption); }         /* wins: the label dropped */
page { title: "Orders" !default; }     /* skipped: a value won */
```

Within a tier the later declaration wins, a value over a node too. The node is
dropped in the build, and the value given in the configure.

Between the two, the attribute is missing. So a custom attribute reading it
[warns](../errors.md#reads-later), as on anything its tier builds or configures.

A read of a mixed union gives a value or a node. So wherever it goes, only one
of the two fits. It's a [mixed-type](../errors.md#mixed-type) warning, and the
run judges each node:

```css
page { caption: attr(title); }               /* a string: a node fails */
page { caption: attr(text of attr(title)); } /* of takes a node: a value fails */
page { subtitle: attr(title); }              /* string | label: a node fails */
```

A value given to `of` fails as a [`call-failed`](../errors.md#call-failed), not
a type mismatch, as `of` takes a node alone.

`mark | string` holds both. A value the mark takes is given in the build, and a
text by the split. A call goes by the type `cttt check` shows it gives.

One that may give either runs in both phases. In the build, a `true` it gives
marks, and anything else takes the slot. In the configure it runs again, and
what it gives then wins. So the mark holds until then:

```css
page { flag: attr(copied); }   /* in the build, and again in the configure */
```

In a list, each item is judged on its own
([Collection](../collection.md#a-union)).

[`!default`](../declaration.md#default) is judged in the build. A node or a
value held makes it skip. So does a value that won earlier in that build.

In a tree, an object whose `"$type"` names one of the union's node types is
that node. It's read as any node is ([Tree](../tree.md)), so its errors are the
node's. It's never read as JSON. Any other object is JSON. A call reading the
attribute gives JSON or a node.

### In a schema file

A `type` list is a union, as in `["string", "number"]`. `anyOf` is a union of
these shapes:

- `{ "type": ... }`, a primitive, or a list's primitives, as each were a shape
- `{ "enum": [...] }`, an enum
- a [`json`](json.md#in-a-schema-file) shape
- `{ "$ref": "#/$defs/Label" }`, a node type
- `{ "$ref": "#/$defs/$Mark", "type": "string" }`, a
  [mark](../extension.md#marks), on the source

A `null` in a `type` list makes the union optional, and so does
`{ "type": "null" }` in `anyOf`. In `items` and `additionalProperties`, the
same shapes make a list and a hash.

As `anyOf`'s last member, an array of the members before it makes a
[plus list](../collection.md#plus-list) of them. Any other array in `anyOf` is
an [invalid type](../errors.md#invalid-type). A `default` is read and checked as
any:

```json
"size": { "anyOf": [{ "type": "number" }, { "enum": ["unset"] }] },
"label": { "type": ["string", "number", "null"] },
"sizes": {
  "type": "array",
  "items": { "anyOf": [{ "type": "number" }, { "enum": ["unset"] }] }
},
"title": { "anyOf": [{ "type": "string" }, { "$ref": "#/$defs/Label" }] },
"tag": {
  "anyOf": [
    { "$ref": "#/$defs/$Mark", "type": "string" },
    { "$ref": "#/$defs/Label" }
  ]
},
"titles": {
  "anyOf": [
    { "type": "string" },
    { "$ref": "#/$defs/Label" },
    {
      "type": "array",
      "items": { "anyOf": [{ "type": "string" }, { "$ref": "#/$defs/Label" }] }
    }
  ]
}
```

A `$ref` to `$Ref` or `$Rel` among them is an
[invalid type](../errors.md#invalid-type). So is one to `$Any` beside anything
but a node type's `$ref`, a family's or `$Node`'s. One to `$Node` holds `node`.
One to a family holds the family, and beside its member's it's a type twice.

A plus list's array is no `anyOf` inside `anyOf`, and its one `$ref` to `$Ref`
or `$Rel`, as in `ref(class)+`, is no union: neither is an error.

A `default` on a union is a value's, or on a plus list an array of them too. An
object there is a [type mismatch](../errors.md#type-mismatch), unless the union
holds `json`.

A family among a union's types is a `$ref` to it:

```json
"title": { "anyOf": [{ "type": "string" }, { "$ref": "#/$defs/Data" }] }
```

### In a tree

A tree's object in a union is a node. It carries its type in `"$type"`,
PascalCased, as a `node` attribute's does
([Extension](../extension.md#child-nodes)).

It does where the union holds one node type too, as a rule names the type there.
The [export](../export.md#type-key) writes it the same way:

```json
"title": { "$type": "Label", "text": "Orders" }
```

On a family, `"$type"` names a member, never the family:
`{ "$type": "Remote", "url": "/orders" }`.

An object with no `"$type"`, or one naming a type the union doesn't hold, is a
[type mismatch](../errors.md#type-mismatch) as the trees load. Beside `json`,
it's JSON ([Mixed union](#mixed-union)).

### Matchers

A matcher is judged against each of the union's types. It's a
[type mismatch](../errors.md#type-mismatch) only when none can match. A node
whose value is of another type fails it, as a missing one does. So does a
node ([`:attr()`](../selectors/attr.md#matchers)):

```css
badge[size>3]       /* a number */
badge[size=unset]   /* the name */
```

`[title]` passes on a node, and on a truthy value. `.title` is `[title]` on a
union holding an extension. Selectors after it test the node, and a value fails
them ([`:attr()`](../selectors/attr.md#selectors-on-the-node-it-holds)).

## Examples

```css
@source tree {
  "badges": [
    {
      "id": "New",
      "size": "unset",
      "title": { "$type": "Label", "text": "New" }
    }
  ]
}
```

---

**Related:**

- [Attribute](../attribute.md#values)
- [Literal](literal.md)
- [`enum()`](enum.md)
- [Family](../schema.md#family)
