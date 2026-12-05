# `article()`

`article()` gives a text with `a` or `an` before it.

## Syntax

```text
<article> =
article ── ( ── <value> ── ) ──▶
```

```css
article("user")
article(attr(name))
```

## Parameters

- `<value>`: a text or a list of texts. A list is converted as every
  [text function](../function.md#text-functions) converts one.

## Return value

The text with `a` or `an` before it. It goes by how its first [word](words.md)
sounds, not by its first letter: `a user`, `an hour`. An all-caps first word is
read letter by letter: `an XML`, `a URL`. A list gives a list, and none gives
none.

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
article("string")    /* "a string" */
article("integer")   /* "an integer" */
article("user")      /* "a user" */
article("hour")      /* "an hour" */
article("XMLFile")   /* "an XMLFile" */
```

---

**Related:**

- [Function](../function.md)
- [Text functions](../function.md#text-functions)
- [`words()`](words.md)
