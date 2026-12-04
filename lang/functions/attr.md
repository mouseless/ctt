# `attr()`

> [!WARNING]
>
> Not built yet: `attr()` on a relation.

`attr()` reads a node's attribute, or the fallback when it has none.

## Syntax

```text
<attr> =
attr ── ( ── NAME ──┬──────────────────┬──┬─────────────────┬── ) ──▶
                    ╰─ of ── <value> ──╯  ╰─ , ── <value> ──╯
```

```css
attr(id)                  /* the node's ID */
attr(id of attr(class))   /* its parent class's ID */
attr(label, attr(id))     /* its label, or its ID without one */
```

## Parameters

- `NAME`: the attribute. `attr(x)` reads the attribute named `x`, so `attr(id)`
  is the ID only while [`source-id`](../tree.md#id) is `id`, as by default:
  under `source-id: "name"` it's `attr(name)`, and [`key()`](key.md) gives the
  ID either way.
- `of <value>`: the node, the rule's node when left out, or in a selector the
  node being [tested](../selector.md#subtype-selectors). It takes one node, as
  anywhere one value goes; [`select()`](select.md) ending on `::x` reads a
  list's.
- `<value>` after the comma: the fallback, given when the node has none.

## Return value

The attribute's value, as the rules that ran before it left it. With no value
and no fallback, none.

On a [ref](../cross-link.md#references), a
[relation](../cross-link.md#relations) or the parent, the node it points at, or
a to-many one's list.

## Errors

- [unknown-attribute](../errors.md#unknown-attribute): an attribute the node
  type lacks, but for a shadow one: the [parent](../tree.md#parent), or a
  generated ID.
- [too-many-nodes](../errors.md#too-many-nodes), as the rule runs: more than one
  node given to `of`.
- [type-mismatch](../errors.md#type-mismatch): a node it gives where data goes.
- [call-failed](../errors.md#call-failed), as the rules are checked: a count of
  arguments its syntax doesn't take.

## Description

On a target node, `attr()` reads its [source](../tree.md#target-tree), which a
loaded node lacks. In a rule on a [pseudo-node](../selector.md#pseudo-nodes) or
a hash entry, it reads the node holding it. In a child node's block, `{ ... }`,
it reads that child node; its [parent](../tree.md#parent) is
`attr(x of attr(type))`, by the parent's type.

> [!NOTE]
>
> `attr()` reads an attribute as the rules that ran before it left it, in
> [run order](../layer.md#run-flow), never its own rule's write, so a rule giving
> the attribute it reads rewrites it in place, a list too:
>
> ```css
> @source {
>   locale { aliases: "en-GB", "en"; }
>   locale !+10 { aliases: lower(attr(aliases)); }   /* "en-gb", "en" */
> }
> ```

## Examples

```css
attr(id of select(> method#approve))             /* one node: Approve's ID */
attr(name of first(select(> label)), attr(id))   /* none: the fallback, its ID */
attr(name of first(select(> label)))             /* none, no fallback: none */
attr(id of attr(methods))                        /* two methods: too-many-nodes */
attr(id of first(attr(methods)))                 /* first() picks one */
select(> method::id)                             /* each method's ID */
```

```css
class::note { content: attr(id); }                       /* the class's ID */
locale::texts > #old { content: "old" attr(note); }      /* the locale's note */
class { ui-data: { title: attr(id of attr(class)); } }   /* its class's ID */
```

```css
attr(id of attr(sort-by))   /* the ID of the property it points at */
attr(sort-by)               /* that property: a type-mismatch in a string */
```

---

**Related:**

- [Function](../function.md)
- [Attribute](../attribute.md)
- [Cross-link](../cross-link.md)
