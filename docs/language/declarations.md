# Declarations

Not built yet: `!default`, and rules nested inside rules other than `&::x`.

Declarations apply to what the rule's selector ends at: a member, a
pseudo-element (an annotation, a relation's links, a slot) or a node. `add` and
`remove` put things into lists and take them out: a member's annotations, a
relation's links, a list slot's positions. Every other declaration edits one
value, a member's field, an annotation's property or a node's prop (slots
included), replacing what an earlier rule gave it; `none` clears it. A member's
`name`, its id, is read-only.

A bare name is a name bake checks (an annotation, a node, a kind), never a
value: quote text. This holds for fields, annotation properties and node props
alike: `path: orders;` fails with `expected a value, found 'orders'; quote text,
as in "orders"`.

| Declaration                             | Effect                                                                      |
| --------------------------------------- | --------------------------------------------------------------------------- |
| `add: <thing>`                          | add to a list; on a single annotation of that name, replace it              |
| `add: <thing> { ... }`                  | add, then edit what was added                                               |
| `remove: <thing>`, `remove;`            | take it out of the list if present; `remove;` what the pseudo-element picks |
| `prop: <value>`, `prop.nested: <value>` | edit a value, replacing                                                     |
| `slot: <node> { ... }`                  | fill a slot, then edit what was placed                                      |
| `prop: none`                            | clear it                                                                    |
| `prop: <value> !default`                | edit only if still empty                                                    |

| Target        | `<thing>`         | Example                                              |
| ------------- | ----------------- | ---------------------------------------------------- |
| `annotations` | annotation        | `add: updater;`, `add: ui-route { path: "orders"; }` |
| `relations`   | member expression | `add: c(types).get("Orders");`                       |
| `slots`       | member expression | `add: c(type).methods.filter(a(updater));`           |
| `nodes`       | node              | `add: button { variant: "primary"; }`                |

**Endings.** A declaration ends with `;`, the last one in a block too: `add:
ui-route { path: "orders"; }`, never `{ path: "orders" }`. Only a declaration
that itself ends with `}` needs none: a block, `add: button { ... }`, or a JSON
object, `options: { "sortable": true }`. A `;` after a `}` is allowed and
ignored, as CSS skips an empty declaration.

**Nested blocks.** Two forms edit inside a rule, following CSS nesting:

- `add: button { ... }` or `slot: button { ... }` places the thing and edits it;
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
needs values given before edits.

**Nested selectors.** A nested rule's selector is relative to its parent, as in
CSS nesting:

| Nested                                      | Equals                                                           |
| ------------------------------------------- | ---------------------------------------------------------------- |
| `parent { child { } }`                      | `parent child` (any depth)                                       |
| `parent { > child { } }`                    | `parent > child`                                                 |
| `parent { &.x { } }`, `parent { &::x { } }` | `parent.x`, `parent::x` (same compound)                          |
| `outer { path & { } }`                      | `path outer` (outer compound at the end, for grouping by member) |

So `page.query { ::title { ::actions { ... } } }` equals `page.query ::title
::actions { ... }`; `slots` paths nest the same way, as in `data-table {
&::columns { ... } }`, and so do annotations: `type#order { add: dangerous;
&::entity { rank: 1; } }` adds one annotation and edits another.
