# Node

A node is an item in a model's tree: a type, a property, a page. Its kind comes
from the schema ([Schema](schema.md)), and its attributes hold its values
([Attribute](attribute.md)).

```text
:root
└─ types
   └─ Order                   id Order          full id Order
      ├─ properties
      │  └─ Total             id Total          full id Order.Total
      └─ methods
         └─ Cancel            id Cancel         full id Order.Cancel
            └─ parameters
               └─ note        id note           full id Order.Cancel.note
```

- `:root` is a model's top node; its attributes are the schema's top ones
  (`types`, `pages`).
- A selector names a node's kind as its element: `type`, `method`, `page`
  ([Rule](rule.md#selectors)).
- A node's owner is the attribute named after its kind: a parameter's `method`,
  a method's or property's `type`.

## Ids

- A node's id is its `name`. `#cancel` finds it by name
  ([Rule](rule.md#selectors)), while `[name="Cancel"]` matches the text exactly,
  case and all.
- A full id joins the owners' ids and the node's own with `.`. A `.` inside a
  name is written `\.`, and a `\` as `\\`: `Order\.Line.Cancel` is method
  `Cancel` of type `Order.Line`.
- A ref names a node as the model writes it, unescaped: `Order.Line`. One naming
  two nodes (overloads) is a build error where it's named; duplicates alone are
  fine. One naming no node leaves the ref absent.
- `#order.line` is id `order` with the mark or child node `line`; `#order\.line`
  finds `Order.Line`.

> [!IMPORTANT]
>
> **Gap: Ids.** Which attribute is a kind's id: always `name` today, though a
> schema may hold kinds identified by another (`key`, `path`). And a child node
> a rule builds (`ui-data`) has none: its id, full id, `--id` path, and what
> `#x` matches on it. The id attribute is likely named in `@config`.

## Target nodes

A target node has a source node, which a map rule gives it
([Rule](rule.md#map-rules)). On a target node, `attr()`, `.x` and `[x]` read its
source: `page.query` is a page whose source is a query, `attr(name)` its
source's name. Target attributes are never read; a value to pass goes in a
custom property, or onto the source in a source rule.

> [!NOTE]
>
> **Gap: Ids on target nodes.** Whether `#x` on a target node reads its source's
> name, as `.x` and `[x]` do (`page#orders`), or takes `:source(#orders)`.

> [!IMPORTANT]
>
> **Gap: Roots.** `page` and `layout` were roots, always there and never added;
> now `:root`'s `pages: page*` is filled by a map rule.
