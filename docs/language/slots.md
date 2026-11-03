# Slots

Not built yet: the `slots` target. Its paths are component paths, as in
[components.md](components.md#component-paths).

Slots resolve on their own; `slots` only decides which members fill a slot when
the default isn't wanted.

**Cardinality** comes from the component that declares the slot:

| Cardinality | No component at the path                                                                   | Example               |
| ----------- | ------------------------------------------------------------------------------------------ | --------------------- |
| optional    | slot renders empty                                                                         | —                     |
| required    | a missing-component placeholder; warning in development builds, error in production builds | `data-panel::content` |
| list        | slot renders empty                                                                         | `page-title::actions` |

**Slot types.** Every UI building block is a component, schemas included. A
plain `slot` takes any component (`data-panel::content`); a slot typed with a
component takes only that one (`dialog::open` takes a `button`). Selecting a
slot selects its positions, where only `add` and `remove` apply, on lists. A
single slot is set on its owner, like any prop. A slot has no properties of its
own: to edit what sits there, end the path at the component (`> button`).

| Slot                                    | In `components`                                                      |
| --------------------------------------- | -------------------------------------------------------------------- |
| typed list (`data-table::columns`)      | implied for each entry; the entries come from `slots`                |
| typed single, required (`dialog::open`) | implied, always there                                                |
| typed single, optional                  | `dialog-options: dialog;` shows it, `dialog-options: none;` drops it |
| generic `slot` (`data-panel::content`)  | `content: <component>;`                                              |

A single slot is set with the component it takes, and its block configures it:
`button { dialog-options: dialog { mode: "Dialog"; } }`. A typed slot takes only
its type; naming another is a build error. A family slot (`slot(action)`, or the
data behind a prop) takes any of its family: `button { action: remote-action; }`.

**Positions and content.** `::slot` selects the slot's positions, and
`::slot(filters)` narrows them. The component at a position is a child of the
slot.

| Selector                               | Selects                                                      |
| -------------------------------------- | ------------------------------------------------------------ |
| `page-title::actions`                  | every position of a list slot                                |
| `page-title::actions(:method.updater)` | positions holding an updater                                 |
| `page-title::actions(:first)`          | the first position                                           |
| `page-title::actions > button`         | buttons directly in the slot                                 |
| `data-table action-column`             | the actions column, the one component in a single typed slot |
| `data-table action-column > button`    | buttons directly in that column's items slot                 |
| `data-table::actions button`           | every button below, nested dialogs included                  |

- A rule ending at a list slot only places: `add` and `remove`, with the new
  component's properties inside `add: x { ... }`. Any other declaration there,
  or a rule ending at a single slot, is a build error; to set a single slot,
  end at its owner, and to edit, end at the component.
- `remove` differs by target. In `slots` it drops positions with their members;
  in `components` it drops only the component at a position, and the position
  stays (empty, or a missing-component placeholder on a required slot).
- After a typed slot, `> element` may only name the slot's own type; another
  type is a build error. On a generic slot it filters by type.
- The space form reaches nested components: `data-table::actions button` also
  hits the buttons of a dialog under actions. Use `>` to stay at the top.
- `(...)` picks between positions, so it belongs on list slots. On a single slot
  the one position carries the owner's member, and a filter there gets a linter
  hint to move it to the owner (`dialog.ui-description::open`, not
  `::open(.ui-description)`).

**Members at slots.** A member drills down through single slots until a list
slot, where each entry carries its own member, or until an `add` in `slots`
replaces it; below that point the new member drills on the same way. A list slot
is empty by default, so a `components` rule on its positions
(`::actions(:method.updater)`) matches nothing until a `slots` rule fills it. No
rule ever wires one slot to another.

**`slots` paths** are component paths ending in a slot. The owner's filters say
whose slot, and `(...)` picks positions, so the same method can get different
members on different pages.

```css
slots {
  data-table:method::columns { add: c(member).return-type.properties.filter(a(ui-data)); }
  page#orders data-table:method::columns(#notes) { remove; }
}
```

- `add:` takes a member expression; `remove:` takes one too, or `remove;` drops
  the selected positions.
- `slots` decides which member sits at each position, `components` which
  component renders it. They share paths, and differ only in what `add` places.
