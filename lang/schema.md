# Schema

A schema is a tree's shape: its node types, and the attributes each type's nodes
have. This page covers node types, families and schema files. Attribute types
are on [Attribute](attribute.md), [Extension](extension.md) and
[Cross-link](cross-link.md).

In a sheet, `@source schema` and `@target schema` write one in place:

```text
<schema> =
──┬─ @source ─┬── schema ── <top-block> ──▶
  ╰─ @target ─╯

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
schema's top level holds [families](#family) too. It writes the same schema a
[schema file](#json-schema) holds in JSON Schema.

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
paginator { size: number; }
```

A node type is open. Each block naming it adds to it, in any sheet, and so does
a schema file's `$def` of that name. An attribute declared again takes its
latest declaration whole:

```css
paginator { size: number; }
paginator { page: number?; }    /* paginator has size and page */
paginator { size: string; }     /* size is a string now */
```

A bare name adds nothing. It takes the kind its name has elsewhere, a node type
or a [family](#family). Otherwise it's an empty node type:

```css
paginator;   /* as paginator { }, unless declared elsewhere */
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

### Inline node type

A node type written inside another's block is inline. It belongs to the one
holding it, and its full name is both, joined by `--`. Another type's `column`
is a different one. A bare name there is an inline one too:

```css
data-table {
  column { title: string; }   /* data-table--column */
  check;                      /* data-table--check */
}
```

<details>
<summary>JSON Schema</summary>

A `$def` nested in its holder's `$defs`, named by its path:
`#/$defs/DataTable/$defs/Column`:

```json
{
  "$defs": {
    "DataTable": {
      "$defs": {
        "Column": { "properties": { "title": { "type": "string" } } },
        "Check": {}
      }
    }
  }
}
```

</details>

A block may use the full name at the top level too. That adds to the type as
writing it inside does. A file's `DataTable/$defs/Column` counts the same:

```css
@target schema {
  data-table--column { width: number?; }   /* as data-table { column { width: number?; } } */
}
```

Inside a schema's block, an attribute's type may name an inline type by its own
name. It's the inline type of that block's type or an enclosing one's, the
nearest first, wherever it's written, as a type is [open](#node-type). With
none, it's the top-level type:

```css
data-table {
  columns: column*;                  /* data-table--column */
  footer { columns: column*; }       /* data-table--column too, an enclosing type's */
  dialog { submit: button?; }        /* the top-level button */

  column { title: string; }
}

data-table { first: column?; }       /* data-table--column, written in another block */
```

A rule's type selector reads a name the same way, after the types its compounds
name before it. A nested rule has its parent's before it. So under a rule on
`data-table`, `column` is `data-table--column`. The nearest type wins, then the
ones before it, then the top-level type:

```css
data-table {
  column { }               /* data-table--column */
  footer { column { } }    /* data-table--footer's column if it has one, else data-table--column */
}

data-table > column { }    /* data-table--column, as nested */
column { }                 /* the top-level column: no type before it */
:method { column { } }     /* the top-level column too: :method names no type */
```

A declaration's value reads a type name the same way, after its rule's types
and the types of the values holding it:

```css
data-table { first: column; }                     /* data-table--column */
:root { tables: data-table { first: column; } }   /* data-table--column, after the value's type */
data-table, data-list { first: column; }          /* each its own: data-table--column, data-list--column */
:method { first: column; }                        /* the top-level column */
```

A selector inside `:is()`, `:not()`, `:has()` or `select()` reads it the same
way, after the type of the node it starts from. A path in a target's `:is()` or
`:not()` does, after the types before it in that path. So does a source type,
after the source types before it:

```css
data-table:has(> column) { }             /* data-table--column */
data-table > :is(column) { }             /* data-table--column */
:is(data-table column) { }               /* on a target, data-table--column */
:class-type > :member { }                /* the source's class-type--member */
```

With no top-level type of that name, it's an
[`unknown-name`](errors.md#unknown-name) error.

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
