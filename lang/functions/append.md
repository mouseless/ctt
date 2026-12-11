# `append()`

`append()` adds values at the end of a list of values.

## Syntax

```text
<append> =
append ── ( ──┬── <listed> ──┬── ) ──▶
              ▲              ▼
              ╰───── , ──────╯
```

| Nonterminal | Defined in                              |
| ----------- | --------------------------------------- |
| `<listed>`  | [Declaration](../declaration.md#values) |

```css
append("en")
append("us", "en-US")
append(var(--extra-aliases))
append(lower(attr(name)))
```

## Parameters

- `<listed>`: a list's item, as a declaration's list takes it: a string, a
  number or a name, of the list's item type, or a call. A call's value is added
  in its place, a list's items each.

`auto`, `none` and `empty` stand alone, and so do `append()`, `insert()`,
`move()`, `remove()` and `sort()`.

## Return value

None: it changes the list its attribute holds. The values go at the end, and
what's there stays. A node that lacks the list gets one.

## Errors

- [type-mismatch](../errors.md#type-mismatch): a value not of the list's item
  type, or nodes as an item, as it takes values.
- [value-in-map](../errors.md#value-in-map): in a map rule, as it gives
  values.
- [fill-outside-map](../errors.md#fill-outside-map), as the rule runs: in a
  target rule, on a list of values map rules attached.
- [fill-outside-map](../errors.md#fill-outside-map), as the rules are checked:
  in a target rule, on a union's list holding a node type.
- [syntax-error](../errors.md#syntax-error): `auto`, `none`, `empty`,
  `append()`, `insert()`, `move()`, `remove()` or `sort()` in it.
- [call-failed](../errors.md#call-failed), as the rules are checked: a count of
  arguments its syntax doesn't take.

## Description

It runs in its attribute's phase. For a list of marks, that's the build. On a
list of a union holding a node type, it runs in the configure and takes values
alone ([Collection](../collection.md#a-union)).

## Examples

```css
@source {
  locale { aliases: append("en"); }
  locale#en-us { aliases: append("us", "en-US"); }
  locale { aliases: append(var(--extra-aliases)); }
  locale { aliases: append(lower(attr(name))); }
}
```

---

**Related:**

- [Function](../function.md)
- [Collection](../collection.md)
- [`remove()`](remove.md)
