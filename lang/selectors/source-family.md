# `:source-family()`

> [!WARNING]
>
> Not built yet: `:source-family()` and its short form, `:*NAME`.

`:source-family()` matches a target node by its source's family.

## Syntax

```text
<source-family> =
──┬─ :source-family ── ( ── NAME ── ) ──┬──▶
  ╰─ :* ── NAME ────────────────────────╯
```

```css
:source-family(x)
:*x
```

## Parameters

- `NAME`: a source [family](../schema.md#family)'s name.

## Errors

- [source-type-on-source](../errors.md#source-type-on-source): on a source
  node, `select()` included.
- [unknown-name](../errors.md#unknown-name): a name no source family has, a
  target family's among them.
- [syntax-error](../errors.md#syntax-error): `:source-family()` with no name.

## Description

`:source-family(x)`, or `:*x` for short, matches a target node whose source's
type is a member of family `x`, a member family's own members included. It's to
[`:family()`](family.md) what [`:source-type()`](source-type.md) is to a type
selector.

```css
@source schema {
  piece family { child; tag; }
}

@target {
  label:*piece { text: "x"; }   /* a label built on a child or a tag */
}
```

What follows it is checked against each member, as what follows
`:source-type()` is checked against its type. So `label:*piece[name]` checks
`name` on `child` and on `tag`.

A source node takes neither form, as `*x` reads its own type.

## Examples

```css
label:*piece                  /* a label built on a member of piece */
label:source-family(piece)    /* the same */
*widget:*piece                /* a member of widget, built on one of piece */
```

---

**Related:**

- [Selector](../selector.md)
- [`:family()`](family.md)
- [`:source-type()`](source-type.md)
- [Target selectors](../selector.md#target-selectors)
