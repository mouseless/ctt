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
NAME ── : ── <attribute-type> ──┬───────┬── ; ──▶
                                ├─ ? ───┤
                                ╰─ * ───╯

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
    id: string;         /* one, required */
    dir: string?;       /* optional: none or one */
    aliases: string*;   /* a list */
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
        "dir": { "type": "string" },
        "aliases": { "type": "array", "items": { "type": "string" } }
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
      "dir": "rtl",
      "aliases": ["ar"]
    }
  ]
}
```

The tree stores each attribute under its key, and leaves out one given `none`. A
rule writes a key in kebab case, found as [names](selector.md) are, case aside
and dashes dropped. A block's `ui-data` is the key `uiData`, as a file writes
it, so the two merge.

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

## Lists

`*` makes a list, none or more: `aliases: string*;`. How a rule writes one is
under [Declaration](declaration.md#lists).

```css
@source schema {
  locale {
    id: string;
    aliases: string*;
  }
}
```

## Values

`STRING` and `NUMBER` are literals, as JSON writes them:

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
lacks a value, and otherwise what `auto` gives.

</details>

These types only configure: rules give them values in the [configure
phase](declaration.md#phases), after the builds. Each takes a value of its type.

A literal alone is a default. A required attribute starts with it, filled in on
load and in a node `auto` builds; an optional one starts missing. A number works
as a string does, its literal declaring a `number`, and a boolean literal as any
other literal.

`|` joins types into a union, and an enum joins strings the same way. Rules give
an enum's value as a string, e.g. `severity: "high";`.

`json` holds free-form data no node type describes, so no selector walks into
it. It takes literal JSON, as [declarations](declaration.md) write it, or what a
function gives, e.g. [`from-keys()`](function.md#from-keys). In a schema file, a
property with no `type`, `{}`, is `json` too, and a `null` among a property's
types makes it optional, as `?` does.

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
- [Rule](rule.md)
- [Declaration](declaration.md)
- [Function](function.md)
- [Layer](layer.md)
- [Tree](tree.md)
- [Errors](errors.md)
