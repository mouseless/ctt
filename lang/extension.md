# Extension

> [!WARNING]
>
> Not built yet: `node`, `any`, an attribute typed with a family, and JSON on a
> child node.

Marks and child nodes are [attributes](attribute.md) that extend the tree, and
so decide what a [selector](selector.md) can match.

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
       ├─ ( ── <literal> ── ) ───┤
       ╰─ ( ── <defaults> ── ) ──╯
```

| Nonterminal   | Defined in                       |
| ------------- | -------------------------------- |
| `<literal>`   | [Attribute](attribute.md#values) |
| `<defaults>`  | [Attribute](attribute.md#values) |
| `<primitive>` | [Attribute](attribute.md#values) |

> [!WARNING]
>
> Marks belong to the source tree alone, as a selector on a target node reads
> its source: a target schema declaring one is a build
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
        "hidden": { "$ref": "#/$defs/$Mark", "default": false }
      },
      "required": ["hidden"]
    }
  }
}
```

A `$Mark` without a `default` or a `type` is `mark(true)`, and one with a
`default` and no `type` takes the default's type, as a block's literal does:
`hidden` is `mark(false)`.

`$Mark` is one of the language's own types, `$defs` it knows by name, prefixed
with `$`, never node types themselves. A property refers to one by `$ref`, with
its type and default beside it as plain JSON Schema keywords, `type` and
`default`.

> [!NOTE]
>
> The `$` types belong to the language, so a file needn't define them in its
> `$defs`. A file also read by other JSON Schema tools defines them itself, for
> those tools; the language reads them by name either way.

</details>

`mark` alone is `mark(true)`: `true` marks it and `false` unmarks it. A literal
gives a mark its default and its type, and `mark(string)`, `mark(number)` and
`mark(boolean)` a type with no default. A mark most nodes lack is optional,
`mark?`, missing until a rule gives it. Several literals are a collection's
default, as an [attribute's](attribute.md#values) are: `mark("a", "b")`,
taking no `?`. Anything else in the parentheses, `mark(json)` or `mark(method)`,
is a [syntax error](errors.md#syntax-error), as a mark holds a primitive.

Only `true` marks a boolean mark, so `auto` keeps `mark(false)` unmarked. A mark
selects while it's [truthy](selector.md#subtype-selectors): `0`, `""` and an
empty list or hash of marks don't.

`keywords` above is a [list](collection.md#marks) of marks.

Rules give marks in the [build phase](declaration.md#phases), so a configure in
the same tier, and any rule in a later tier, can already select `.entity`.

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

The tree stores a mark as `"entity": true`, and one holding a value as its
value.

## Child nodes

A child node adds a branch under its node. Its attribute is typed with its node
type, or with `node`, which takes a node of any type, the rule naming which:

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
([Marks](#marks)); `dialect: plain` writes it as `{ "type": "object" }`.

</details>

An attribute typed with a node type takes `{ ... }`, its node type's name or
JSON; a `node` one takes a node type, `badge` or `badge { ... }`. A key before
either gives the node its ID, `"main" { ... }` or `"main" badge`, as
[Collection](collection.md#child-nodes) shows.

An attribute typed with a [family](schema.md#family) works as a `node` one
does, but takes only its members, a node of another type being a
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

`auto` builds the child node as its type gives it, defaults filled in, so a
required attribute with no default must come from a later rule, as `auto` asks
one for it, or it's an [error](errors.md#required-missing) at the end. The
tree's own children build the same way, e.g. `properties: property*`.

A block builds it with what the block gives alone, its ID its key or, left out,
generated, and its [parent](tree.md#parent) set, one
[renewing](declaration.md#a-single-child-node) a child node keeping its ID: `{}`
builds an empty node, and a required attribute the block leaves out is an
[error](errors.md#required-missing) at the end.

A rule selecting a child node edits it, on nodes that have it; a space walks
into it:

```css
@source {
  /* ids stay out of tables */
  class.entity property#id > ui-data { visible: false; }
}
```

`class.entity property#id > ui-data` and
`class.entity property#id::ui-data > ui-data` say the same.

`any` takes any value: a literal, JSON, or a node of any type, written with
its type as `node` takes one:

```css
@source schema {
  inline { value: any; }
}

@source {
  inline#count { value: 10; }                        /* a literal */
  inline#options { value: { "rows": 10 }; }          /* JSON */
  inline#badge { value: badge { text: "entity"; } }  /* a node, with its type */
}
```

<details>
<summary>JSON Schema</summary>

`$Any`, another of the language's own `$` types:

```json
{ "$defs": { "Inline": { "properties": { "value": { "$ref": "#/$defs/$Any" } } } } }
```

`dialect: plain` writes it as `{}`, any JSON.

</details>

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

The tree stores a child node as its object, and one in a `node`, `any` or
family attribute carries its type, e.g.
`{ "$type": "Badge", "text": "entity" }`.

> [!IMPORTANT]
>
> Read from a tree, an object in an `any` attribute is a node when it maps to
> one, its `$type` naming a node type and the rest fitting it, and JSON
> otherwise.

---

**Related:**

- [Attribute](attribute.md)
- [Cross-link](cross-link.md)
- [Collection](collection.md)
- [Tree](tree.md)
- [Rule](rule.md)
