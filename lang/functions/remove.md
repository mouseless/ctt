# `remove()`

`remove()` takes every match of each value it's given out of the list rules
fill.

## Syntax

```text
<remove> =
remove ── ( ──┬──┬── <item> ───┬──┬── ) ──▶
              ▲  ├── <select> ─┤  ▼
              │  ╰── <var> ────╯  │
              ╰──────── , ────────╯
```

| Nonterminal | Defined in                              |
| ----------- | --------------------------------------- |
| `<item>`    | [Declaration](../declaration.md#values) |

```css
remove("Sale")
remove(select(property#tenant-id))
remove(var(--legacy-aliases))
```

## Parameters

- `<item>`: a string, a number or a name, of the list's item type.
- `<select>`: a [`select()`](select.md). One that names a type gives the
  list's nodes. One that names no type takes out only the list's items among
  its nodes. One that ends on `::x` or an entry takes out its values.
- `<var>`: a [`var()`](var.md). Its value is taken out as the others are.

Only strings, numbers, names, `select()` and `var()` go in it. `auto`, `none`,
`empty` and any other call stand alone.

## Return value

None: it changes the list its attribute holds, nodes or values alike. A node
that lacks the list keeps lacking it. A child node it takes out leaves the tree,
and every ref that points at it goes with it.

## Errors

- [type-mismatch](../errors.md#type-mismatch): a value not of the list's item
  type.
- [fill-outside-map](../errors.md#fill-outside-map), as the rules are checked:
  `remove(select(...))` in a target rule.
- [fill-outside-map](../errors.md#fill-outside-map), as the rule runs: a target
  rule's `remove("text")` on a list that map rules attached, as giving it
  values fails there.
- [syntax-error](../errors.md#syntax-error): `auto`, `none`, `empty` or any
  other call in it.
- [call-failed](../errors.md#call-failed), as the rules are checked: a count of
  arguments its syntax doesn't take.

## Description

It runs in its attribute's phase. For a list of marks, that's the build.

A source or a map rule takes `remove(select(...))`. Its list and `select()`'s
nodes are both the source's. A target rule never does. A target rule's
`remove("text")` takes values out of a list it gave its items.

## Examples

```css
@source {
  class#audit-log { keys: remove(select(property#tenant-id)); }   /* a node */
  class { aliases: remove("Sale"); }
  class { aliases: remove("Sale", "Purchase"); }
  class { aliases: remove(select(> method::code)); }               /* each method's code */
  class { aliases: remove(var(--legacy-aliases)); }
}
```

---

**Related:**

- [Function](../function.md)
- [Collection](../collection.md)
- [`append()`](append.md)
