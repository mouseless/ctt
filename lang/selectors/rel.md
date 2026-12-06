# `:rel()`

`:rel()` matches a node that has a relation, as `..x` does.

## Syntax

```text
<rel> =
──┬─ :rel ── ( ── ATTRIBUTE ── ) ──┬──▶
  ╰─ .. ── ATTRIBUTE ──────────────╯
```

```css
:rel(x)
..x
```

## Parameters

- `ATTRIBUTE`: the [relation](../cross-link.md#relations).

## Errors

- [unknown-attribute](../errors.md#unknown-attribute): `x` naming what the node
  type lacks.
- [extension-selector](../errors.md#extension-selector): `..x` on what isn't a
  relation, a value, which `[x]` tests, or a ref, which `[x]` selects. In a
  compound selector that names no type, it's a warning that skips those types.

## Description

`:rel(x)` is the long form of `..x`.

For a relation `x`:

- `..x` has the relation
- `[x[...]]` tests its far end, as across a ref
- `.role` on the far end is one
- `::x ->` crosses it

[Cross-link](../cross-link.md#relations) has the details.

## Examples

```css
class:rel(label)   /* class..label */
```

---

**Related:**

- [Selector](../selector.md)
- [Cross-link](../cross-link.md#relations)
- [`:attr()`](attr.md)
