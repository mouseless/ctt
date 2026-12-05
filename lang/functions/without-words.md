# `without-words()`

`without-words()` gives a text without some of its words.

## Syntax

```text
<without-words> =
without-words ── ( ── <value> ──┬── , ── <value> ──┬── ) ──▶
                                ▲                  ▼
                                ╰──────────────────╯
```

```css
without-words(text, words...)
```

## Parameters

- `text`: a text, or a list of texts, each converted as every [text
  function](../function.md#text-functions) converts a list.
- `words`: one or more words to take out.

## Return value

The text without those of its [words](words.md), with the rest as written.
`replace-all()` takes out any match instead. So `GetSettings` less `Get` and
`Set` is `Settings`, not `tings`, as `Set` isn't one of its words.

The separators after a word go with it, or those before it when it's last. So
`get-settings-list` less `settings` is `get-list`. Every word gone gives `""`.
A list gives a list, and none gives none.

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
without-words("GetSettings", "Get", "Set")   /* "Settings" */
without-words("Get", "Get")                  /* "" */
```

---

**Related:**

- [Function](../function.md)
- [Text functions](../function.md#text-functions)
- [`words()`](words.md)
- [`replace-all()`](replace-all.md)
