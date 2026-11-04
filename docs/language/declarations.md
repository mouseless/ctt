# Declarations

Not built yet: `!default`, and rules nested inside rules other than `&::x`.

Declarations apply to what the rule's selector ends at: a member, a
pseudo-element (an annotation, a relation's links, a slot) or a node.

```css
annotations {
  type.entity {
    add: ui-route { path: "orders"; }   /* add to a list, then edit what was added */
    remove: draft;                      /* take out of a list */
    note: "persisted";                  /* edit one value, replacing */
    summary: none;                      /* set it to null */
  }
}
```

- `add` and `remove` put things into lists and take them out: a member's
  annotations, a relation's links, a list slot's positions.
- Every other declaration edits one value, a member's field, an annotation's
  property or a node's prop (slots included), replacing what an earlier rule
  gave it. A member's `name`, its id, its children and its references are
  read-only ([Model](model.md#fields)).
- A bare name is a name bake checks (an annotation, a node, a kind), never a
  value: quote text. For fields, properties and props alike, `path: orders;`
  fails with `expected a value, found 'orders'; quote text, as in "orders"`.

| Declaration                             | Effect                                                                      |
| --------------------------------------- | --------------------------------------------------------------------------- |
| `add: <thing>`                          | add to a list; on a single annotation of that name, replace it              |
| `add: <thing> { ... }`                  | add, then edit what was added                                               |
| `remove: <thing>`, `remove;`            | take it out of the list if present; `remove;` what the pseudo-element picks |
| `prop: <value>`, `prop.nested: <value>` | edit a value, replacing                                                     |
| `slot: <node> { ... }`                  | fill a slot, then edit what was placed                                      |
| `prop: none`                            | set it to null; on a slot or a relation end, empty it                       |
| `prop: <value> !default`                | edit only if still empty                                                    |

| Target        | `<thing>`         | Example                                              |
| ------------- | ----------------- | ---------------------------------------------------- |
| `annotations` | annotation        | `add: updater;`, `add: ui-route { path: "orders"; }` |
| `relations`   | member expression | `add: c(types).get("Orders");`                       |
| `slots`       | member expression | `add: c(type).methods.filter(a(updater));`           |
| `nodes`       | node              | `add: button { variant: "primary"; }`                |

## Endings

```css
type { add: ui-route { path: "orders"; } }       /* ; after every declaration, the last one too */
type { add: ui-route { path: "orders" } }        /* error: missing ; */
data-table { options: { "sortable": true } }     /* none needed after a } */
type { add: ui-route { path: "orders"; }; }      /* a ; after } is allowed and ignored */
```

## Nested blocks

```css
page.query ::title ::actions {
  add: button {
    label: l(c(member).name.title());   /* edits only the button this placed */
  }
}

page.query ::title {
  ::actions button { variant: "primary"; }   /* edits any button there */
}
```

- `add: button { ... }` or `slot: button { ... }` places the thing and edits it;
  the block applies only to what this declaration placed.
- A nested rule, `button { ... }`, only edits: it selects every match under the
  parent selector, like `parent button`.
- There are no init arguments; an `add-init` verb can come back if a real case
  needs values given before edits.

A nested rule's selector is relative to its parent, as in CSS nesting:

| Nested                                      | Equals                                                           |
| ------------------------------------------- | ---------------------------------------------------------------- |
| `parent { child { } }`                      | `parent child` (any depth)                                       |
| `parent { > child { } }`                    | `parent > child`                                                 |
| `parent { &.x { } }`, `parent { &::x { } }` | `parent.x`, `parent::x` (same compound)                          |
| `outer { path & { } }`                      | `path outer` (outer compound at the end, for grouping by member) |

```css
page.query { ::title { ::actions { ... } } }      /* = page.query ::title ::actions */
data-table { &::columns { ... } }                 /* = data-table::columns */
type#order { add: dangerous; &::entity { rank: 1; } }   /* adds one annotation, edits another */
```
