# `append()`

`append()` adds values at the end of a list of values.

## Syntax

```text
<append> =
append ── ( ──┬──┬── <item> ──┬──┬── ) ──▶
              ▲  ╰── <var> ───╯  ▼
              ╰─────── , ────────╯
```

| Nonterminal | Defined in                              |
| ----------- | --------------------------------------- |
| `<item>`    | [Declaration](../declaration.md#values) |

```css
append("en")
append("us", "en-US")
append(var(--extra-aliases))
```

## Parameters

- `<item>`: a string, a number or a name, of the list's item type.
- `<var>`: a [`var()`](var.md). Its value is added as the others are.

Only strings, numbers, names and `var()` go in it. `auto`, `none`, `empty` and
any other call stand alone.

## Return value

None: it changes the list its attribute holds. The values go at the end, and
what's there stays. A node that lacks the list gets one.

## Errors

- [type-mismatch](../errors.md#type-mismatch): a value not of the list's item
  type.
- [syntax-error](../errors.md#syntax-error): `auto`, `none`, `empty` or any
  other call in it.
- [call-failed](../errors.md#call-failed), as the rules are checked: a count of
  arguments its syntax doesn't take.

## Description

It runs in its attribute's phase. For a list of marks, that's the build.

## Examples

```css
@source {
  locale { aliases: append("en"); }
  locale#en-us { aliases: append("us", "en-US"); }
  locale { aliases: append(var(--extra-aliases)); }
}
```

---

**Related:**

- [Function](../function.md)
- [Collection](../collection.md)
- [`remove()`](remove.md)
