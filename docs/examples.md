# Examples

Sheets in the language of [language/](language/README.md); none bakes yet, since
`@map`, `@target` and relations aren't built.

## Every at-rule

One sheet using every at-rule: classes with an ID are entities, each queried by
the class named after its plural; a query's page lists its entity's updater
methods as action buttons, and those buttons get labels.

```css
@require "./base.bake";          /* shared rules, in sheets of their own */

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
only the keys rules used: a key with no translation holds itself, so a new one
shows in the diff, ready to translate. An app keeps it next to its entry sheet,
or takes it from a package on a [search path](language/sheet.md#search-paths).

```css
/* locale.bake */
@config { --locale-keys: empty !default; }

@source schema {
  locale: locale?;
  locale { any: language; }
  language { any: string; }
}

@target schema {
  locale: locale;
  locale { any: language; }
  language { any: string; }
}

@map {
  :root { locale: select(> locale); }
}

@target {
  locale::any { content: from-keys(var(--locale-keys), part(content)) !global max; }
}

@export target tree {
  locale > language { file: concat("locale.", part(key), ".json"); }
}
```

An app requires it and adds the keys it uses, in source or target rules:

```css
@require "./locale.bake";

@target {
  page { title: add(--locale-keys, attr(name)); }
}
```

With pages `Order` and `Invoice`, and this source locale:

```json
{ "locale": { "fr": { "Order": "Commande", "Customer": "Client" } } }
```

The run writes `locale.fr.json`:

```json
{ "Order": "Commande", "Invoice": "Invoice" }
```

[`add()`](language/function.md#add) collects the keys,
[`from-keys()`](language/function.md#from-keys) cuts each language to them, and
`!global max` waits for every page. A source with no locale leaves the target's
locale built but empty, so nothing is written. A page holds the key, `Order`,
and the UI looks it up in its language's file at runtime, so a key with no
translation shows as written.

## Real baked features

Two existing baked features, rewritten as sheets. Both assume a base sheet that
gives every node its default component (`column:property { component: text; }`)
and fills the optional actions column where a table has actions
(`data-table:method { actions: action-column; }`). Without it, the column and
dialog content they edit would render missing-component placeholders, and the
actions column rules would match nothing. Both also use a `theme` tier and an
`infra` level, defined as in [Layer](language/layer.md), and name nodes by
`name`, `@config { source-id: "name"; }`. The component dump names a table's
column `column`, a node type of its own, not an inline one.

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

@target {
  field.ui-description { wide: true; }

  data-table::columns(.ui-description) column !theme { component: dialog; }

  dialog.ui-description::open > button {
    icon: "pi pi-eye";
    label: add(--locale-keys, title(attr(name)));
  }

  *:parameter.ui-description { content: textarea; }
  input-group:parameter.ui-description { wide: true; }

  dialog:property::content > * { data: context-data !default { key: "parent"; } }
}
```

### DataTableDefaults

```css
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
    title: add(--locale-keys, attr(label of attr(ui-data)));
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
can express them. `ui-data`, `ui-action` (an action's `icon` among its
attributes) and `label` come from a domain sheet; `return-type` and
`property-type` are refs.
