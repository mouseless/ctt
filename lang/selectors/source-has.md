# `:source-has()`

`:source-has()` matches a target node whose source has a match under it.

## Syntax

```text
<source-has> =
:source-has ── ( ── <selector-list> ── ) ──▶
```

| Nonterminal       | Defined in                          |
| ----------------- | ----------------------------------- |
| `<selector-list>` | [Selector](../selector.md#selector) |

```css
:source-has(selectors)
```

## Parameters

- `<selector-list>`: what to find under the source. Its selectors start at the
  source, as [`:has()`](has.md)'s start at the node.

## Errors

- [target-only-selector](../errors.md#target-only-selector): where
  [`:source-is()`](source-is.md) is one.

## Description

`:source-has()` reads under the target node's
[attached source](../tree.md#target-tree), as [`:has()`](has.md) reads under a
source node. A target node has no `:has()`, as what lies under it may be built
later.

## Examples

```css
page:source-has(property#id)               /* its source has an Id property */
button:source-has(> parameter.from-body)   /* its source has a parameter of its own */
```

---

**Related:**

- [Selector](../selector.md)
- [`:has()`](has.md)
- [`:source-is()`](source-is.md)
- [Target selectors](../selector.md#target-selectors)
