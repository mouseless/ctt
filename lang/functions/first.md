# `first()`

`first()` gives a list's first item.

## Syntax

```text
<first> =
first ── ( ── <value> ──┬─────────────────┬── ) ──▶
                        ╰─ , ── <value> ──╯
```

```css
first(list)
first(list, default)
```

## Parameters

- `list`: the list.
- `default`: optional, given when the list is empty. Without one, it's none.

## Return value

The list's first item. When the list is empty, it gives the default, or none
without one.

## Errors

- [call-failed](../errors.md#call-failed), as the rules are checked: a count of
  arguments its syntax doesn't take.

## Description

Where one value is expected, a list gives its one item, or none when it's
empty. More items [fail](../errors.md#too-many-values), as C#'s
`SingleOrDefault()` does. `first()` takes one of many.

A source rule and a target rule take it in any value. A map rule takes it around
`select()`, as it keeps the items found as they are.

## Examples

```css
first(split("A.B", "."))            /* "A" */
first(attr(aliases), attr(id))      /* its first alias, or its ID without any */
first(select(> property#name),
      first(select(> property)))    /* the default a call too */
```

---

**Related:**

- [Function](../function.md)
- [List functions](../function.md#list-functions)
- [`last()`](last.md)
- [`nth()`](nth.md)
