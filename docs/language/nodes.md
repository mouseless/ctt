# Nodes

Not built yet: the `nodes` target and `define node`, both skipped with a
warning.

Nodes make the output tree; in a UI, they're its components. `define node`
declares them, and `nodes` places and configures them.

```text
page#orders                                 a root: always there
└─ ::content                                a slot
   └─ data-panel                            a node
      └─ ::content
         └─ data-table                      rendering method Orders.List
            ├─ ::columns
            │  ├─ column                    rendering property Order.Name
            │  └─ column                    rendering property Order.Total
            └─ ::actions
               └─ action-column
                  └─ ::items
                     └─ button              rendering method Order.Cancel
```

## Defining

```css
define node {
  data-table {
    rows: number?;
    paginator: boolean?;
    columns: slots(column);
    actions: slot(action-column)?;

    column {
      title: string?;
      slot;
      footer-template: slot?;
    }

    action-column {
      frozen: boolean?;
      items: slots;
    }
  }

  dialog {
    header: string?;
    open: slot(button);
    slot;
  }

  button {
    label: string?;
    variant: string?;
    action: slot(action)?;
    dialog-options: slot(dialog)?;
  }
}
```

- `name: type;` is a prop; `name { ... }` inside a node is a nested node.
- A prop holds data, typed `string`, `number`, `boolean`, `array` or `object`,
  or nodes: a slot ([Slots](slots.md)), reached in selectors with `::name`.

  | Slot type       | Holds               |
  | --------------- | ------------------- |
  | `slot`          | any one node        |
  | `slot(button)`  | one `button`        |
  | `slots`         | a list of any nodes |
  | `slots(column)` | a list of `column`s |

- A trailing `?` makes a prop optional. A required data prop that no rule edits
  is a build error; a required slot is a warning.
- `content` and `action` are reserved, for the two unnamed slots: `content:
  slot;` (short `slot;`) is Vue's unnamed `<slot />`, single and untyped;
  `action: slot(action);` is the unnamed action. Selectors reach them as
  `::content` and `::action`.
- An emit is a slot typed with the dump's action family: `submit:
  slot(action);`, optional with `?`. Rules fill it like any slot and reach it as
  `::submit`.
- `define` blocks hold definitions only; rule targets like `nodes` hold rules.
  Mixing them is a build error.

No node is built in. `page` and `layout` are roots: they always exist and are
never added, but their props and slots come from `define node`, usually written
by a dump of the Vue components. Every other node is placed into a slot.

### Nested names

A nested node goes by its short name: `column` is `DataTable.Column`.

- Inside a path, the short name resolves from the enclosing node, as a nested
  type resolves inside its outer one: inside `button`, `dialog` is
  `button--dialog`.
- Elsewhere a top-level node wins, then a nested one if only one node has it.
- When it's still ambiguous, prefix the outer name with `--`:
  `data-table--column`. Kebab names never contain `--`, so the boundary is
  clear.

## Node paths

A path reads from the outside in, starting at the root `page`:

```css
nodes {
  page.query ::title ::actions(:method.updater) { add: button; }   /* positions: add */
  page.query ::title ::actions > button:method.updater { label: l(c(member).name); }  /* node: edit */
  :parameter.ui-description { content: textarea; }                /* any node rendering it */
  field:property.ui-description { wide: true; }                   /* anywhere */
}
```

- A space means any depth, `>` a direct child, `*` any single segment. Segments
  never match partially.
- `page::title` is page's own slot; `page ::title`, with a space, is any
  `::title` below a page.
- `>` from a node reaches nodes in any of its slots: `button > remote-action`
  finds the action, `data-panel > data-table` the content. `::name` binds one
  slot: `column::content > *`.
- Leaving the element out means `*`: every node rendering the member, and what
  the rule edits applies to all of them.
- A path not starting with `page` matches anywhere.

The fully explicit form, from the page root down to one parameter's textarea,
keeps each owner's filters and each slot's position filters, and every `>` is a
real parent-child step:

```css
page:type#orders.query::title
  > page-title:type::actions(:method.updater:first)
  > button::dialog-options
  > dialog > simple-form::inputs(:parameter#note)
  > textarea {
  rows: 5;
}
```

When the structure doesn't matter, the loose form does the same:

```css
page#orders textarea:parameter#note { rows: 5; }
```

## Filtering

Every compound filters the member its node renders, and positions the member
they hold. A node inherits its member's id, fields, annotations and relations,
as an HTML element has its id, attributes and classes:

```css
button:method[name^="Get"].api-action([method="GET"])   /* every filter tests the method */
```

A node's own props are never filterable.

## Editing props

A rule ending at a node edits its props, slots included; the unnamed slots go by
their reserved names:

```css
nodes {
  data-panel:method.updater {
    content: simple-form;
    collapsed: true;
  }
}
```

- A literal on a prop is the data itself: `label: "Run";`.
- `slot: node { ... }` fills a single slot, replacing what an earlier rule
  placed, and configures the node it placed; `slot: node;` places it as it is.
- A list slot given a list takes it whole, separated by commas: `parts: a { ...
  }, b { ... }`. To add from several rules, each ends at the slot and adds:
  `data-table:method::actions { add: button; }`.
- `slot: none;` empties a slot, while `name: none;` sets a data prop to null.

## Data and actions

Dynamic data comes from the dump's data nodes, so it's filled like any slot, in
place, and a rule reaching it can configure what's there:

```css
nodes {
  /* placed in place */
  button:method.ui-action {
    label: "Run";
    action: remote-action {
      params: context-data {
        key: "parent";
        prop: "row";
      }
    }
  }

  /* configured by a rule reaching it */
  button:method.ui-action > remote-action { method: "POST"; }
}
```

- A rule reaching a slot hits what's there however it got there, placed in place
  or added, as long as it runs after the placement ([Order](order.md)).
- Data and action nodes (`remote-data`, `context-data`, `remote-action`,
  `publish-action`, ...) come from the dump, like any other; the language names
  none.
