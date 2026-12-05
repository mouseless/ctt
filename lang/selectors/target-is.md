# `:target-is()`

> [!WARNING]
>
> Not built yet: `:target-is()`.

`:target-is()` matches a target node by its own ancestors.

## Syntax

```text
<target-is> =
:target-is ── ( ── <selector-list> ── ) ──▶
```

| Nonterminal       | Defined in                          |
| ----------------- | ----------------------------------- |
| `<selector-list>` | [Selector](../selector.md#selector) |

```css
:target-is(selectors)
```

## Parameters

- `<selector-list>`: the paths to match. Each one ends at the node.

## Errors

- [target-only-selector](../errors.md#target-only-selector): on a source node,
  `select()` included.

## Description

`:target-is()` matches its paths against the target node's own ancestors, as
[`:is()`](is.md) does against its source's. Each ancestor's subtype selectors
still read its source.

A map rule takes it, as a target rule does. Its node is a target node, with its
ancestors built before it. A source node has no target ancestors, so it takes
neither this nor [`:target-not()`](target-not.md).

## Examples

```css
button:target-is(page.entity *)  /* under a page whose source is an entity */
```

---

**Related:**

- [Selector](../selector.md)
- [`:target-not()`](target-not.md)
- [`:is()`](is.md)
- [Target selectors](../selector.md#target-selectors)
