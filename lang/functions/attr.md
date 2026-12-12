# `attr()`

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

- `NAME`: the attribute. `attr(x)` reads the attribute named `x`. So `attr(id)`
  is the ID only while [`source-id`](../tree.md#id) is `id`, as by default.
  Under `source-id: "name"` it's `attr(name)`. [`key()`](key.md) gives the ID
  either way.
- `of <value>`: the node. Left out, it's the rule's node, or in a selector the
  node being [tested](../selectors/id.md). It takes one node, as anywhere one
  value goes. [`select()`](select.md) ending on `::x` reads a list's.
- `<value>` after the comma: the fallback, given when the node has none.

## Return value

The attribute's value, as the rules that ran before it left it. With no value
and no fallback, none.

On a [ref](../cross-link.md#references), a
[relation](../cross-link.md#relations) or the parent, it gives the node pointed
at. A to-many one gives its list.

## Errors

- [unknown-attribute](../errors.md#unknown-attribute): an attribute the node
  type lacks. A shadow one is fine: the [parent](../tree.md#parent) or a
  generated ID.
- [unknown-attribute](../errors.md#unknown-attribute) of a
  [`node`](../extension.md#child-nodes), as in `attr(text of attr(holder))`:
  only one no node type has. Of a [family](../schema.md#family)'s, only one no
  member has. On a node whose type lacks it, `attr()` gives none.
- [too-many-nodes](../errors.md#too-many-nodes), as the rule runs: more than one
  node given to `of`.
- [type-mismatch](../errors.md#type-mismatch): a node it gives where data goes.
- [call-failed](../errors.md#call-failed), as the rules are checked: a count of
  arguments its syntax doesn't take.

## Description

On a target node, `attr()` reads its [source](../tree.md#target-tree), which a
loaded node lacks. In a rule on a [pseudo-node](../selector.md#pseudo-nodes) or
a hash entry, it reads the node that holds it.

On a target attachment, it reads that attachment's source, as
[map rules](../target.md#map-rules) attach it:
`:root::locales(:locale) { content: attr(id) locale; }` keys each locale by its
own.

In a child node's block (`{ ... }`), it reads that child node. Its
[parent](../tree.md#parent) is `attr(x of attr(type))`, by the parent's type.

> [!NOTE]
>
> `attr()` reads an attribute as the rules that ran before it left it, in
> [run order](../layer.md#run-flow). It never reads its own rule's write. So a
> rule that gives the attribute it reads rewrites it in place, a list too:
>
> ```css
> @source {
>   locale { aliases: "en-GB", "en"; }
>   locale !+10 { aliases: lower(attr(aliases)); }   /* "en-gb", "en" */
> }
> ```
>
> A [nested rule](../rule.md#nested-rules) is a rule of its own, and a
> declaration with an order of its own runs apart. So each reads what its rule
> wrote before it:
>
> ```css
> @source {
>   locale {
>     code: "en";
>     title: attr(code);           /* none: its own rule's write */
>     label: attr(code) !+10;      /* "en": its own order splits it */
>     & { name: attr(code); }      /* "en": a nested rule */
>     caption: attr(code);         /* "en": after the nested rule */
>   }
> }
> ```

> [!NOTE]
>
> CSS's `attr()` reads only the element's own attribute. Here `of` reads another
> node's. A ref, a relation or the parent gives the node it points at, which CSS
> has no way to give.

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
