# Subsequent-sibling combinator

`~`, the subsequent-sibling combinator, reaches later siblings.

## Syntax

```text
<subsequent-sibling-combinator> =
<compound-selector> ── ~ ── <compound-selector> ──▶
```

| Nonterminal           | Defined in                          |
| --------------------- | ----------------------------------- |
| `<compound-selector>` | [Selector](../selector.md#selector) |

```css
a ~ b
```

## Errors

- [source-only-selector](../errors.md#source-only-selector): in a map or target
  rule's own selector, as [Target selectors](../selector.md#target-selectors)
  says.

## Description

`~` reaches the later items of the same list, as positions count one list at a
time. So `method#create ~ *` is the methods after create, never a property.

## Examples

```css
method.initializer ~ method   /* the methods after an initializer */
```

---

**Related:**

- [Selector](../selector.md)
- [Child combinator](child.md)
- [`:nth-child()`](nth-child.md)
