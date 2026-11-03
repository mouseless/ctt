# Expressions

Not built yet: everything but literals. Context reads, function calls,
localized text, `var()`, joined texts, lists and JSON objects say "not supported
yet".

A value is a literal, a JSON object, or a call: a function, reading the run's
context or a sheet's value, then navigated with `.`. Calls and `.` are all an
expression has; there are no other symbols. Texts side by side join into one,
and several values separated by commas make a list.

- **Literals**: strings in double quotes only (`"text"`), numbers (`12`, `-3`,
  `1.5`), `true`, `false`, and `none` to clear a value (`icon: none;`), as CSS
  writes `content: none`.
- **Joining**: texts written side by side join into one, as CSS's `content`
  does: `prop: "row." c(member).a(ui-data).prop;`. Only texts join (strings,
  templates, calls giving text); numbers or names side by side are a build
  error, so a forgotten comma in a list fails.
- **Lists**: values separated by commas, as CSS writes `font-family`:
  `page-sizes: 5, 10, 25;`, `route-parts: c(type).name.plural(), "items";`. A
  list property given one value holds a list of one. A list takes no brackets;
  `[` starting a value is a build error. Inside a call, commas separate the
  arguments, so a list is always a whole value.
- **JSON objects**: a `{` right after a declaration's `:` opens a JSON object,
  as strict JSON, arrays inside it included: `options: { "sortable": true };`.
  A `{` after a value (`add: button { ... }`) or a bare `add` opens a block
  instead.
- **Calls**: `f(x, a)` calls a function, standard or plugin; `x.f(a)` is the
  same call written on its first argument, so calls chain:
  `c(member).name.words().without("Get").join()`. [functions.md](functions.md)
  lists the standard ones. The parentheses make a call:
  `c(member).a(ui-data).title` reads the annotation's `title` property, while
  `c(member).a(ui-data).title.uppercase()` converts it. Text has no fields, so
  `c(member).name.title` is a build error.
- **Localized text**: `l(<expr>)` makes a value a localization key, as in
  `l(c(member).name)`; ``l`Save changes` `` is short for `l("Save changes")`,
  written as a JavaScript tagged template. A template is plain text, with no
  `${…}`. Every key hit goes to the `locale` export.
- **Sheet values**: `var(--name)` reads a value a `config` sets, as CSS reads a
  custom property: `var(--base-namespace)` ([sheets](sheets.md#config)).
- **Names**: bare words the compiler resolves and checks at build time: kinds,
  roles, annotations, components and functions. `true`, `false` and `none` are
  reserved and never names.

## Context, annotations and relations

Four functions start or step through most expressions. Each has a short, a
medium and a long name, all the same function and all reserved, so no plugin
function takes one; examples use the short ones.

| Short | Medium | Long          | Reads                                      |
| ----- | ------ | ------------- | ------------------------------------------ |
| `c`   | `ctx`  | `context`     | the run's context, by root (below)         |
| `a`   | `anno` | `annotations` | `.a(x)`: an annotation and its properties  |
| `r`   | `rel`  | `relations`   | `.r(role)`: the member(s) on the other end |
| `l`   | `l10n` | `localize`    | a localization key (above)                 |

| Root                | Value                                                            |
| ------------------- | ---------------------------------------------------------------- |
| `c(member)`         | the member the rule runs for                                     |
| `c(type)`           | its owning type, or itself when it is a type                     |
| `c(types)`          | every type in the domain model                                   |
| `c(item)`           | the current item, inside `map()` and `filter()`                  |
| `c(path, selector)` | nearest ancestor segment matching the selector (components only) |

| Form       | Meaning                                               | Example                             |
| ---------- | ----------------------------------------------------- | ----------------------------------- |
| `.name`    | read a field or collection                            | `c(type).name`, `c(type).methods`   |
| `.kind`    | the nearest owner of that kind, as in filters         | `c(type).namespace`                 |
| `.full-id` | the member's full id as text, as a reference names it | `c(type).namespace.full-id`         |
| `.a(x)`    | an annotation and its properties                      | `c(member).a(data-table).page-size` |
| `.r(role)` | the member(s) on the other end playing the role       | `c(type).r(locatable)`              |
| `.f(args)` | a function called on the value                        | `c(type).name.plural()`             |
| `.member`  | on a path segment, the member it renders              | `c(path, page).member.name`         |

- A role reads four ways. `.role` in a selector is the member's own role.
  `:relation(role)` in a selector, and `.r(role)` in an expression, are the
  other end. A role as the element in `relations` (`query:type.entity`) is that
  end, to set. `.a(role)` is the annotation itself.
- `.r()` returns one member or a list, depending on the role's multiplicity.
- On a list, `.field`, `.a()` and `.r()` read each item and join the results
  into one list, as a selector works on a set:
  `c(member).r(initializer).parameters` is every initializer's parameters.
  Functions take the list itself: `.first()`, `.join()`, `.length`.
- Where one value is expected, a function of text or a declaration's value, a
  list of one item is that item and an empty list is nothing; more than one is
  an error at the rule, naming the member.
- Inside `map` and `filter`, `a()` and `r()` written without a value read the
  current item, as CSS's `attr()` reads the element a rule applies to:
  `c(type).methods.filter(a(initializer))`. Selectors stay out of expressions;
  `filter` with the [comparisons](functions.md) does their job.
- `.full-id` joins the member's and its owners' names with `.`, unescaped:
  `Baked.Playground.Orm.Parent`, the text a reference holds.
- Example: `c(type).r(child).filter(a(entity)).first().name`.
