# `:source-not()`

`:source-not()` matches a target node whose source's ancestors match none of its
paths.

## Syntax

```text
<source-not> =
:source-not ── ( ── <selector-list> ── ) ──▶
```

| Nonterminal       | Defined in                          |
| ----------------- | ----------------------------------- |
| `<selector-list>` | [Selector](../selector.md#selector) |

```css
:source-not(selectors)
```

## Parameters

- `<selector-list>`: the paths to match. Each one ends at the source.

## Errors

- [target-only-selector](../errors.md#target-only-selector): where
  [`:source-is()`](source-is.md) is one.
- [syntax-error](../errors.md#syntax-error): a path that ends at a pseudo-node.

## Description

`:source-not()` is [`:source-is()`](source-is.md) matching none, as
[`:not()`](not.md) is to `:is()`. It goes where `:source-is()` goes.

A target node written in place or imported has no source, so `:source-is()`
never matches it and `:source-not()` always does, as `:not(.x)` does:

```css
page:source-not(*)   /* a page written in place or imported */
```

## Examples

```css
button:source-not(.initializer, [is-static])   /* its source neither an initializer nor static */
```

---

**Related:**

- [Selector](../selector.md)
- [`:source-is()`](source-is.md)
- [`:not()`](not.md)
- [Target selectors](../selector.md#target-selectors)
