# `nth()`

`nth()` gives a list's nth item.

## Syntax

```text
<nth> =
nth ── ( ── <value> ── , ── <value> ── ) ──▶
```

```css
nth(list, n)
```

## Parameters

- `list`: the list.
- `n`: the position, counting from 1.

## Return value

The list's nth item, none past its end.

## Errors

- [call-failed](../errors.md#call-failed), as the rules are checked: a count of
  arguments its syntax doesn't take.
- [syntax-error](../errors.md#syntax-error): a written position that isn't a
  whole number from 1, as `0`, `1.5` or `"a"`.
- [call-failed](../errors.md#call-failed), as the rule runs: a computed
  position that isn't a whole number from 1. A position of none gives none.

## Description

A source rule and a target rule take it in any value. A map rule takes it around
`select()`, as it keeps the items found as they are.

## Examples

```css
nth(split("A.B.C", "."), 2)   /* "B" */
```

---

**Related:**

- [Function](../function.md)
- [List functions](../function.md#list-functions)
- [`first()`](first.md)
- [`last()`](last.md)
