# `number`

`number` holds a number, as JSON's number does. `integer` holds one with no
fraction.

## Syntax

```text
──┬─ number ──┬──▶
  ╰─ integer ─╯
```

```css
@source schema {
  parent {
    number: number?;
    integer: integer?;
  }
}
```

<details>
<summary>JSON Schema</summary>

```json
"number": { "type": "number" },
"integer": { "type": "integer" }
```

</details>

## Errors

- [type-mismatch](../errors.md#type-mismatch): a value of another type, a
  sheet's or a tree's: `'number' takes a number, not a string`. Or a fraction
  given to an `integer`: `'integer' takes an integer, not 1.5`.
- [syntax-error](../errors.md#syntax-error): a number with an exponent, with a
  leading zero, or out of range.

## Description

A rule writes a number bare, as JSON does. It may be negative or a fraction. It
takes no exponent, so `1e3` is a syntax error, and no leading zero, as `007`. A
model's numbers never need an exponent ([Literal](literal.md)).

A number out of range is a syntax error, in a sheet or in a tree's JSON
([invalid-json](../errors.md#invalid-json)).

`none` removes it. `empty` gives `0`
([Declaration](../declaration.md#auto-none-and-empty)).

A number is never given as text by itself, nor a text as a number.
[`string()`](../functions/string.md) gives it as text, where a text goes, and
[`number()`](../functions/number.md) reads a text as one.

A type mismatch names any number as a number, whether a sheet or a tree gives
it. An integer given a fraction names the fraction.

### `integer`

An `integer` takes a number with no fraction, as JSON Schema does. So it takes
`2.0` too, and refuses `2.5`. A `number` takes either.

A number literal alone declares a `number`, never an `integer`. So
`default-integer: 3;` takes `1.5`.

### Matchers

A matcher's number is bare, as a rule's is. `=` compares it, and `<`, `<=`, `>`
and `>=` order it. An `integer` is matched the same
([`:attr()`](../selectors/attr.md#matchers)):

```css
[value>=100][value<200]   /* a range, as media queries write it */
class[rank="3"]           /* error: rank is a number, never a string */
```

## Examples

```css
@source {
  parent#edited {   /* none clears, and a number may be negative */
    text: none;
    number: -1.5;
    integer: 2.0;   /* no fraction, so an integer, as JSON Schema reads it */
    boolean: true;
  }

  parent#fraction {
    default-integer: 1.5;   /* 3 declared a number, not an integer */
  }
}
```

```css
@source {
  parent { rank: 99999999999999999999; }   /* out of range */
}

@target {
  outer { rank: 1e3; }        /* no exponent */
  outer { rank: 007; }        /* a leading zero */
}
```

```text
main.ctts:2:18: error: number '99999999999999999999' is out of range [syntax-error]
main.ctts:6:20: error: expected ';', found 'e3' [syntax-error]
main.ctts:7:17: error: number '007' has a leading zero [syntax-error]
```

---

**Related:**

- [Attribute](../attribute.md#values)
- [Literal](literal.md)
- [`:attr()`](../selectors/attr.md#matchers)
- [`number()`](../functions/number.md)
- [`string()`](../functions/string.md)
