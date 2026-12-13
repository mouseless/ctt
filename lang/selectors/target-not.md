# `:target-not()`

`:target-not()` matches a target node whose own ancestors match none of its
paths.

## Syntax

```text
<target-not> =
:target-not ── ( ── <selector-list> ── ) ──▶
```

| Nonterminal       | Defined in                          |
| ----------------- | ----------------------------------- |
| `<selector-list>` | [Selector](../selector.md#selector) |

```css
:target-not(selectors)
```

## Parameters

- `<selector-list>`: the paths to match. Each one ends at the node.

## Errors

- [target-only-selector](../errors.md#target-only-selector): on a source node,
  `select()` included, and inside `:is()`, `:not()`, `:has()`, `:some()` or
  `:every()`, which test the source.
- [source-only-selector](../errors.md#source-only-selector): `~` or `->` in a
  path, which steps through target nodes.

## Description

`:target-not()` is [`:target-is()`](target-is.md) matching none, as
[`:not()`](not.md) is to `:is()`. It goes where `:target-is()` goes.

## Examples

```css
button:target-not(form-page *)   /* a button outside a form page */
```

---

**Related:**

- [Selector](../selector.md)
- [`:target-is()`](target-is.md)
- [`:not()`](not.md)
- [Target selectors](../selector.md#target-selectors)
