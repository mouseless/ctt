# Extension

> [!WARNING]
>
> Not built yet: `any` and JSON on a child node.

Marks and child nodes are [attributes](attribute.md) that extend the tree, and
so decide what a [selector](selector.md) can match.

`TYPE` is a node type's [name](sheet.md#names):

```text
<extension> =
──┬─ <mark> ─┬──▶
  ├─ TYPE ───┤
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
       ╰─ ( ── <literal> ── ) ───╯
```

| Nonterminal   | Defined in                       |
| ------------- | -------------------------------- |
| `<literal>`   | [Attribute](attribute.md#values) |
| `<primitive>` | [Attribute](attribute.md#values) |

```css
@source schema {
  class {
    entity: mark?;
    route: mark(string)?;
    keywords: mark(string)*;
  }
}
```

`mark` alone is `mark(true)`: `auto` or `true` marks it, `false` unmarks it, and
`none` clears it. A literal gives a mark its default and its type, and
`mark(string)`, `mark(number)` and `mark(boolean)` a type with no default. A
mark most nodes lack is optional, `mark?`, missing until a rule gives it.
Defaults and `auto` work as on any [attribute](attribute.md#values):

| Declared            | On load | `auto` when missing | Missing at the end    |
| ------------------- | ------- | ------------------- | --------------------- |
| `x: mark;`          | `true`  | gives `true`        | an error              |
| `x: mark?;`         | missing | gives `true`        | fine                  |
| `x: mark(false);`   | `false` | gives `false`       | an error              |
| `x: mark("/")?;`    | missing | gives `"/"`         | fine                  |
| `x: mark(string)?;` | missing | makes it required   | an error after `auto` |

Only `true` marks a boolean mark, so `auto` keeps `mark(false)` unmarked. A mark
selects while it's [truthy](selector.md#subtype-selectors): `0`, `""` and an
empty list of marks don't.

`keywords` above is a [list](attribute.md#lists) of marks, which takes a type,
never a literal: `mark*`, which would hold `true` alone, and `mark(false)*` are
[errors](errors.md#invalid-type).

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
      }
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

## Child nodes

A child node adds a branch under its node. Its attribute is typed with its node
type, or with `any`, which takes a node of any type, the rule naming which:

```css
@source schema {
  class {
    ui-data: ui-data?;
    extras: any*;
  }
  ui-data { visible: true; }
  badge { text: string; }
}
```

An attribute typed with a node type takes `auto`, `{ ... }`, its node type's
name, JSON, `empty` or `none`; an `any` one takes a node type, `badge` or `badge
{ ... }`, `none`, or `auto`, leaving its type to another rule. A key before
either gives the node its ID, `"main" { ... }` or `"main" badge`, as
[Declaration](declaration.md#a-list-of-child-nodes) shows.

`auto` builds the child node as its type gives it, defaults filled in, so a
required attribute with no default must come from a rule, or it's an
[error](errors.md#required-missing) at the end. The tree's own children build
the same way, e.g. `properties: property*`.

A block builds it with what the block gives alone, its ID its key or, left out,
generated, and its [parent](tree.md#parent) set: `{}` builds an empty node, and
a required attribute the block leaves out is an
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

The tree stores a child node as its object, and one in an `any` attribute
carries its type, e.g. `{ "$type": "Badge", "text": "entity" }`.

<details>
<summary>JSON Schema</summary>

```json
{
  "$defs": {
    "Class": {
      "properties": {
        "uiData": { "$ref": "#/$defs/UiData" },
        "extras": { "type": "array", "items": { "$ref": "#/$defs/$Any" } }
      },
      "required": ["extras"]
    },
    "UiData": {
      "properties": { "visible": { "type": "boolean", "default": true } }
    },
    "Badge": {
      "properties": { "text": { "type": "string" } },
      "required": ["text"]
    }
  }
}
```

`$Any` is another of the language's own `$` types, as `$Mark` is
([Marks](#marks)).

</details>

---

**Related:**

- [Attribute](attribute.md)
- [Cross-link](cross-link.md)
- [Tree](tree.md)
- [Rule](rule.md)
