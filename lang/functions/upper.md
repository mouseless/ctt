# `upper()`

`upper()` gives a text with every letter uppercase.

## Syntax

```text
<upper> =
upper ── ( ── <value> ── ) ──▶
```

```css
upper("get-users")
upper(attr(id))
```

## Parameters

- `<value>`: a text, or a list of texts, each converted as every [text
  function](../function.md#text-functions) converts a list.

## Return value

The text with every letter uppercase. It splits nothing, as CSS's
`text-transform` does. A list gives a list, and none gives none.

## Errors

- [type-mismatch](../errors.md#type-mismatch), as the rules are checked: a value
  that isn't a text, or a node.
- [conversion-in-map](../errors.md#conversion-in-map), as the rules are checked:
  a call in a map rule.
- [call-failed](../errors.md#call-failed), as the rules are checked: a count of
  arguments its syntax doesn't take.

## Description

A source rule and a target rule take it in any value. A selector takes it in
`#(...)` and a computed operand. A map rule never does, as it only picks and
orders what `select()` finds.

It departs from CSS's word:

| CSS                         | Here      | Why                      |
| --------------------------- | --------- | ------------------------ |
| `text-transform: uppercase` | `upper()` | a call chain stays short |

## Examples

```css
upper("get-users")   /* "GET-USERS" */
```

---

**Related:**

- [Function](../function.md)
- [Text functions](../function.md#text-functions)
- [`lower()`](lower.md)
- [`constant()`](constant.md)
- [`words()`](words.md)
