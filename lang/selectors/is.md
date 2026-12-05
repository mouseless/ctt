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

## Description

`:is()` takes paths, as CSS's does. A complex selector inside it ends at the
node, and its ancestors lead down to it. As in CSS, a path never ends at a
pseudo-node.

On a target, it reads the source, as every
[target selector](../selector.md#pseudo-extensions-target-only) does.
[`:target-is()`](target-is.md) matches the target node's own ancestors instead.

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
- [`:target-is()`](target-is.md)
