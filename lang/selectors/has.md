# `:has()`

`:has()` matches a node with a match under it.

## Syntax

```text
<has> =
:has ── ( ── <selector-list> ── ) ──▶
```

| Nonterminal       | Defined in                          |
| ----------------- | ----------------------------------- |
| `<selector-list>` | [Selector](../selector.md#selector) |

```css
:has(selectors)
```

## Parameters

- `<selector-list>`: what to find under the node. Its selectors start at the
  node, as a nested rule's do. So they may start with `>` or `::x`.

## Description

`:has()` looks under the node at any depth, ref walks included. Inside it,
[`:scope`](scope.md) stays what it is outside, as in CSS.

On a target, it reads the node's source, as every
[target selector](../selector.md#pseudo-extensions-target-only) does.

> [!NOTE]
>
> CSS's `:has()` walks only the element tree, and takes no pseudo-element. Here
> it walks refs too, and its selectors may start with `::x`.

## Examples

```css
page:has(property#id)                 /* an Id property at any depth */
method:has(> parameter.from-body)     /* a parameter of its own */
class:has(::values(:nth-child(4)))    /* four values or more */
```

---

**Related:**

- [Selector](../selector.md)
- [`:is()`](is.md)
- [`:scope`](scope.md)
