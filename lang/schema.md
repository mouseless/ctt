# Schema

> [!WARNING]
>
> Not built yet: target schemas; in `@source schema`, inline JSON Schema, inline
> node types (one inside another, or nested in its `$defs`) and attributes other
> than primitives, literals, lists of them, marks, child nodes and refs; and
> several imported schemas merging, the last one winning instead.

A schema is a tree's shape: its node types, and the attributes each type's nodes
have. This page covers node types and schema files, leaving attribute types to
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
      ▲ ╰─ <node-type> ─╯ ▼
      ╰───────────────────╯
```

| Nonterminal   | Defined in                |
| ------------- | ------------------------- |
| `<attribute>` | [Attribute](attribute.md) |
| `<node-type>` | [Node type](#node-type)   |

```css
@source schema {
  class { note: string?; }
}

@target schema {
  pages: page*;

  page { title: string; }
}
```

A block holds [attributes](attribute.md) and [node types](#node-type).
`JSON-SCHEMA` is inline JSON Schema, the block then starting with a string;
either form writes the same JSON Schema a [schema file](#json-schema) holds. A
block counts wherever it stands, after the rules using it too.

> [!NOTE]
>
> ```css
> @import source schema "./source.schema.json";
> ```
>
> A schema can also be [imported](import.md) from a file, the block above then
> adding to it. Several schemas, imported or written, merge in require order,
> and within a sheet in the order they're written, by key, and an attribute
> declared again takes its latest declaration whole: its type, and whether it's
> required.

## Node type

A node type is a name and its block, `NAME` being a [name](sheet.md#names):

```text
<node-type> =
NAME ──┬─ <schema-block> ─┬──▶
       ╰─ ; ──────────────╯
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

A bare name is an empty node type, merging as any block does:

```css
paginator;      /* as paginator { } */
```

<details>
<summary>JSON Schema</summary>

A `$def` with no properties:

```json
{ "$defs": { "Paginator": {} } }
```

</details>

A node type can be written inline, inside the one holding it, as `column` is
above. It then belongs to that type, and rules always name it after both, e.g.
`data-table--column`, never `column` alone: a name means the same node type
wherever it's written, and another type's `column` is a different one.

Attributes at a block's top level belong to the root, as `pages` does in the
`@target` schema at the top.

## JSON Schema

A schema file is a [JSON Schema](https://json-schema.org/) document that says
what a block says.

Every `$def` is read as a node type, but the language's own `$` ones, and one
nested in a type's `$defs` as its inline type. The document's own properties are
the root's attributes, and [Attribute](attribute.md) shows how each type is
written.

A node type's name is its key, kebab-cased, so a block's `class` adds to a
file's `Class`:

| Key                      | Node type                                      |
| ------------------------ | ---------------------------------------------- |
| `Class`                  | `class`                                        |
| `UIData`                 | `ui-data`: a run of capitals splits before its |
|                          | last                                           |
| `DataTable/$defs/Column` | `data-table--column`, an inline type           |

The `data-table` node type above, as a file:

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
    "classes": { "type": "array", "items": { "$ref": "#/$defs/Class" }, "default": [] }
  },
  "$defs": {
    "Class": {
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
