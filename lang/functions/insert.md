# `insert()`

`insert()` puts values into a list of values, at a position.

## Syntax

```text
<insert> =
insert ── ( ── <position> ── , ──┬── <listed> ──┬── ) ──▶
                                 ▲              ▼
                                 ╰───── , ──────╯
```

| Nonterminal  | Defined in                              |
| ------------ | --------------------------------------- |
| `<position>` | [Parameters](#parameters)               |
| `<listed>`   | [Declaration](../declaration.md#values) |

```css
insert(first, "en")
insert(after("en"), "us", "en-US")
insert(2, var(--extra-aliases))
insert(before("Sale"), lower(attr(name)))
```

## Parameters

- `<position>`: `first`, `last`, `before()` or `after()` an item, or a
  number counting from 1. The item is a value, a call's values, or a node by
  `#` and its ID: after the last named, before the first.
- `<listed>`: a list's item, as [`append()`](append.md) takes it: a string, a
  number or a name, of the list's item type, or a call. A call's value goes in
  its place, a list's items each.

`auto`, `none` and `empty` stand alone, and so do `append()`, `insert()`,
`move()`, `remove()` and `sort()`.

## Return value

None: it changes the list its attribute holds. The values go at the position,
in order, and what's there stays. A number past the end puts them last. So
does `before()` or `after()` naming none of the list's items, and the run
[warns](../errors.md#missing-item). A node that lacks the list gets one.

## Errors

- [type-mismatch](../errors.md#type-mismatch): a value not of the list's item
  type, or nodes as an item, as it takes values.
- [missing-item](../errors.md#missing-item), a warning, as the rule runs: an
  item that `before()` or `after()` names, which the list lacks.
- [value-in-map](../errors.md#value-in-map): in a map rule, as it gives
  values.
- [fill-outside-map](../errors.md#fill-outside-map), as the rule runs: in a
  target rule, on a list of values map rules attached.
- [fill-outside-map](../errors.md#fill-outside-map), as the rules are checked:
  in a target rule, on a union's list holding a node type.
- [syntax-error](../errors.md#syntax-error): `auto`, `none`, `empty`,
  `append()`, `insert()`, `move()`, `remove()` or `sort()` in it. A call as
  the position, or a number that isn't whole, fails too.
- [call-failed](../errors.md#call-failed), as the rules are checked: an
  attribute that isn't a list, or a count of arguments its syntax doesn't take.

## Description

It runs in its attribute's phase. For a list of marks, that's the build. On a
list of a union holding a node type, it runs in the configure and takes values
alone ([Collection](../collection.md#a-union)).

[`with()`](with.md) gives a list with the values at a position instead.

## Examples

```css
@source {
  locale { aliases: insert(first, "en"); }                     /* "en" first */
  locale#en-us { aliases: insert(after("en"), "us", "en-US"); }   /* several, in order */
  locale { aliases: insert(2, var(--extra-aliases)); }         /* a list's items each */
  locale#fr { aliases: insert(before("Sale"), "x"); }          /* missing-item: no Sale, x goes last */
}
```

---

**Related:**

- [Function](../function.md)
- [Collection](../collection.md)
- [`append()`](append.md)
- [`move()`](move.md)
- [`with()`](with.md)
