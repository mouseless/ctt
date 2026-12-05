# `replace-all()`

`replace-all()` makes every match in a text another text, as JavaScript's
`replaceAll` does.

## Syntax

```text
<replace-all> =
replace-all ── ( ── <value> ── , ── <value> ── , ── <value> ── ) ──▶
```

```css
replace-all(text, a, b)
```

## Parameters

- `text`: a text, or a list of texts, each converted as every [text
  function](../function.md#text-functions) converts a list.
- `a`: the text to find.
- `b`: the text put in its place.

## Return value

The text with every `a` made `b`. A list gives a list, and none gives none.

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

> [!NOTE]
>
> JavaScript's `replace` and `replaceAll` read `$&`, `$1` and the like in the
> new text. Here the new text goes in as written.

## Examples

```css
replace-all("A.B.C", ".", "/")   /* "A/B/C" */
```

---

**Related:**

- [Function](../function.md)
- [Text functions](../function.md#text-functions)
- [`replace()`](replace.md)
- [`without-words()`](without-words.md)
