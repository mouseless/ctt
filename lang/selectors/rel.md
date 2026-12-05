# `:rel()`

`:rel()` matches a node that has a relation, as `..x` does.

## Syntax

```text
<rel> =
:rel ── ( ── ATTRIBUTE ── ) ──▶
```

```css
:rel(x)
```

## Parameters

- `ATTRIBUTE`: the [relation](../cross-link.md#relations).

## Description

`:rel(x)` is the long form of `..x`.

## Examples

```css
class:rel(label)   /* class..label */
```

---

**Related:**

- [Selector](../selector.md)
- [Cross-link](../cross-link.md#relations)
- [`:attr()`](attr.md)
