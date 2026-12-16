# Literal

A literal is a value written as it is: a text, a number, `true` or `false`.
Alone in a schema block, it's the attribute's default, and it types it.

## Syntax

`STRING` and `NUMBER` are literals as JSON writes them. But a number takes no
exponent, so `1e3` is a [syntax error](../errors.md#syntax-error). The language
transforms one model into another: metadata rather than data. A model's numbers
never need an exponent:

```text
<literal> =
──┬─ STRING ─┬──▶
  ├─ NUMBER ─┤
  ├─ true ───┤
  ╰─ false ──╯

<defaults> =
──┬─ <literal> ── , ──┬─ <literal> ─┬──┬──▶
  │                   ▲             ▼  │
  │                   ╰───── , ─────╯  │
  ╰─┬─ STRING ── <literal> ─┬──────────╯
    ▲                       ▼
    ╰────────── , ──────────╯
```

```css
@source schema {
  parent {
    default-text: "default";
    default-number: 2.5;
    default-integer: 3;
    default-true: true;
    default-false: false;
    langs: "en", "en-GB";
    codes: "en"*;
    greets: "hi" "Hello", "bye" "Bye";
  }
}
```

<details>
<summary>JSON Schema</summary>

```json
"defaultText": { "type": "string", "default": "default" },
"defaultTrue": { "type": "boolean", "default": true }
```

A `default` is the literal. It's filled in on load where a property in
`required` lacks a value. Otherwise it's what `auto` gives.

</details>

## Errors

- [type-mismatch](../errors.md#type-mismatch): a value of another type than its
  default's, given by a rule: `'label' takes a string, not a number`. Or a
  collection's literal of another type than the first, or a lone literal on a
  hash.
- [syntax-error](../errors.md#syntax-error): a number with an exponent, or a
  `?` after a collection's default.

## Description

A literal alone is a default. A required attribute starts with it. It's filled
in on load, and in a node that `auto` builds. An optional one starts missing,
as `size: 1?;` does, and `auto` gives it.

A literal declares its attribute's type, so a rule's value of another type is a
type mismatch.

A number works as a string does, and its literal declares a `number`, never an
[`integer`](number.md#integer). A boolean literal works as any other literal.

### A collection's default

Literals are a collection's default, written as a rule writes them:

- values are a list's or a plus list's default
- entries are a hash's default

`*`, `+` or `#` may follow, and a lone literal needs it. A block's collection is
optional, so only `auto` gives the default:

```css
@source schema {
  locale {
    aliases: "en", "en-GB";             /* string*, its default ["en", "en-GB"] */
    codes: "en"*;                       /* string*, its default ["en"] */
    locales: "en"+;                     /* string+, its default ["en"] */
    texts: "hi" "Hello", "bye" "Bye";   /* string#, its default { "hi": "Hello", "bye": "Bye" } */
    greets: "hi" "Hello";               /* string#, one entry */
    ranks: 1, "a";                      /* type-mismatch: a number, then a string */
    sizes: 3#;                          /* type-mismatch: hash entries, not a number */
    welcomes: "hi" "Hello"+;            /* type-mismatch: values, not entries */
    names: "a", "b"?;                   /* syntax-error: a collection takes no ? */
    tags: mark("a", "b")?;              /* syntax-error: nor a mark's */
  }
}
```

The first literal types the items. So another of a different type is a
[type mismatch](../errors.md#type-mismatch), as a rule's would be.

## Examples

```css
@source {
  parent#overridden {
    default-text: "given";
    default-number: -1;
    default-integer: 0;
    default-true: false;
    default-false: true;
  }

  parent#fraction {
    default-integer: 1.5;   /* 3 declared a number, not an integer */
  }

  parent#defaults { langs: auto; codes: auto; greets: auto; }   /* a collection's default only by auto: en, en-GB; en; hi, bye */
}
```

```css
@target schema {
  outer {
    label: "a";
    size: 1?;
  }
}

@target {
  outer { label: 5; size: "big"; }   /* each default declared a type */
}
```

```text
main.ctts:9:19: error: 'label' takes a string, not a number [type-mismatch]
main.ctts:9:32: error: 'size' takes a number, not a string [type-mismatch]
```

---

**Related:**

- [Attribute](../attribute.md#values)
- [Collection](../collection.md)
- [`auto`, `none` and `empty`](../declaration.md#auto-none-and-empty)
