# Target

> [!WARNING]
>
> Not built yet: map and target rules, skipped with a warning.

Map rules fill the target tree with source nodes, and target rules transform
what they build, the [tree](tree.md#target-tree) attaching each target node to
its source. How the two build the target together is in
[Transformation](transformation.md#target-tree).

From this source tree:

```json
{
  "types": [
    { "id": "Order", "query": true },
    { "id": "Audit" }
  ]
}
```

these rules:

```css
@target tree {
  "pages": [{ "component": { "$type": "Text" } }]
}

@map {
  /* a page per query type: only `Order` in the sample */
  :root { pages: select(type.query); }
}

@target {
  /* pages of query types become `query-page` */
  page.query { component: query-page; }

  /* title out of id: Order -> Orders */
  query-page { title: plural(attr(id)); }
}
```

build this target tree:

```json
{
  "pages": [
    { "component": { "$type": "Text" } },
    {
      "component": {
        "$type": "QueryPage",
        "title": "Orders"
      }
    }
  ]
}
```

## Map rules

A map rule names a target node and the attribute of it to fill, as a target rule
does; its value is source nodes:

```css
@map {
  :root { pages: select(type.query); }

  page.query page-title {
    actions: select(::locates -> * method.initializer, method[is-public]);
  }

  /* no notes column: a later rule takes it out */
  page.query data-table {
    columns: exclude(select(::locates -> * property#notes));
  }
}
```

[`select()`](function.md#select)'s selectors are relative to the target node's
source; one starting with `:root`, or on a node with no source, searches from
the source's root. Rules filling one attribute merge as any
[list](attribute.md#lists) does, a source reached twice getting one position.
`page-title { actions: ... }` fills every position, and
`::actions(:method) { content: ... }` fills some.

## Target rules

```css
@target {
  page { path: kebab(attr(id)); }
  page.query {
    title: { text: localize(title(attr(id))); }
    component: data-table { rows: 10; }
  }
  page.query::title page-title::actions(:method.initializer) {
    content: button { label: localize(title(attr(id))); }
  }
  data-table::columns(.label) data-table--column { frozen: true; }
}
```

A path reads from the outside in. `page::title` is page's own attribute, while
`page ::title`, with a space, is any `::title` below a page; a path not starting
at `:root` matches anywhere. A rule reaching a node hits what's there however it
got there, built in place or by another rule, whenever it's built. Data and
action kinds (`context-data`, `remote-action`, ...) come from the component
dump, `components.bake` ([Packages](../packages.md#npm)), like any other; the
language names none.

---

**Related:**

- [Rule](rule.md)
- [Tree](tree.md)
- [Transformation](transformation.md)
- [Export](export.md)
- [Layer](layer.md)
