# `kebab()`

`kebab()` gives a text in kebab case.

## Syntax

```text
<kebab> =
kebab ── ( ── <value> ── ) ──▶
```

```css
kebab("GetUsers")
kebab(attr(id))
```

## Parameters

- `<value>`: a text, or a list of texts, each converted as every [text
  function](../function.md#text-functions) converts a list.

## Return value

The text in kebab case: its words, as [`words()`](words.md) splits them,
lowercase, joined by `-`. A list gives a list, and none gives none.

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
kebab("GetUsers")   /* "get-users" */
```

---

**Related:**

- [Function](../function.md)
- [Text functions](../function.md#text-functions)
- [`snake()`](snake.md)
- [`constant()`](constant.md)
- [`words()`](words.md)
