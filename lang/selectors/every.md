# `:every()`

`:every()` matches a node when its selectors hold for every item of a list.

## Syntax

```text
<every> =
:every ── ( ── <value> ── , ── <subtype-selectors> ── ) ──▶
```

| Nonterminal           | Defined in                                            |
| --------------------- | ----------------------------------------------------- |
| `<value>`             | [Declaration](../declaration.md#values)               |
| `<subtype-selectors>` | [Subtype selectors](../selector.md#subtype-selectors) |

```css
:every(list, selectors)
```

## Parameters

- `<value>`: the list, computed from the node being tested.
- `<subtype-selectors>`: the tests for each item, which
  [`item()`](../functions/item.md) reads.

## Errors

- [syntax-error](../errors.md#syntax-error): a type selector or a combinator
  among its selectors.

## Description

`:every()` takes what [`:some()`](some.md) takes, and reads its list and items
the same way. It holds when its selectors match for every item, as JavaScript's
`every()` does.

An empty list, or none, matches every node, as JavaScript's `[].every()` is
true.

## Examples

```css
@config {
  --required-aliases: "Sale", "Deal";
}

class:every(var(--required-aliases), [aliases~=item()])   /* holding every alias */
```

---

**Related:**

- [Selector](../selector.md)
- [`:some()`](some.md)
- [`item()`](../functions/item.md)
