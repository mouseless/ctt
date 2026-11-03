# Declarations

Not built yet: `!default`, and rules nested inside rules.

Declarations apply to what the rule's selector selects; without an element,
that's the member itself (or `*`, any component rendering it, in UI targets).
`add` and `remove` put things into lists and take them out: a member's
annotations, a role's ends, a list slot's positions. Every other declaration
sets one value, an annotation's property or a component's prop (slots
included), replacing what an earlier rule set; `none` clears it.

A bare name is a name bake checks (an annotation, a component, a kind), never a
value: quote text. This holds for annotation properties and component props
alike: `path: orders;` fails with `expected a value, found 'orders'; quote text,
as in "orders"`.

| Declaration                             | Effect                                                               |
| --------------------------------------- | -------------------------------------------------------------------- |
| `add: <thing>`                          | add to a list; on a single annotation of that name, replace it       |
| `add: <thing> { ... }`                  | add, then set what was added                                         |
| `remove: <thing>`, `remove;`            | take it out of the list if present; `remove;` the selected positions |
| `prop: <value>`, `prop.nested: <value>` | set a value, replacing                                               |
| `slot: <component> { ... }`             | set a slot, then set what was placed                                 |
| `prop: none`                            | clear it                                                             |
| `prop: <value> !default`                | set only if still empty                                              |

| Target        | `<thing>`         | Example                                              |
| ------------- | ----------------- | ---------------------------------------------------- |
| `annotations` | annotation        | `add: updater;`, `add: ui-route { path: "orders"; }` |
| `relations`   | member expression | `add: c(types):is(#order);`                          |
| `slots`       | member expression | `add: c(type).methods:is(.updater);`                 |
| `components`  | component         | `add: button { variant: "primary"; }`                |

**Endings.** A declaration ends with `;`, unless it ends with `}`: `label:
"Run";`, `add: button { ... }`, `options: { "sortable": true }`. A `;` after a
`}` is allowed and ignored, as CSS skips an empty declaration.

**Nested blocks.** Two forms edit inside a rule, following CSS nesting:

- `add: button { ... }` or `slot: button { ... }` places the thing and sets it;
  the block applies only to what this declaration placed.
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
