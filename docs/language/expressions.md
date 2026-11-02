# Expressions

Not built yet: everything but literals. `$` expressions (with `@`, `~` and
`:is()`), function calls, `l()` and `l"…"`, `+`, text conversions and JSON
values say "not supported yet".

A value is a literal, a JSON array or object, a `+` concatenation, a function
call (`l()` or a plugin function), or a `$` expression: a few roots, navigated
with `.`, the `@` and `~` shorthands, text conversions and `:is()` filtering.

- **Literals**: strings in double quotes only (`"text"`), numbers (`12`, `-3`,
  `1.5`), `true`, `false`, and `null` to clear a property (`icon: null;`);
  `remove:` removes a thing (`remove: button;`).
- **JSON values**: a `[` or `{` right after a declaration's `:` opens a JSON
  array or object, as strict JSON: `page-sizes: [5, 10, 25];`, `options: {
  "sortable": true };`. A `{` after a value (`add: button { ... }`) or a bare
  `add` opens a block instead.
- **Text conversions**: `.kebab()`, `.snake()`, `.camel()`, `.pascal()`,
  `.constant()`, `.title()`, `.sentence()`, `.upper()` and `.lower()` convert a
  text value: `$member.name.title()` turns `GetUsers` into `Get Users`,
  `$member.name.kebab()` into `get-users` and `$member.name.constant()` into
  `GET_USERS`. The parentheses make it a conversion: `$member@ui-data.title`
  reads the annotation's `title` property, while `$member@ui-data.title.upper()`
  converts it. Text has no fields, so `$member.name.title` is a build error.
- **Localized text**: `l(<expr>)` makes a value a localization key, as in
  `l($member.name)`; `l"Save changes"` is short for `l("Save changes")`. Every
  key hit goes to the `locale` export.
- **Names**: bare words the compiler resolves and checks at build time: kinds,
  roles, annotations, components and functions. `true`, `false` and `null` are
  reserved and never names.
- **`$` expressions**: `$` starts an expression rooted in the run context, and
  the root is whatever that context holds: a model value (`$member`, `$type`,
  `$types`, `$path(...)`) or a builder (`$fetch`, `$exec`).

| Root              | Value                                                            |
| ----------------- | ---------------------------------------------------------------- |
| `$member`         | the member the rule runs for                                     |
| `$type`           | its owning type, or itself when it is a type                     |
| `$types`          | every type in the domain model                                   |
| `$path(selector)` | nearest ancestor segment matching the selector (components only) |

| Form               | Meaning                                               | Example                                             |
| ------------------ | ----------------------------------------------------- | --------------------------------------------------- |
| `.name`            | read a field or collection                            | `$type.name`, `$type.methods`, `$member.parameters` |
| `.annotations(x)`  | an annotation and its properties                      | `$member.annotations(data-table).page-size`         |
| `@x`               | short for `.annotations(x)`                           | `$member@data-table.page-size`                      |
| `.relations(role)` | the member(s) on the other end playing the role       | `$type.relations(locatable)`                        |
| `~role`            | short for `.relations(role)`                          | `$type~locatable`                                   |
| `:is(selector)`    | keep items matching the selector; `,` = or            | `$type.methods:is(.updater)`                        |
| `.member`          | on a path segment, the member it renders              | `$path(page).member.name`                           |
| `#(<expr>)`        | inside a selector, a name computed from an expression | `$types:is(#(plural($type.name)))`                  |

- A role reads four ways. `.role` in a selector is the member's own role.
  `:relation(role)` in a selector, and `.relations(role)` (short `~role`) in an
  expression, are the other end. A role as the element in `relations`
  (`query:type.entity`) is that end, to set. `.annotations(role)` (short
  `@role`) is the annotation itself.
- `.relations()` returns one member or a list, depending on the role's
  multiplicity; `:is()` on a single value returns it or nothing.
- Example: `$type~child:is(#address)`.
