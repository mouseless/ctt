# Descendant combinator

A space, the descendant combinator, walks children at any depth.

## Syntax

```text
<descendant-combinator> =
<compound-selector> ── SPACE ── <compound-selector> ──▶
```

| Nonterminal           | Defined in                          |
| --------------------- | ----------------------------------- |
| `<compound-selector>` | [Selector](../selector.md#selector) |

```css
a b
```

## Description

A space walks children, at any depth. It never crosses refs or relations, so
nothing walks in circles.

## Examples

```css
class.entity method#delete   /* a delete method under an entity class */
```

---

**Related:**

- [Selector](../selector.md)
- [Child combinator](child.md)
- [Cross combinator](cross.md)
