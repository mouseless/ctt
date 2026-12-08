# Attribute

> [!WARNING]
>
> Not built yet:
>
> - a union holding a node type, `node`, `any`, a family, a mark, a ref or a
>   relation ([Union](data-types/union.md))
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
──┬─ <literal> ──────────────┬──▶
  ╰─┬─┬─ <primitive> ──┬─┬───╯
    ▲ ├─ json ─────────┤ ▼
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
`dir` is one in the `locale` node type's JSON Schema above. A `null` among a
property's types makes it optional too, as `?` does, except on a
[`json`](data-types/json.md) property. How `?` meets `auto` is under
[Declaration](declaration.md#auto-none-and-empty).

## Values

An attribute's data type says what value it takes. Each data type has a page of
its own with its syntax, errors and examples.

These types only configure. Rules give them values in the
[configure phase](declaration.md#phases), after the builds. Each takes a value
of its type.

An enum and a union are values, as a primitive is. Where a page says a
primitive, it means them too.

```css
@source schema {
  badge {
    visible: true;               /* a default */
    size: number | enum(unset);  /* a union */
    severity: enum(low, high);   /* an enum */
    settings: json?;             /* any JSON */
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
        "size": { "anyOf": [{ "type": "number" }, { "enum": ["unset"] }] },
        "severity": { "enum": ["low", "high"] },
        "settings": {
          "type": ["object", "array", "string", "number", "boolean", "null"]
        }
      }
    }
  }
}
```

</details>

### Primitives

```text
<primitive> =
──┬─ string ──┬──▶
  ├─ number ──┤
  ├─ integer ─┤
  ╰─ boolean ─╯
```

| Data type                                 | Holds                     |
| ----------------------------------------- | ------------------------- |
| [`boolean`](data-types/boolean.md)        | `true` or `false`         |
| [`integer`](data-types/number.md#integer) | a number with no fraction |
| [`number`](data-types/number.md)          | a number                  |
| [`string`](data-types/string.md)          | a text                    |

### Fixed values

| Data type                        | Holds                           |
| -------------------------------- | ------------------------------- |
| [`enum()`](data-types/enum.md)   | one of its names                |
| [Literal](data-types/literal.md) | one value, or a block's default |

### JSON

| Data type                    | Holds                               |
| ---------------------------- | ----------------------------------- |
| [`json`](data-types/json.md) | any JSON value, written in `json()` |

### Unions

| Data type                    | Holds                       |
| ---------------------------- | --------------------------- |
| [Union](data-types/union.md) | a value of any of its types |

### In a schema file

As in a block, a `type` that names no type is [unknown](errors.md#unknown-name),
as `"strng"` is. So is a `$ref` to no `$def`:

```text
"typo": { "type": "strng" },              /* unknown-name: did you mean string? */
"lost": { "$ref": "#/$defs/Missing" }     /* unknown-name: no Missing */
```

### Example

```css
@source tree {
  "badges": [
    {
      "id": "New",
      "size": "unset",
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
