# `:target-is()`

`:target-is()` matches a target node by its own ancestors.

## Syntax

```text
<target-is> =
:target-is ── ( ── <selector-list> ── ) ──▶
```

| Nonterminal       | Defined in                          |
| ----------------- | ----------------------------------- |
| `<selector-list>` | [Selector](../selector.md#selector) |

```css
:target-is(selectors)
```

## Parameters

- `<selector-list>`: the paths to match. Each one ends at the node.

## Errors

- [target-only-selector](../errors.md#target-only-selector): on a source node,
  `select()` included, and inside `:is()`, `:not()`, `:has()`, `:some()` or
  `:every()`, which test the source.
- [source-only-selector](../errors.md#source-only-selector): `~` or `->` in a
  path, which steps through target nodes.

## Description

`:target-is()` matches its paths against the target node's own ancestors, as
[`:is()`](is.md) does against its source's.

On each ancestor, as on the node itself, a type selector and
[`*x`](family.md) read the target node's own type, and its subtype selectors
read its source, as [target selectors](../selector.md#target-selectors) read
any target node.

```css
button:target-is(page:parent.flagged *)   /* under a page on a flagged parent */
:target-is(*widget)                        /* the node itself, a widget member */
```

One inside a path tests that ancestor, a target node, so it holds there. One
inside a selector that tests the source doesn't:

```css
button:target-is(page:target-is(section *) *)   /* a page under a section */
button:not(:target-is(page *))                  /* error: write :target-not(page *) */
```

A map rule takes it, as a target rule does. Its node is a target node, with its
ancestors built before it. A source node has no target ancestors, so it takes
neither this nor [`:target-not()`](target-not.md).

## Examples

```css
button:target-is(page.entity *)  /* under a page whose source is an entity */
```

---

**Related:**

- [Selector](../selector.md)
- [`:target-not()`](target-not.md)
- [`:is()`](is.md)
- [Target selectors](../selector.md#target-selectors)
