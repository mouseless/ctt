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
- [source-only-selector](../errors.md#source-only-selector): `~` or `->` in a
  target node's path, which steps through target nodes.

## Description

`:not()` reads its paths as [`:is()`](is.md) does, on a target too, and holds
where `:is()` wouldn't.

```css
button:not(form-page *)   /* a button outside a form page */
```

## Examples

```css
parameter:not(class.entity method > *)  /* any but an entity's method's */
method:not(.initializer, [is-static])   /* neither an initializer nor static */
```

---

**Related:**

- [Selector](../selector.md)
- [`:is()`](is.md)
- [`:source-not()`](source-not.md)
