# `json()`

`json()` gives a JSON value, for an attribute typed `json`.

## Syntax

```text
<json> =
json ── ( ──┬─ JSON-VALUE ─┬── ) ──▶
            ╰─ <call> ─────╯
```

```css
json({ "rows": 10 })
json([1, 2, 3])
json("compact")
json(null)
json(attr(aliases))
```

## Parameters

- `JSON-VALUE`: any JSON value, written as JSON writes it: an object, an array,
  a string, a number, `true`, `false` or `null`.
- `<call>`: a call whose value becomes JSON.

## Return value

The JSON value. For a call, what it gives as JSON:

- a text, a number or a boolean as itself
- an [enum](../data-types/enum.md)'s name as a string
- a list as an array
- a hash as an object

## Errors

- [invalid-json](../errors.md#invalid-json), as the sheets are read: JSON that
  isn't valid. It points at the call. Nothing inside it, two values or a bare
  word are invalid too.
- [type-mismatch](../errors.md#type-mismatch), as the rules are checked: a call
  that gives a node, or `json()` given to an attribute not typed `json`.

## Description

The JSON is strict, as RFC 8259 has it, and a JSON parser reads it. So it takes
no comment, no trailing comma and no call inside it:

```css
json({ "rows": 10, })              /* invalid-json: a trailing comma */
json({ "title": attr(name) })      /* invalid-json: no call inside */
json({ "rows": 10 /* page */ })    /* invalid-json: no comment */
```

A `json` attribute holds free-form data that no node type describes. It's a
value, as a primitive is ([Attribute](../attribute.md#values)). So no node is
read as JSON, and none is built from it. A node is copied by a block that names
each attribute:

```css
method { require-user: json(attr(require-user of attr(type))); }   /* type-mismatch */
method {
  require-user: {
    claims: attr(claims of attr(require-user of attr(type)));
  }
}
```

## Examples

```css
@source schema {
  badge {
    aliases: string*;
    settings: json?;
    plugins: json*;
  }
}

@source {
  badge#plain { settings: json({ "rows": 10 }); }
  badge#compact { settings: json("compact"); }
  badge#empty { settings: json(null); }            /* JSON's null, held */
  badge#listed { settings: json(attr(aliases)); }  /* an array of its aliases */
  badge { plugins: json({ "name": "auth" }), json({ "name": "cache" }); }
}
```

---

**Related:**

- [Function](../function.md)
- [Attribute](../attribute.md)
- [`json`](../data-types/json.md)
- [Declaration](../declaration.md)
- [`var()`](var.md)
