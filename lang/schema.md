# Schema

> [!WARNING]
>
> Not built yet: families, and several imported schemas merging; the last one
> wins instead. A schema block can't hold inline JSON Schema, a node type
> written inside another, unions, enums, `json`, `node`, `any` or relations yet,
> nor a schema file a `$ref` into another file.

A schema is a tree's shape: its node types, and the attributes each type's nodes
have. This page covers node types, families and schema files, leaving attribute
types to [Attribute](attribute.md), [Extension](extension.md) and
[Cross-link](cross-link.md). In a sheet, `@source schema` and `@target schema`
write one in place:

```text
<schema> =
──┬─ @source ─┬── schema ──┬─ <top-block> ──┬──▶
  ╰─ @target ─╯            ╰─ JSON-SCHEMA ──╯

<top-block> =
{ ──┬─────────────────────┬── } ──▶
    ╰─┬─┬─ <attribute> ─┬─┤
      ▲ ├─ <node-type> ─┤ ▼
      │ ╰─ <family> ────╯ │
      ╰───────────────────╯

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
| `<family>`    | [Family](#family)         |

```css
@source schema {
  class { note: string?; }
}

@target schema {
  pages: page*;

  page { title: string; }
}
```

A block holds [attributes](attribute.md) and [node types](#node-type), and a
schema's top level [families](#family) too.
`JSON-SCHEMA` is inline JSON Schema, the block then starting with a string;
either form writes the same JSON Schema a [schema file](#json-schema) holds. A
block counts wherever it stands, after the rules using it too.

> [!NOTE]
>
> ```css
> @import source schema "./source.schema.json";
> @import target schema "./target.schema.json";
> ```
>
> A schema can also be [imported](import.md) from a file. Several schemas,
> imported or written, merge in require order, and within a sheet in the order
> they're written, by key, and an attribute declared again takes its latest
> declaration whole: its type, and whether it's required.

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

A bare name adds nothing: it takes the kind its name has elsewhere, a node
type or a [family](#family), and is otherwise an empty node type. Inside a node
type's block, it's an inline one:

```css
paginator;                 /* as paginator { }, unless declared elsewhere */
data-table { check; }      /* data-table--check */
```

A misspelled bare name so declares a new node type, which no error catches
there; what goes wrong is reported where the type is used.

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

So a block may name it so at the top level too, adding to it as writing it
inside does, a file's `DataTable/$defs/Column` included:

```css
@target schema {
  data-table--column { width: number?; }   /* as data-table { column { width: number?; } } */
}
```

Attributes at a block's top level belong to the root, as `pages` does in the
`@target` schema at the top. `cttl { ... }` there is a
[syntax error](errors.md#syntax-error), not the root's block; a node type of the
schema's own named `cttl` takes backticks:

```css
@source schema {
  locales: locale#;            /* the root's */
  cttl { locales: locale#; }   /* syntax-error: the root's go at the top level */
}
```

## Family

A family names a set of node types, its members, as CSS's `font-family` names a
set of fonts. `family` after its name declares one, in a source or target
schema, at its top level only:

```text
<family> =
NAME ── family ──┬─ { ──┬───────────────────┬── } ─┬──▶
                 │      ╰─┬─ <node-type> ─┬─╯      │
                 │        ▲               ▼        │
                 │        ╰───────────────╯        │
                 ╰─ ; ─────────────────────────────╯
```

| Nonterminal   | Defined in              |
| ------------- | ----------------------- |
| `<node-type>` | [Node type](#node-type) |

```css
@target schema {
  panel family {
    data-panel { content: component; }   /* defined here */
    data-container;                      /* defined elsewhere */
  }

  component family {
    panel;                               /* a family: its members count too */
    text { value: string; }
  }
}
```

<details>
<summary>JSON Schema</summary>

A `$def` holding only a `oneOf` of its members' `$ref`s, a member's own
`$def` written at the top level:

```json
{
  "$defs": {
    "Panel": {
      "oneOf": [{ "$ref": "#/$defs/DataPanel" }, { "$ref": "#/$defs/DataContainer" }]
    },
    "Component": {
      "oneOf": [{ "$ref": "#/$defs/Panel" }, { "$ref": "#/$defs/Text" }]
    }
  }
}
```

</details>

A node type defined in a family keeps its own name, `data-panel`, and a block
inside it stays inline, e.g. `data-table--column`. A bare name is a node type
defined elsewhere, or another family, whose members then count as this one's.
Families and node types share one namespace, so a name is
[one or the other](errors.md#family-conflict).

Blocks merge by key, as node types do, so a later sheet adds members, and a
node type sits in every family naming it:

```css
@target schema {
  component family { my-text { value: string; } }   /* an app adds a member */
}
```

A family is membership only: it holds no attributes, its members inherit
nothing, and no family is defined in it, another one taking part only by its
bare name. Its block may stay empty, `component family { }` as
`component family;`, but a family still empty once every sheet merges is an
[error](errors.md#empty-family).

## JSON Schema

A schema file is a [JSON Schema](https://json-schema.org/) document that says
what a block says.

Every `$def` is read as a node type, but the language's own `$` ones, a
[family](#family), and one nested in a type's `$defs` as its inline type. The document's own properties are
the root's attributes, and [Attribute](attribute.md) shows how each type is
written.

A node type's name is its key, kebab-cased, so a block's `class` adds to a
file's `Class`:

| Key                      | Node type                                      |
| ------------------------ | ---------------------------------------------- |
| `Class`                  | `class`                                        |
| `UIData`                 | `ui-data`: a run of capitals splits before its |
|                          | last                                           |
| `OrderV2`                | `order-v2`: digits join the word before them   |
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

A top-level `$def` holding only a `oneOf` of `$ref`s is a
[family](#family), each `$ref` a member, a node type or another family, and a
[schema export](export.md#schema) writes a family so.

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
