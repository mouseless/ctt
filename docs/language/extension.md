# Extension

> [!WARNING]
>
> Not built yet: `any`, JSON and `empty` on a child node, and rules writing
> lists of child nodes ([Declaration](declaration.md#a-list-of-child-nodes)).

Marks and child nodes are [attributes](attribute.md) that extend the tree, and
so decide what a [selector](selector.md) can match.

`KIND` is a kind's [name](sheet.md#names):

```text
<extension> =
──┬─ <mark> ─┬──▶
  ├─ KIND ───┤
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
  type {
    entity: mark?;
    route: mark(string)?;
    tags: mark(string)*;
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
selects while it's [truthy](selector.md#filters): `0`, `""` and an empty list of
marks don't.

`tags` above is a [list](attribute.md#lists) of marks, which takes a type, never
a literal: `mark*`, which would hold `true` alone, and `mark(false)*` are
[errors](errors.md#invalid-type).

Rules give marks in the [build phase](declaration.md#phases), so a configure in
the same tier, and any rule in a later tier, can already select `.entity`.

### Example

```css
@source tree {
  "types": [{ "id": "Order" }]
}

@source {
  type#order { entity: auto; }

  /* .entity selects what the rule above marked */
  type.entity { route: "/orders"; }
}
```

The tree stores a mark as `"entity": true`, and one holding a value as its
value.

<details>
<summary>JSON Schema</summary>

```json
{
  "$defs": {
    "Type": {
      "properties": {
        "entity": { "$ref": "#/$defs/$Mark" },
        "route": { "$ref": "#/$defs/$Mark", "type": "string" },
        "tags": { "type": "array", "items": { "$ref": "#/$defs/$Mark", "type": "string" } },
        "hidden": { "$ref": "#/$defs/$Mark", "default": false }
      }
    }
  }
}
```

A `$Mark` without a `default` is `mark(true)`, and one with a `default` and no
`type` takes the default's type, as a block's literal does: `hidden` is
`mark(false)`. `$Mark` is one of the language's own types, `$defs` it knows by
name, prefixed with `$`, never kinds themselves. A property refers to one by
`$ref`, with its type and default beside it as plain JSON Schema keywords,
`type` and `default`.

> [!NOTE]
>
> The `$` types belong to the language, so a file needn't define them in its
> `$defs`. A file also read by other JSON Schema tools defines them itself, for
> those tools; the language reads them by name either way.

</details>

## Child nodes

A child node adds a branch under its node. Its attribute is typed with its
kind, or with `any`, which takes a node of any kind, the rule naming which:

```css
@source schema {
  type {
    ui-data: ui-data?;
    extras: any*;
  }
  ui-data { visible: true; }
  badge { text: string; }
}
```

A kind-typed attribute takes `auto`, `{ ... }`, JSON, `empty` or `none`; an
`any` one takes `kind`, `kind { ... }`, `none`, or `auto`, leaving its kind to
another rule.

`auto` builds the child node as its kind gives it, defaults filled in. The
tree's own children build the same way, e.g. `properties: property*`.

A rule selecting a child node edits it, on nodes that have it; a space walks
into it:

```css
@source {
  /* ids stay out of tables */
  type.entity property#id > ui-data { visible: false; }
}
```

`type.entity property#id > ui-data` and
`type.entity property#id::ui-data > ui-data` say the same.

### Example

```css
@source tree {
  "types": [{ "id": "Order" }]
}

@source {
  type#order {
    ui-data: { visible: false; }
    extras: badge {
      text: "entity";
    }
  }
}
```

The tree stores a child node as its object, and one in an `any` attribute
carries its kind, e.g. `{ "$type": "Badge", "text": "entity" }`.

<details>
<summary>JSON Schema</summary>

```json
{
  "$defs": {
    "Type": {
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
