# `:is()`

`:is()` matches a node that any of its selectors matches.

## Syntax

```text
<is> =
:is ── ( ── <selector-list> ── ) ──▶
```

| Nonterminal       | Defined in                          |
| ----------------- | ----------------------------------- |
| `<selector-list>` | [Selector](../selector.md#selector) |

```css
:is(selectors)
```

## Parameters

- `<selector-list>`: the paths to match. Each one ends at the node.

## Errors

- [syntax-error](../errors.md#syntax-error): a path that ends at a pseudo-node.
- [source-only-selector](../errors.md#source-only-selector): `~` or `->` in a
  target node's path, which steps through target nodes.

## Description

`:is()` takes paths, as CSS's does. A complex selector inside it ends at the
node, and its ancestors lead down to it. As in CSS, a path never ends at a
pseudo-node.

On a target, it reads as the compound around it does: a type selector and
[`*x`](family.md) read the target node's own type, and its subtype selectors
read its source, as [target selectors](../selector.md#target-selectors) do. Its
ancestors are the target node's own, built before it:

```css
button:is(page:parent.flagged *)   /* under a page on a flagged parent */
input > :is(select, select-button) /* a select or select-button under an input */
```

[`:source-is()`](source-is.md) reads a target's source instead, whole.

## Examples

```css
parameter:is(class.entity method > *)  /* as class.entity method > parameter */
parameter:is(method#delete > *, #id)   /* a delete's, or any named id */
method:is(class::methods)              /* error: ends at a pseudo-node */
```

---

**Related:**

- [Selector](../selector.md)
- [`:not()`](not.md)
- [`:has()`](has.md)
- [`:source-is()`](source-is.md)
