# Schema

> [!WARNING]
>
> Not built yet: target schemas; in `@source schema`, inline JSON Schema, inline
> kinds (a kind inside a kind, or nested in its `$defs`) and attributes other
> than primitives, literals, lists of them, marks, child nodes and refs; and
> several imported schemas merging, the last one winning instead.

A schema is a tree's shape: its kinds, and the attributes each kind's nodes
have. This page covers kinds and schema files, leaving attribute types to
[Attribute](attribute.md), [Extension](extension.md) and
[Cross-link](cross-link.md). In a sheet, `@source schema` and `@target schema`
write one in place:

```text
<schema> =
──┬─ @source ─┬── schema ──┬─ <schema-block> ──┬──▶
  ╰─ @target ─╯            ╰─ JSON-SCHEMA ─────╯

<schema-block> =
{ ──┬─────────────────────┬── } ──▶
    ╰─┬─┬─ <attribute> ─┬─┤
      ▲ ╰─ <kind> ──────╯ ▼
      ╰───────────────────╯
```

| Nonterminal   | Defined in                |
| ------------- | ------------------------- |
| `<attribute>` | [Attribute](attribute.md) |
| `<kind>`      | [Kind](#kind)             |

```css
@source schema {
  type { note: string?; }
}

@target schema {
  pages: page*;

  page { title: string; }
}
```

A block holds [attributes](attribute.md) and [kinds](#kind). `JSON-SCHEMA` is
inline JSON Schema, the block then starting with a string; either form writes
the same JSON Schema a [schema file](#json-schema) holds. A block counts
wherever it stands, after the rules using it too.

> [!NOTE]
>
> ```css
> @import source schema "./source.schema.json";
> ```
>
> A schema can also be [imported](import.md) from a file, the block above then
> adding to it. Several schemas, imported or written, merge in require order, by
> key, and an attribute declared again takes its latest declaration whole: its
> type, and whether it's required.

## Kind

A kind is a name and its block, `NAME` being a [name](sheet.md#names):

```text
<kind> =
NAME ── <schema-block> ──▶
```

| Nonterminal      | Defined in        |
| ---------------- | ----------------- |
| `<schema-block>` | [Schema](#schema) |

```css
data-table {
  columns: column*;

  column { title: string; }
}
```

A kind can be written inline, inside the kind holding it, as `column` is above.
It then belongs to that kind, and rules name it after both, e.g.
`data-table--column`, so another kind's `column` is a different one.

Attributes at a block's top level belong to the root, as `pages` does in the
`@target` schema at the top.

## JSON Schema

A schema file is a [JSON Schema](https://json-schema.org/) document that says
what a block says.

Every `$def` is read as a kind, but the language's own `$` ones, and one nested
in a kind's `$defs` as its inline kind. A kind's name is its key, kebab-cased:
`Type` is `type`, and `DataTable/$defs/Column` is `data-table--column`, so a
block's `type` adds to a file's `Type`. The document's own properties are the
root's attributes, and [Attribute](attribute.md) shows how each type is written.

The `data-table` kind above, as a file:

```json
{
  "$defs": {
    "DataTable": {
      "properties": {
        "columns": {
          "type": "array",
          "items": { "$ref": "#/$defs/DataTable/$defs/Column" }
        }
      },
      "$defs": {
        "Column": {
          "properties": {
            "title": { "type": "string" }
          },
          "required": ["title"]
        }
      }
    }
  }
}
```

A schema of types, their properties and methods, abridged:

```json
{
  "properties": {
    "types": { "type": "array", "items": { "$ref": "#/$defs/Type" }, "default": [] }
  },
  "$defs": {
    "Type": {
      "properties": {
        "id": { "type": "string" },
        "properties": { "type": "array", "items": { "$ref": "#/$defs/Property" }, "default": [] },
        "methods": { "type": "array", "items": { "$ref": "#/$defs/Method" }, "default": [] },
        "abstract": { "type": "boolean", "default": false }
      }
    },
    "Property": { "properties": { "id": { ... } } },
    "Method": { "properties": { "id": { ... } } }
  }
}
```

---

**Related:**

- [Tree](tree.md)
- [Attribute](attribute.md)
- [Import](import.md)
- [Rule](rule.md)
