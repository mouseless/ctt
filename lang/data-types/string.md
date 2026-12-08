# `string`

`string` holds a text, as JSON's string does.

## Syntax

```text
string
```

```css
@source schema {
  parent {
    required-text: string;
    text: string?;
  }
}
```

<details>
<summary>JSON Schema</summary>

```json
"requiredText": { "type": "string" },
"text": { "type": "string" }
```

</details>

## Errors

- [unquoted-text](../errors.md#unquoted-text): a text without quotes, as in
  `name: orders;`.
- [unexpected-character](../errors.md#unexpected-character): a text in single
  quotes.
- [syntax-error](../errors.md#syntax-error): an escape JSON doesn't have, as
  `"\q"`, or half of a pair, as `"\ud83d"`.
- [type-mismatch](../errors.md#type-mismatch): a value of another type, a
  sheet's or a tree's: `'aliases' takes a string, not a number`.

## Description

A rule writes a text in double quotes. It's never left bare
([Declaration](../declaration.md#values)). Its escapes are JSON's, a pair of
them for one character too. Inside the quotes, `/*`, `}` and `;` are text, never
a comment or a block's end.

Two texts side by side are a hash entry and are never joined.
[`concat()`](../functions/concat.md) joins them.

`none` removes it. `empty` gives `""`
([Declaration](../declaration.md#auto-none-and-empty)).

A call's [enum](enum.md)'s name is given as text where a text goes, as in
`title: attr(severity);` ([Text functions](../function.md#text-functions)). A
number never is, so `title: 3;` and `title: attr(rank);` are a
[type mismatch](../errors.md#type-mismatch).
[`string()`](../functions/string.md) gives a number as text.

### Matchers

A matcher's text is quoted, as a rule's is. Unquoted text is an
[error](../errors.md#unquoted-text). `=` compares it as written, case and all.
`^=`, `$=` and `*=` compare characters, not words
([`:attr()`](../selectors/attr.md#matchers)):

```css
method[id^="Get"]             /* starts with */
property[id$="Description"]   /* ends with */
class[id*="Order"]            /* contains */
class[id="Order"]             /* is, exactly: case and all */
class[title<3]                /* error: < compares numbers */
```

## Examples

```css
@source {
  parent#given { text: "http://x /* y */ }"; }                 /* text, never a comment or the block's end */
  parent#escaped { text: "a\nb \u00e9 \ud83d\ude00 \"q\""; }   /* escapes as JSON's, a pair of them for one character too */
}
```

```css
@source {
  parent { name: "\q"; }                   /* no such escape */
  parent { name: "\ud83d"; }               /* half a pair */
}

@target {
  outer { name: "\u00"; }     /* four hex digits */
  outer { name: 'orders'; }   /* single quotes */
  outer { name: orders; }
}
```

```text
main.ctts:2:18: error: '\q' is not an escape JSON has [syntax-error]
main.ctts:3:18: error: '\ud83d' is not an escape JSON has [syntax-error]
main.ctts:7:17: error: '\u00' is not an escape JSON has [syntax-error]
main.ctts:8:17: error: unexpected character ''' [unexpected-character]
main.ctts:9:17: error: expected a value, found 'orders'; quote text, as in "orders" [unquoted-text]
```

---

**Related:**

- [Attribute](../attribute.md#values)
- [Literal](literal.md)
- [Text functions](../function.md#text-functions)
- [`string()`](../functions/string.md)
