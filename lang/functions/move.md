# `move()`

`move()` moves an item of the list or hash rules fill to a position.

## Syntax

```text
<move> =
move ── ( ── <id> ── , ──┬── first ────────────────────┬── ) ──▶
                         ├── last ─────────────────────┤
                         ├── after ── ( ── <id> ── ) ──┤
                         ├── before ── ( ── <id> ── ) ─┤
                         ╰── INDEX ────────────────────╯

<id> =
──┬── STRING ──────┬──▶
  ╰── # ── NAME ───╯
```

```css
move("en", first)
move(#name, after(#id))
```

## Parameters

- `<id>`: the item. A string names a list's value. `#` names a node by its ID,
  or a hash's entry by its key, as a selector's `#` does: `#get-drafts` finds
  `GetDrafts`, and ``#`GetDrafts` `` names it exactly. On a list of nodes or a
  hash, a string is a type mismatch. A map rule's list holds source nodes, so
  its items go by their source's ID.
- the position, as [`insert()`](insert.md) takes it: `first`, `last`,
  `after()` or `before()` another item, or a number counting from 1. The other
  item is named the same way. A number past the end puts it last. So does an
  `after()` or `before()` that names an item the list lacks, and the run
  [warns](../errors.md#missing-item).

## Return value

None: it changes the list or hash its attribute holds. The others keep their
order. A list or hash that lacks the item stays as it is, and the run
[warns](../errors.md#missing-item).

## Errors

- [type-mismatch](../errors.md#type-mismatch): a string on a list of nodes or
  a hash.
- [missing-item](../errors.md#missing-item), a warning, as the rule runs: an
  item the list lacks, or one that `after()` or `before()` names.
- [fill-outside-map](../errors.md#fill-outside-map), as the rule runs: in a
  target rule, on items map rules attached.
- [call-failed](../errors.md#call-failed), as the rules are checked: an
  attribute holding one value.
- [call-failed](../errors.md#call-failed), as the rules are checked: a count of
  arguments its syntax doesn't take.

## Description

It runs in its attribute's phase. A source or a map rule takes it.

A target rule's `move()` reorders a list of values it gave its items. On items
map rules attached, it's a [fill-outside-map](../errors.md#fill-outside-map) as
the rule runs.

## Examples

```css
@source {
  locale { aliases: move("en", first); }           /* "en" first */
  locale { texts: move(#invoice, first); }         /* the invoice entry first */
  class { properties: move(#name, after(#id)); }   /* Name right after Id */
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
