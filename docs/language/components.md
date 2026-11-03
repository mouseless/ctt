# Components

Not built yet: the `components` target and `define component`.

## Component paths

In `components`, a path reads from the outside in, starting at the root
component `page`. A rule ends at a slot's positions or at a component (its
unnamed slots) to add, or at a component to edit.

```css
components {
  page.query ::title ::actions(:method.updater) { add: button; }                      /* positions: add */
  page.query ::title ::actions > button:method.updater { label: l(c(member).name); }  /* component: edit */
  :parameter.ui-description { add: textarea; }                                        /* any renderer: its content slot */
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
- An element-less compound is `*`: every component rendering the member. `add`
  there skips components without a fitting unnamed slot; edits apply to all of
  them.
- A path not starting with `page` matches anywhere:
  `field:property.ui-description { ... }`.

**Nested component types** go by their short name: `column` is
`DataTable.Column`. Inside a path, the short name resolves from the enclosing
component, the way C# resolves a nested type in its outer class. Elsewhere a
top-level component wins, then a nested one if only one component has it. When
it's still ambiguous, prefix the outer name with `--`: `data-table--column`.
Kebab names never contain `--`, so the boundary is clear.

In a rule that ends at a component, `add:` places into its best-fitting unnamed
slot, while every other declaration configures the component itself:

```css
data-panel:method.updater {
  add: simple-form;   /* into the data-panel's content slot */
  collapsed: true;    /* the data-panel itself */
}
```

With an element named, a component with no fitting unnamed slot is a build
error; an element-less compound skips such components silently.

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
    @action;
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

- `name: type;` is a prop or a slot; `name { ... }` inside a component is a
  nested component.
- Prop types are `string`, `number`, `boolean`, `array` and `object`; a trailing
  `?` makes one nullable. A non-nullable prop that no rule sets is a build
  error.
- Slot types are `slot` (any component), `slot(button)` (typed), `slots` (a list
  of any components) and `slots(column)` (a typed list); a trailing `?` makes a
  slot optional.
- A nested name shadows a top-level one inside its outer component, as in C#:
  inside `button`, `dialog` is `button--dialog`. Outside, `dialog` is the
  top-level one; write `button--dialog` for the nested one.
- `define` blocks hold definitions only (`name { ... }` and settings); rule
  targets like `components` hold selector rules. Mixing them is a build error.
- `content` and `action` are reserved slot names, for the two unnamed slots:
  - `slot;` or `slot?;` is the content slot (long form `content: slot;`), always
    single and untyped: Vue's unnamed `<slot />`, written `::content` in
    selectors.
  - `@action;` or `@action?;` is the action slot (long form `action:
    slot(action);`; `slot(action);` also works, but `@action;` is preferred),
    written `::action`.
- `>` from a component reaches components in any of its slots, so `button >
  remote-action` finds the action and `data-panel > data-table` the content;
  `::name` binds one slot (`column::content > *`). Plain descent passes through
  every slot.
- `add` on a component places into the unnamed slot that fits, and a family
  match beats the untyped `content`: `button { add: remote-action; }` goes to
  `action`.
- `@name;` declares an emit, short for `name: slot(action);`; `@name?;` makes it
  optional (`name: slot(action)?;`). The reserved emit is `@action;`. Only the
  declaration uses `@`; rules and selectors use the plain name (`name:
  remote-action { ... }`, `::name`).

## Data and actions

Any slot takes a component two ways: in place, written on the slot, or by a rule
reaching it. A prop is a slot too, so dynamic data works the same way, and a
literal is inline data.

```css
components {
  /* in place */
  button:method.ui-action {
    label: "Run";
    action: remote-action {
      params: context-data {
        key: "parent";
        prop: "row";
      }
    }
  }

  /* or by a rule */
  button:method.ui-action::action { add: remote-action; }
  button:method.ui-action > remote-action {
    params: context-data {
      key: "parent";
      prop: "row";
    }
  }
}
```

- `slot: component { ... }` is short for `::slot { add: component { ... } }`, for
  any slot: named, a prop, or a reserved one (`content: ...`, `action: ...`).
  Without a block, `slot: component;` adds it as it is. A list slot takes
  several, separated by commas as any list: `parts: a { ... }, b { ... }`. A
  rule reaching the slot configures the same component (`::slot > component {
  ... }`).
- A literal on a prop is the data itself: `label: "Run";`.
- Data and action components (`remote-data`, `context-data`, `remote-action`,
  `publish-action`, ...) come from the dump, like any other; the language names
  none. An emit is a slot of the dump's `action` family ([Component
  declarations](#component-declarations)).
