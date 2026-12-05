# Cross combinator

> [!WARNING]
>
> Not built yet: `->` across a relation.

`->`, the cross combinator, crosses a ref, a relation or the parent.

## Syntax

```text
<cross-combinator> =
<compound-selector> ── -> ── <compound-selector> ──▶
```

| Nonterminal           | Defined in                          |
| --------------------- | ----------------------------------- |
| `<compound-selector>` | [Selector](../selector.md#selector) |

```css
a::x -> b
```

## Errors

- [syntax-error](../errors.md#syntax-error): no `::x` right before it.
- [nothing-to-cross](../errors.md#nothing-to-cross): `::x` names an attribute
  that holds nothing to cross. In a compound selector that names no type, it's a
  warning instead.
- [source-only-selector](../errors.md#source-only-selector): in a map or target
  rule's own selector, as [Target selectors](../selector.md#target-selectors)
  says.

## Description

`->` takes one step. The compound selector after it tests where it lands, with
`*` for any.

`->` crosses a node's [parent](../tree.md#parent) as it does a ref, so a
selector starting at a node reaches what its parent holds:

```css
property::type -> type > ui-route   /* the ui-route of the property's type */
```

`->` crosses the attribute `::x` names right before it: a ref, a relation or the
parent. With no `::x`, it's a [syntax error](../errors.md#syntax-error). On
another attribute it has [nothing to cross](../errors.md#nothing-to-cross):

```css
parent::pointer -> parent   /* pointer: a ref */
child::parent -> parent     /* the child's parent */
parent#a -> parent          /* syntax-error: no ::x to cross */
parent::box -> box          /* nothing-to-cross: box is a child node */
```

## Examples

```css
class::locates -> class.entity   /* the entity class a query locates */
```

---

**Related:**

- [Selector](../selector.md)
- [Child combinator](child.md)
- [Cross-link](../cross-link.md)
- [Tree](../tree.md#parent)
