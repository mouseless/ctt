# Examples

Two sheets on one source tree: what runs today, then the full one, its unbuilt
parts commented out, `// waits for: ...` above each.

In, `source.json`:

```json
{
  "types": [
    { "id": "Order", "properties": [{ "id": "Id" }, { "id": "Total" }], "methods": [{ "id": "Delete" }, { "id": "Cancel" }] },
    { "id": "Customer", "methods": [{ "id": "Delete" }] }
  ]
}
```

## Built

```cttl
@import source {
  schema: "./domain.schema.json";
  tree: "./source.json";
}

@source schema {
  type {
    entity: mark?;
    sort-by: ref(property)?;
    ui-route: ui-route?;
  }
  property { hidden: mark?; }
  method { dangerous: mark?; }
  ui-route { path: string; }
}

@source {
  /* orders are persisted */
  type#order { entity: auto; }

  /* ids stay out of tables */
  property#id { hidden: auto; }

  type#order {
    sort-by: first(select(property#id));
    ui-route: { path: "orders"; }
  }

  /* deleting an order can't be undone */
  type#order method#delete { dangerous: auto; }
}

@export source tree "source.json";
```

Out, `.ctt/source.json`:

```json
{
  "types": [
    {
      "id": "Order", "entity": true, "sortBy": "Order/Id", "uiRoute": { "path": "orders" },
      "properties": [{ "id": "Id", "hidden": true }, { "id": "Total" }],
      "methods": [{ "id": "Delete", "dangerous": true }, { "id": "Cancel" }]
    },
    { "id": "Customer", "methods": [{ "id": "Delete" }] }
  ]
}
```

## Full

```cttl
@require "./rules/*";

@import source {
  schema: "./domain.schema.json";
  tree: "./source.json";
}

@import target schema "./pages.schema.json";

@source schema {
  type { entity: mark?; }
  property { hidden: mark?; }
  method { dangerous: mark?; }
}

@target schema {
  query-page {
    title: string;
    table: table;
  }
  table { columns: column*; }
  column { title: string; }
}

@layer {
  tier { theme { index: after(main); } }
}

@source {
  /* ids stay out of tables */
  property#id { hidden: auto; }

  /* types with an id are entities */
  type:has(> property#id) { entity: auto; }

  /* deleting an entity can't be undone */
  type.entity method#delete { dangerous: auto; }
}

// waits for: a node type given to a `node`
// @map {
//   /* a page per entity */
//   :root { pages: select(type.entity); }
//
//   /* each query page's table, its source the page's type */
//   query-page table { columns: select(property:not(.hidden)); }
// }

// waits for: a node type given to a `node`, the text functions
// @target {
//   /* every page is a query page */
//   page { component: query-page; }
//
//   /* a query page is titled after its type's plural */
//   query-page !theme { title: plural(attr(id)); }
//
//   /* a column is titled after its property */
//   column { title: title(attr(id)); }
// }

@export source tree "source.json";

@export target tree "pages.json";
```

Out today, `.ctt/source.json`: `Id` is hidden, Order is an entity and its
`Delete` dangerous. `.ctt/pages.json` is `{}`, as its map and target rules wait.

```json
{
  "types": [
    { "id": "Order", "entity": true, "properties": [{ "id": "Id", "hidden": true }, { "id": "Total" }], "methods": [{ "id": "Delete", "dangerous": true }, { "id": "Cancel" }] },
    { "id": "Customer", "methods": [{ "id": "Delete" }] }
  ]
}
```
