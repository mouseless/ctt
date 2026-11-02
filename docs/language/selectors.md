# Selectors

Not built yet: `>`, `::slot` and positions, `:is()`, `:not()`, `:has()`,
`:relation()`, functions as filters, `#(…)`, and grouping with `&`.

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
  `entity[rank]`. A property the annotation doesn't declare is an error. Pairs
  with `:relation(role filters)`.
- `#name`: the member's id, short for `:id(name)` and `[id=name]`. `#(expr)`
  computes it.
- `[field op value]`, `[field]`: a member field, with `=`, `^=`, `$=` or `*=`. A
  value is a string, matched as written, or a kebab name, matched after the
  PascalCase mapping: `[name$="Description"]` and `[name$=description]` are the
  same filter. Bare `[field]` is true when the field is truthy, as in
  JavaScript: missing, `null`, `false`, `0` and `""` are falsy; `[]` and `{}`
  are truthy.
- `[field filters]`: a field whose value is a member (a reference, or an owner),
  filtered like one: `[method#update]` is a parameter whose `method` is
  `update`, `[type.entity]` a member whose `type` is an entity. One level only,
  no nested brackets.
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

**Nested component types** go by their short name: `column` is
`DataTable.Column`. Inside a path, the short name resolves from the enclosing
component, the way C# resolves a nested type in its outer class. Elsewhere a
top-level component wins, then a nested one if only one component has it. When
it's still ambiguous, prefix the outer name with `--`: `data-table--column`.
Kebab names never contain `--`, so the boundary is clear. `data-table::columns`
is the data-table's own slot; `data-table ::columns` would mean any `::columns`
below a data-table.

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

- `$member` is the member of the selector's last compound, or the member a
  selected position holds.
- Plugin functions are ordinary filters, anywhere in a path:
  `:method:is-command`.
