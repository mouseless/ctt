# Examples

Two existing baked features, rewritten as sheets in the language of
[specs.md](specs.md); neither bakes yet, since `slots` and `components` aren't
built. Both assume a base sheet that
gives every member its default component (`column:property { add: text; }`) and
adds the optional actions column where a table has actions (`data-table::actions
{ add; }`). Without it, the column and dialog content they edit would render
missing-component placeholders, and the actions column rules would match
nothing. Both also use a `theme` tier and an `infra` level, defined as in
[Order](specs.md#order).

## DescriptionProperty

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

  data-table::columns(.ui-description) > column !theme { add: dialog; }

  dialog.ui-description::open > button {
    icon: "pi pi-eye";
    label: l($member.name.title());
  }

  :parameter.ui-description { add: textarea; }
  input-group:parameter.ui-description { wide: true; }

  dialog:property::content > * { data: $fetch.parent() !default; }
}
```

## DataTableDefaults

```css
slots {
  /* assumed navigation to the listed item type */
  data-table:method::columns { add: $member.return-type.properties:is(.ui-data); }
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

  data-table::actions remote-action:method.ui-action { params: $fetch.parent("row") !+10; }

  data-table::columns(.ui-data) > column {
    title: l($member@ui-data.label);
    exportable: true;
  }

  data-table::columns(.ui-data) > column::content > * {
    data: $fetch.parent("row." + $member@ui-data.prop) !default !theme max;
  }

  data-table::columns(.ui-data) > column::footer-template > * {
    data: $fetch.parent("data." + $member@ui-data.prop) !default !theme max;
  }

  page#($member~locatable.name) data-table::columns(:property:relation(locatable)) > column {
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
member's icon annotation; `$member.return-type` is a reference.
