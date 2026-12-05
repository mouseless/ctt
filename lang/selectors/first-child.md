# `:first-child`

`:first-child` matches the first position in a list.

## Syntax

```text
<first-child> =
:first-child ──▶
```

## Description

`:first-child` is [`:nth-child(1)`](nth-child.md). Positions count as
[Pseudo-nodes](../selector.md#pseudo-nodes) says.

> [!NOTE]
>
> CSS counts an element among all its siblings. Here positions count within one
> list, as a node may hold several. An attribute that isn't a list counts as a
> list of one.

## Examples

```css
class::keys(:first-child) -> property   /* the first key */
```

---

**Related:**

- [Selector](../selector.md)
- [`:last-child`](last-child.md)
- [`:nth-child()`](nth-child.md)
- [`:only-child`](only-child.md)
