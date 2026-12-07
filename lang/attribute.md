# Attribute

> [!WARNING]
>
> Not built yet:
>
> - unions and enums
> - a schema file's `$` types, except `$Mark` and `$Ref`

An attribute is a node's named value. It's declared with its attribute type in
its [node type](schema.md#node-type)'s block. Below, `NAME` is a
[name](sheet.md#names):

```text
<attribute> =
NAME ── : ──┬─ <attribute-type> ──┬────────────────┬─┬── ; ──▶
            │                     ├─ ? ────────────┤ │
            │                     ╰─ <collection> ─╯ │
            ╰─ <defaults> ──┬────────────────┬───────╯
                            ╰─ <collection> ─╯

<attribute-type> =
──┬─┬─ <primitive> ──┬─┬──▶
  ▲ ├─ json ─────────┤ ▼
  │ ├─ <literal> ────┤ │
  │ ├─ <enum> ───────┤ │
  │ ├─ <extension> ──┤ │
  │ ╰─ <cross-link> ─╯ │
  ╰─────── | ──────────╯
```

| Nonterminal    | Defined in                  |
| -------------- | --------------------------- |
| `<collection>` | [Collection](collection.md) |
| `<primitive>`  | [Values](#values)           |
| `<literal>`    | [Values](#values)           |
| `<defaults>`   | [Values](#values)           |
| `<enum>`       | [Values](#values)           |
| `<extension>`  | [Extension](extension.md)   |
| `<cross-link>` | [Cross-link](cross-link.md) |

> [!NOTE]
>
> An attribute type is one of these:
>
> - a data type, as in `string` or a literal
> - a node type: that of a child node or a ref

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

The tree stores each attribute under its key. It leaves out one given `none`.

A rule writes a key in kebab case. It's found as [names](selectors/id.md) are:
by the key in kebab case. So a block's `ui-data` is the key `uiData` as a file
writes it, and the two merge.

Two keys of one kebab case make the name
[ambiguous](errors.md#ambiguous-name), as `apiUrl` and `apiURL` do. Backticks
write one exactly, as in `` `apiURL` ``.

## Optional

Without a multiplier, an attribute is required. It needs a value by the end of
the run. Otherwise the run [fails](errors.md#required-missing) and points to it.
`?` makes it optional, so it takes none or one:

```css
@source schema {
  locale {
    id: string;     /* required */
    dir: string?;   /* optional */
  }
}
```

In a schema file, an optional attribute is one that its `required` leaves out.
`dir` is one in the `locale` node type's JSON Schema above. How `?` meets `auto`
is under [Declaration](declaration.md#auto-none-and-empty).

## Values

`STRING` and `NUMBER` are literals as JSON writes them. But a number takes no
exponent, so `1e3` is a [syntax error](errors.md#syntax-error). The language
transforms one model into another: metadata rather than data. A model's numbers
never need an exponent:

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

<defaults> =
──┬─ <literal> ── , ──┬─ <literal> ─┬──┬──▶
  │                   ▲             ▼  │
  │                   ╰───── , ─────╯  │
  ╰─┬─ STRING ── <literal> ─┬──────────╯
    ▲                       ▼
    ╰────────── , ──────────╯
```

An `integer` takes a number with no fraction, as JSON Schema does. So it takes
`2.0` too, and refuses `2.5`. A `number` takes either.

```css
@source schema {
  badge {
    visible: true;             /* a default */
    size: number | "auto";     /* a union */
    severity: enum(low, high); /* an enum */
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

A `default` is the literal. It's filled in on load where a property in
`required` lacks a value. Otherwise it's what `auto` gives. A family among a
union's types is a `$ref` to it:

```json
"title": { "anyOf": [{ "type": "string" }, { "$ref": "#/$defs/Data" }] }
```

</details>

These types only configure. Rules give them values in the
[configure phase](declaration.md#phases), after the builds. Each takes a value
of its type.

A literal alone is a default. A required attribute starts with it. It's filled
in on load, and in a node that `auto` builds. An optional one starts missing.

A number works as a string does, and its literal declares a `number`. A boolean
literal works as any other literal.

Literals are a collection's default, written as a rule writes them:

- values are a list's default
- entries are a hash's default

`*` or `#` may follow, and a lone literal needs it. A block's collection is
optional, so only `auto` gives the default:

```css
@source schema {
  locale {
    aliases: "en", "en-GB";             /* string*, its default ["en", "en-GB"] */
    codes: "en"*;                       /* string*, its default ["en"] */
    texts: "hi" "Hello", "bye" "Bye";   /* string#, its default { "hi": "Hello", "bye": "Bye" } */
    greets: "hi" "Hello";               /* string#, one entry */
    ranks: 1, "a";                      /* type-mismatch: a number, then a string */
    sizes: 3#;                          /* type-mismatch: hash entries, not a number */
    names: "a", "b"?;                   /* syntax-error: a collection takes no ? */
    tags: mark("a", "b")?;              /* syntax-error: nor a mark's */
  }
}
```

The first literal types the items. So another of a different type is a
[type mismatch](errors.md#type-mismatch), as a rule's would be.

`enum()` lists names as CSS writes keywords. A rule gives one bare, as in
`severity: high;`. A name outside the list is a
[type mismatch](errors.md#type-mismatch):

```text
<enum> =
enum ── ( ──┬─ NAME ─┬── ) ──▶
           ▲        ▼
           ╰── , ───╯
```

`|` joins types into a union. A union may hold a [family](schema.md#family).
Its member is then given with its type, as a `node` attribute takes one
([Extension](extension.md#child-nodes)):

```css
page { title: string | data; }   /* a text, or a member of the data family */
```

`json` holds free-form data that no node type describes, so no selector walks
into it. It takes any JSON value, written in [`json()`](functions/json.md):

- an object or an array
- a string, a number or a boolean
- `json(null)`, JSON's own null

It takes `json()` alone, or a call that reads JSON: `attr()` of a `json`
attribute, or `var()` of a custom attribute holding JSON. A bare literal is a
[type mismatch](errors.md#type-mismatch), and so is a call giving another type.
`json()` around either makes it JSON. `none`, `empty` and `auto` stay bare.
`json(null)` on any attribute but a `json` one is a type mismatch.

`none` isn't JSON's null, since `none` removes the attribute:

```css
badge {
  settings: json({ "rows": 10 });   /* an object */
  settings: json("compact");        /* a string */
  settings: json(attr(name));       /* a text, as JSON */
  settings: json(null);             /* JSON's null */
  settings: "compact";              /* type-mismatch: not JSON */
  settings: attr(name);             /* type-mismatch: a text */
  settings: none;                   /* removes settings */
}
```

In a schema file:

- a property with no `type` is `json` too, as in `{}`
- a `null` among a property's types makes it optional, as `?` does. On a
  `json` property it's a value instead, and `required` alone makes one
  optional
- other types are a union, as in `["string", "number"]`

As in a block, a `type` that names no type is [unknown](errors.md#unknown-name),
as `"strng"` is. So is a `$ref` to no `$def`. An array with no `items` is
`json`:

```text
"typo": { "type": "strng" },              /* unknown-name: did you mean string? */
"lost": { "$ref": "#/$defs/Missing" },    /* unknown-name: no Missing */
"bare": { "type": "array" }               /* json */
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
