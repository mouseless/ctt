# Attribute

> [!WARNING]
>
> Not built yet: `any` as a name, unions and enums, `json`, `empty` on `json`,
> and a schema file's `$` types but `$Mark` and `$Ref`.

An attribute is a node's named value, declared in its
[node type](schema.md#node-type)'s block with its attribute type. Below, `NAME`
is a [name](sheet.md#names):

```text
<attribute> =
──┬─ NAME ─┬── : ── <attribute-type> ──┬───────┬── ; ──▶
  ╰─ any ──╯                           ├─ ? ───┤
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
> CSS has two kinds of type: an element type, which a type selector names, and a
> data type, such as `<length>`, which a value has. It needs no word for both,
> as a property never holds an element.
>
> An attribute can hold a node, so the language adds one: an attribute type is a
> data type for a value, e.g. `string` or a literal, or a node type for a node,
> a child node's or a ref's. Where plain "type" could mean either, the docs say
> which.

```css
locale {
  id: string;
  dir: string?;
  aliases: string*;
  labels: label-set?;

  label-set { any: string; }
}
```

| Multiplier         | Means                         | As                      |
| ------------------ | ----------------------------- | ----------------------- |
| none               | one, required                 | `id: string;`           |
| `?`                | none or one                   | `dir: string?;`         |
| `*` on values      | a list, none or more          | `aliases: string*;`     |
| `*` on child nodes | a map by ID, none or more     | `tags: tag*;`           |
| `*` on refs        | a map by ref ID, none or more | `keys: ref(property)*;` |
| `*` on relations   | a map by ref ID, none or more | `parts: rel(part)*;`    |

> [!WARNING]
>
> `*` makes a list or a map by what it holds. Values, a primitive's or a mark's,
> make a [list](#lists): its last write wins, and `append()` adds to it. Nodes,
> a [child node](declaration.md#a-list-of-child-nodes)'s, an `any`'s, a
> [ref](cross-link.md#references)'s or a [relation](cross-link.md#relations)'s,
> make an ordered map keyed by ID: each node once, a node given twice kept once,
> and each rule adds or renews its entries.

As a name, `any` stands for any key, for key-value objects, as in `label-set`
above; `` `any` `` names the key `any` ([Names](sheet.md#names)).

Each section below shows what a [rule](declaration.md) can give each type.

A required attribute needs a value by the end of the run, or the run
[fails](errors.md#required-missing), pointing to it.

A rule whose selector names a node type, `locale#en-us`, may give only that
type's attributes; any other is a [build error](errors.md#unknown-attribute).

One naming no type, `#en-us` or `*`, gives each attribute only to the nodes
whose type has it and skips the rest, as CSS ignores a property that doesn't
apply. Its value must suit every node type that has the attribute, or it's a
[type mismatch](errors.md#type-mismatch), and `empty` gives each node its own
type's empty value.

### Example

```css
@source tree {
  "locales": [{ "id": "ar-EG" }]
}

@source {
  locale#ar-eg {
    dir: "rtl";
    aliases: "ar";
    labels: { order: "طلب"; cancel: "إلغاء"; }
  }
}
```

The tree stores each attribute under its key, and leaves out one given `none`. A
rule writes a key in kebab case, found as [names](selector.md) are, case aside
and dashes dropped. A block's `ui-data` is the key `uiData`, as a file writes
it, so the two merge. A key under `any` is data, kept as the tree holds it, e.g.
`order` or `OrderLine`.

<details>
<summary>JSON Schema</summary>

The `locale` node type above, in a [schema file](schema.md#json-schema):

```json
{
  "$defs": {
    "Locale": {
      "properties": {
        "id": { "type": "string" },
        "dir": { "type": "string" },
        "aliases": { "type": "array", "items": { "type": "string" } },
        "labels": { "$ref": "#/$defs/Locale/$defs/LabelSet" }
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
badge {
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
load and in a node `auto` builds; an optional one starts missing, and `auto`
gives it. `auto` gives a value only to a node lacking one, and `none` clears any
attribute:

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
string, `[]` to a list of any type, refs too, `{}` to `json`, and an empty node,
as a `{}` block builds, to a child node. A boolean, an enum, a union and a
single ref have none, so `empty` on one is an [error](errors.md#type-mismatch):

```css
locale#ar-eg {
  dir: empty;        /* "" */
  aliases: empty;    /* [] */
  labels: empty;     /* {} */
}

badge { settings: empty; }   /* {} */
```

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
  "badges": [{ "id": "New" }]
}

@source {
  badge#new {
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

## Lists

A list's last write wins, as a single value's does ([Layer](layer.md)): a rule's
values replace it, in the order written, a value given twice kept twice, as a
list is a list, not a set. [`append()`](function.md#append) adds values at the
end instead, [`remove()`](function.md#remove) takes every match out, and `empty`
empties the list. `none` removes the list. A list's default is always empty, so
`auto` gives `[]`.

A list is required only where a schema file's `required` lists it, and then
starts as `[]`; a block's never is, so it's missing until a rule gives it.

```css
@source {
  locale { aliases: "en"; }                  /* replace */
  locale { aliases: "en-GB", "en", "en"; }   /* replace: the last write wins, en twice */
  locale { aliases: append("en-AU"); }       /* add at the end */
  locale { aliases: remove("en"); }          /* take out, every match */
  locale#en-us { aliases: empty; }           /* empty */
  locale#en-us { aliases: append("us"); }    /* then add */
}
```

In a schema file, a list is an array of `items`, as the `locale` node type's
JSON Schema above shows; in the tree, an array, e.g. `"aliases": ["en"]`.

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
