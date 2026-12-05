# `words()`

`words()` gives a text's words.

## Syntax

```text
<words> =
words ── ( ── <value> ── ) ──▶
```

```css
words("GetUsers")
words(select(method::id))
```

## Parameters

- `<value>`: a text or a list of texts. A list is converted as every
  [text function](../function.md#text-functions) converts one.

## Return value

A list of the text's words. A name's words split where its case changes, or
where a `-`, `_` or space comes. Given a list, it flattens, as every
[text function](../function.md#text-functions) does. None gives none.

## Errors

- [type-mismatch](../errors.md#type-mismatch), as the rules are checked: a value
  that isn't a text, or a node.
- [conversion-in-map](../errors.md#conversion-in-map), as the rules are checked:
  a call in a map rule.
- [call-failed](../errors.md#call-failed), as the rules are checked: a count of
  arguments its syntax doesn't take.

## Description

A source rule and a target rule take it in any value. A selector takes it in
`#(...)` and a computed operand. A map rule never does, as it only picks and
orders what `select()` finds.

## Examples

```css
words("GetUsers")   /* "Get", "Users" */
```

---

**Related:**

- [Function](../function.md)
- [Text functions](../function.md#text-functions)
- [`kebab()`](kebab.md)
- [`split()`](split.md)
