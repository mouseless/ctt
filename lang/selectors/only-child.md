# `:only-child`

`:only-child` matches a position alone in its list.

## Syntax

```text
<only-child> =
:only-child ──▶
```

## Description

`:only-child` is [`:first-child`](first-child.md) and
[`:last-child`](last-child.md) at once. An attribute that isn't a list counts as
a list of one, as [Pseudo-nodes](../selector.md#pseudo-nodes) says.

> [!NOTE]
>
> CSS counts an element among all its siblings. Here positions count within one
> list, as a node may hold several. An attribute that isn't a list counts as a
> list of one.

## Examples

```css
page-title::actions(:only-child)   /* the only action */
property > ui-data:only-child      /* a single child node, always */
```

---

**Related:**

- [Selector](../selector.md)
- [`:first-child`](first-child.md)
- [`:last-child`](last-child.md)
