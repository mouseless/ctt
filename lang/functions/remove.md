# `remove()`

`remove()` takes every match of each value it's given out of the list rules
fill.

## Syntax

```text
<remove> =
remove ── ( ──┬── <item> ──┬── ) ──▶
              ▲            ▼
              ╰──── , ─────╯

<item> =
──┬── <listed> ───┬──▶
  ╰── # ── NAME ──╯
```

| Nonterminal | Defined in                              |
| ----------- | --------------------------------------- |
| `<listed>`  | [Declaration](../declaration.md#values) |

```css
remove("Sale")
remove(#new)
remove(select(property#tenant-id))
remove(var(--legacy-aliases))
remove(upper(attr(name)))
```

## Parameters

- `<listed>`: a list's item, as a declaration's list takes it: a string, a
  number or a name, of the list's item type, or a call. A call's value is taken
  out as the others are, a list's items each.

`#` names a node by its ID, or a hash's entry by its key, as in
[`move()`](move.md). It takes out the list's own item: `tags: remove(#new);` is
short for `tags: remove(select(::tags > #new));`. On a list of nodes or a hash,
a string is a type mismatch.

A [`select()`](select.md) takes out nodes too. One that names a type gives the
list's nodes. One that names no type takes out only the list's items among its
nodes. One that ends on `::x` or an entry takes out its values, and on a hash
the entries it gives.

`auto`, `none` and `empty` stand alone, and so do `append()`, `insert()`,
`move()`, `remove()` and `sort()`.

## Return value

None: it changes the list its attribute holds, nodes or values alike. A node
that lacks the list keeps lacking it. A child node it takes out leaves the tree,
and every ref that points at it goes with it.

## Errors

- [type-mismatch](../errors.md#type-mismatch): a value not of the list's item
  type, or a string on a list of nodes or a hash.
- [fill-outside-map](../errors.md#fill-outside-map), as the rules are checked:
  `remove(#x)` or `remove(select(...))` in a target rule, or any on a list of
  child nodes, a union's holding a node type too.
- [fill-outside-map](../errors.md#fill-outside-map), as the rule runs: a target
  rule's `remove("text")` on a list that map rules attached, as giving it
  values fails there.
- [syntax-error](../errors.md#syntax-error): `auto`, `none`, `empty`,
  `append()`, `insert()`, `move()`, `remove()` or `sort()` in it.
- [call-failed](../errors.md#call-failed), as the rules are checked: a count of
  arguments its syntax doesn't take.

## Description

It runs in its attribute's phase. For a list of marks, that's the build. On a
list of a union holding a node type, `remove(#x)` runs in the build and
`remove("text")` in the configure ([Collection](../collection.md#a-union)).

A source or a map rule takes `remove(#x)` and `remove(select(...))`. Its list and `select()`'s
nodes are both the source's. A target rule never does. A target rule's
`remove("text")` takes values out of a list it gave its items.

## Examples

```css
@source {
  class#audit-log { keys: remove(select(property#tenant-id)); }   /* a node */
  class#audit-log { keys: remove(#tenant-id); }                    /* the same, from the list */
  locale { texts: remove(#greeting); }                             /* an entry by its key */
  class { aliases: remove("Sale"); }
  class { aliases: remove("Sale", "Purchase"); }
  class { aliases: remove(select(> method::code)); }               /* each method's code */
  class { aliases: remove(var(--legacy-aliases)); }
  class { aliases: remove(upper(attr(name))); }
}
```

---

**Related:**

- [Function](../function.md)
- [Collection](../collection.md)
- [`append()`](append.md)
