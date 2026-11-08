# Schema

> [!WARNING]
>
> Not built yet: `rel()` and `opposite()`, `json`, unions, a schema file's `$`
> types and their arguments, and target schemas.

A schema is a tree's shape: its kinds, and the attributes each kind's nodes
have, written in place:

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

```css
@source schema {
  type { entity: mark; }
}

@target schema {
  pages: page*;

  page { title: string; }
}
```

`JSON-SCHEMA` is inline JSON Schema, the block then starting with a string;
either form writes the same JSON Schema a [schema file](#json-schema) holds.

> [!NOTE]
>
> ```css
> @import source schema "./model.schema.json";
> ```
>
> A schema can also be [imported](import.md) from a file, the block above then
> adding to it. Several schemas merge as JSON, in require order, imported and
> written alike: objects by key, arrays by union.

## Block

A kind is a block of its [attributes](attribute.md) and inline kinds. Below,
`NAME` is a [name](sheet.md#names), `KIND` a kind's, `ROLE` a relation's far-end
role, and `STRING` and `NUMBER` literals as JSON writes them:

```text
<kind> =
NAME ── <schema-block> ──▶

<attribute> =
──┬─ NAME ─┬── : ── <type> ──┬───────┬── ; ──▶
  ╰─ * ────╯                 ├─ ? ───┤
                             ╰─ * ───╯

<type> =
──┬─┬─ <primitive> ─┬─┬──▶
  ▲ ├─ json ────────┤ ▼
  │ ├─ <literal> ───┤ │
  │ ╰─ <built> ─────╯ │
  ╰────── | ──────────╯

<primitive> =
──┬─ string ──┬──▶
  ├─ number ──┤
  ├─ integer ─┤
  ╰─ boolean ─╯

<literal> =
──┬─ STRING ─┬──▶
  ├─ NUMBER ─┤
  ├─ true ───┤
  ╰─ false ──╯

<built> =
──┬─ <mark> ─┬──▶
  ├─ KIND ───┤
  ├─ any ────┤
  ├─ <ref> ──┤
  ╰─ <rel> ──╯

<mark> =
mark ──┬─────────────────────────┬──▶
       ╰─ ( ── <primitive> ── ) ─╯

<ref> =
ref ── ( ── KIND ── ) ──▶

<rel> =
rel ── ( ── KIND ── <role> ── ) ──┬────────────────┬──▶
                                  ╰─ <opposite> ───╯

<opposite> =
opposite ── ( ── NAME ── <role> ── ) ──▶

<role> =
──┬────────────────┬──▶
  ╰─ , ── ROLE ────╯
```

> [!NOTE]
>
> A `<built>` type decides what exists, and so what a
> [selector](rule.md#selectors) can match; any other type only holds a value.
> Each tier [builds, then configures](layer.md#phases).

```css
type {
  name: string;              /* a primitive */
  dir: string?;              /* optional */
  aliases: string*;          /* a list */
  visible: true;             /* a default */
  size: number | "auto";     /* a union */
  severity: "low" | "high";  /* an enum */
  settings: json?;           /* any JSON */
  entity: mark;              /* a mark */
  route: mark(string)?;      /* a mark holding a value */
  ui-data: ui-data?;         /* a child node */
  extras: any*;              /* nodes of any kind */
  sort-by: ref(property)?;   /* a link to a node */
  extends: rel(type, base)?; /* a relation */
  locates: rel(type, locatable) opposite(queried-by, query)?;  /* with its way back */
  labels: label-set?;        /* an inline kind, below */

  label-set { *: string; }   /* any key */
}
```

| Multiplier | Means                | As                  |
| ---------- | -------------------- | ------------------- |
| none       | one, required        | `name: string;`     |
| `?`        | none or one          | `dir: string?;`     |
| `*`        | a list, none or more | `aliases: string*;` |

As a name, `*` stands for any key, for key-value objects, as in `label-set`
above.

A kind can be written inline, inside the kind holding it, as `label-set` is
above. It then belongs to that kind: inside the block it's `label-set`, while
rules name it after both, `type--label-set`, so another kind's inline
`label-set` is a different kind.

Attributes at a block's top level belong to the root:
`@target schema { pages: page*; }` gives `:root` its `pages`.

## JSON Schema

A schema file is a [JSON Schema](https://json-schema.org/) document, saying what
a block says. Every `$def` is a kind, named after it, `Type` being `type`, and
one nested in a kind's `$defs` is that kind's inline kind, `DataTable`'s
`Column` being `data-table--column`.

The language's own types are the exception: `$defs` it knows by name, prefixed
with `$`, never kinds themselves. A property refers to any of them by `$ref`,
and arguments go beside it, in keywords prefixed the same way:

| Block                         | In the file                                                                |
| ----------------------------- | -------------------------------------------------------------------------- |
| a kind, `type`                | `{ "$ref": "#/$defs/Type" }`                                               |
| an inline kind                | a `$def` inside its kind's, `{ "$ref": "#/$defs/DataTable/$defs/Column" }` |
| `string`, ...                 | `{ "type": "string" }`, ...                                                |
| `json`                        | `{ "type": ["object", "array", "string", "number", "boolean", "null"] }`   |
| `mark`                        | `{ "$ref": "#/$defs/$Mark" }`                                              |
| `mark(string)`                | `{ "$ref": "#/$defs/$Mark", "type": "string" }`                            |
| `any`                         | `{ "$ref": "#/$defs/$Any" }`                                               |
| `ref(type)`                   | `{ "$ref": "#/$defs/$Ref", "$kind": "Type" }`                              |
| `rel(property, key)`          | `{ "$ref": "#/$defs/$Rel", "$kind": "Property", "$role": "key" }`          |
| `opposite(queried-by, query)` | `"$opposite": ["queried-by", "query"]`, beside a `$Rel`                    |
| `a \| b`                      | `{ "anyOf": [ ... ] }`                                                     |
| `"a" \| "b"`                  | `{ "enum": ["a", "b"] }`                                                   |
| a literal default             | `"default": true`, beside the type                                         |
| `?`                           | left out of the kind's `required`                                          |
| `*`                           | `{ "type": "array", "items": { ... } }`                                    |
| `*` as a key                  | `"additionalProperties": { ... }`                                          |

A `default` is filled in on load where a value is missing, and a property
holding a list of kinds holds children, what a space and `:has()` walk. Any
other keyword, `format` or `allOf` say, is left for editors and other tools, and
a `$ref` outside the document is a build error, not supported yet.

> [!NOTE]
>
> The `$` types belong to the language, so a file needn't define them in its
> `$defs`. A file also read by other JSON Schema tools defines them itself, for
> those tools; the language reads them by name either way.

A kind holding an inline kind, as a file, `Column` being `data-table--column`:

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
            "title": { "type": "string" },
            "component": { "$ref": "#/$defs/$Any" }
          },
          "required": ["component"]
        }
      }
    }
  }
}
```

A schema of types and their members (abridged; every `name` is a string):

```json
{
  "properties": {
    "types": { "type": "array", "items": { "$ref": "#/$defs/Type" }, "default": [] }
  },
  "$defs": {
    "Type": {
      "properties": {
        "name": { "type": "string" },
        "properties": { "type": "array", "items": { "$ref": "#/$defs/Property" }, "default": [] },
        "methods": { "type": "array", "items": { "$ref": "#/$defs/Method" }, "default": [] },
        "abstract": { "type": "boolean", "default": false }
      }
    },
    "Property": { "properties": { "name": { ... } } },
    "Method": { "properties": { "name": { ... } } }
  }
}
```

A selector names a kind as its `$def` does, kebab-cased: `type`, `property`. An
unknown kind fails, listing the ones there are:

```text
unknown kind 'tabel'; did you mean 'table'? The schema's kinds are module, table and column
```

A kind named like something the language reserves, a pseudo-class such as `has`
or `root`, is a build error.

---

**Related:**

- [Tree](tree.md)
- [Attribute](attribute.md)
- [Node](node.md)
- [Import](import.md)
- [Rule](rule.md)
