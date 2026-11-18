# Transformation

> [!WARNING]
>
> Not built yet: the target tree, map and target rules.

A run transforms in two passes. First the source rules build the source tree,
to the end; then map and target rules build the target tree depth first, over a
source tree that no longer changes.

## Source tree

Every source rule runs, in its [order](layer.md#run-flow), before any target
node is built. Map and target rules see the source tree as the source rules left
it.

## Target tree

The target tree is built only when something needs it, an `@export target` or
[`cttt inspect`](../docs/inspect.md), and then whole, depth first from its root,
each node in the [phases](declaration.md#phases) its attributes take, before any
[export](export.md) runs, so an export's rules select on the finished tree:

1. A node's type is known on entering it, from its schema or from a target rule
   on its parent.
2. Its [custom properties](function.md#var) are set, each before its tier's
   builds, for its later rules and every node under it to read.
3. The [map rules](target.md#map-rules) matching it give its attributes their
   source nodes, on any node at any depth, with a source or without.
4. Its [target rules](target.md#target-rules) build: its child nodes, and their
   types. Each child node is then built the same way, its whole subtree before
   the next one.
5. Its target rules configure its primitives, once its children are done.

Orders work as on the source: each tier builds, then configures, and
`!global max` runs after everything ([Layer](layer.md#run-flow)). A custom
property is set before its tier's builds, and an `@error` checks the whole
target tree once it's built.

Target rules read only the fixed source and custom properties, never a target
attribute, so the steps above give the same result node by node, which
[speed](../docs/speed.md#target-build) relies on. A rule ordered after other
nodes' rules, such as `!global max`, runs once they're done.

`:root` is attached to the source tree's root, so a target with no map rules is
built on it alone: every single child node takes it, lists stay empty, and
target rules read it.

The [README](README.md)'s sheet builds its target this way, the source on the
left and each target node linked to its source. Entering `:root`:

```text
(root)  · · · · · · · · · · · · · :root   ← pages mapped to Order
╰─ class Order
   ├─ property Id .hidden
   ├─ property Total
   ╰─ property PlacedAt
```

Entering `table`, the query page not configured yet:

```text
(root)  · · · · · · · · · · · · · :root
╰─ class Order  · · · · · · · ┬ · ╰─ page
   │                          ├  · · ╰─ query-page
   │                          ╰ · · · · ╰─ table   ← columns mapped
   ├─ property Id .hidden
   ├─ property Total
   ╰─ property PlacedAt
```

Done, the query page configured last:

```text
(root)  · · · · · · · · · · · · · :root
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

## Child nodes

A node's attributes are built as its [schema](schema.md) says:

| Attribute                      | Built                                     |
| ------------------------------ | ----------------------------------------- |
| a primitive                    | never: target rules configure it          |
| a required, concrete node type | by itself, its source the parent's unless |
|                                | mapped                                    |
| a required `any`               | as the node type a target rule gives, on  |
|                                | the parent's                              |
| an optional node type          | only when a target rule gives it: `auto`, |
|                                | `{ ... }`                                 |
| an optional `any`              | only when a target rule gives it a node   |
|                                | type, or `auto`                           |
| a list                         | empty, map rules adding its items         |
| a list of `any`                | as a list, a target rule giving each item |
|                                | its node type                             |
| any key, `any: ...`            | a key per key its source has, a primitive |
|                                | one empty                                 |

### A primitive

Never built: target rules configure it, once the node's children are done.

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
built, with no source.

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

### A required `any`

Built as the node type a target rule gives.

```css
@target schema {
  page { component: any; }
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

### An optional `any`

Built only when a target rule gives it a node type, or `auto`, which asks for it
and leaves the node type to another rule, as a required `any` does:

```css
@layer { tier { derived { index: after(main); } } }

@target schema {
  page { aside: any?; }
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

### A list of `any`

As a list, each item needing its node type from a target rule, as a required
`any` does; `::x(...)` picks the items by their source
([Target](target.md#target-rules)).

```css
@target schema {
  toolbar { actions: any*; }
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

### Any key

A key per key its source has, each built as its type says, on its source's
node under the same key, so `::any` matches them and
[`part(key)`](function.md#part) gives each one's name. A key of a primitive type
is never built, only configured, so it starts empty, and being required asks a
value only of the keys rules give:

```css
@target schema {
  locale: locale;
  locale { any: language; }
  language { any: string; }
}

@map {
  :root { locale: select(> locale); }   /* the source's, with en and fr */
}

@target {
  locale::any { content: part(content); }   /* en and fr, each a copy of its source's */
}
```

> [!IMPORTANT]
>
> A required attribute no rule fills is an [error](errors.md#required-missing),
> and so is a required `any`, or an item of a list of `any`, no target rule
> gives a [node type](errors.md#missing-node-type).

## In-place and imported nodes

A target node written in place or imported, with `@target tree` or `@import
target tree`, has no source ([Tree](tree.md#target-tree)), and is built as any
other. It merges with what map rules build by ID, as trees merge
([Tree](tree.md#merging)).

Map rules fill its attributes with source nodes where its schema allows, each
child they add attached to its own source; a single child node no map rule fills
has no source either, and a `select()` on it searches from the source's root, as
if it started with `:root`.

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
