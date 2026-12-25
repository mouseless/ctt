# Examples

Sheets in the language of the pages in [lang/](../README.md). The first two run
on one source tree: a short one, then the full sheet. The rest assume trees and
sheets of their own.

The sheets and trees below are this page's own. The project in this folder is a
separate one, with its own `main.ctts` and `source.json`.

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

@map {
  /* a page per entity */
  :root { pages: select(type.entity); }

  /* each query page's table, its source the page's type */
  query-page table { columns: select(property:not(.hidden)); }
}

@target {
  /* every page is a query page */
  page { component: query-page; }

  /* a query page is titled after its type's plural */
  query-page !theme { title: plural(attr(id)); }

  /* a column is titled after its property */
  column { title: title(attr(id)); }
}

@export source tree "source.json";

@export target tree "pages.json";
```

It hides `Id`. It makes Order an entity, and its `Delete` dangerous. It writes
`.ctt/source.json`:

```json
{
  "types": [
    {
      "id": "Order",
      "entity": true,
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

And `.ctt/pages.json`, a page for the one entity:

```json
{
  "pages": [
    {
      "component": {
        "$type": "QueryPage",
        "title": "Orders",
        "table": {
          "columns": [
            { "title": "Total" }
          ]
        }
      }
    }
  ]
}
```

## Every at-rule

One sheet that uses every at-rule:

- classes with an ID are entities
- each entity is queried by the class named after its plural
- a query's page lists its entity's updater methods as action buttons
- those buttons get labels

```css
@require "./base.ctts";          /* shared rules, in sheets of their own */

@config { source-id: "name"; }   /* source.json names its nodes */

@import source {
  schema: "./domain.schema.json";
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
  page-title { actions: node*; }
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

A shared sheet that writes the target's locale, a file per language. Each file
holds every text the app gives to localize. A key with no translation holds
itself, so a new one shows in the diff, ready to translate.

An app keeps the sheet next to its entry sheet, or takes it from a package on a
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

  locale::texts {
    content:
      content()
      first(
        select(:root locale#(var(--locale))::texts > #(content())),
        content()
      );
  }
}

@export target tree {
  locale::texts { file: concat("locale.", var(--locale), ".json"); }
}
```

An app requires it and gives each text it localizes as an `l`. The text is read
where it's shown:

```css
@require "./locale.ctts";

@source schema {
  class { l: string#; }
}

@source {
  class { l: "page-title" attr(name); }
}

@target {
  page { title: select(> #page-title); }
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

Every `l` is a key in each language's file. It holds its translation there,
else itself. `Customer`, which no `l` gives, drops out. With no locale file, the
rules on `locale` hit no node, so the run [fails](../errors.md#no-hit).

A page holds the key, `Order`. The UI looks it up in its language's file at
runtime, so a key with no translation shows as written.

## Real app features

Two features of baked, an existing app, as its coverage check runs them, in
[ux/](../../misc/evals/baked-coverage/ui/ux/). They use that check's sheets for
the model, layers, components, data and actions.

The layers sheet defines a `theme` tier and an `infra` level, as in
[Layer](../layer.md). The check's default theme gives every node its default
component.

### DescriptionProperty

Description properties and parameters are wide, and a description column opens
its text in a dialog:

```css
@source {
  /* a parameter's name is camelCase: baked pascalizes it first; no
     parameter in the playground ends with Description */
  property[name$="Description"],
  method > parameter[name$="Description"],
  method > parameter[name="description"] !allow-no-hit !infra {
    ui-description: auto;
  }
}

@map !theme {
  /* a description column's content is its property, not the property's
     type: baked's dialog is a property component, its content the
     property's own (theme/theme.ctts) */
  data-table > column.ui-description::content !+10 {
    content: first(select(:scope));
  }
}

@target !theme {
  fieldset > field.ui-description {
    wide: true;
  }
  form-page input-group:parameter.ui-description {
    wide: true;
  }
  input:parameter.ui-description::content !+10 {
    content: textarea;
  }
  data-table > column.ui-description::content !+10 {
    content: dialog;
  }
  dialog:property.ui-description::open > button {
    icon: "pi pi-eye";
    label: lstring { key: title(attr(name)); }
  }
  /* what the dialog itself was given */
  dialog:property::content > * {
    value: context {
      key: "parent";
      prop: "data";
    } !default
  }
}
```

### DataTableDefaults

A data table pages its rows, titles its columns, and fills its action column. A
row action publishes under its type's name, and the table reloads on it:

```css
@source schema {
  type { label-prop: string?; }
}

@source !theme {
  /* the prop a locatable is labeled by: its first label's, else its id's */
  type.locatable {
    label-prop: attr(prop of attr(ui-data of first(attr(labels), attr(id-property))));
  }
}

@map !theme {
  /* a data table reloads on its action column's events, one per action, under
     its type's name as the column publishes it */
  data-table:method > reactions {
    reload: select(::row-type -> type > method.row-action);
  }
}

@target !theme {
  data-table:method {
    rows: 5;
    paginator: true;
  }
  data-table > column.ui-data {
    title: lstring { key: attr(label of attr(ui-data)); }
    exportable: true;
  }
  /* on a locatable's own page, a column pointing back to it hides */
  *page:type {
    --page-type: attr(name);
  }
  *page:type data-table column:property[property-type#(current(var(--page-type)))][property-type.locatable] {
    hidden: true;
  }
  /* a column's content shows its property's type (theme/theme.ctts), so
     the column passes its property's prop down */
  data-table column.ui-data {
    --column-prop: attr(prop of attr(ui-data));
  }
  /* a locatable's column shows the prop its type is labeled by */
  data-table column:property[property-type.locatable] {
    --column-prop: concat(attr(prop of attr(ui-data)), ".", attr(label-prop of attr(property-type)));
  }
  data-table > column.ui-data::content > * !theme max {
    value: context {
      key: "parent";
      prop: concat("row.", var(--column-prop));
    } !default
  }
  data-table > column.ui-data::content > dialog !theme max {
    data: context {
      key: "parent";
      prop: concat("row.", var(--column-prop));
    } !default
  }
  data-table footer column.ui-data::content > * !theme max {
    value: context {
      key: "parent";
      prop: concat("data.", var(--column-prop));
    } !default
  }
  composite request:method.ui-action !+10 {
    params: context {
      key: "parent";
      prop: "row";
    }
  }

  data-table::actions > column {
    frozen: true;
    align-right: true;
    exportable: false;
  }

  composite button,
  data-table column dialog > button !+10 {
    variant: "text";
    rounded: true;
  }

  /* a button with an icon has no label: a row action that
     ux/actions-as-buttons.ctts gives one, and a description's open button
     (ux/description-property.ctts); an Add row action has no case */
  composite button:method.api-action(:is([http-method="DELETE"], [http-method="PATCH"], [http-method="PUT"])),
  data-table column dialog > button !+10 {
    label: none;
  }

  /* an action a data table shows in its rows publishes under its type's name,
     so two tables' actions don't collide; its dialog's form closes the dialog */
  composite button:method.ui-action > publish,
  composite button:method.ui-action > request > publish {
    event: concat(kebab(attr(name of attr(type))), ":", attr(event of attr(ui-action)));
  }

  data-table:method[row-type:has(> method.row-action)] {
    reactions: auto;
  }
  data-table reactions::reload(:method) {
    content: on {
      event: concat(kebab(attr(name of attr(type))), ":", attr(event of attr(ui-action)));
    }
  }
}
```

`ui-data`, `ui-action`, `ui-description`, `labels` and `id-property` come from
the domain sheets, and `row-type` and `row-action` from the sheet that makes a
list a data table. `type`, `row-type` and `property-type` are refs.
