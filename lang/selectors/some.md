# `:some()`

`:some()` matches a node when its selectors hold for some item of a list.

## Syntax

```text
<some> =
:some ── ( ── <value> ── , ── <subtype-selectors> ── ) ──▶
```

| Nonterminal           | Defined in                                            |
| --------------------- | ----------------------------------------------------- |
| `<value>`             | [Declaration](../declaration.md#values)               |
| `<subtype-selectors>` | [Subtype selectors](../selector.md#subtype-selectors) |

```css
:some(list, selectors)
```

## Parameters

- `<value>`: the list, computed from the node being tested.
- `<subtype-selectors>`: the tests for each item, which
  [`item()`](../functions/item.md) reads.

## Errors

- [syntax-error](../errors.md#syntax-error): a type selector or a combinator
  among its selectors.

## Description

`:some()` holds when its selectors match the node for some item of the list, as
JavaScript's `some()` does. The list is computed from the node being tested, as
`#(...)`'s value is.

An empty list, or none, matches no node, as JavaScript's `[].some()` is false.

The selectors test the node itself, as `::x(...)`'s do. So a type selector or a
combinator in them is an error. A path or an alternative goes through
[`:is()`](is.md), as below.

## Examples

```css
@config {
  --command-names: "Execute", "Process";
}

method:some(var(--command-names), #(item()))                     /* Execute or Process */
method:some(var(--command-names), [id$=item()].public)           /* ending with either, and public */
parameter:some(var(--command-names), :is(method#(item()) > *))   /* a parameter of either */
```

---

**Related:**

- [Selector](../selector.md)
- [`:every()`](every.md)
- [`item()`](../functions/item.md)
