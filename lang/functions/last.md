# `last()`

`last()` gives a list's last item.

## Syntax

```text
<last> =
last ── ( ── <value> ──┬─────────────────┬── ) ──▶
                       ╰─ , ── <value> ──╯
```

```css
last(list)
last(list, default)
```

## Parameters

- `list`: the list.
- `default`: optional, given when the list is empty. Without one, it's none.

## Return value

The list's last item. When the list is empty, it gives the default, or none
without one.

## Errors

- [call-failed](../errors.md#call-failed), as the rules are checked: a count of
  arguments its syntax doesn't take.

## Description

A source rule and a target rule take it in any value. A map rule takes it around
`select()`, as it keeps the items found as they are.

## Examples

```css
last(split("A.B", "."))         /* "B" */
last(attr(aliases), "none")     /* "none" when there's no alias */
```

---

**Related:**

- [Function](../function.md)
- [List functions](../function.md#list-functions)
- [`first()`](first.md)
