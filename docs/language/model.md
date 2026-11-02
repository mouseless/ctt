# Model

`define model` gives a run its model, as JSON data; `define metamodel` gives the
model's shape, as a JSON Schema. Neither has a default: without `define model`
the model is empty, and a `define model` without a `define metamodel` is a build
error.

```css
define metamodel { src: "./model.schema.json"; }
define model { src: "./model.json"; }
define model { src: "./models/*.json"; }
define model { "types": [{ "name": "Audit" }] }
```

- `src` reads a file, or every file a glob matches, in path order.
- A body whose first token is a quoted key is the JSON itself, inline. Inline
  JSON is strict: quoted keys, no comments, no trailing commas.
- Both always go to a JSON parser, never to the sheet parser. The model isn't
  validated against the metamodel.
- Several `define model` blocks merge in import order, deeply, by id. Members
  with the same id under the same owner merge, the later one winning per field;
  child arrays merge the same way, `annotations` append, and new members are
  added.
- `define metamodel` never merges: the last one in import order wins whole.

**Reading the metamodel.** Bake reads a handful of keywords and ignores the
rest; `type`, `required`, `enum`, `allOf` and the like are left for editors and
other tools.

| In the metamodel                                                          | Means                                             |
| ------------------------------------------------------------------------- | ------------------------------------------------- |
| a `$def` whose `annotations` property is `{ "$ref": "bake:annotations" }` | a kind, named after the `$def`: `Type` is `:type` |
| a property of the root or of a kind: an array of `$ref`s to a kind        | children: what a space and `:has()` walk          |
| `x-ref` on a property, naming a kind                                      | a reference: the value is a member's path         |
| `default`                                                                 | filled in on load where the value is missing      |
| any other `$def`                                                          | plain data, carried along                         |
| a `$ref` outside the document, other than `bake:annotations`              | build error: not supported yet                    |

- `bake:annotations` is built in: an array of annotations, each a `name` plus
  the properties its definition declares. It defaults to `[]`.
- Only kinds hold annotations. A kind named like something bake reserves
  (`member`, or a pseudo-class such as `has` or `first`) is a build error.

A metamodel shaped like C# (abridged; every kind's `name` is a string):

```json
{
  "properties": {
    "types": { "type": "array", "items": { "$ref": "#/$defs/Type" }, "default": [] }
  },
  "$defs": {
    "Type": {
      "properties": {
        "name": { "type": "string" },
        "annotations": { "$ref": "bake:annotations" },
        "properties": { "type": "array", "items": { "$ref": "#/$defs/Property" }, "default": [] },
        "methods": { "type": "array", "items": { "$ref": "#/$defs/Method" }, "default": [] },
        "base": { "type": "string", "x-ref": "Type" },
        "abstract": { "type": "boolean", "default": false }
      }
    },
    "Property": { "properties": { "name": { … }, "annotations": { "$ref": "bake:annotations" } } },
    "Method": {
      "properties": {
        "name": { … },
        "annotations": { "$ref": "bake:annotations" },
        "parameters": { "type": "array", "items": { "$ref": "#/$defs/Parameter" }, "default": [] }
      }
    },
    "Parameter": { "properties": { "name": { … }, "annotations": { "$ref": "bake:annotations" } } }
  }
}
```

**Ids.** A member's id is its `name`: `#cancel` is short for `:id(cancel)`,
which is short for `[id=cancel]`. A member without a name is a build error.

- **Full ids** join the owners' ids and the member's own with `.`:
  `Order.Cancel.note`. A `.` inside a name is written `\.`, and a `\` as `\\`,
  so `Order\.Line.Cancel` is method `Cancel` of type `Order.Line`.
- **References**, and a relation's `of`, name a member as the model writes it,
  unescaped: `Order.Line`. One naming two members (overloads) is a build error
  where it's named; duplicates alone are fine. One naming no member leaves the
  reference absent.
- **In a sheet**, `\` makes the next character part of a name, as in CSS:
  `#order\.line` finds `Order.Line`, while `#order.line` is id `order` with
  annotation `line`.

**Fields.** Every other field of a member is data: filtered with `[...]`, read
with `.name` in expressions, exported as read. The metamodel's other fields
(`primitive` on a type, say) mean nothing to bake.
