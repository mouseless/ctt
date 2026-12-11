# `move()`

`move()` moves items of the list or hash rules fill to a position, together.

## Syntax

```text
<move> =
move ── ( ── <id> ── , ──┬── first ────────────────────┬── ) ──▶
                         ├── last ─────────────────────┤
                         ├── after ── ( ── <id> ── ) ──┤
                         ├── before ── ( ── <id> ── ) ─┤
                         ╰── INDEX ────────────────────╯

<id> =
──┬── <listed> ───┬──▶
  ╰── # ── NAME ──╯
```

| Nonterminal | Defined in                              |
| ----------- | --------------------------------------- |
| `<listed>`  | [Declaration](../declaration.md#values) |

```css
move("en", first)
move(#name, after(#id))
move(var(--first-aliases), first)
move(select(> property.key), first)
move(#total, before(select(> property.audit)))
```

## Parameters

- `<id>`: the items, as [`remove()`](remove.md) names them:
  - a value of the list's item type: a string, a number or a name
  - a call, its list's items each: `var(--first-aliases)`
  - `#x`, a node by its ID or a hash's entry by its key, as a selector's `#`:
    `#get-drafts` finds `GetDrafts`, ``#`GetDrafts` `` exactly. On a map rule's
    list, the source's ID. On a list of nodes or a hash, a string is a type
    mismatch
  - a [`select()`](select.md): naming a type, the list's nodes; naming none,
    the list's items among its nodes; ending on `::x` or an entry, its values
- the position, as [`insert()`](insert.md) takes it: `first`, `last`,
  `after()` or `before()` another item, or a number counting from 1. The other
  item is named the same way. A number past the end puts it last. So does an
  `after()` or `before()` that names an item the list lacks, and the run
  [warns](../errors.md#missing-item).

## Return value

None: it changes the list or hash its attribute holds. The others keep their
order.

Several items move together, in the list's order, to the position. `after()`
naming several puts them after the last, `before()` before the first. A list or
hash that lacks the item stays as it is, and the run
[warns](../errors.md#missing-item).

## Errors

- [type-mismatch](../errors.md#type-mismatch): a string on a list of nodes or
  a hash.
- [missing-item](../errors.md#missing-item), a warning, as the rule runs: an
  item the list lacks, or one that `after()` or `before()` names; a call that
  gives none of the list's items. Of several, the ones it holds move.
- [fill-outside-map](../errors.md#fill-outside-map), as the rule runs: in a
  target rule, on items map rules attached.
- [fill-outside-map](../errors.md#fill-outside-map), as the rules are checked:
  in a target rule, on a list of child nodes, a union's holding a node type
  too.
- [call-failed](../errors.md#call-failed), as the rules are checked: an
  attribute holding one value.
- [call-failed](../errors.md#call-failed), as the rules are checked: a count of
  arguments its syntax doesn't take.

## Description

It runs in its attribute's phase. A source or a map rule takes it. On a list of
a union holding a node type, `move(#x, ...)` runs in the build and
`move("text", ...)` in the configure ([Collection](../collection.md#a-union)).

A target rule's `move()` reorders a list of values it gave its items. On items
map rules attached, it's a [fill-outside-map](../errors.md#fill-outside-map) as
the rule runs.

## Examples

```css
@source {
  locale { aliases: move("en", first); }           /* "en" first */
  locale { texts: move(#invoice, first); }         /* the invoice entry first */
  class { properties: move(#name, after(#id)); }   /* Name right after Id */
  class { properties: move(select(> property.key), first); }   /* the keys first, in their order */
  locale#fr { aliases: move("en", first); }        /* missing-item: no en */
}

@map {
  tab { contents: move(#get-drafts, before(#get-shipped)); }   /* drafts before shipped */
}

@target {
  page { names: "Name", "Id"; }
  page { names: move("Id", first); }   /* "Id" first, a list it gave */
}
```

---

**Related:**

- [Function](../function.md)
- [Collection](../collection.md)
- [`insert()`](insert.md)
