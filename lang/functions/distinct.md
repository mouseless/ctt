# `distinct()`

`distinct()` keeps each value of a list once, as JavaScript's `new Set()` does.

## Syntax

```text
<distinct> =
distinct ── ( ── <value> ── ) ──▶
```

```css
distinct(list)
```

## Parameters

- `list`: the list.

## Return value

The list with each value once, where it first stands.

## Errors

- [call-failed](../errors.md#call-failed), as the rules are checked: a count of
  arguments its syntax doesn't take.

## Description

A source rule and a target rule take it in any value. A map rule takes it around
`select()`, as it keeps the items found as they are.

## Examples

```css
distinct(split("A.B.A", "."))   /* "A", "B" */
```

---

**Related:**

- [Function](../function.md)
- [List functions](../function.md#list-functions)
- [`without()`](without.md)
