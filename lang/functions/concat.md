# `concat()`

`concat()` puts texts or lists in a row, as JavaScript's `String.concat` and
`Array.concat` do.

## Syntax

```text
<concat> =
concat ── ( ──┬── <value> ──┬── ) ──▶
              ▲             ▼
              ╰───── , ─────╯
```

```css
concat("row.", attr(id))
```

## Parameters

- `<value>`: a text or a list, one or more. A none among them is skipped.

## Return value

The arguments in a row. It's a list when any argument is a list, even one of a
single item or an empty one. Otherwise it's one text, and none when every
argument is none. Texts never join side by side without it.

## Errors

- [conversion-in-map](../errors.md#conversion-in-map), as the rules are checked:
  a call in a map rule.
- [call-failed](../errors.md#call-failed), as the rules are checked: a count of
  arguments its syntax doesn't take.

## Description

A source rule and a target rule take it in any value. A map rule never does, as
it only picks and orders what `select()` finds.

A selector takes it in `#(...)` and a computed operand.

> [!NOTE]
>
> JavaScript's `concat` turns a number or a null into text. A string's `concat`
> takes a list as text, too.
>
> Here texts go in, and a call's enum's name as text
> ([Text functions](../function.md#text-functions)). A number goes in by
> [`string()`](string.md), and a none is skipped. Any list makes the result a
> list.

## Examples

```css
concat("row.", attr(id))                              /* "row.Name" */
concat(split("A.B", "."), "C")                        /* "A", "B", "C" */
concat(kebab(attr(base-route)), attr(route-parts))   /* route-parts alone, with no base-route */
concat("{", attr(code), "}")                          /* "{}" with no code */
```

---

**Related:**

- [Function](../function.md)
- [List functions](../function.md#list-functions)
- [`join()`](join.md)
