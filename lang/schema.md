# Schema

> [!WARNING]
>
> Not built yet:
>
> - families
> - several imported schemas merging: the last one wins instead
> - in a schema block: inline JSON Schema, and a node type written inside
>   another
> - in a schema file: a `$ref` into another file, and `items` as a list of
>   schemas

A schema is a tree's shape: its node types, and the attributes each type's nodes
have. This page covers node types, families and schema files. Attribute types
are on [Attribute](attribute.md), [Extension](extension.md) and
[Cross-link](cross-link.md).

In a sheet, `@source schema` and `@target schema` write one in place:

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

A block holds [attributes](attribute.md) and [node types](#node-type). A
schema's top level holds [families](#family) too. `JSON-SCHEMA` is inline JSON
Schema, and then the block starts with a string. Either form writes the same
JSON Schema a [schema file](#json-schema) holds.

A block counts wherever it stands, even after the rules that use it.

> [!NOTE]
>
> ```css
> @import source schema "./source.schema.json";
> @import target schema "./target.schema.json";
> ```
>
> A schema can also be [imported](import.md) from a file. Several schemas,
> imported or written, merge by key. They merge in require order, and within a
> sheet in the order they're written. An attribute declared again takes its
> latest declaration whole: its type, and whether it's required.

## Node type

A node type is a name and its block. `NAME` is a [name](sheet.md#names):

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

A bare name adds nothing. It takes the kind its name has elsewhere, a node type
or a [family](#family). Otherwise it's an empty node type. Inside a node type's
block, it's an inline one:

```css
paginator;                 /* as paginator { }, unless declared elsewhere */
data-table { check; }      /* data-table--check */
```

So a misspelled bare name declares a new node type, and no error catches it
there. What goes wrong is reported where the type is used.

<details>
<summary>JSON Schema</summary>

A `$def` with no properties:

```json
{ "$defs": { "Paginator": {} } }
```

</details>

A node type can be written inline inside the one holding it, as `column` is
above. It then belongs to that type, and rules always name it after both, as in
`data-table--column`. They never name it `column` alone. A name means the same
node type wherever it's written, and another type's `column` is a different one.

So a block may use that name at the top level too. That adds to the type as
writing it inside does. A file's `DataTable/$defs/Column` counts the same:

```css
@target schema {
  data-table--column { width: number?; }   /* as data-table { column { width: number?; } } */
}
```

Attributes at a block's top level belong to the root, as `pages` does in the
`@target` schema at the top. `cttl { ... }` there is a
[syntax error](errors.md#syntax-error), not the root's block. A node type of the
schema's own named `cttl` takes backticks:

```css
@source schema {
  locales: locale#;            /* the root's */
  cttl { locales: locale#; }   /* syntax-error: the root's go at the top level */
}
```

## Family

A family names a set of node types, its members, as CSS's `font-family` names a
set of fonts. `family` after its name declares one. It goes in a source or
target schema, at its top level only:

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

A `$def` that holds only a `oneOf` of its members' `$ref`s. A member's own
`$def` is written at the top level:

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

A node type defined in a family keeps its own name, such as `data-panel`. A
block inside it stays inline, as in `data-table--column`. A bare name is a node
type defined elsewhere, or another family whose members then count as this
one's.

Families and node types share one namespace, so a name is
[one or the other](errors.md#family-conflict).

Blocks merge by key, as node types do. So a later sheet adds members, and a node
type sits in every family that names it:

```css
@target schema {
  component family { my-text { value: string; } }   /* an app adds a member */
}
```

A family is membership only. It holds no attributes, and its members inherit
nothing. No family is defined in it: another family takes part only by its bare
name.

Its block may stay empty, so `component family { }` is the same as
`component family;`. But a family still empty once every sheet merges is an
[error](errors.md#empty-family).

## JSON Schema

A schema file is a [JSON Schema](https://json-schema.org/) document that says
what a block says.

Every `$def` is read as a node type, with these exceptions:

- the language's own `$` ones
- a [family](#family)
- one nested in a type's `$defs`, read as its inline type

The document's own properties are the root's attributes.
[Attribute](attribute.md) shows how each type is written.

A node type's name is its key, kebab-cased. So a block's `class` adds to a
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

A top-level `$def` that holds only a `oneOf` of `$ref`s is a
[family](#family). Each `$ref` is a member: a node type or another family. A
[schema export](export.md#schema) writes a family this way.

A `oneOf` anywhere else is an [invalid type](errors.md#invalid-type): in a
property, in a nested `$def`, beside other keys, or holding anything but
`$ref`s.

A property holding either type writes `anyOf`
([Union](data-types/union.md#in-a-schema-file)). So the first line is the
error, and the second its fix:

```json
"title": { "oneOf": [{ "type": "string" }, { "$ref": "#/$defs/Label" }] }
"title": { "anyOf": [{ "type": "string" }, { "$ref": "#/$defs/Label" }] }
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
