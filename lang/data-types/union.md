# Union

> [!WARNING]
>
> Not built yet: a union holding a node type, `node`, `any` or a family, as in
> `content: label | button;` and `title: string | label;`; one holding a mark,
> a ref or a relation.

A union holds a value of any of its types, as TypeScript's union does.

## Syntax

```text
<attribute-type> =
──┬─ <literal> ──────────────┬──▶
  ╰─┬─┬─ <primitive> ──┬─┬───╯
    ▲ ├─ json ─────────┤ ▼
    │ ├─ <enum> ───────┤ │
    │ ├─ <extension> ──┤ │
    │ ╰─ <cross-link> ─╯ │
    ╰─────── | ──────────╯
```

| Nonterminal    | Defined in                          |
| -------------- | ----------------------------------- |
| `<primitive>`  | [Attribute](../attribute.md#values) |
| `<literal>`    | [Literal](literal.md)               |
| `<enum>`       | [`enum()`](enum.md)                 |
| `<extension>`  | [Extension](../extension.md)        |
| `<cross-link>` | [Cross-link](../cross-link.md)      |

```css
@source schema {
  badge {
    size: number | enum(unset);  /* a union */
  }
}
```

<details>
<summary>JSON Schema</summary>

```json
"size": { "anyOf": [{ "type": "number" }, { "enum": ["unset"] }] }
```

</details>

## Errors

- [invalid-type](../errors.md#invalid-type): a literal among its types, a type
  twice, or a second `enum()`.
- [type-mismatch](../errors.md#type-mismatch): `empty`, as a union has no empty
  value.
- [not-supported](../errors.md#not-supported): a node type, `node`, `any`, a
  family, a mark, a ref or a relation among its types.

## Description

`|` joins types into a union. A union holds values: primitives, enums and
`json`, as in `size: number | enum(unset);`.

> [!NOTE]
>
> [`json`](json.md) is a type as any other. It takes `json()`, and a string
> takes a quoted text, so each value goes to its own type. On
> `settings: json | string;`:
>
> ```css
> badge { settings: "compact"; }              /* a string */
> badge { settings: json("compact"); }        /* JSON: a JSON string */
> badge { settings: json({ "rows": 10 }); }   /* JSON: an object */
> ```
>
> A call reading the attribute may give JSON or a text. So it fits only what
> takes both: `attr(settings)` fits another `json | string`, never a `string`
> or a `json` alone. Each is a [type mismatch](../errors.md#type-mismatch).

A union may hold a [family](../schema.md#family) too. Its member is then given
with its type, as a `node` attribute takes one
([Extension](../extension.md#child-nodes)):

```css
page { title: string | data; }   /* a text, or a member of the data family */
```

A value fits a union when it fits one of its types. So
`enum(low, high) | number` takes `low` and `3`.

A union joins types, never a [literal](literal.md). A literal is a default, and
a union takes none. A fixed value is an enum's name instead:

```css
@source schema {
  badge {
    size: number | enum(unset);   /* a number, or the name unset */
    width: number | "unset";      /* invalid-type: a literal is a default */
  }
}

@source {
  badge { size: unset; }   /* "unset" */
  badge { size: 3; }
}
```

> [!TIP]
>
> A name spelled as a keyword, as `auto`, takes backticks, in the list and in a
> rule ([`enum()`](enum.md)): ``size: number | enum(`auto`);`` is given
> ``size: `auto`;``.

A union starts missing, as a block declares no default for it. A schema file's
`default` gives one. `auto` gives its default, else asks for one. `none`
removes it ([Declaration](../declaration.md#auto-none-and-empty)).

`?`, `*` and `#` follow the whole union. So `number | enum(unset)?` is optional,
and `number | enum(unset)*` is a list whose items are either.

A type twice, as in `string | string`, is an
[invalid type](../errors.md#invalid-type), as an enum's name twice is. So is a
second `enum()`, whose names belong in the first.

### In a schema file

A `type` list is a union, as in `["string", "number"]`. A family among a
union's types is a `$ref` to it:

```json
"title": { "anyOf": [{ "type": "string" }, { "$ref": "#/$defs/Data" }] }
```

## Examples

```css
@source tree {
  "badges": [
    {
      "id": "New",
      "size": "unset"
    }
  ]
}
```

---

**Related:**

- [Attribute](../attribute.md#values)
- [Literal](literal.md)
- [`enum()`](enum.md)
- [Family](../schema.md#family)
