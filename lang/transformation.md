# Transformation

> [!WARNING]
>
> Not built yet: target rules giving a node type to a `node` or a family.

A run transforms in two passes. First the source rules build the source tree,
to the end; then map and target rules build the target tree depth first, over a
source tree that no longer changes.

## Source tree

Every source rule runs, in its [order](layer.md#run-flow), before any target
node is built. Map and target rules see the source tree as the source rules left
it.

## Target tree

The target tree is built whole, depth first from its root, each node in the
[phases](declaration.md#phases) its attributes take, before any
[export](export.md) runs, so an export's rules select on the finished tree:

1. A node's type is known on entering it, from its schema or from a target rule
   on its parent.
2. Its [custom attributes](function.md#var) are set, each before its tier's
   builds, for its later rules and every node under it to read.
3. The [map rules](target.md#map-rules) matching it give its attributes
   attachments, from source nodes or [values](target.md#values), on any node at
   any depth, with a source or without.
4. Its [target rules](target.md#target-rules) build what the attachments of a
   node type's attributes hold: its child nodes, and their types. Each child
   node is then built the same way, its whole subtree before the next one; a
   value's attachment holds no node, so the build stops there.
5. Its target rules configure its primitives, once its children are done.

Orders work as on the source: each tier builds, then configures, and
`!global max` runs after everything ([Layer](layer.md#run-flow)). A custom
property is set before its tier's builds, and an `@error` checks the whole
target tree once it's built.

A block building or renewing a child node counts as the child's own rule: it
runs with the child's other rules, tier by tier, so a later tier's block drops
what an earlier tier gave the child, as
[on the source](declaration.md#a-single-child-node):

```css
@target { page { panel: { note: "main"; } } }            /* main: builds the panel */
@target !derived { page { panel: { title: "late"; } } }  /* derived: renews it, note gone */
```

Target rules read only the fixed source and custom attributes, never a target
attribute, so the steps above give the same result node by node, which
[speed](../docs/speed.md#target-build) relies on. A rule ordered after other
nodes' rules, such as `!global max`, runs once they're done.

> [!NOTE]
>
> The run matches every map and target selector top-down, through one
> automaton: entering a node, it steps its parent's state by the node's own
> facts, read from its source, and reaches the rules that apply
> ([speed](../docs/speed.md#top-down-matching)).

`:root` is attached to the source tree's root, so a target with no map rules is
built on it alone: every single child node takes it, lists stay missing, and
target rules read it.

The [README](README.md)'s sheet builds its target this way, the source on the
left and each target node linked to its source. Entering `:root`:

```text
:root   · · · · · · · · · · · · · :root   ← pages mapped to Order
╰─ class Order
   ├─ property Id .hidden
   ├─ property Total
   ╰─ property PlacedAt
```

Entering `table`, the query page not configured yet:

```text
:root   · · · · · · · · · · · · · :root
╰─ class Order  · · · · · · · ┬ · ╰─ page
   │                          ├  · · ╰─ query-page
   │                          ╰ · · · · ╰─ table   ← columns mapped
   ├─ property Id .hidden
   ├─ property Total
   ╰─ property PlacedAt
```

Done, the query page configured last:

```text
:root   · · · · · · · · · · · · · :root
╰─ class Order  · · · · · · · ┬ · ╰─ page
   │                          ├  · · ╰─ query-page "Orders"
   │                          ╰ · · · · ╰─ table
   ├─ property Id .hidden                  │
   ├─ property Total · · · · · · · · · · · ├─ column "Total"
   ╰─ property PlacedAt  · · · · · · · · · ╰─ column "Placed At"
```

The same build, step by step:

```text
:root                      map        pages: select(class)
  page  Order              build      component: query-page
    query-page  Order      build      table, required, by itself
      table  Order         map        columns: select(property:not(.hidden))
        column  Total      configure  title: title(attr(id))
        column  PlacedAt   configure  title: title(attr(id))
    query-page  Order      configure  title: plural(attr(id))
```

### Circular rules

Rules that build without end fail. A node standing where an ancestor stood, its
type, its source and its rules the same, would build the same below it: the run
reports [`circular-rules`](errors.md#circular-rules), builds nothing more on
that path, and goes on with the rest.

```css
@target {
  box { inner: auto; }   /* a box in every box, without end */
}
```

A rule ending the build deeper down sets each level apart, so nothing fails:

```css
@target {
  box { inner: auto; }
  box box box { inner: none; }   /* three deep, then no more */
}
```

### Depth limit

A circle the check can't see still ends: a build going deeper than a limit
fails, [`max-depth-reached`](errors.md#max-depth-reached), and the target's
build stops there. The limit, 1000 levels by default, sits far above any real
tree, and the command line raises or lowers it, here on the sheet above:

```text
$ cttt --max-depth 2

main.ctts:2:9: error: the build goes deeper than 2 levels [max-depth-reached]
  hint: cttt --max-depth 4
```

## Child nodes

The target never builds a node without a source: a list's item stands on a map
rule's attachment, a single child node on its own or its parent's, and a
declaration building on none of the nodes it hits is
[`nothing-built`](errors.md#nothing-built). Only a loaded node has no source.

A node's attributes are built as its [schema](schema.md) says:

| Attribute                      | Built                                     |
| ------------------------------ | ----------------------------------------- |
| a primitive                    | never: target rules configure it          |
| a required, concrete node type | by itself, its source the parent's unless |
|                                | mapped; never without one                 |
| a required `node`              | as the node type a target rule gives, on  |
|                                | the parent's                              |
| an optional node type          | only when a target rule gives it: `auto`, |
|                                | `{ ... }`, on a source                    |
| an optional `node`             | only when a target rule gives it a node   |
|                                | type, or `auto`                           |
| a list                         | missing, map rules adding its items       |
| a list or hash of primitives   | missing, map rules adding an attachment   |
|                                | per value or node, target rules filling   |
|                                | each; with no attachment, target rules    |
|                                | give its items, as on the source          |
| a list of `node`               | as a list, a target rule giving each item |
|                                | its node type                             |

An attribute typed with a [family](schema.md#family) builds as a `node` one
does, a target rule giving one of its members.

Where no target rule gives one, [`auto`](target.md#auto) is implied on a list's
or a hash's attachments and on a required, concrete node type; an optional node type, a
`node` and a family wait for a target rule.

### A primitive

Never built: target rules configure it, once the node's children are done, and
never given an attachment: a map rule on it is a
[build error](errors.md#value-in-map).

```css
@target schema {
  page { path: string; }
}

@target {
  page { path: kebab(attr(id)); }
}
```

### A required node type

Built by itself, its source the parent's unless a map rule maps another, as if
`select(:scope)` filled it ([Tree](tree.md#target-tree)); the README's `table`
takes its query page's source, `Order`. A map rule finding nothing leaves it
unbuilt, [`required-missing`](errors.md#required-missing) at the end.

```css
@target schema {
  page { header: header; }
  header { text: string?; }
}

/* implied:
@map {
  page { header: select(:scope); }
}
*/

@target {
  header { text: title(attr(id)); }   /* reads the page's source */
}
```

### A required `node`

Built as the node type a target rule gives.

```css
@target schema {
  page { component: node; }
  query-page { title: string?; }
}

@target {
  page { component: query-page; }
}
```

### An optional node type

Built only when a target rule gives it, `auto` or `{ ... }`; a map rule alone
gives it a source, not the node.

```css
@target schema {
  page { footer: footer?; }
  footer { text: string?; }
}

@map {
  page { footer: first(select(property#id)); }   /* a source, no footer yet */
}

@target {
  page.query { footer: auto; }                   /* built, on the Id property */
  footer { text: attr(id); }
}
```

### An optional `node`

Built only when a target rule gives it a node type, or `auto`, which asks for it
and leaves the node type to another rule, as a required `node` does:

```css
@layer { tier { derived { index: after(main); } } }

@target schema {
  page { aside: node?; }
  badge { text: string?; }
}

@target {
  page.entity { aside: badge { text: "entity"; } }
  page.query { aside: auto; }           /* a feature: there is an aside */
  page.query { aside: badge !derived; } /* derived: which one */
}
```

### A list

Empty until map rules add its items, each a child node on its own source.

```css
@target schema {
  table { columns: column*; }
  column { title: string?; }
}

@map {
  table { columns: select(property:not(.hidden)); }
}

@target {
  column { title: title(attr(id)); }
}
```

### A list of `node`

As a list, each item needing its node type from a target rule, as a required
`node` does; `::x(...)` picks the items by their source
([Target](target.md#target-rules)).

```css
@target schema {
  toolbar { actions: node*; }
  button { label: string?; }
  link { text: string?; }
}

@map {
  toolbar { actions: select(method); }   /* an item per method */
}

@target {
  toolbar::actions(:method.initializer) { content: button; }
  toolbar::actions(:method:not(.initializer)) { content: link; }
  button { label: title(attr(id)); }
}
```

> [!IMPORTANT]
>
> A required attribute no rule fills is an [error](errors.md#required-missing),
> and so is a required `node`, or an item of a list of `node`, no target rule
> gives a [node type](errors.md#missing-node-type).

## In-place and imported nodes

A target node written in place or imported, with `@target tree` or `@import
target tree`, has no source ([Tree](tree.md#target-tree)), and the build goes on
top of it, never merging by ID: a node built with a key renews a loaded one
holding that ID, one built without stands beside it, and a loaded node no rule
builds again keeps no source.

Map rules give its attributes attachments where its schema allows, each child
built on one attached to its own source. A single child node no map rule fills
has no source to take, so it isn't built: a target rule giving it is
[`nothing-built`](errors.md#nothing-built), and a required one
[`required-missing`](errors.md#required-missing). A `select()` on the loaded
node searches from the source's root, as if it started with `:root`.

Target rules hit it too, but a selector testing the source, `#x`, `.x` or `[x]`,
never matches it:

```css
@target schema {
  menu: menu?;
  menu {
    title: string?;
    items: menu-item*;
  }
  menu-item { label: string?; }
}

@target tree {
  "menu": { "title": "Main" }
}

@map {
  menu { items: select(class.query); }   /* from the source's root */
}

@target {
  menu-item { label: plural(attr(id)); }   /* each item reads its class */
  menu { title: "Menu"; }                  /* its type selects it */
  menu.entity { title: "Entities"; }       /* never: .entity reads a source */
}
```

---

**Related:**

- [Rule](rule.md)
- [Target](target.md)
- [Layer](layer.md)
- [Tree](tree.md)
- [Export](export.md)
