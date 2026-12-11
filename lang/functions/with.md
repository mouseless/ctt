# `with()`

`with()` gives a list with an item at a position.

## Syntax

```text
<with> =
with ── ( ── <value> ── , ── <position> ── , ── <value> ── ) ──▶
```

| Nonterminal  | Defined in           |
| ------------ | -------------------- |
| `<position>` | [Layer](../layer.md) |

```css
with(list, position, item)
```

## Parameters

- `list`: the list.
- `<position>`: the one an entry's [index](../layer.md) takes: `first`, `last`,
  `before()` or `after()` an item, or a number counting from 1, as `nth()` does.
  `before()` and `after()` take a value or a call, `var()` too, a list's
  items each: after the last the list holds, before the first.
- `item`: the item to put there. A list puts its items there, in order, as
  lists never nest.

## Return value

The list with the item at the position. A number past the end puts it last. So
does `before()` or `after()` naming none of the list's items, and the run
[warns](../errors.md#missing-item).

## Errors

- [missing-item](../errors.md#missing-item), a warning, as the rule runs: an
  item that `before()` or `after()` names, which the list lacks.
- [type-mismatch](../errors.md#type-mismatch), as the rules are checked: nodes
  as its list or item, as it takes values.
- [conversion-in-map](../errors.md#conversion-in-map), as the rules are checked:
  a call in a map rule.
- [call-failed](../errors.md#call-failed), as the rules are checked: a count of
  arguments its syntax doesn't take.

## Description

A source rule and a target rule take it in any value. A map rule never does, as
it only picks and orders what `select()` finds.

On a list of a union holding a node type, it runs in the configure and takes
values alone ([Collection](../collection.md#a-union)).

[`insert()`](insert.md) puts the values into the list its attribute holds
instead.

## Examples

```css
with(split("a/c", "/"), 2, "b")            /* "a", "b", "c" */
with(split("a/c", "/"), after("a"), "b")   /* the same */
with(split("a", "/"), 5, "b")              /* past the end: last, "a", "b" */
with(split("a", "/"), after("z"), "b")     /* an item the list lacks: last, missing-item */
with(split("a/b/c", "/"), after(var(--marks)), "x")   /* --marks "a", "b": after b */
```

---

**Related:**

- [Function](../function.md)
- [List functions](../function.md#list-functions)
- [`insert()`](insert.md)
- [`move()`](move.md)
