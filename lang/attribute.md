# Attribute

> [!WARNING]
>
> Not built yet: unions and enums, `json`, `empty` on `json`, and a schema file's
> `$` types but `$Mark` and `$Ref`.

An attribute is a node's named value, declared in its
[node type](schema.md#node-type)'s block with its attribute type. Below, `NAME`
is a [name](sheet.md#names):

```text
<attribute> =
NAME ── : ── <attribute-type> ──┬────────────────┬── ; ──▶
                                ├─ ? ────────────┤
                                ╰─ <collection> ─╯

<attribute-type> =
──┬─┬─ <primitive> ──┬─┬──▶
  ▲ ├─ json ─────────┤ ▼
  │ ├─ <literal> ────┤ │
  │ ├─ <extension> ──┤ │
  │ ╰─ <cross-link> ─╯ │
  ╰─────── | ──────────╯
```

| Nonterminal    | Defined in                  |
| -------------- | --------------------------- |
| `<collection>` | [Collection](collection.md) |
| `<primitive>`  | [Values](#values)           |
| `<literal>`    | [Values](#values)           |
| `<extension>`  | [Extension](extension.md)   |
| `<cross-link>` | [Cross-link](cross-link.md) |

> [!NOTE]
>
> An attribute type is a data type, `string` or a literal, or a node type, a
> child node's or a ref's.

```css
@source schema {
  locale {
    id: string;     /* one, required */
    dir: string?;   /* optional: none or one */
  }
}
```

<details>
<summary>JSON Schema</summary>

The `locale` node type, in a [schema file](schema.md#json-schema):

```json
{
  "$defs": {
    "Locale": {
      "properties": {
        "id": { "type": "string" },
        "dir": { "type": "string" }
      },
      "required": ["id"]
    }
  }
}
```

</details>

### Example

```css
@source tree {
  "locales": [
    {
      "id": "ar-EG",
      "dir": "rtl"
    }
  ]
}
```

The tree stores each attribute under its key, and leaves out one given `none`. A
rule writes a key in kebab case, found as [names](selector.md) are: the key in
kebab case. A block's `ui-data` is the key `uiData`, as a file writes it, so the
two merge.

Two keys of one kebab case, `apiUrl` and `apiURL`, make the name
[ambiguous](errors.md#ambiguous-name): backticks write one exactly,
`` `apiURL` ``.

## Optional

Without a multiplier, an attribute is required: it needs a value by the end of
the run, or the run [fails](errors.md#required-missing), pointing to it. `?`
makes it optional, none or one:

```css
@source schema {
  locale {
    id: string;     /* required */
    dir: string?;   /* optional */
  }
}
```

In a schema file, an optional attribute is one its `required` leaves out, as
`dir` in the `locale` node type's JSON Schema above. How `?` meets `auto` is
under [Declaration](declaration.md#auto-none-and-empty).

## Values

`STRING` and `NUMBER` are literals, as JSON writes them, but a number takes no
exponent, so `1e3` is a [syntax error](errors.md#syntax-error). The language
transforms a model into another, metadata rather than data, and a model's
numbers never need one:

```text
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
```

An `integer` takes a number with no fraction, `2.0` too, as JSON Schema does,
and refuses `2.5`; a `number` takes either.

```css
@source schema {
  badge {
    visible: true;             /* a default */
    size: number | "auto";     /* a union */
    severity: "low" | "high";  /* an enum */
    settings: json?;           /* any JSON */
  }
}
```

<details>
<summary>JSON Schema</summary>

```json
{
  "$defs": {
    "Badge": {
      "required": ["visible", "size", "severity"],
      "properties": {
        "visible": { "type": "boolean", "default": true },
        "size": { "anyOf": [{ "type": "number" }, { "const": "auto" }] },
        "severity": { "enum": ["low", "high"] },
        "settings": {
          "type": ["object", "array", "string", "number", "boolean", "null"]
        }
      }
    }
  }
}
```

A `default` is the literal: filled in on load where a property in `required`
lacks a value, and otherwise what `auto` gives. A family among a union's types
is a `$ref` to it:

```json
"title": { "anyOf": [{ "type": "string" }, { "$ref": "#/$defs/Data" }] }
```

</details>

These types only configure: rules give them values in the [configure
phase](declaration.md#phases), after the builds. Each takes a value of its type.

A literal alone is a default. A required attribute starts with it, filled in on
load and in a node `auto` builds; an optional one starts missing. A number works
as a string does, its literal declaring a `number`, and a boolean literal as any
other literal.

`|` joins types into a union, and an enum joins strings the same way. Rules give
an enum's value as a string, e.g. `severity: "high";`. A union may hold a
[family](schema.md#family), a member given with its type as a `node` attribute
takes one ([Extension](extension.md#child-nodes)):

```css
page { title: string | data; }   /* a text, or a member of the data family */
```

`json` holds free-form data no node type describes, so no selector walks into
it. It takes any JSON value, as [declarations](declaration.md) write it, or what
a function gives: an object, an array, a string, a number, a boolean, or
`null`, JSON's own null, which `none` isn't, as `none` removes the attribute:

```css
badge {
  settings: { "rows": 10 };   /* an object */
  settings: "compact";        /* a string */
  settings: null;             /* JSON's null */
  settings: none;             /* removes settings */
}
```

`null` on any attribute but a `json` one is a
[type mismatch](errors.md#type-mismatch). In a schema file, a property with no
`type`, `{}`, is `json` too, a `null` among a property's types makes it
optional, as `?` does, and other types, `["string", "number"]`, are a union.

A `type` naming no type, `"strng"`, and a `$ref` to no `$def` are
[unknown](errors.md#unknown-name), as in a block, and an array with no `items`
is a list of `json`:

```text
"typo": { "type": "strng" },              /* unknown-name: did you mean string? */
"lost": { "$ref": "#/$defs/Missing" },    /* unknown-name: no Missing */
"bare": { "type": "array" }               /* json* */
```

### Example

```css
@source tree {
  "badges": [
    {
      "id": "New",
      "size": "auto",
      "severity": "high",
      "settings": { "pageSize": 10 }
    }
  ]
}
```

The tree stores a value as it is, and `json` as written.

---

**Related:**

- [Schema](schema.md)
- [Extension](extension.md)
- [Cross-link](cross-link.md)
- [Collection](collection.md)
- [Rule](rule.md)
- [Declaration](declaration.md)
- [Function](function.md)
- [Layer](layer.md)
- [Tree](tree.md)
- [Errors](errors.md)
