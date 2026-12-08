# `boolean`

`boolean` holds `true` or `false`, as JSON's boolean does.

## Syntax

```text
boolean
```

```css
@source schema {
  parent {
    boolean: boolean?;
  }
}
```

<details>
<summary>JSON Schema</summary>

```json
"boolean": { "type": "boolean" }
```

</details>

## Errors

- [type-mismatch](../errors.md#type-mismatch): a value of another type, a
  sheet's or a tree's: `'flag' takes a boolean, not a string`. Or `empty`:
  `'flag' is a boolean and has no empty value`.

## Description

A rule writes `true` and `false` bare. A boolean has no empty value, so `empty`
is a type mismatch ([Declaration](../declaration.md#auto-none-and-empty)).
`none` removes it.

A boolean is never given as text by itself, nor a text as a boolean.
[`string()`](../functions/string.md) gives it as text, where a text goes, and
[`boolean()`](../functions/boolean.md) reads a text as one.

### Matchers

A matcher's boolean is bare, as a rule's is, and takes `=` alone
([`:attr()`](../selectors/attr.md#matchers)). `[x]` fails on `false`, as on a
missing attribute ([Truthiness](../selectors/attr.md#truthiness)).
`[x=false]` matches `false` alone:

```css
class[abstract=false]   /* false, not a missing one */
class[abstract]         /* true */
```

## Examples

```css
@source {
  parent#all-given {
    required-text: "value";
    text: "value";
    number: 2.5;
    integer: 3;
    boolean: false;
  }

  parent[boolean=false] { boolean-false: auto; }
}
```

```css
@source {
  parent { flag: empty; }
}

@target {
  outer { flag: "yes"; }
}
```

```text
main.ctts:2:18: error: 'flag' is a boolean and has no empty value [type-mismatch]
main.ctts:6:17: error: 'flag' takes a boolean, not a string [type-mismatch]
```

---

**Related:**

- [Attribute](../attribute.md#values)
- [Literal](literal.md)
- [`:attr()`](../selectors/attr.md#truthiness)
- [`boolean()`](../functions/boolean.md)
- [`string()`](../functions/string.md)
