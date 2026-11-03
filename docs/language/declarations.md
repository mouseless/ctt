# Declarations

Not built yet: `!default`, and rules nested inside rules.

Declarations apply to what the rule's selector selects; without an element,
that's the member itself (or `*`, any component rendering it, in UI targets).
`add` and `remove` take the thing to place as their value; every other
declaration edits a property of something that already exists.

A bare name is a name bake checks (an annotation, a component, a kind), never a
value: quote text. This holds for annotation properties and component props
alike: `path: orders;` fails with `expected a value, found 'orders'; quote text,
as in "orders"`.

| Declaration                             | Effect                                                                                                  |
| --------------------------------------- | ------------------------------------------------------------------------------------------------------- |
| `add: <thing>`                          | place one: replaces on a single annotation, role, slot or component location, appends on a multiple one |
| `add;`                                  | on a typed slot, place the slot's own type                                                              |
| `add { ... }`                           | on a typed slot, place the slot's own type, then edit it                                                |
| `add: <thing> { ... }`                  | add, then edit what was added                                                                           |
| `remove: <thing>`                       | delete if present                                                                                       |
| `prop: <value>`, `prop.nested: <value>` | edit a property                                                                                         |
| `prop: <value> !default`                | edit only if still empty                                                                                |

| Target        | `<thing>`         | Example                                              |
| ------------- | ----------------- | ---------------------------------------------------- |
| `annotations` | annotation        | `add: updater;`, `add: ui-route { path: "orders"; }` |
| `relations`   | member expression | `add: c(types):is(#order);`                          |
| `slots`       | member expression | `add: c(type).methods:is(.updater);`                 |
| `components`  | component         | `add: button { variant: "primary"; }`                |

**Nested blocks.** Two forms edit inside a rule, following CSS nesting:

- `add: button { ... }` (or `add { ... }` on a typed slot) adds the thing and
  edits it; the block applies only to what this `add` placed.
- A nested rule `button { ... }` only edits: it selects every match under the
  parent selector, like `parent button`.

```css
page.query ::title ::actions {
  add: button {
    label: l(c(member).name.title());   /* edits the button just added */
  }
}

page.query ::title {
  ::actions button { variant: "primary"; }   /* edit only, any button there */
}
```

There are no init arguments; an `add-init` verb can come back if a real case
needs values set before edits.

**Nested selectors.** A nested rule's selector is relative to its parent, as in
CSS nesting:

| Nested                                         | Equals                                                           |
| ---------------------------------------------- | ---------------------------------------------------------------- |
| `parent { child { } }`                         | `parent child` (any depth)                                       |
| `parent { > child { } }`                       | `parent > child`                                                 |
| `parent { &.x { } }`, `parent { &::slot { } }` | `parent.x`, `parent::slot` (same compound)                       |
| `outer { path & { } }`                         | `path outer` (outer compound at the end, for grouping by member) |

So `page.query { ::title { ::actions { ... } } }` equals `page.query ::title
::actions { ... }`; `slots` paths nest the same way, as in `data-table {
&::columns { ... } }`.
