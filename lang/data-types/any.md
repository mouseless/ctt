# `any`

`any` holds any value: a string, a number, a boolean or JSON.

## Syntax

```text
any
```

```css
@source schema {
  inline { value: any; }
}
```

<details>
<summary>JSON Schema</summary>

`$Any` is another of the language's own `$` types:

```json
{ "$defs": { "Inline": { "properties": { "value": { "$ref": "#/$defs/$Any" } } } } }
```

`dialect: plain` writes it as `{}`, any JSON.

</details>

## Errors

- [type-mismatch](../errors.md#type-mismatch): a node.
- [unquoted-text](../errors.md#unquoted-text): a bare name
  ([`enum`](enum.md)).

## Description

It holds what `string | number | boolean | json` holds, each as its own type. It
never holds a node:

```css
@source {
  inline#count { value: 10; }                         /* a number */
  inline#title { value: "Order"; }                    /* a text */
  inline#options { value: json({ "rows": 10 }); }     /* JSON */
  inline#badge { value: badge { text: "entity"; } }   /* a type mismatch: a node */
}
```

Read from a tree, an object in it is JSON. A `"$type"` in it is a key like any
other. A tree's `null` is `json(null)` ([Tree](../tree.md)).

An enum's name read into it is held as text ([Enum](enum.md#in-an-any)).

---

**Related:**

- [Attribute](../attribute.md#values)
- [`json`](json.md)
- [Union](union.md)
