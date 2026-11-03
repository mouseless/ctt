# Examples

Sheets in the language of [language/](language/README.md); none bakes yet, since
`slots`, `components` and `relations` aren't built.

## Every target

One sheet using every target: entities get the query type named after their
plural, query types list their updater methods as action buttons, and those
buttons get labels.

```css
define metamodel { src: "./model.schema.json"; }
define model { src: "./model.json"; }
/* plural and is-command come from a plugin:
   bake --functions "node ./plugins/naming.js" */

define annotation {
  updater { target: method; }
  entity { target: type; }
}

define relation {
  query {
    opposite: locatable;
    target: type;
  }
  locatable {
    opposite: query;
    target: type;
  }
}

define layer {
  tier { theme { after: main; } }
}

annotations {
  /* commands that change state are updaters */
  :method:is-command { add: updater; }
}

relations {
  query:type.entity { add: c(types).filter(c(item).name.eq(c(type).name.plural())); }
}

slots {
  /* updaters show up as title actions */
  page.query ::title page-title:type::actions { add: c(type).methods.filter(a(updater)); }
}

components {
  page.query ::title ::actions(:method.updater) {
    add: button {
      label: l(c(member).name.title());
    }
  }

  page.query ::title ::actions > button:method.updater {
    variant: "primary" !theme max;
    tooltip: c(path, page).member.name " / " c(member).name !default;
  }
}
```

## Real baked features

Two existing baked features, rewritten as sheets. Both assume a base sheet that
gives every member its default component (`column:property { content: text;
}`) and sets the optional actions column where a table has actions
(`data-table:method { actions: action-column; }`). Without it, the column and dialog content they edit would render
missing-component placeholders, and the actions column rules would match
nothing. Both also use a `theme` tier and an `infra` level, defined as in
[Order](language/order.md).

### DescriptionProperty

```css
define annotation {
  ui-description { target: property, parameter; }
}

annotations !infra {
  :property[name$=description],
  :parameter[name$=description] {
    add: ui-description;
  }
}

components {
  field:property.ui-description { wide: true; }

  data-table::columns(.ui-description) > column !theme { content: dialog; }

  dialog.ui-description::open > button {
    icon: "pi pi-eye";
    label: l(c(member).name.title());
  }

  :parameter.ui-description { content: textarea; }
  input-group:parameter.ui-description { wide: true; }

  dialog:property::content > * { data: context-data !default { key: "parent"; } }
}
```

### DataTableDefaults

```css
slots {
  /* assumed navigation to the listed item type */
  data-table:method::columns { add: c(member).return-type.properties.filter(a(ui-data)); }
}

components {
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

  data-table::columns(.ui-data) > column {
    title: l(c(member).a(ui-data).label);
    exportable: true;
  }

  data-table::columns(.ui-data) > column::content > * {
    data: context-data !default !theme max {
      key: "parent";
      prop: "row." c(member).a(ui-data).prop;
    }
  }

  data-table::columns(.ui-data) > column::footer-template > * {
    data: context-data !default !theme max {
      key: "parent";
      prop: "data." c(member).a(ui-data).prop;
    }
  }

  page#(c(member).r(locatable).name) data-table::columns(:property:relation(locatable)) > column {
    hidden: true;
  }

  /* button defaults inside data tables */
  data-table action-column > button,
  data-table::columns ::open > button {
    variant: "text" !+10;
    rounded: true !+10;
    &:has-icon { label: "" !+10; }
  }
}
```

DataTableDefaults now covers everything except the export schema and three
imperative parts with no sheet form yet: reloading on action events, event
scoping, and the locatable label lookup. They wait for rules and plugin
functions that can express them. `:has-icon` is a plugin function checking the
member's icon annotation; `c(member).return-type` is a reference.
