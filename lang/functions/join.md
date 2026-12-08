# `join()`

`join()` makes one text of a list.

## Syntax

```text
<join> =
join ── ( ── <value> ──┬─────────────────┬── ) ──▶
                       ╰─ , ── <value> ──╯
```

```css
join(list)
join(list, separator)
```

## Parameters

- `list`: the list.
- `separator`: optional, put between its items. Left out, it's `","`, as
  JavaScript's `join` has it.

## Return value

One text, with the separator between the list's items.

## Errors

- [conversion-in-map](../errors.md#conversion-in-map), as the rules are checked:
  a call in a map rule.
- [call-failed](../errors.md#call-failed), as the rules are checked: a count of
  arguments its syntax doesn't take.

## Description

A source rule and a target rule take it in any value. A map rule never does, as
it only picks and orders what `select()` finds.

> [!NOTE]
>
> JavaScript's `join` turns each item into text, and a null into `""`. Here
> texts go in, and a call's enum's name as text
> ([Text functions](../function.md#text-functions)). A number goes in by
> [`string()`](string.md). A none is skipped, so no separator stands for it.

## Examples

```css
join(split("A.B", "."), "/")   /* "A/B" */
join(split("A.B", "."), "")    /* "AB" */
join(words("GetUsers"))        /* "Get,Users" */
```

---

**Related:**

- [Function](../function.md)
- [List functions](../function.md#list-functions)
- [`split()`](split.md)
- [`concat()`](concat.md)
