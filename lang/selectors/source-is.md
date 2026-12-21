# `:source-is()`

`:source-is()` matches a target node by its source's ancestors.

## Syntax

```text
<source-is> =
:source-is ── ( ── <selector-list> ── ) ──▶
```

| Nonterminal       | Defined in                          |
| ----------------- | ----------------------------------- |
| `<selector-list>` | [Selector](../selector.md#selector) |

```css
:source-is(selectors)
```

## Parameters

- `<selector-list>`: the paths to match. Each one ends at the source.

## Errors

- [target-only-selector](../errors.md#target-only-selector): on a source node,
  `select()` included, and inside `:source-is()`, `:source-not()` or
  `:source-has()`, which test the source already.
- [syntax-error](../errors.md#syntax-error): a path that ends at a pseudo-node.

## Description

`:source-is()` reads its paths whole on the target node's
[attached source](../tree.md#target-tree), as [`:is()`](is.md) reads them on a
source rule. A type there names a source type:

```css
button:source-is(class.entity *)   /* its source sits under an entity class */
```

Inside it, `:is()`, `:not()` and `:has()` read the source too, as on a source
rule.

A map rule takes it, as a target rule does. A source node takes neither this
nor [`:source-not()`](source-not.md) nor [`:source-has()`](source-has.md): its
own `:is()`, `:not()` and `:has()` read it already.

## Examples

```css
parameter-input:source-is(method#delete > *)   /* built on a delete's parameter */
```

---

**Related:**

- [Selector](../selector.md)
- [`:source-not()`](source-not.md)
- [`:source-has()`](source-has.md)
- [`:is()`](is.md)
- [Target selectors](../selector.md#target-selectors)
