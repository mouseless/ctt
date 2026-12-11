# Extension

> [!WARNING]
>
> Not built yet: an attribute typed with a family.

Marks and child nodes are [attributes](attribute.md) that extend the tree. So
they decide what a [selector](selector.md) can match.

`TYPE` is a node type's [name](sheet.md#names):

```text
<extension> =
──┬─ <mark> ─┬──▶
  ├─ TYPE ───┤
  ├─ node ───┤
  ╰─ any ────╯
```

| Nonterminal | Defined in      |
| ----------- | --------------- |
| `<mark>`    | [Marks](#marks) |

## Marks

A mark extends a node so rules can select it as `.mark`, the way CSS selects a
class:

```text
<mark> =
mark ──┬─────────────────────────┬──▶
       ├─ ( ── <primitive> ── ) ─┤
       ├─ ( ── <enum> ── ) ──────┤
       ├─ ( ── <literal> ── ) ───┤
       ╰─ ( ── <defaults> ── ) ──╯
```

| Nonterminal   | Defined in                       |
| ------------- | -------------------------------- |
| `<enum>`      | [`enum()`](data-types/enum.md)   |
| `<literal>`   | [Literal](data-types/literal.md) |
| `<defaults>`  | [Literal](data-types/literal.md) |
| `<primitive>` | [Attribute](attribute.md#values) |

> [!WARNING]
>
> Marks belong to the source tree alone, as a selector on a target node reads
> its source. A target schema that declares one is a build
> [error](errors.md#source-only-attribute).
>
> ```css
> @target schema {
>   page { visible: mark?; }   /* an error: the source's alone */
> }
> ```

```css
@source schema {
  class {
    entity: mark?;
    route: mark(string)?;
    keywords: mark(string)*;
    hidden: mark(false);
    note: mark(any)?;
  }
}
```

<details>
<summary>JSON Schema</summary>

```json
{
  "$defs": {
    "Class": {
      "properties": {
        "entity": { "$ref": "#/$defs/$Mark" },
        "route": { "$ref": "#/$defs/$Mark", "type": "string" },
        "keywords": { "type": "array", "items": { "$ref": "#/$defs/$Mark", "type": "string" } },
        "hidden": { "$ref": "#/$defs/$Mark", "default": false },
        "note": { "$ref": "#/$defs/$Mark", "$type": "$Any" }
      },
      "required": ["hidden"]
    }
  }
}
```

A `$Mark` alone is `mark(true)`. With a `default` and no `type`, it takes the
default's type, as a block's literal does. So `hidden` is `mark(false)`.

All six JSON types make it `mark(json)`, as on a
[`json` property](data-types/json.md). An `enum` of strings makes it an enum's
mark, its names spelled as the file has them.

`"$type": "$Any"` makes it `mark(any)`, as JSON Schema can't tell `any` from
`json`. Any other `$type`, or a `type` beside `"$Any"`, is an
[invalid type](errors.md#invalid-type).

`$Mark` is one of the language's own types. These are `$defs` it knows by name,
prefixed with `$`, and never node types themselves. A property refers to one by
`$ref`. Its type and default sit beside it as the plain JSON Schema keywords
`type` and `default`.

> [!NOTE]
>
> The `$` types belong to the language, so a file needn't define them in its
> `$defs`. A file that other JSON Schema tools also read defines them itself,
> for those tools. The language reads them by name either way.

</details>

`mark` alone is `mark(true)`: `true` marks it and `false` unmarks it. A literal
gives a mark its default and its type. `mark(string)`, `mark(number)`,
`mark(boolean)`, `mark(json)` and `mark(enum(low, high))` give a type with no
default. A rule gives an enum's mark a bare name, as `level: high;`.

A mark most nodes lack is optional (`mark?`), and missing until a rule gives it.
Several literals are a collection's default, as an
[attribute's](data-types/literal.md) are. So `mark("a", "b")` takes no `?`.

A mark holds a primitive, an enum, JSON or [`any`](data-types/any.md). So
anything else in the parentheses is a [syntax error](errors.md#syntax-error),
such as `mark(method)`.

A `mark(json)` takes [`json()`](functions/json.md), as a `json` attribute does.
It selects while its JSON is truthy. A `mark(any)` takes what an `any` takes,
and selects while it's truthy.

A mark joins a [union](data-types/union.md) on the source, as marks are the
source's alone. A union of marks takes the place of a union inside `mark()`.
Each mark member is typed, `mark` alone being the boolean one:

```css
@source schema {
  class {
    tag: mark(string) | button;          /* a marked text, or a button */
    flag: mark | string;                 /* marked, or a text */
    size: mark(string) | mark(number);   /* not mark(string | number) */
  }
}
```

A value goes to the member whose type takes it. So two members taking one type
are an [invalid type](errors.md#invalid-type), as in `mark(string) | string`.

A union of marks alone takes `*` and `#` as a mark does. On a target, a union
holding a mark is a [source-only attribute](errors.md#source-only-attribute), as
a mark is.

Only `true` marks a boolean mark, so `auto` keeps `mark(false)` unmarked. A mark
selects while it's [truthy](selectors/attr.md#truthiness). So `0`, `""` and an
empty list or hash of marks don't select.

`keywords` above is a [list](collection.md#marks) of marks.

Rules give marks in the [build phase](declaration.md#phases). So a configure in
the same tier can already select `.entity`, and so can any rule in a later
tier.

### Example

```css
@source tree {
  "classes": [{ "id": "Order" }]
}

@source {
  class#order { entity: auto; }

  /* .entity selects what the rule above marked */
  class.entity { route: "/orders"; }
}
```

The tree stores a mark as `"entity": true`. It stores a mark that holds a value
as that value.

## Child nodes

A child node adds a branch under its node. Its attribute is typed with its node
type, or with `node`. A `node` attribute takes a node of any type, and the rule
names which:

```css
@source schema {
  class {
    ui-data: ui-data?;
    extras: node*;
  }
  ui-data { visible: true; }
  badge { text: string; }
}
```

<details>
<summary>JSON Schema</summary>

```json
{
  "$defs": {
    "Class": {
      "properties": {
        "uiData": { "$ref": "#/$defs/UiData" },
        "extras": { "type": "array", "items": { "$ref": "#/$defs/$Node" } }
      }
    },
    "UiData": {
      "properties": { "visible": { "type": "boolean", "default": true } },
      "required": ["visible"]
    },
    "Badge": {
      "properties": { "text": { "type": "string" } },
      "required": ["text"]
    }
  }
}
```

`$Node` is another of the language's own `$` types, as `$Mark` is
([Marks](#marks)). `dialect: plain` writes it as `{ "type": "object" }`.

</details>

An attribute typed with a node type takes `{ ... }` or its node type's name. A
`node` attribute takes a node type, as in `badge` or `badge { ... }`. A key
before either gives the node its ID, as in `"main" { ... }` or `"main" badge`.
[Collection](collection.md#child-nodes) shows more.

On a `node`, `{ ... }`, `"main"` and `"main" { ... }` name no type. Each is a
[type mismatch](errors.md#type-mismatch), and so are `empty` and the root's
type. A name no node type has is [unknown](errors.md#unknown-name). A key on a
type declaring no ID is a [`generated-id`](errors.md#generated-id).

A node of the type held renews it. One of another type takes its place, its ID
kept, as on a [union](data-types/union.md#building).

A tree's object on a `node` carries its `"$type"`. With none, or one naming no
node type, it's a type mismatch as the trees load. Where two trees give one ID
two types, the later one takes the place.

An attribute typed with a [family](schema.md#family) works as a `node` one
does, but takes only the family's members. A node of another type is a
[type mismatch](errors.md#type-mismatch):

```css
@target schema {
  page { content: component; }

  component family {
    text { value: string; }
    icon;
  }
}

@target {
  page { content: text { value: "Orders"; } }
}
```

`auto` builds the child node as its type gives it, with its defaults filled in.
A required attribute with no default must then come from a later rule, as `auto`
asks one for it. Otherwise it's an [error](errors.md#required-missing) at the
end. The tree's own children build the same way, as in `properties: property*`.

A block builds the child node with only what the block gives. Its ID is its
key, or generated when there's none. Its [parent](tree.md#parent) is set. A
block [renewing](declaration.md#a-single-child-node) a child node keeps its ID.

`{}` builds an empty node. A required attribute that the block leaves out is an
[error](errors.md#required-missing) at the end.

A rule that selects a child node edits it, on nodes that have it. A space walks
into it:

```css
@source {
  /* ids stay out of tables */
  class.entity property#id > ui-data { visible: false; }
}
```

`class.entity property#id > ui-data` and
`class.entity property#id::ui-data > ui-data` say the same.

### Example

```css
@source tree {
  "classes": [{ "id": "Order" }]
}

@source {
  class#order {
    ui-data: { visible: false; }
    extras: badge {
      text: "entity";
    }
  }
}
```

The tree stores a child node as its object. One in a `node`, family or union
attribute carries its type, as in `{ "$type": "Badge", "text": "entity" }`.

---

**Related:**

- [Attribute](attribute.md)
- [Cross-link](cross-link.md)
- [Collection](collection.md)
- [Tree](tree.md)
- [Rule](rule.md)
