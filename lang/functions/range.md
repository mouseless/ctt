# `range()`

`range()` gives the whole numbers from one to another, both included.

## Syntax

```text
<range> =
range ── ( ── <value> ── , ── <value> ── ) ──▶
```

```css
range(from, to)
```

## Parameters

- `from`: the first number, a whole number.
- `to`: the last number, a whole number.

## Return value

A list of the whole numbers from `from` up to `to`, as Sass's `from 1 through 5`
counts. A `to` below `from` gives an empty list. None gives none.

## Errors

- [call-failed](../errors.md#call-failed), as the rules are checked: a count of
  arguments its syntax doesn't take.
- [call-failed](../errors.md#call-failed), as the rule runs: a value that isn't
  a whole number, as `1.5` or `"a"`.
- [value-in-map](../errors.md#value-in-map), as the rules are checked: a call in
  a map rule.

## Description

A source rule and a target rule take it in any value. A map rule never does, as
it only gives what `select()` finds.

As a call before a type gives a node per key, and a key is a text, it builds
nodes through [`string()`](string.md): `string(range(1, 3)) slot` is a slot per
number, keyed `"1"`, `"2"` and `"3"`.

## Examples

```css
range(1, 3)                          /* 1, 2, 3 */
range(1, var(--count))               /* 1 up to the count */
slots: string(range(1, 3)) slot;     /* three slots, keyed "1", "2", "3" */
```

---

**Related:**

- [Function](../function.md)
- [List functions](../function.md#list-functions)
- [`nth()`](nth.md)
- [`string()`](string.md)
