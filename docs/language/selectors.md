# Selectors

Not built yet: `>`, `::slot` and positions, `:is()`, `:not()`, `:has()`,
`:relation()`, functions as filters, `#(…)`, grouping with `&`, and the range
operators `<`, `<=`, `>` and `>=`.

## Compound selectors

A compound selects one thing and filters it, in this order: element, filters,
slot, position filters.

The parts:

- `element`: what the target configures, an annotation, role end or component.
  `*` means any; leaving it out means `*`.
- `:kind`: the member's kind, one the metamodel defines (`:type`, `:method`,
  ...). `:member` means any kind.
- `.annotation`: the member has the annotation, its own role included. Short for
  `:annotation(name)`.
- `:annotation(name filters)`: has the annotation, filtered by its own
  properties: `:annotation(ui-data[label])`, `:annotation(entity[rank])`. A bare
  `[property]` is truthiness, as for fields below: `rank: 0` fails
  `entity[rank]`. Only property filters go inside, and a property the annotation
  doesn't declare is an error. Pairs with `:relation(role filters)`.
- `#name`: the member's id, short for `:id(name)` and `[id=name]`. `#(expr)`
  computes it.
- `[field op value]`, `[field]`: a member field, with `=`, `^=`, `$=` or `*=`. A
  value is a string, matched as written, case and all, a kebab name, matched
  after the PascalCase mapping, a number or `true`/`false`:
  `[name$="Description"]` and `[name$=description]` are the same filter, and
  `[rank=3]`, `[abstract=false]` compare values. Bare `[field]` is true when the
  field is truthy, as in JavaScript: missing, `null`, `false`, `0` and `""` are
  falsy; `[]` and `{}` are truthy.
- `<`, `<=`, `>` and `>=` compare a number field, as CSS's media queries write
  ranges: `[value>=100][value<200]`. A missing or non-number field fails them.
- `[field filters]`: a field whose value is a member (a reference, or an owner),
  filtered like one: `[method#update]` is a parameter whose `method` is
  `update`, `[type.entity]` a member whose `type` is an entity. An owner is a
  field named after its kind: a parameter's `method`, a method's or property's
  `type`. One level only, no nested brackets.
- `:has(...)`: has a descendant member, following the metamodel's children.
- `:relation(role filters ...)`: has a related member playing `role`; a space
  inside means the next hop.
- `:is(...)`, `:not(...)`: or, not.
- `:function(args)`: a function as a filter, passing when its result is truthy,
  with the member passed first.
- `::slot`: a slot of the component (component paths only).
- `::slot(filters)`: the slot's positions, filtered by member and by `:first`,
  `:last`, `:nth(n)`.

How the parts combine:

- A filter belongs to the nearest part on its left: owner filters go before
  `::slot`, position filters inside `::slot(...)`.
- Order is free within a part. `.a.b` and several brackets mean "and"; `:is(.a,
  .b)` means "or".
- `:has()` follows children only. Relations are reached only through
  `:relation()`, one written hop at a time, so nothing walks in circles.
- Position filters count within what the rest of the parentheses matched:
  `::actions(:method.updater:last)` is the last updater.
- Inside brackets, `.` is still an annotation filter; selectors have no dot
  navigation.
- Filters only ever see members: kinds, annotations, ids, fields, relations and
  plugin functions (`:has-icon` checks the member's icon annotation). Component
  values are never filterable.

```css
input:parameter#note[method#update]
:parameter[method:has(.ui-description)]
:type.entity:relation(query.paginated default-method primary-parameter#name)
```

## Member paths and grouping

A rule's member comes from its selector. Domain targets walk the metamodel's
children with spaces; UI targets filter the member each component renders.

```css
annotations {
  :type.entity :method#delete { add: dangerous; }          /* delete methods of entities */
}

components {
  page.query ::title ::actions > button:method.updater { ... }
}
```

Rules sharing a member filter can group under it, with a trailing `&`, as in CSS
nesting; the outer compound lands where the `&` is, at the end:

```css
:method.updater {
  page.query ::title ::actions > button& { ... }   /* = ... > button:method.updater */
  data-table action-column > button& { ... }
}
```

- `c(member)` is the member of the selector's last compound, or the member a
  selected position holds.
- Plugin functions are ordinary filters, anywhere in a path:
  `:method:is-command`.
