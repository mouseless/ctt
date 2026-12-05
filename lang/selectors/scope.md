# `:scope`

`:scope` matches the node a selector starts from.

## Syntax

```text
<scope> =
:scope ──▶
```

## Description

In a rule's selector, `:scope` is the tree's top node, as `:root` is.

In [`select()`](../functions/select.md), it's the rule's node, or on a target
its source.

A [`:has()`](has.md) keeps it, as CSS's does. So it's the top node in a rule's
`:has()`, and the rule's node in one inside `select()`. It's never the node
`:has()` tests.

In a rule that isn't nested, [`&`](../selector.md#nesting) is `:scope`, as in
CSS. [`scope()`](../functions/scope.md) gives the node.

## Examples

```css
@map { form-page--input-group { inputs: select(:scope); } }   /* the group's own source */
type { holders: select(:root > namespace:has(:scope)); }        /* the namespaces holding the type */
```

---

**Related:**

- [Selector](../selector.md)
- [`:root`](root.md)
- [`:has()`](has.md)
- [`scope()`](../functions/scope.md)
- [`select()`](../functions/select.md)
