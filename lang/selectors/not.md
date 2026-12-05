# `:not()`

`:not()` matches a node that none of its selectors matches.

## Syntax

```text
<not> =
:not ── ( ── <selector-list> ── ) ──▶
```

| Nonterminal       | Defined in                          |
| ----------------- | ----------------------------------- |
| `<selector-list>` | [Selector](../selector.md#selector) |

```css
:not(selectors)
```

## Parameters

- `<selector-list>`: the paths to match. Each one ends at the node.

## Errors

- [syntax-error](../errors.md#syntax-error): a path that ends at a pseudo-node.

## Description

`:not()` reads its paths as [`:is()`](is.md) does, and holds where `:is()`
wouldn't.

## Examples

```css
parameter:not(class.entity method > *)  /* any but an entity's method's */
method:not(.initializer, [is-static])   /* neither an initializer nor static */
```

---

**Related:**

- [Selector](../selector.md)
- [`:is()`](is.md)
- [`:target-not()`](target-not.md)
