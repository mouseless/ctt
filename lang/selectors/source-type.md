# `:source-type()`

> [!WARNING]
>
> Not built yet: `:source-type(*)` and its short form, `:*`.

`:source-type()` matches a target node by its source's type.

## Syntax

```text
<source-type> =
──┬─ :source-type ── ( ──┬─ TYPE ─┬── ) ──┬──▶
  │                      ╰─ * ────╯       │
  ├─ : ── TYPE ───────────────────────────┤
  ╰─ :* ──────────────────────────────────╯
```

```css
:source-type(x)
:x
:source-type(*)
:*
```

## Parameters

- `TYPE`: a source node type.
- `*`: any source type.

## Errors

- [source-type-on-source](../errors.md#source-type-on-source): on a source
  node, `select()` included.
- [unknown-name](../errors.md#unknown-name): a family's name, whose message
  says `:*NAME` ([`:source-family()`](source-family.md)).

## Description

`:source-type(x)`, or `:x` for short, matches a target node whose source is of
type `x`. The language's own pseudo-extensions win the short form. So `:root` is
the tree's top node, while `:source-type(root)` reaches a node type named
`root`.

`:source-type(*)`, or `:*`, matches a target node whose source is of any type,
as `*` is any node. So `label:*` matches every label but one written in place
or loaded, which has no source ([Tree](../tree.md#target-tree)).

A source node takes neither form, as its type selector names its type.

## Examples

```css
button:method                 /* a button built on a method */
button:source-type(method)    /* the same */
label:*                       /* a label built on a source of any type */
label:piece                   /* unknown-name: 'piece' is a family: write ':*piece' */
```

---

**Related:**

- [Selector](../selector.md)
- [`:source-family()`](source-family.md)
- [Target selectors](../selector.md#target-selectors)
- [Target](../target.md)
