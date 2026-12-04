# `item()`

`item()` gives the current item of a list, a node or a value.

## Syntax

```text
<item-of> =
item ── ( ── ) ──▶
```

```css
item()
```

## Parameters

None.

## Return value

- In a [`sort()`](sort.md) or [`to-sorted()`](to-sorted.md) key, the item the
  key reads.
- In [`:some()` and `:every()`](../selector.md#pseudo-extensions), the item they
  test. When they nest, it's the innermost one's item.

## Errors

- [call-failed](../errors.md#call-failed), as the rules compile: anywhere but a
  `sort()` or `to-sorted()` key, `:some()` or `:every()`.
- [call-failed](../errors.md#call-failed), as the rules are checked: a count of
  arguments its syntax doesn't take.

## Description

Other reads don't change. In a key, a bare `attr(x)` reads the rule's
`content()`. In the selectors, it reads the node being tested.

## Examples

```css
to-sorted(split("b.a", "."), item())                                       /* "a", "b" */
to-sorted(select(> property), attr(order of attr(ui-data of item()), 0))   /* by each one's order */
method:some(var(--command-names), #(item()))                               /* named one of them */
```

---

**Related:**

- [Function](../function.md)
- [List functions](../function.md#list-functions)
- [`sort()`](sort.md)
- [`to-sorted()`](to-sorted.md)
- [Selector](../selector.md)
