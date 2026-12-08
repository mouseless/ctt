# `boolean()`

`boolean()` gives a text as a boolean, where a boolean goes.

## Syntax

```text
<boolean> =
boolean ── ( ── <value> ── ) ──▶
```

```css
boolean(attr(flag))
boolean("true")
```

## Parameters

- `<value>`: a text, a boolean, or a list of them.

## Return value

The value as a boolean. A text is read as a sheet writes a boolean: `"true"` or
`"false"`, in lowercase, with no space. A boolean is itself. A list gives a
list, item by item, and none gives none.

## Errors

- [type-mismatch](../errors.md#type-mismatch), as the rules are checked: a
  number, an enum's name, JSON, a node or a hash.
- [type-mismatch](../errors.md#type-mismatch), as the rule runs: a text that
  isn't `"true"` or `"false"`.
- [conversion-in-map](../errors.md#conversion-in-map), as the rules are checked:
  a call in a map rule.
- [call-failed](../errors.md#call-failed), as the rules are checked: a count of
  arguments its syntax doesn't take.

## Description

A text is never given as a boolean by itself. A boolean attribute and an operand
against one each refuse it as a [type mismatch](../errors.md#type-mismatch). A
call's message names `boolean()`. The check can't tell what a text holds, so the
run judges it on each node.

A source rule and a target rule take it in any value. A selector takes it in a
computed operand. A map rule never does, as it only picks and orders what
`select()` finds.

> [!NOTE]
>
> JavaScript's `Boolean()` gives `true` for any text but an empty one, so
> `"false"` gives `true`. Here a text gives the boolean it spells, or an error.

## Examples

```css
class { abstract: boolean(attr(flag)); }     /* "true" gives true */
class { abstract: boolean("yes"); }          /* type-mismatch as it runs */
class { abstract: attr(flag); }              /* type-mismatch: a string */
class[abstract=boolean(attr(flag))] { }      /* a computed operand */
```

---

**Related:**

- [Function](../function.md)
- [`boolean`](../data-types/boolean.md)
- [`number()`](number.md)
- [`string()`](string.md)
