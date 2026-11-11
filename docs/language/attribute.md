# Attribute

> [!WARNING]
>
> Not built yet: `any` as a name, unions and enums, `json`, `empty` on a child
> node or `json`, and a schema file's `$` types but `$Mark`.

An attribute is a node's named value, declared in its [kind](schema.md#kind)'s
block with its type. Below, `NAME` is a [name](sheet.md#names):

```text
<attribute> =
──┬─ NAME ─┬── : ── <type> ──┬───────┬── ; ──▶
  ╰─ any ──╯                 ├─ ? ───┤
                             ╰─ * ───╯

<type> =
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

```css
type {
  id: string;
  dir: string?;
  aliases: string*;
  labels: label-set?;

  label-set { any: string; }
}
```

| Multiplier | Means                | As                  |
| ---------- | -------------------- | ------------------- |
| none       | one, required        | `id: string;`       |
| `?`        | none or one          | `dir: string?;`     |
| `*`        | a list, none or more | `aliases: string*;` |

As a name, `any` stands for any key, for key-value objects, as in `label-set`
above; `` `any` `` names the key `any` ([Names](sheet.md#names)).

Each section below shows what a [rule](declaration.md) can give that type.

A required attribute needs a value by the end of the run, or the run
[fails](errors.md#required-missing), pointing to it.

A rule whose selector names a kind, `type#order`, may give only that kind's
attributes; any other is a [build error](errors.md#unknown-attribute). One
naming no kind, `#order` or `*`, gives each attribute only to the nodes whose
kind has it and skips the rest, as CSS ignores a property that doesn't apply.
Its value must suit every kind that has the attribute, or it's a [type
mismatch](errors.md#type-mismatch), and `empty` gives each node its own kind's
empty value.

### Example

```css
@source tree {
  "types": [{ "id": "Order" }]
}

@source {
  type#order {
    dir: "sales";
    aliases: "Purchase";
    labels: { en: "Order"; fr: "Commande"; }
  }
}
```

The tree stores each attribute under its key, and leaves out one given `none`. A
rule writes a key in kebab case, found as [names](selector.md) are, case aside
and dashes dropped. A block's `ui-data` is the key `uiData`, as a file writes
it, so the two merge. A key under `any` is data, kept as the tree holds it, e.g.
`Order` or `en-US`.

<details>
<summary>JSON Schema</summary>

The `type` kind above, in a [schema file](schema.md#json-schema):

```json
{
  "$defs": {
    "Type": {
      "properties": {
        "id": { "type": "string" },
        "dir": { "type": "string" },
        "aliases": { "type": "array", "items": { "type": "string" } },
        "labels": { "$ref": "#/$defs/Type/$defs/LabelSet" }
      },
      "required": ["id"],
      "$defs": {
        "LabelSet": { "additionalProperties": { "type": "string" } }
      }
    }
  }
}
```

</details>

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
type {
  visible: true;             /* a default */
  size: number | "auto";     /* a union */
  severity: "low" | "high";  /* an enum */
  settings: json?;           /* any JSON */
}
```

These types only configure: rules give them values in the [configure
phase](declaration.md#phases), after the builds. Each takes a value of its type,
`auto` or `none`.

A literal alone is a default. A required attribute starts with it, filled in on
load; an optional one starts missing, and `auto` gives it. `auto` gives a value
only to a node lacking one, and `none` clears any attribute:

| Declared      | On load | `auto` when missing | Missing at the end    |
| ------------- | ------- | ------------------- | --------------------- |
| `x: string;`  | missing | nothing             | an error              |
| `x: string?;` | missing | makes it required   | an error after `auto` |
| `x: "a";`     | `"a"`   | gives `"a"`         | an error              |
| `x: "a"?;`    | missing | gives `"a"`         | fine                  |

A number works as a string does, its literal declaring a `number`, and a boolean
literal as any other literal: `auto` gives `hidden: false;` its `false`. A
`none` after an `auto` cancels what the `auto` asked for.

`empty` gives an attribute its type's empty value: `0` to a number, `""` to a
string, `[]` to a list of any type, refs too, and `{}` to a child node or
`json`. A boolean, an enum, a union and a single ref have none, so `empty` on
one is an [error](errors.md#type-mismatch):

```css
type#order {
  dir: empty;        /* "" */
  aliases: empty;    /* [] */
  labels: empty;     /* {} */
  settings: empty;   /* {} */
}
```

`|` joins types into a union, and an enum joins strings the same way. Rules give
an enum's value as a string, e.g. `severity: "high";`.

`json` takes literal JSON, as [declarations](declaration.md) write it, or what a
function gives, e.g. [`from-keys()`](function.md#from-keys). In a schema file, a
property with no `type`, `{}`, is `json` too, and a `null` among a property's
types makes it optional, as `?` does.

### Example

```css
@source tree {
  "types": [{ "id": "Order" }]
}

@source {
  type#order {
    size: "auto";
    severity: "high";
    settings: { "pageSize": 10 };
  }
}
```

The tree stores a value as it is, and `json` as written.

<details>
<summary>JSON Schema</summary>

```json
{
  "$defs": {
    "Type": {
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

## Lists

A single value's last write wins ([Layer](layer.md)), but a list is a set: each
rule adds to it, in order, and a value given twice is kept once.
[`exclude()`](function.md#exclude) takes values out, and `empty` empties the
list, so `empty` then a value replaces it. `none` removes the list. A list's
default is always empty, so `auto` gives `[]`.

A list is required only where a schema file's `required` lists it, and then
starts as `[]`; a block's never is, so it's missing until a rule adds to it.

```css
@source {
  type { aliases: "Purchase"; }             /* add */
  type { aliases: "Sale", "Purchase"; }     /* add; Purchase kept once */
  type { aliases: exclude("Sale"); }        /* take out */
  type#money { aliases: empty; }            /* empty */
  type#money { aliases: "Cash"; }           /* then add */
}
```

In a schema file, a list is an array of `items`, as the
`type` kind's JSON Schema above shows; in the tree, an array, e.g.
`"aliases": ["Purchase"]`.

---

**Related:**

- [Schema](schema.md)
- [Extension](extension.md)
- [Cross-link](cross-link.md)
- [Rule](rule.md)
- [Layer](layer.md)
- [Tree](tree.md)
- [Errors](errors.md)
