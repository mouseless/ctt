# `:root`

`:root` matches the tree's top node.

## Syntax

```text
<root> =
:root ──▶
```

## Errors

- [no-hit](../errors.md#no-hit): a type before it that is never the root.

## Description

With a type, `:root` is still a test, as CSS's `svg:root` is. `parent:root` is a
parent that is the root, checked as a `parent`. Only `cttl` ever is the root
([Tree](../tree.md)).

## Examples

```css
:root { title: "Orders"; }   /* the top node */
parent:root { flag: true; }  /* no-hit: a parent is never the root */
```

---

**Related:**

- [Selector](../selector.md)
- [Tree](../tree.md)
- [`:scope`](scope.md)
