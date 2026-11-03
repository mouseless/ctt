# Components

Not built yet: the `components` target and `define component`.

## Component paths

In `components`, a path reads from the outside in, starting at the root
component `page`. A rule ends at a list slot's positions to add or remove, or
at a component to set its props, slots included.

```css
components {
  page.query ::title ::actions(:method.updater) { add: button; }                      /* positions: add */
  page.query ::title ::actions > button:method.updater { label: l(c(member).name); }  /* component: set */
  :parameter.ui-description { content: textarea; }                                    /* any renderer: its content */
}
```

- A space means any depth, `>` a direct child, `*` any single segment. Segments
  never match partially.
- Every compound filters the member its own component renders; positions filter
  the member they hold.
- No component is built in. `page` and `layout` are roots: they always exist and
  are never added, but their props and slots, like every component's, come from
  `define component`, usually written by a dump of the Vue components. Every
  other component is placed into a slot.
- `page::title` is page's own slot; `page ::title`, with a space, is any
  `::title` below a page.
- An element-less compound is `*`: every component rendering the member, and
  what it sets applies to all of them.
- A path not starting with `page` matches anywhere:
  `field:property.ui-description { ... }`.

**Nested component types** go by their short name: `column` is
`DataTable.Column`. Inside a path, the short name resolves from the enclosing
component, the way C# resolves a nested type in its outer class. Elsewhere a
top-level component wins, then a nested one if only one component has it. When
it's still ambiguous, prefix the outer name with `--`: `data-table--column`.
Kebab names never contain `--`, so the boundary is clear.

In a rule that ends at a component, every declaration sets one of its props,
the slots included; the unnamed slots go by their reserved names:

```css
data-panel:method.updater {
  content: simple-form;
  collapsed: true;
}
```

**A fully explicit path**, from the page root down to one parameter's textarea:

```css
page:type#orders.query::title
  > page-title:type::actions(:method.updater:first)
  > button::dialog-options
  > dialog > simple-form::inputs(:parameter#note)
  > textarea {
  rows: 5;
}
```

Each owner keeps its own filters, each slot its position filters, and every `>`
is a real parent-child step. When the structure doesn't matter, the loose form
does the same: `page#orders textarea:parameter#note { rows: 5; }`.

## Component declarations

`define component` declares components, with their props and slots. Short ones
fit on one line; components usually don't.

```css
define component {
  data-table {
    rows: number?;
    paginator: boolean?;
    columns: slots(column);
    actions: slot(action-column)?;

    column {
      title: string?;
      exportable: boolean?;
      hidden: boolean?;
      slot;
      footer-template: slot?;
    }

    action-column {
      frozen: boolean?;
      align-right: boolean?;
      exportable: boolean?;
      items: slots;
    }
  }

  dialog {
    header: string?;
    open: slot(button);
    slot;
  }

  button {
    icon: string?;
    label: string?;
    variant: string?;
    action: slot(action)?;
    dialog-options: slot(dialog)?;

    dialog {
      mode: string?;
      dismissable-mask: boolean?;
      confirm: slot(button);
      cancel: slot(button);
      slot;
    }
  }
}
```

- `name: type;` is a prop; `name { ... }` inside a component is a nested
  component.
- A prop holds data, typed `string`, `number`, `boolean`, `array` or `object`,
  or components, typed `slot` (any component), `slot(button)` (typed), `slots`
  (a list of any components) or `slots(column)` (a typed list). A prop holding
  components is a slot, reached in selectors with `::name`. A trailing `?` makes
  a prop optional; a required data prop that no rule sets is a build error, and
  a required slot is a warning ([Slots](slots.md)).
- A nested name shadows a top-level one inside its outer component, as in C#:
  inside `button`, `dialog` is `button--dialog`. Outside, `dialog` is the
  top-level one; write `button--dialog` for the nested one.
- `define` blocks hold definitions only (`name { ... }` and settings); rule
  targets like `components` hold selector rules. Mixing them is a build error.
- `content` and `action` are reserved names, for the two unnamed slots:
  `content: slot;` (short `slot;`) is Vue's unnamed `<slot />`, single and
  untyped; `action: slot(action);` is the unnamed action. In selectors they're
  `::content` and `::action`.
- `>` from a component reaches components in any of its slots, so `button >
  remote-action` finds the action and `data-panel > data-table` the content;
  `::name` binds one slot (`column::content > *`). Plain descent passes through
  every slot.
- An emit is a slot typed with the dump's action family: `submit:
  slot(action);`, optional with `?`. Rules set it like any slot (`submit:
  remote-action { ... }`) and selectors reach it as `::submit`.

## Data and actions

A slot is set like any prop, in place, and a rule reaching it can configure
what's there. Dynamic data works the same way, since data comes from the dump's
data components; a literal is inline data.

```css
components {
  /* set in place */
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

- `slot: component { ... }` sets a single slot, replacing what an earlier rule
  set, and configures the component it placed; `slot: component;` sets it as it
  is. A list slot takes a list, separated by commas as any list: `parts: a {
  ... }, b { ... }`.
- `slot: none;` empties a slot, as `name: none;` clears any prop.
- To add to a list slot from several rules, each rule ends at the slot and adds:
  `data-table:method::actions { add: button; }`. `add:` and `remove:` work only
  on lists: a list slot's positions, and a member's annotations.
- A literal on a prop is the data itself: `label: "Run";`.
- A rule reaching a slot hits what's there however it got there, set in place
  or added, as long as it runs after the placement ([Order](order.md)).
- Data and action components (`remote-data`, `context-data`, `remote-action`,
  `publish-action`, ...) come from the dump, like any other; the language names
  none.
