# `:last-child`

`:last-child` matches the last position in a list.

## Syntax

```text
<last-child> =
:last-child ──▶
```

## Description

`:last-child` is [`:nth-last-child(1)`](nth-last-child.md). Positions count as
[Pseudo-nodes](../selector.md#pseudo-nodes) says.

> [!NOTE]
>
> CSS counts an element among all its siblings. Here positions count within one
> list, as a node may hold several. An attribute that isn't a list counts as a
> list of one.

## Examples

```css
class > method:last-child   /* the last method */
```

---

**Related:**

- [Selector](../selector.md)
- [`:first-child`](first-child.md)
- [`:nth-last-child()`](nth-last-child.md)
- [`:only-child`](only-child.md)
