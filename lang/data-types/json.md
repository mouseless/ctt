# `json`

`json` holds free-form data that no node type describes, any JSON value.

## Syntax

```text
json
```

```css
@source schema {
  parent {
    data: json;
    optional: json?;
    listed: json*;
    hashed: json#;
  }
}
```

<details>
<summary>JSON Schema</summary>

```json
"settings": {
  "type": ["object", "array", "string", "number", "boolean", "null"]
}
```

</details>

## Errors

- [type-mismatch](../errors.md#type-mismatch): a bare literal, or a call giving
  another type: `'data' takes JSON, not a string; write json("compact")`. Or
  `json()` on an attribute of another type: `'note' takes a string, not JSON`.

## Description

`json` holds free-form data that no node type describes, so no selector walks
into it. It takes any JSON value, written in [`json()`](../functions/json.md):

- an object or an array
- a string, a number or a boolean
- `json(null)`, JSON's own null

It takes `json()` alone, or a call that reads JSON: `attr()` of a `json`
attribute, or `var()` of a custom attribute holding JSON. A bare literal is a
[type mismatch](../errors.md#type-mismatch), and so is a call giving another
type. `json()` around either makes it JSON. `none`, `empty` and `auto` stay
bare. `json(null)` on any attribute but a `json` one is a type mismatch.

`empty` gives `{}` ([Declaration](../declaration.md#auto-none-and-empty)).

A later rule replaces the value whole. An object's keys never merge with the
ones it had, and any JSON value replaces any other.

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

[Collection](../collection.md#json) has a list and a hash of `json`.

### Matchers

A `json` attribute takes `=` alone, and a list of `json` takes `~=`. Its operand
is [`json()`](../functions/json.md) or a call that reads JSON. It compares
whole values, as JSON has them: an object's key order doesn't count, an array's
does. Any other matcher is a [type mismatch](../errors.md#type-mismatch), and
so is a bare literal:

```css
badge[settings=json(null)]                 /* a held null */
badge[settings=json({ "rows": 10 })]       /* that object, its keys in any order */
badge[plugins~=json({ "name": "auth" })]   /* a list holding it */
badge[settings="compact"]                  /* error: not JSON */
badge[settings^=json("c")]                 /* error: ^= compares text */
```

`[x=none]` matches a missing one alone, since `json(null)` is a value.
`[x=empty]` matches `json({})` ([`:attr()`](../selectors/attr.md#matchers)).

### In a schema file

- a property with no `type` is `json` too, as in `{}`
- a `null` among its types is a value, not optional, and `required` alone
  makes one optional
- an array with no `items` is `json`

```text
"bare": { "type": "array" }               /* json */
```

## Examples

```css
@source tree {
  "parents": [
    { "id": "Object", "data": { "pageSize": 10, "nested": { "rows": [1, 2] } } },
    { "id": "Array", "data": [1, "a", true, { "b": 2 }] },
    { "id": "Text", "data": "compact" },
    { "id": "Number", "data": 2.5 },
    { "id": "Boolean", "data": false },
    { "id": "Null", "data": null, "optional": null },
    { "id": "NullInside", "data": { "a": null } },
    { "id": "Listed", "data": {}, "listed": [{ "a": 1 }, [1, 2], null, "x"] },
    { "id": "Hashed", "data": {}, "hashed": { "x": { "a": 1 }, "y": null } },
    { "id": "Missing", "data": [] }
  ]
}
```

```css
@source {
  parent {
    replaced: json({ "b": 3 });   /* whole: a is gone, never merged */
    retyped: json("text");        /* any JSON value replaces any other */
    cleared: none;                /* none removes, where json(null) holds a value */
    required-data: json(null);    /* JSON's null fills a required one */
    tree-replaced: json({ "c": 3 });   /* the tree's is replaced whole too */
  }
}
```

```css
@source {
  parent { data: "compact"; }    /* a bare literal: a json attribute takes json() */
  parent { data: 10; }
  parent { data: attr(note); }   /* a call giving a text */
  parent { note: json("x"); }    /* json() on a text attribute */
}
```

```text
main.ctts:2:18: error: 'data' takes JSON, not a string; write json("compact") [type-mismatch]
main.ctts:3:18: error: 'data' takes JSON, not a number; write json(10) [type-mismatch]
main.ctts:4:18: error: 'data' takes JSON, not a string; write json(attr(note)) [type-mismatch]
main.ctts:5:18: error: 'note' takes a string, not JSON [type-mismatch]
```

---

**Related:**

- [Attribute](../attribute.md#values)
- [`json()`](../functions/json.md)
- [Collection](../collection.md#json)
