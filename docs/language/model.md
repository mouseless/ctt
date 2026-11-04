# Model

`define model` gives a run its model, as JSON data; `define metamodel` gives its
shape, as a JSON Schema.

```css
define metamodel { src: "./model.schema.json"; }
define model { src: "./model.json"; }
define model { src: "./models/*.json"; }
define model { "types": [{ "name": "Audit" }] }
```

- Neither has a default: without `define model` the model is empty, and a
  `define model` without a `define metamodel` is a build error.
- `src` reads a file, or every file a glob matches, in path order. A body whose
  first token is a quoted key is the JSON itself, strict: quoted keys, no
  comments, no trailing commas. Both go to a JSON parser, never the sheet
  parser. The model isn't validated against the metamodel.
- `define metamodel` never merges: the last one in import order wins whole.

**Merging.** Several `define model` blocks merge in import order, deeply, by id:

```text
a.json    { "types": [{ "name": "Order", "note": "a", "$annotations": { "tag": [{ "label": "x" }] } }] }
b.json    { "types": [{ "name": "Order", "note": "b", "$annotations": { "tag": [{ "label": "y" }] } }, { "name": "Audit" }] }
merged    { "types": [{ "name": "Order", "note": "b", "$annotations": { "tag": [{ "label": "x" }, { "label": "y" }] } }, { "name": "Audit" }] }
```

Members with the same id under the same owner merge, the later one winning per
field; child arrays merge the same way, and new members are added.
`$annotations` and `$relations` merge by key: a single annotation or end is
replaced, a multiple one appends.

## The metamodel

Bake reads a handful of keywords and ignores the rest; `required`, `enum`,
`allOf` and the like are left for editors and other tools.

| In the metamodel                                                           | Means                                            |
| -------------------------------------------------------------------------- | ------------------------------------------------ |
| a `$def` whose `$annotations` property is `{ "$ref": "bake:annotations" }` | a kind, named after the `$def`: `Type` is `type` |
| a property of the root or of a kind: an array of `$ref`s to a kind         | children: what a space and `:has()` walk         |
| `x-ref` on a property, naming a kind                                       | a reference: the value is a member's path        |
| `default`                                                                  | filled in on load where the value is missing     |
| `type` on a kind's property: one JSON type, or a list of them              | what a rule may set the field to (below)         |
| any other `$def`                                                           | plain data, carried along                        |
| a `$ref` outside the document, other than `bake:annotations`               | build error: not supported yet                   |

A metamodel of types and their members (abridged; every `name` is a string):

```json
{
  "properties": {
    "types": { "type": "array", "items": { "$ref": "#/$defs/Type" }, "default": [] }
  },
  "$defs": {
    "Type": {
      "properties": {
        "name": { "type": "string" },
        "$annotations": { "$ref": "bake:annotations" },
        "properties": { "type": "array", "items": { "$ref": "#/$defs/Property" }, "default": [] },
        "methods": { "type": "array", "items": { "$ref": "#/$defs/Method" }, "default": [] },
        "base": { "type": "string", "x-ref": "Type" },
        "abstract": { "type": "boolean", "default": false }
      }
    },
    "Property": { "properties": { "name": { … }, "$annotations": { "$ref": "bake:annotations" } } },
    "Method": {
      "properties": {
        "name": { … },
        "$annotations": { "$ref": "bake:annotations" },
        "parameters": { "type": "array", "items": { "$ref": "#/$defs/Parameter" }, "default": [] }
      }
    },
    "Parameter": { "properties": { "name": { … }, "$annotations": { "$ref": "bake:annotations" } } }
  }
}
```

- `bake:annotations` is built in: an object keyed by each annotation's name in
  camelCase, holding its properties, `true` when it has none, or a list of those
  for a multiple annotation: `{ "entity": true, "uiRoute": { "path": "orders"
  } }`. It's absent while the member has none.
- Every kind also holds `$relations`, its links ([Relations](relations.md)),
  without the metamodel declaring it; it's absent until the member has one.
- Bake's own keys start with `$`, so no model field can collide with them.
- A selector names a kind as its `$def` does: `type`, `property`. An unknown
  kind fails, listing the ones there are: `unknown kind 'tabel'; did you mean
  'table'? The metamodel's kinds are module, table and column`.
- Only kinds hold annotations and links. A kind named like something bake
  reserves (`member`, or a pseudo-class such as `has` or `first`) is a build
  error.

## Ids

```text
types
└─ Order                   id Order          full id Order
   ├─ properties
   │  └─ Total             id Total          full id Order.Total
   └─ methods
      └─ Cancel            id Cancel         full id Order.Cancel
         └─ parameters
            └─ note        id note           full id Order.Cancel.note
```

- A member's id is its `name`; a member without one is a build error. `#cancel`
  finds it by the name rule ([README](README.md)), while `[name="Cancel"]`
  matches the text exactly, case and all.
- A full id joins the owners' ids and the member's own with `.`. A `.` inside a
  name is written `\.`, and a `\` as `\\`: `Order\.Line.Cancel` is method
  `Cancel` of type `Order.Line`.
- References, and a link's `to`, name a member as the model writes it,
  unescaped: `Order.Line`. One naming two members (overloads) is a build error
  where it's named; duplicates alone are fine. One naming no member leaves the
  reference absent.
- In a sheet, `\` makes the next character part of a name, as in CSS:
  `#order\.line` finds `Order.Line`, while `#order.line` is id `order` with
  annotation `line`.

## Fields

Every other field of a member is data: filtered with `[...]`, read with `.name`
in expressions, and edited by a rule ending at the member
([Declarations](declarations.md)); `name`, the id, children and references are
the model's structure, read-only. Fields are exported as the run leaves them.
The metamodel's other fields (`primitive` on a type, say) mean nothing to bake.
A field the metamodel gives a `type` takes only a value of that type, and `none`
only where it lists `null`: `"rank": { "type": ["number", "null"] }`. An
`integer` takes a whole number. Without a `type`, a field takes any value.
