# `camel()`

`camel()` gives a text in camel case.

## Syntax

```text
<camel> =
camel ── ( ── <value> ── ) ──▶
```

```css
camel("get-users")
camel(attr(id))
```

## Parameters

- `<value>`: a text or a list of texts. A list is converted as every
  [text function](../function.md#text-functions) converts one.

## Return value

The text in camel case. Its words, as [`words()`](words.md) splits them, are
joined. Each is capitalized but the first, which is lowercase. A list gives a
list, and none gives none.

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

## Examples

```css
camel("get-users")   /* "getUsers" */
```

---

**Related:**

- [Function](../function.md)
- [Text functions](../function.md#text-functions)
- [`pascal()`](pascal.md)
- [`words()`](words.md)
