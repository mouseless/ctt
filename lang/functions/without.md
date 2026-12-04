# `without()`

`without()` gives the rest of a list.

## Syntax

```text
<without> =
without ── ( ── <value> ──┬── , ── <value> ──┬── ) ──▶
                          ▲                  ▼
                          ╰──────────────────╯
```

```css
without(list, items...)
```

## Parameters

- `list`: the list.
- `items`: one or more items to leave out.

## Return value

The rest of the list, in order.

## Errors

- [call-failed](../errors.md#call-failed), as the rules are checked: a count of
  arguments its syntax doesn't take.

## Description

A source rule and a target rule take it in any value. A map rule takes it around
`select()`, as it keeps the items found as they are.

## Examples

```css
without(split("A.B", "."), "A")   /* "B" */
```

---

**Related:**

- [Function](../function.md)
- [List functions](../function.md#list-functions)
- [`distinct()`](distinct.md)
- [`without-words()`](without-words.md)
