# Examples

Sheets in the language of the pages in [lang/](../README.md). The first two run
today, on one source tree: what's built, then the full sheet, its unbuilt parts
commented out, each under a `// waits for:` line. The rest waits for `@map`,
`@target` and relations.

The sheets and trees below are this page's own: the project in this folder,
with its own `main.ctts` and `source.json`, is a separate one.

The source tree both import, `source.json`:

```json
{
  "types": [
    {
      "id": "Order",
      "properties": [
        { "id": "Id" },
        { "id": "Total" }
      ],
      "methods": [
        { "id": "Delete" },
        { "id": "Cancel" }
      ]
    },
    {
      "id": "Customer",
      "methods": [
        { "id": "Delete" }
      ]
    }
  ]
}
```

## Built

Marks, a child node and a ref, given by ID:

```css
@import source {
  schema: "./source.schema.json";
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

It writes `.ctt/source.json`:

```json
{
  "types": [
    {
      "id": "Order",
      "entity": true,
      "sortBy": "Order/Id",
      "uiRoute": { "path": "orders" },
      "properties": [
        { "id": "Id", "hidden": true },
        { "id": "Total" }
      ],
      "methods": [
        { "id": "Delete", "dangerous": true },
        { "id": "Cancel" }
      ]
    },
    {
      "id": "Customer",
      "methods": [
        { "id": "Delete" }
      ]
    }
  ]
}
```

## Full

The same idea as a whole sheet, a page per entity in the target:

```css
@require "./rules/*";

@import source {
  schema: "./source.schema.json";
  tree: "./source.json";
}

// waits for: targets
// @import target schema "./pages.schema.json";

@source schema {
  type { entity: mark?; }
  property { hidden: mark?; }
  method { dangerous: mark?; }
}

// waits for: targets
// @target schema {
//   query-page {
//     title: string;
//     table: table;
//   }
//   table { columns: column*; }
//   column { title: string; }
// }

@layer {
  tier { theme { index: after(main); } }
}

@source {
  /* ids stay out of tables */
  property#id { hidden: auto; }

  // waits for: :has()
  // /* types with an id are entities */
  // type:has(> property#id) { entity: auto; }

  /* deleting an entity can't be undone */
  type.entity method#delete { dangerous: auto; }
}

// waits for: targets, functions
// @map {
//   /* a page per entity */
//   :root { pages: select(type.entity); }
//
//   /* each query page's table, its source the page's type */
//   query-page table { columns: select(property:not(.hidden)); }
// }

// waits for: targets, functions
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

// waits for: targets
// @export target tree "pages.json";
```

Today it hides `Id` alone, as `.entity` waits for `:has()`, so no `Delete` is
dangerous yet:

```json
{
  "types": [
    {
      "id": "Order",
      "properties": [
        { "id": "Id", "hidden": true },
        { "id": "Total" }
      ],
      "methods": [
        { "id": "Delete" },
        { "id": "Cancel" }
      ]
    },
    {
      "id": "Customer",
      "methods": [
        { "id": "Delete" }
      ]
    }
  ]
}
```

## Every at-rule

One sheet using every at-rule: classes with an ID are entities, each queried by
the class named after its plural; a query's page lists its entity's updater
methods as action buttons, and those buttons get labels.

```css
@require "./base.ctts";          /* shared rules, in sheets of their own */

@config { source-id: "name"; }   /* source.json names its nodes */

@import source {
  schema: "./source.schema.json";
  tree: "./source.json";
}

@source schema {
  class {
    entity: mark?;
    locates: rel(class, locatable) opposite(queried-by, query)?;
  }
  method { updater: mark?; }
}

@target schema {
  pages: page*;

  page {
    path: string;
    title: page-title;
  }
  page-title { actions: any*; }
  button {
    label: string?;
    variant: string?;
    tooltip: string?;
  }
}

@layer {
  tier { theme { index: after(main); } }
}

@source {
  /* classes with an id are entities */
  class:has(> property#id) { entity: auto; }

  /* methods that aren't getters change state: they're updaters */
  method:not([name^="Get"]) { updater: auto; }

  class.entity {
    queried-by: first(select(:root class#(plural(attr(name)))));
  }
}

@map {
  :root { pages: select(class.query); }

  /* the entity's updaters show up as title actions */
  page.query page-title { actions: select(::locates -> * method.updater); }
}

@target {
  page.query {
    path: kebab(attr(name));
    --page-name: attr(name);
  }

  page.query::title page-title::actions(:method.updater) {
    content: button { label: title(attr(name)); }
  }

  page.query::title page-title::actions button:method.updater {
    variant: "primary" !theme max;
    tooltip: concat(var(--page-name), " / ", attr(name)) !default;
  }
}

@export target tree "pages.json";
```

## Locale

A shared sheet writing the target's locale, a file per language, each holding
every text the app gives to localize: a key with no translation holds itself, so
a new one shows in the diff, ready to translate. An app keeps it next to its
entry sheet, or takes it from a package on a
[search path](../sheet.md#search-paths).

```css
/* locale.ctts */
@source schema {
  locales: locale#;

  locale { id: string; texts: string#; }
}

@import source tree "./locale.*.json" {
  locales: match(1) {
    texts: content();
  }
}

@target schema {
  locales: locale#;

  locale { id: string; texts: string#; }
}

@map {
  :root { locales: select(locale); }

  locale { texts: select(:root ::l); }
}

@target {
  locale { --locale: attr(id); }

  locale::texts(:string) {
    content:
      content()
      first(
        select(:root locale#(var(--locale))::texts(#(content()))),
        content()
      );
  }
}

@export target tree {
  locale::texts { file: concat("locale.", var(--locale), ".json"); }
}
```

An app requires it and gives each text it localizes as an `l`, read where it's
shown:

```css
@require "./locale.ctts";

@source schema {
  class { l: string#; }
}

@source {
  class { l: "page-title" attr(name); }
}

@target {
  page { title: select(::l(#page-title)); }
}
```

With pages `Order` and `Invoice`, and this `locale.fr.json`:

```json
{ "Order": "Commande", "Customer": "Client" }
```

The run writes `locale.fr.json`:

```json
{ "Order": "Commande", "Invoice": "Invoice" }
```

Every `l` is a key in each language's file, its translation there, else
itself; `Customer`, which no `l` gives, drops out. With no locale file, no
locale is built, so nothing is written.

A page holds the key, `Order`, and the UI looks it up in its language's file at
runtime, so a key with no translation shows as written.

## Real baked features

Two existing baked features, rewritten as sheets. Both assume a base sheet that
gives every node its default component and fills the optional actions column
where a table has actions:

```css
column:property { component: text; }
data-table:method { actions: action-column; }
```

Without it, the column and dialog content they edit would render
missing-component placeholders, and the actions column rules would match
nothing.

Both also use a `theme` tier and an `infra` level, defined as in
[Layer](../layer.md), and name nodes by `name`,
`@config { source-id: "name"; }`. The component dump names a table's column
`column`, a node type of its own, not an inline one.

### DescriptionProperty

```css
@source schema {
  property { ui-description: mark?; }
  parameter { ui-description: mark?; }
}

@source !infra {
  property[name$="Description"],
  parameter[name$="Description"] {
    ui-description: auto;
  }
}

@source {
  property.ui-description { l: "dialog-button" title(attr(name)); }
}

@target {
  field.ui-description { wide: true; }

  data-table::columns(.ui-description) column !theme { component: dialog; }

  dialog.ui-description::open > button {
    icon: "pi pi-eye";
    label: select(> #dialog-button);
  }

  input:parameter.ui-description::content { content: textarea; }
  input-group:parameter.ui-description { wide: true; }

  dialog:property::content > * { data: context-data !default { key: "parent"; } }
}
```

### DataTableDefaults

```css
@source {
  property.ui-data { l: "column-title" attr(label of attr(ui-data)); }
}

@map {
  /* return-type is a ref to the listed item class */
  data-table:method::columns {
    content: select(::return-type -> * property.ui-data);
  }
}

@target {
  data-table:method {
    rows: 5;
    paginator: true;
  }

  data-table:method action-column {
    frozen: true;
    align-right: true;
    exportable: false;
  }

  data-table::actions remote-action:method.ui-action {
    params: context-data !+10 {
      key: "parent";
      prop: "row";
    }
  }

  data-table::columns(.ui-data) column {
    title: select(> #column-title);
    exportable: true;
  }

  /* on a type's page, its source that type, a column pointing back to it is hidden */
  page { --page-type: attr(name); }
  data-table::columns column[property-type#(var(--page-type))] { hidden: true; }

  data-table::columns(.ui-data) column::component > * {
    data: context-data !default !theme max {
      key: "parent";
      prop: concat("row.", attr(prop of attr(ui-data)));
    }
  }

  data-table::columns(.ui-data) column::footer-template > * {
    data: context-data !default !theme max {
      key: "parent";
      prop: concat("data.", attr(prop of attr(ui-data)));
    }
  }

  /* button defaults inside data tables */
  data-table action-column > button,
  data-table::columns dialog::open > button {
    variant: "text" !+10;
    rounded: true !+10;
    &:method[ui-action[icon]] { label: "" !+10; }   /* the source's icon */
  }
}
```

DataTableDefaults now covers everything except the export schema and three
imperative parts with no sheet form yet: reloading on action events, event
scoping, and the locatable label lookup. They wait for rules and functions that
can express them.

`ui-data`, `ui-action` (an action's `icon` among its attributes) and `label`
come from a domain sheet; `return-type` and `property-type` are refs.
