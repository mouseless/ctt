# `number()`

`number()` gives a text as a number, where a number goes.

## Syntax

```text
<number> =
number ── ( ── <value> ── ) ──▶
```

```css
number(attr(code))
number("10")
```

## Parameters

- `<value>`: a text, a number, or a list of them.

## Return value

The value as a number. A text is read as a sheet writes a number: negative or a
fraction, with no exponent, no leading zero and no space. A number is itself. A
list gives a list, item by item, and none gives none.

## Errors

- [type-mismatch](../errors.md#type-mismatch), as the rules are checked: a
  boolean, an enum's name, JSON, a node or a hash.
- [type-mismatch](../errors.md#type-mismatch), as the rule runs: a text that
  isn't a number, or a fraction where an `integer` goes.
- [conversion-in-map](../errors.md#conversion-in-map), as the rules are checked:
  a call in a map rule.
- [call-failed](../errors.md#call-failed), as the rules are checked: a count of
  arguments its syntax doesn't take.

## Description

A text is never given as a number by itself. A number attribute, `<`, `<=`, `>`
and `>=` each refuse one as a [type mismatch](../errors.md#type-mismatch). A
call's message names `number()`. The check can't tell what a text holds, so the
run judges it on each node.

A source rule and a target rule take it in any value. A selector takes it in a
computed operand. A map rule never does, as it only picks and orders what
`select()` finds.

> [!NOTE]
>
> JavaScript's `Number()` gives `NaN` for a text that isn't a number, and `0`
> for an empty one. Here either is an error, as the rule runs.

## Examples

```css
class { rank: number(attr(code)); }      /* "10" gives 10 */
class { rank: number("1e3"); }           /* type-mismatch as it runs: an exponent */
class { rank: attr(code); }              /* type-mismatch: a string */
class { ranks: number(attr(codes)); }    /* "1", "2" give 1, 2 */
class[rank>number(attr(code))] { }       /* a computed operand */
```

---

**Related:**

- [Function](../function.md)
- [`number`](../data-types/number.md)
- [`string()`](string.md)
- [`enum()`](../data-types/enum.md)
