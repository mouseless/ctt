# `:source-type()`

`:source-type()` matches a target node by its source's type.

## Syntax

```text
<source-type> =
──┬─ :source-type ── ( ── TYPE ── ) ──┬──▶
  ╰─ : ── TYPE ───────────────────────╯
```

```css
:source-type(x)
:x
```

## Parameters

- `TYPE`: a source node type.

## Errors

- [source-type-on-source](../errors.md#source-type-on-source): on a source
  node, `select()` included.

## Description

`:source-type(x)`, or `:x` for short, matches a target node whose source is of
type `x`. The language's own pseudo-extensions win the short form. So `:root` is
the tree's top node, while `:source-type(root)` reaches a node type named
`root`.

A source node takes neither form, as its type selector names its type.

## Examples

```css
button:method                 /* a button built on a method */
button:source-type(method)    /* the same */
```

---

**Related:**

- [Selector](../selector.md)
- [Target pseudo-extensions](../selector.md#pseudo-extensions-target-only)
- [Target](../target.md)
