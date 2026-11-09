# Examples

Sheets in the language of [language/](language/README.md); none bakes yet, since
`@map`, `@target` and relations aren't built.

## Every at-rule

One sheet using every at-rule: types with an ID are entities, each queried by
the type named after its plural; a query's page lists its entity's updater
methods as action buttons, and those buttons get labels.

```css
@require "./base.bake";          /* shared rules, in sheets of their own */

@config { source-id: "name"; }   /* model.json names its nodes */

@import source {
  schema: "./model.schema.json";
  tree: "./model.json";
}

@source schema {
  type {
    entity: mark;
    locates: rel(type, locatable) opposite(queried-by, query)?;
  }
  method { updater: mark; }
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
  /* types with an id are entities */
  type:has(property#id) { entity: auto; }

  /* methods that aren't getters change state: they're updaters */
  method:not([name^="Get"]) { updater: auto; }

  type.entity {
    queried-by: first(select(:root type#(plural(attr(name)))));
  }
}

@map {
  :root { pages: select(type.query); }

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
shows in the diff, ready to translate.

```css
/* locale.bake */
@config { --locales: [] !default; }

@source schema {
  locale: locale?;
  locale { any: json; }
}

@target schema {
  locale: locale?;
  locale { any: json; }
}

@map {
  :root { locale: select(::locale); }
}

@target {
  locale::any { content: from-keys(var(--locales), part(value)) !global max; }
}

@export target tree {
  locale::any { file: concat("locale.", part(key), ".json"); }
}
```

An app requires it and adds the keys it uses, in source or target rules:

```css
@require "./locale.bake";

@target {
  page { title: add(--locales, attr(name)); }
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
`!global max` waits for every page. A source with no locale writes nothing.

## Real baked features

Two existing baked features, rewritten as sheets. Both assume a base sheet that
gives every node its default component (`column:property { component: text; }`)
and fills the optional actions column where a table has actions
(`data-table:method { actions: action-column; }`). Without it, the column and
dialog content they edit would render missing-component placeholders, and the
actions column rules would match nothing. Both also use a `theme` tier and an
`infra` level, defined as in [Layer](language/layer.md), and name nodes by
`name`, `@config { source-id: "name"; }`.

### DescriptionProperty

```css
@source schema {
  property { ui-description: mark; }
  parameter { ui-description: mark; }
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
    label: add(--locales, title(attr(name)));
  }

  *:parameter.ui-description { content: textarea; }
  input-group:parameter.ui-description { wide: true; }

  dialog:property::content > * { data: context-data !default { key: "parent"; } }
}
```

### DataTableDefaults

```css
@map {
  /* return-type is a ref to the listed item type */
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
    title: add(--locales, attr(label of attr(ui-data)));
    exportable: true;
  }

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
    &:method[ui-action.icon] { label: "" !+10; }   /* the source's icon */
  }
}
```

DataTableDefaults now covers everything except the export schema and three
imperative parts with no sheet form yet: reloading on action events, event
scoping, and the locatable label lookup. They wait for rules and functions that
can express them. `ui-data`, `ui-action` (an action's `icon` among its
attributes) and `label` come from a domain sheet; `return-type` is a ref.

> [!NOTE]
>
> **Gap: Comparing nodes.** DataTableDefaults also hides, on a query's page,
> the columns pointing back to what the query locates. That compares a
> column's property with the page's source, which waits for the coverage
> check's G4
> ([evals/baked-coverage/](../evals/baked-coverage/README.md#gaps)): inside a
> filter, `attr()` and `var()` read the node being tested
> ([Selector](language/selector.md#filters)), so `select()` can't reach the
> page.
