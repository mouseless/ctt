# `string()`

`string()` gives a number or a boolean as text, where a text goes.

## Syntax

```text
<string> =
string ── ( ── <value> ── ) ──▶
```

```css
string(attr(rank))
concat("row-", string(attr(rank)))
```

## Parameters

- `<value>`: a number, a boolean, a text, an [enum](../data-types/enum.md)'s
  name, or a list of them.

## Return value

The value as text. A number is written as a sheet writes it, at its shortest:
`3`, `-1.5`, and `2` for `2.0`. A boolean is `"true"` or `"false"`. A text is
itself, and an enum's name is as the tree spells it. A list gives a list, item
by item, and none gives none.

## Errors

- [type-mismatch](../errors.md#type-mismatch), as the rules are checked: JSON,
  a node or a hash.
- [conversion-in-map](../errors.md#conversion-in-map), as the rules are checked:
  a call in a map rule.
- [call-failed](../errors.md#call-failed), as the rules are checked: a count of
  arguments its syntax doesn't take.

## Description

A number or a boolean is never given as text by itself. A text attribute, a text
function, `concat()`, `join()`, a hash entry's key, `#(...)` and an operand
against a text each refuse one as a [type mismatch](../errors.md#type-mismatch).

A call's message names `string()`. An enum's name needs no call, as it's given
as text already ([Text functions](../function.md#text-functions)).

A source rule and a target rule take it in any value. A selector takes it in
`#(...)` and a computed operand. A map rule never does, as it only picks and
orders what `select()` finds.

> [!NOTE]
>
> JavaScript's `String()` turns any value into text, and `+` does so by itself.
> Here a number goes in by `string()` alone, so a misread attribute stays an
> error.

## Examples

```css
class { title: string(attr(rank)); }                 /* "3" */
class { title: concat("row-", string(attr(rank))); } /* "row-3" */
class { title: concat("row-", attr(rank)); }         /* type-mismatch: a number */
class { aliases: string(attr(ranks)); }              /* "1", "2" */
```

---

**Related:**

- [Function](../function.md)
- [`string`](../data-types/string.md)
- [`number`](../data-types/number.md)
- [`concat()`](concat.md)
- [`json()`](json.md)
- [`boolean()`](boolean.md)
- [`number()`](number.md)
