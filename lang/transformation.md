# Transformation

A run transforms in two passes. First the source rules build the source tree,
to the end. Then map and target rules build the target tree depth first, over a
source tree that no longer changes.

## Source tree

Every source rule runs, in its [order](layer.md#run-flow), before any target
node is built. Map and target rules see the source tree as the source rules left
it.

## Target tree

The target tree is built whole, depth first from its root, before any
[export](export.md) runs. So an export's rules select on the finished tree. Each
node is built in the [phases](declaration.md#phases) its attributes take:

1. A node's type is known on entering it, from its schema or from a target rule
   on its parent.
2. Its [custom attributes](functions/var.md) are set, each before its tier's
   builds. Its later rules and every node under it read them.
3. The [map rules](target.md#map-rules) that match it give its attributes
   attachments, from source nodes or [values](target.md#values). This works on
   any node at any depth, with a source or without.
4. Its [target rules](target.md#target-rules) build what the attachments of a
   node type's attributes hold: its child nodes, and their types. Each child
   node is then built the same way, its whole subtree before the next one. A
   value's attachment holds no node, so the build stops there.
5. Its target rules configure its primitives, once its children are done.

Orders work as on the source. Each tier builds, then configures, and `!global
max` runs after everything ([Layer](layer.md#run-flow)). A custom attribute is
set before its tier's builds. An [`error`](rule.md#declared-error) checks the
whole target tree once it's built.

A block that builds or renews a child node counts as the child's own rule. It
runs with the child's other rules, tier by tier. So a later tier's block drops
what an earlier tier gave the child, as
[on the source](declaration.md#a-single-child-node):

```css
@target { page { panel: { note: "main"; } } }            /* main: builds the panel */
@target !derived { page { panel: { title: "late"; } } }  /* derived: renews it, note gone */
```

Target rules read only the fixed source and custom attributes, never a target
attribute. So the steps above give the same result node by node, and speed
relies on that. A rule ordered after other nodes' rules, such as `!global max`,
runs once they're done.

> [!NOTE]
>
> The run matches every map and target selector top-down, through one
> automaton. Entering a node, it steps its parent's state by the node's own
> facts, read from its source. That reaches the rules that apply.

`:root` is attached to the source tree's root. So a target with no map rules is
built on it alone. Every single child node takes it, lists stay missing, and
target rules read it.

The [README](README.md)'s sheet builds its target this way. The source is on
the left, and each target node is linked to its source. Entering `:root`:

```text
:root   · · · · · · · · · · · · · :root   ← pages mapped to Order
╰─ class Order
   ├─ property Id .hidden
   ├─ property Total
   ╰─ property PlacedAt
```

Entering `table`, with the query page not configured yet:

```text
:root   · · · · · · · · · · · · · :root
╰─ class Order  · · · · · · · ┬ · ╰─ page
   │                          ├  · · ╰─ query-page
   │                          ╰ · · · · ╰─ table   ← columns mapped
   ├─ property Id .hidden
   ├─ property Total
   ╰─ property PlacedAt
```

Done, with the query page configured last:

```text
:root   · · · · · · · · · · · · · :root
╰─ class Order  · · · · · · · ┬ · ╰─ page
   │                          ├  · · ╰─ query-page "Orders"
   │                          ╰ · · · · ╰─ table
   ├─ property Id .hidden                  │
   ├─ property Total · · · · · · · · · · · ├─ column "Total"
   ╰─ property PlacedAt  · · · · · · · · · ╰─ column "Placed at"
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

Rules that build without end fail. A node that stands where an ancestor stood,
with the same type, source and rules, would build the same below it. The run
reports [`circular-rules`](errors.md#circular-rules) and builds nothing more on
that path. Then it goes on with the rest.

```css
@target {
  box { inner: auto; }   /* a box in every box, without end */
}
```

A rule that ends the build deeper down sets each level apart, so nothing
fails:

```css
@target {
  box { inner: auto; }
  box box box { inner: none; }   /* three deep, then no more */
}
```

### Depth limit

A circle the check can't see still ends. A build that goes deeper than a limit
fails with [`max-depth-reached`](errors.md#max-depth-reached), and the target's
build stops there. The limit is 1000 levels by default, far above any real tree.
The command line raises or lowers it, here on the sheet above:

```text
$ cttt --max-depth 2

main.ctts:2:9: error: the build goes deeper than 2 levels [max-depth-reached]
  hint: cttt --max-depth 4
```

## Child nodes

The target never builds a node without a source. A list's item stands on a map
rule's attachment, and a single child node on its own or its parent's. A
[plus list](collection.md#plus-list)'s item with none attached stands on its
parent's, as a single child node does. Only a loaded node has no source.

A declaration that builds on none of the nodes it hits is
[`nothing-built`](errors.md#nothing-built). A target rule never adds, takes out
or reorders a list's child nodes ([Target](target.md#auto)). On a plus list
with none attached, it gives the one item, as on a single attribute.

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
| a union holding a node type    | only when a target rule gives it one of   |
|                                | its node types; a value configured        |
| a list                         | missing, map rules adding its items       |
| a list or hash of primitives   | missing, map rules adding an attachment   |
|                                | per value or node, target rules filling   |
|                                | each; with no attachment, target rules    |
|                                | give its items, as on the source          |
| a list of `node`               | as a list, a target rule giving an item   |
|                                | its node type; one no rule names left out |

An attribute typed with a [family](schema.md#family) builds as a `node` one
does. A target rule gives one of its members.

Where no target rule gives one, [`auto`](target.md#auto) is implied on a list's
or a hash's attachments. It's also implied on a required, concrete node type. An
optional node type, a [plus list](collection.md#plus-list), a `node` and a
family wait for a target rule.

### A primitive

Never built. Target rules configure it, once the node's children are done. It's
never given an attachment, so a map rule on it is a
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

Built by itself. Its source is the parent's unless a map rule maps another, as
if `select(:scope)` filled it ([Tree](tree.md#target-tree)). The README's
`table` takes its query page's source, `Order`.

A map rule that finds nothing leaves it unbuilt. Then it's
[`required-missing`](errors.md#required-missing) at the end.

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

Built only when a target rule gives it, with `auto` or `{ ... }`. A map rule
alone gives it a source, not the node.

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

Built only when a target rule gives it a node type, or `auto`. `auto` asks for
it and leaves the node type to another rule, as a required `node` does:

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

### A union

A [union](data-types/union.md) holding a node type is built as an optional
`node` is: only when a target rule gives it one of its node types. A value is
configured, as a primitive is. With no rule, an optional one stays missing.

`auto` is never implied. Written, it asks for one and builds nothing:

```css
@layer { tier { derived { index: after(main); } } }

@target schema {
  page { title: string | label?; body: table | panel?; }
  label { text: string?; }
  table; panel;
}

@target {
  page.entity { title: label { text: "entity"; } }
  page.query { title: "Query"; }
  page.query { body: auto; }             /* a feature: there is a body */
  page.query { body: table !derived; }   /* derived: which one */
}
```

The node stands on its parent's source, unless a map rule maps another. So a
map rule on the union is no [`value-in-map`](errors.md#value-in-map). Where the
union holds a value, the map rule is skipped, as a map rule works on lists,
hashes and nodes alone.

A union of node types alone, as `table | panel`, is
[`missing-node-type`](errors.md#missing-node-type) at the end in two cases:

- it's required, and no rule gives it
- `auto` asks for one, and no rule names it

A union a value fills too, as `string | label`, is
[`required-missing`](errors.md#required-missing) instead. A `none` after the
`auto` cancels the ask, and nothing fails. On the source both are
`required-missing`, as a required child node is.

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

As a list, where a target rule gives an item its node type. An item no rule
names is left out, as on a [union](#a-union)'s list. One an `auto` asks for
needs its node type, as a required `node` does. `::x(...)` picks the items by
their source ([Target](target.md#target-rules)).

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
> A required attribute that no rule fills is an
> [error](errors.md#required-missing). So is a required `node`, or one an `auto`
> asks for, that no target rule gives a
> [node type](errors.md#missing-node-type).

## In-place and imported nodes

A target node written in place or imported has no source
([Tree](tree.md#target-tree)). It comes from `@target tree` or
`@import target tree`. The build goes on top of it, never merging by ID:

- a node built with a key renews a loaded one that holds that ID
- one built without a key stands beside it
- a loaded node that no rule builds again keeps no source

Map rules give its attributes attachments where its schema allows. Each child is
built on one, attached to its own source. A `select()` on the loaded node
searches from the source's root, as if it started with `:root`.

A single child node that no map rule fills has no source to take, so it isn't
built. A target rule that gives it is
[`nothing-built`](errors.md#nothing-built), and a required one is
[`required-missing`](errors.md#required-missing).

Target rules hit it too. But a selector that tests the source, such as `#x`,
`.x` or `[x]`, never matches it:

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
