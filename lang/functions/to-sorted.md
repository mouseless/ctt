# `to-sorted()`

`to-sorted()` gives a list in its keys' order, as JavaScript's `toSorted()`
does.

## Syntax

```text
<to-sorted> =
to-sorted ── ( ── <value> ── , ── <value> ── ) ──▶
```

```css
to-sorted(list, key)
```

## Parameters

- `list`: the list.
- `key`: read once per item, which [`item()`](item.md) gives.

## Return value

The list in its keys' order, ascending. Numbers compare as numbers and texts by
character. Items with equal keys keep their order, and an item whose key is none
goes last.

## Errors

- [call-failed](../errors.md#call-failed): a list mixing numbers and texts.
- [call-failed](../errors.md#call-failed), as the rules are checked: a list or
  keys that are JSON or an enum's names, or keys that are booleans, which have
  no order.
- [call-failed](../errors.md#call-failed), as the rule runs: a key that is a
  node, or a boolean its type didn't tell.
- [call-failed](../errors.md#call-failed), as the rules are checked: a count of
  arguments its syntax doesn't take.

## Description

A source rule and a target rule take it in any value. A map rule takes it around
`select()`, as it keeps the items found as they are.

`concat()` around a key gives an [enum](../data-types/enum.md)'s name as text,
so the items sort by name, as in
`to-sorted(select(> badge), concat(attr(severity of item())))`.

> [!NOTE]
>
> JavaScript's `toSorted()` compares items as text unless a compare function is
> given, so `10` comes before `9`. Here a key is read per item, and numbers
> compare as numbers. Keys that mix numbers and texts
> [fail](../errors.md#call-failed) instead of comparing as text.

## Examples

```css
to-sorted(split("b.c.a", "."), item())                                     /* "a", "b", "c" */
to-sorted(select(> property), attr(order of attr(ui-data of item()), 0))   /* -10 first, the rest as they stand */
to-sorted(select(> property), attr(order of attr(ui-data of item())))      /* those without an order last */
```

---

**Related:**

- [Function](../function.md)
- [List functions](../function.md#list-functions)
- [`item()`](item.md)
- [`sort()`](sort.md)
