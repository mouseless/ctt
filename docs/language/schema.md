# Schema

> [!WARNING]
>
> Not built yet: `rel()` and `opposite()`, `json`, and target schemas.

A schema is a tree's shape: its kinds, and the attributes each kind's nodes
have. It's imported from a JSON Schema file, or written in place:

```css
@import source schema "./model.schema.json";

@source schema {
  type {
    entity: mark;
    dir: string?;
  }
  property { ui-data: ui-data?; }
  ui-data {
    title: string?;
    visible: true;
  }
}
```

- `@source schema { ... }` and `@target schema { ... }` take the block syntax
  below, or inline JSON Schema when the first token is a string: the whole block
  is then JSON.
- Several schemas merge as JSON, in require order, imported and written alike:
  objects by key, arrays by union. A block writes the same JSON Schema a file
  holds.

## Block syntax

A kind is a block of its attributes, each `name: type;`
([Attribute](attribute.md) says what each type does):

| Type                                                        | Means                                                |
| ----------------------------------------------------------- | ---------------------------------------------------- |
| `string`, `number`, `integer`, `boolean`, `array`, `object` | a plain value, only configured                       |
| `json`                                                      | any JSON, configured with a literal                  |
| `mark(type)`, a simple type                                 | a value rules build: `mark` alone is `mark(boolean)` |
| a kind (`title: page-title;`)                               | a child node, built                                  |
| `any`                                                       | a child node of any kind, built                      |
| `ref(kind)`                                                 | a link to a node, holding its id, built              |
| `rel(kind, role)`                                           | a relation, with a role on its far end, built        |
| `a \| b`                                                    | an enum                                              |
| a literal (`true`, `0`, `"text"`)                           | a default, typed as the literal                      |

A kind-typed attribute is a child node and builds by itself, a JSON Schema
file's children included (`types: type*`); a plain simple type is only
configured.

- `?` makes an attribute optional, and `*` a list: `pages: page*;`.
- `*` names any key, for key-value objects: `language { *: string; }`.
- A kind can be inline, named after its attribute:

  ```css
  data-table {
    columns: column*;

    column {
      title: string?;
      component: any;
    }
  }
  ```

- Attributes at the block's top are the root's:
  `@target schema { pages: page*; }` gives `:root` its `pages`.

> [!NOTE]
>
> **Gap: Nested kinds.** The scope of an inline kind's name, and whether
> `data-table--column` stays for an ambiguous one.

## Schema files

Bake reads a handful of keywords and ignores the rest; `required`, `enum`,
`allOf` and the like are left for editors and other tools.

| In the schema                                                      | Means                                        |
| ------------------------------------------------------------------ | -------------------------------------------- |
| a `$def`                                                           | a kind, named after it: `Type` is `type`     |
| a property of the root or of a kind: an array of `$ref`s to a kind | children: what a space and `:has()` walk     |
| `default`                                                          | filled in on load where the value is missing |
| `type` on a kind's property: one JSON type, or a list of them      | what a rule may give the attribute           |
| `{}` as a kind's property                                          | `any`: a child node of any kind              |
| a `$ref` outside the document                                      | build error: not supported yet               |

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

- A selector names a kind as its `$def` does: `type`, `property`. An unknown
  kind fails, listing the ones there are: `unknown kind 'tabel'; did you mean
  'table'? The schema's kinds are module, table and column`.
- A kind named like something bake reserves (a pseudo-class such as `has` or
  `root`) is a build error.
- A schema's other keywords (`primitive` on a type, say) mean nothing to bake.

> [!IMPORTANT]
>
> **Gap: Kinds without `$annotations`.** What makes a `$defs` entry of a schema
> file a kind, and the JSON Schema that `mark()`, `ref()`, `rel()`, `*` as a
> key, `opposite()`, `?`, `*` and enums write, so a file can say what a block
> says; `x-ref` and `bake:annotations` go.
