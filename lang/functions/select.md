# `select()`

`select()` gives source nodes in tree order, as `querySelectorAll` does.

## Syntax

```text
<select> =
select ── ( ── <selector-list> ── ) ──▶
```

| Nonterminal       | Defined in                 |
| ----------------- | -------------------------- |
| `<selector-list>` | [Selector](../selector.md) |

```css
select(property#id)
select(> method::code)
select(::texts > *)
```

## Parameters

- `<selector-list>`: the nodes to find, from `:scope`. `:root` and `&` start
  elsewhere. On a target node, `:scope` or `&` starts from its
  [source](../tree.md#target-tree). On a loaded one, which has none, a map rule
  starts from the source's root, and a target rule only at `:root`.

## Return value

The source nodes it finds, in tree order.

Ending on `::x`, it gives values instead. Ending on a
[hash](../collection.md#hash)'s entry, it gives entries, each its value where a
value goes. Where one value goes, finding no value or entry gives none.

An `x` that holds nodes gives those nodes: a child node, a ref or the
[parent](../tree.md#parent).

On a [union](../data-types/union.md) of values and nodes, a step past `::x` to
a node type gives nodes. So `::held > box`, on `string | box`, gives a box.

From a node, `> #key` reaches its entries in every hash and a child node with
that ID. So the tree decides what it gives, and `::x` names the hash to settle
it.

## Errors

- [call-failed](../errors.md#call-failed), as the rule runs: a target rule's
  start on a loaded node anywhere but `:root`.
- [type-mismatch](../errors.md#type-mismatch): nodes and values from one list of
  selectors, wherever either can't go.
- [type-mismatch](../errors.md#type-mismatch), as the rule runs: `> #key`
  reaching a child node where a value goes.
- [too-many-values](../errors.md#too-many-values), as the rule runs: `> #key`
  reaching entries in two hashes where one value goes.
- [call-failed](../errors.md#call-failed), as the rules are checked: a count of
  arguments its syntax doesn't take.

## Description

A list of refs is a map keyed by ref ID
([Cross-link](../cross-link.md#references)). So it merges what each rule gives,
and keeps a node given twice once.

It gives the nodes and values there when its rule runs. A later rule that
changes them never [warns](../errors.md#reads-later), on purpose. To act on
what's there and then add to it is a sheet's intent as often as not.

> [!NOTE]
>
> JavaScript's `querySelectorAll` matches each selector against the whole
> document, then keeps what lies under the element. So
> `p.querySelectorAll("div span")` finds a span whose div sits above `p`. Here a
> selector starts at `:scope`, so the whole path lies under the node.

## Examples

```css
@source {
  class { keys: select(property#id); }           /* add */
  class { keys: select(property#tenant-id); }    /* add */
  class#order { keys: select(property#id); }     /* kept once */
}
```

```css
@source {
  class { codes: select(> method::code); }      /* each method's code; none for one without */
  class { codes: select(> method::aliases); }   /* every method's aliases, one flat list */
  class { codes: select(> method::aliases(:first-child)); }   /* each method's first alias */
  class { title: select(> #page-title); }       /* its page-title entry's value */
  class { labels: select(::texts > *); }        /* texts' entries, keys kept */
  class { keys: select(::properties); }         /* its properties, as nodes */
}
```

```css
@source {
  class { title: select(> #page-title); }           /* texts and labels hold it: too-many-values */
  class { title: select(> #total); }                /* a child node total: a type-mismatch */
  class { title: select(::texts > #page-title); }   /* only the texts hash's */
}
```

```css
@source {
  class#order { properties: remove(select(> property#total)); }    /* the tree's total out */
  class#order { properties: "total"; }                             /* then a fresh one in */
}
```

---

**Related:**

- [Function](../function.md)
- [Selector](../selector.md)
- [Target](../target.md)
