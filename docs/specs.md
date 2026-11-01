# Baked Rule Sheets (.bake) — Language Specification

v7 · 2026-10-29

## Overview

A rule sheet (`.bake`) is a CSS-like file that says how a code generator should
treat a model: which members get which annotations, which pages show what. It
replaces C# conventions entirely and runs at build time.

```css
annotations {
  /* deleting an entity can't be undone */
  :type.entity :method#delete { add: dangerous; }
}
```

A selector picks members, as CSS picks elements; its declarations add, edit or
remove annotations, relations, slots and components. The model is JSON data, and
a metamodel (a JSON Schema) describes its shape.

- Bake reads JSON and writes JSON; JSON is what passes between bake and builds.
  Turning a .NET assembly or Vue components into JSON or sheets is the job of
  dumps, outside the language.
- Functions come from the standard library, or from one plugin the command line
  names ([Functions](#functions)); sheets never define them. There is no
  imperative escape hatch: what rules and functions can't express stays in the
  generator.
- Every name in a sheet is kebab-case, and finds a model name case-insensitively
  with its dashes dropped: `#customer` finds `Customer`, `#order-line` finds
  `OrderLine`, `#id` finds `id`. Names bake writes into the model are
  PascalCase, without an `Attribute` suffix: `add: entity` adds `Entity`, and
  `data-table` is `DataTable`.
- A comment right before a rule becomes that rule's reason in diagnostics.

## Not built yet

This document specifies the whole language; bake builds part of it so far.
Everything below says "not supported yet" when a sheet uses it, and this list is
kept current.

| Area         | Not built yet                                                                                              |
| ------------ | ---------------------------------------------------------------------------------------------------------- |
| Targets      | `relations`, `slots`, `components`, with `define relation` and `define component`                          |
| Selectors    | `>`, `::slot` and positions, `:is()`, `:not()`, `:has()`, `:relation()`, functions as filters, `#(…)`      |
| Nesting      | a rule inside a rule, `&`                                                                                  |
| Values       | `$` expressions (with `@`, `~` and `:is()`), function calls, `l()` and `l"…"`, `+`, text conversions, JSON |
| Declarations | `!default`                                                                                                 |
| Exports      | `pages`, `locale`                                                                                          |
| Functions    | all of [Functions](#functions): plugins, host and guest mode                                               |

Built: imports, `config`, `define annotation`, `define layer`, `define model`
and `define metamodel`, the `annotations` target (adding, removing and editing
annotations and their properties), selectors made of elements, kinds,
`.annotation`, `:annotation(…)`, `#name`, field filters and references, spaces
between compounds and comma lists, orders, and the `model` export.

## Sheet structure

A run starts from one entry sheet, `main.bake` in the current folder unless the
command line names another, and sheets are its only input. A sheet holds
imports, config and export blocks, definitions and target blocks, in any order.
Each target holds rules, and each rule is a selector with declarations. There
are no `if`s: kinds and other member filters live in the selector.

```css
import "./theme/*";
config { order { components: theme base; } }
export {
  model: "obj/model.baked.json";
  pages: "pages/{name;}.page.json";
}

define model      { src: "./model.json"; }
define metamodel  { src: "./model.schema.json"; }
define annotation { name { ... } }
define relation   { role { ... } }
define component  { name { ... } }
define layer      { tier { ... } level { ... } }

annotations { selector { declarations; } }
relations   { selector { declarations; } }
slots       { selector { declarations; } }
components  { selector { declarations; } }
```

| Target        | Element in the selector     | Filters                           | A space walks    |
| ------------- | --------------------------- | --------------------------------- | ---------------- |
| `annotations` | annotation (`ui-route`)     | the member it sits on             | member ownership |
| `relations`   | role end (`query`)          | the member                        | member ownership |
| `slots`       | component, ending in a slot | the member each component renders | components       |
| `components`  | component                   | the member it renders             | components       |

The element is always what the target works on, and the filters always say which
member. Without an element, a selector selects the member itself in domain
targets, and `*` (any component rendering the member) in UI targets.

**Runs.** A run applies whatever targets its sheets hold, and writes what they
export ([Export](#export)); it knows nothing of domain or UI. One run holds
every target: UI rules see what domain rules did when they sort later, in a
later tier ([Order](#order)).

**Block bodies.** Every `define`, `config` and `export` block has the same body:
settings (`name: value;`) and nested entries (`name { ... }`). The block's kind
decides which are allowed. Any `define` also takes `src:`, reading its entries
from a JSON file (the shape is settled with the first dump that writes one).
`define model` and `define metamodel` also take inline JSON ([Model](#model)).

## Imports

`import` reads another sheet right where it stands, anywhere in a sheet. As in
Crystal's `require`, the `.bake` extension is left out, and `*` and `**` import
a folder's sheets:

```css
import "./base";          /* base.bake, next to this sheet */
import "./theme/*";       /* every sheet in theme/, in path order */
import "./theme/**";      /* every sheet below theme/, in path order */
import "@acme/theme/**";  /* from a search path */
```

- **Paths.** A path starting with `./`, `../` or `/` is relative to the
  importing sheet, or absolute. Any other path is looked up in the search paths
  (`--lib`, `BAKE_LIB`; see [cli.md](cli.md)), in order. Every `src:` works the
  same way. Writing the `.bake` extension is allowed but not needed.
- Sheets apply in import order, depth first: an imported sheet's contents apply
  where its `import` stands.
- A sheet is read once: imported twice, it applies at its first import, so
  import cycles end by themselves.
- A path naming no file is a build error; a glob matching nothing imports
  nothing.
- Every sheet is read before any rule runs, so a `define` is visible from every
  sheet, wherever it stands.

## Config

`config` holds a run's settings, in any sheet:

```css
config {
  order {
    components: theme base;
  }
}
```

| Setting | Default                | Meaning                                                |
| ------- | ---------------------- | ------------------------------------------------------ |
| `order` | `main base` per target | each target's default tier and level ([Order](#order)) |

- The last one in import order wins, per target.
- An unknown setting is a build error, with a "did you mean" hint.

## Model

`define model` gives a run its model, as JSON data; `define metamodel` gives the
model's shape, as a JSON Schema. Neither has a default: without `define model`
the model is empty, and a `define model` without a `define metamodel` is a build
error.

```css
define metamodel { src: "./model.schema.json"; }
define model { src: "./model.json"; }
define model { src: "./models/*.json"; }
define model { "types": [{ "name": "Audit" }] }
```

- `src` reads a file, or every file a glob matches, in path order.
- A body whose first token is a quoted key is the JSON itself, inline. Inline
  JSON is strict: quoted keys, no comments, no trailing commas.
- Both always go to a JSON parser, never to the sheet parser. The model isn't
  validated against the metamodel.
- Several `define model` blocks merge in import order, deeply, by id. Members
  with the same id under the same owner merge, the later one winning per field;
  child arrays merge the same way, `annotations` append, and new members are
  added.
- `define metamodel` never merges: the last one in import order wins whole.

**Reading the metamodel.** Bake reads a handful of keywords and ignores the
rest; `type`, `required`, `enum`, `allOf` and the like are left for editors and
other tools.

| In the metamodel                                                          | Means                                             |
| ------------------------------------------------------------------------- | ------------------------------------------------- |
| a `$def` whose `annotations` property is `{ "$ref": "bake:annotations" }` | a kind, named after the `$def`: `Type` is `:type` |
| a property of the root or of a kind: an array of `$ref`s to a kind        | children: what a space and `:has()` walk          |
| `x-ref` on a property, naming a kind                                      | a reference: the value is a member's path         |
| `default`                                                                 | filled in on load where the value is missing      |
| any other `$def`                                                          | plain data, carried along                         |
| a `$ref` outside the document, other than `bake:annotations`              | build error: not supported yet                    |

- `bake:annotations` is built in: an array of annotations, each a `name` plus
  the properties its definition declares. It defaults to `[]`.
- Only kinds hold annotations. A kind named like something bake reserves
  (`member`, or a pseudo-class such as `has` or `first`) is a build error.

A metamodel shaped like C# (abridged; every kind's `name` is a string):

```json
{
  "properties": {
    "types": { "type": "array", "items": { "$ref": "#/$defs/Type" }, "default": [] }
  },
  "$defs": {
    "Type": {
      "properties": {
        "name": { "type": "string" },
        "annotations": { "$ref": "bake:annotations" },
        "properties": { "type": "array", "items": { "$ref": "#/$defs/Property" }, "default": [] },
        "methods": { "type": "array", "items": { "$ref": "#/$defs/Method" }, "default": [] },
        "base": { "type": "string", "x-ref": "Type" },
        "abstract": { "type": "boolean", "default": false }
      }
    },
    "Property": { "properties": { "name": { … }, "annotations": { "$ref": "bake:annotations" } } },
    "Method": {
      "properties": {
        "name": { … },
        "annotations": { "$ref": "bake:annotations" },
        "parameters": { "type": "array", "items": { "$ref": "#/$defs/Parameter" }, "default": [] }
      }
    },
    "Parameter": { "properties": { "name": { … }, "annotations": { "$ref": "bake:annotations" } } }
  }
}
```

**Ids.** A member's id is its `name`: `#cancel` is short for `:id(cancel)`,
which is short for `[id=cancel]`. A member without a name is a build error.

- **Full ids** join the owners' ids and the member's own with `.`:
  `Order.Cancel.note`. A `.` inside a name is written `\.`, and a `\` as `\\`,
  so `Order\.Line.Cancel` is method `Cancel` of type `Order.Line`.
- **References**, and a relation's `of`, name a member as the model writes it,
  unescaped: `Order.Line`. One naming two members (overloads) is a build error
  where it's named; duplicates alone are fine. One naming no member leaves the
  reference absent.
- **In a sheet**, `\` makes the next character part of a name, as in CSS:
  `#order\.line` finds `Order.Line`, while `#order.line` is id `order` with
  annotation `line`.

**Fields.** Every other field of a member is data: filtered with `[...]`, read
with `.name` in expressions, exported as read. The metamodel's other fields
(`primitive` on a type, say) mean nothing to bake.

## Export

`export` says what a run writes, and where. Only the entry sheet exports:

```css
export {
  model: "obj/model.baked.json";
  pages: "pages/{name;}.page.json";
  locale: "obj/locale.json";
}
```

| Export   | Writes                                                                        |
| -------- | ----------------------------------------------------------------------------- |
| `model`  | the model after `annotations` and `relations`: as read, defaults filled in    |
| `pages`  | one file per page `slots` and `components` built; `{name}` is the page's name |
| `locale` | a sorted JSON array of every key `l(...)` hit in the run                      |

- Paths are relative to the entry sheet. The last one per export wins.
- `export` in an imported sheet is a build error; so is an unknown export, with
  a "did you mean" hint.
- A run without `export` writes nothing.
- A page's name is the kebab-case id of the member it renders (`orders`).

## Functions

Not built yet. Rules call functions by name, `plural($type.name)`, or as a
filter, `:has-icon`. A name means a standard-library function (`l`, the text
conversions) or one of the run's plugin, decided before the run starts.

- Sheets never define functions or name a plugin; the command line does
  ([cli.md](cli.md)). A run has at most one plugin.
- Function names come from the rules alone, so `bake check` resolves them
  without the model. A name that means nothing is a build error; so is a plugin
  function named like a built-in one, since nothing is overridden.
- Functions have no signatures: wrong arguments fail at the call, during the
  run, at the call's rule.
- A function used as a filter passes when its result is truthy, and gets the
  member first: `:has-icon` calls `has-icon($member)`, `:in-module("sales")`
  calls `in-module($member, "sales")`.
- Functions are deterministic: a result is cached by function and arguments for
  the run. One the plugin marks `no-cache` is called every time.

**Plugin modes.** A plugin is a process, joined to bake in one of two ways:

- **Host:** `--functions "<command>"`. Bake starts the command, split on
  whitespace (never by a shell), and asks it to `describe` its functions.
- **Guest:** a parent process starts bake with `--guest` (or `BAKE_GUEST=1`) and
  registers its functions; bake calls them back. One run per process: the parent
  starts bake again to re-bake. Bake's stdout is then the protocol only; what it
  would print there goes to the parent.

`--timeout <ms>` (500 by default) limits `describe` or registration, and every
call; going past it fails the run.

**Protocol.** JSON-RPC 2.0 over stdin and stdout, each message framed as in LSP:
a `Content-Length` header, a blank line, the JSON. Both sides answer
asynchronously, matching responses by id, since either may be waiting on the
other. The plugin's stderr is a log, passed through.

```text
→ {"jsonrpc":"2.0","id":1,"method":"describe"}
← {"jsonrpc":"2.0","id":1,"result":{"functions":[{"name":"plural"},{"name":"now","no-cache":true}]}}
→ {"jsonrpc":"2.0","id":2,"method":"call","params":{"function":"plural","args":["Order"]}}
← {"jsonrpc":"2.0","id":2,"result":"Orders"}
```

- In guest mode the parent sends the same list in a `register` request.
- `call` passes a member as its own JSON object, without child arrays, with its
  full id in `$id`. A JSON-RPC error fails the run at the call's rule.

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
  properties: `:annotation(ui-data[label])`. Pairs with `:relation(role
  filters)`.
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

## Component paths

In `components`, a path reads from the outside in, starting at the root
component `page`. A rule ends at a slot's positions or at a component (its
unnamed slots) to add, or at a component to edit.

```css
components {
  page.query ::title ::actions(:method.updater) { add: button; }                    /* positions: add */
  page.query ::title ::actions > button:method.updater { label: l($member.name); }  /* component: edit */
  :parameter.ui-description { add: textarea; }                                      /* any renderer: its content slot */
}
```

- A space means any depth, `>` a direct child, `*` any single segment. Segments
  never match partially.
- Every compound filters the member its own component renders; positions filter
  the member they hold.
- `page` and `layout` are roots: they always exist and are never added. Every
  other component is placed into a slot.
- An element-less compound is `*`: every component rendering the member. `add`
  there skips components without a fitting unnamed slot; edits apply to all of
  them.
- A path not starting with `page` matches anywhere:
  `field:property.ui-description { ... }`.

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

## Slots

Slots resolve on their own; `slots` only decides which members fill a slot when
the default isn't wanted.

**Cardinality** comes from the component that declares the slot:

| Cardinality | No component at the path                                                     | Example               |
| ----------- | ---------------------------------------------------------------------------- | --------------------- |
| optional    | slot renders empty                                                           | —                     |
| required    | a missing-component placeholder; warning in development builds, error in production builds | `data-panel::content` |
| list        | slot renders empty                                                           | `page-title::actions` |

**Slot types.** Every UI building block is a component, schemas included. A
plain `slot` takes any component (`data-panel::content`); a slot typed with a
component takes only that one (`dialog::open` takes a `button`). Selecting a
slot selects its positions, where only `add` and `remove` apply. A slot has no
properties of its own: to edit what sits there, end the path at the component
(`> button`).

| Slot                                    | In `components`                                       |
| --------------------------------------- | ----------------------------------------------------- |
| typed list (`data-table::columns`)      | implied for each entry; the entries come from `slots` |
| typed single, required (`dialog::open`) | implied, always there                                 |
| typed single, optional                  | `add;` to show it, `remove;` to drop it               |
| generic `slot` (`data-panel::content`)  | `add: <component>;`                                   |

`add` takes a value only where the type is open. On a typed slot, `add { ... }`
sets the new component's properties (`button::dialog-options { add { mode:
"Dialog"; } }`); on a generic slot, `add: button { ... }` does. Naming a typed
slot's own type (`add: dialog { ... }` on `::dialog-options`) is allowed but
redundant, and gets a linter hint; naming another type is a build error.

A family slot (`slot(action)`, or the data slot behind a prop) is open within
its family: `add` names the kind (`::action { add: remote-action; }`), so a bare
`add;` isn't enough there.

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

- A rule ending at a slot only places: `add` and `remove`, with the new
  component's properties inside `add { ... }`. Any other declaration there is a
  build error; to edit, end at the component.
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
is empty by default. No rule ever wires one slot to another.

**`slots` paths** are component paths ending in a slot. The owner's filters say
whose slot, and `(...)` picks positions, so the same method can get different
members on different pages.

```css
slots {
  data-table:method::columns { add: $member.return-type.properties:is(.ui-data); }
  page#orders data-table:method::columns(#notes) { remove; }
}
```

- `add:` takes a member expression; `remove:` takes one too, or `remove;` drops
  the selected positions.
- `slots` decides which member sits at each position, `components` which
  component renders it. They share paths, and differ only in what `add` places.

## Annotations

`define annotation` declares annotations, and `annotations` puts them on
members, edits them or removes them.

```css
define annotation {
  updater { target: method; }
  ui-route {
    target: type;
    path: string?;
  }
}

annotations {
  :method:is-command { add: updater; }                  /* member selected: add */
  ui-route:type.entity { path: plural($type.name); }    /* the annotation on a member: edit */
}
```

- The element names the annotation to edit. Without one, the selector selects
  the member, where `add:` and `remove:` place annotations. An edit changes
  every instance of the annotation on the matching members, and only on members
  that have it.
- `add: ui-route { path: "orders"; }` adds and then configures exactly the
  annotation it added; the block runs in the configure phase. If a later build
  removed or replaced that annotation, the block configures nothing.
- `multiple` (or `multiple: true`) decides what `add` does: it replaces on a
  single annotation and appends on a multiple one. `remove` drops every
  instance.
- `target` lists the kinds an annotation can be on, separated by commas, and is
  a kind filter `add` brings along: `#order { add: ui-route; }` places it only
  on a type named `Order`. A rule whose kind filter names no target kind is a
  build error. A role is an annotation with an `opposite`, and `define relation`
  takes the same properties.
- An annotation declares its properties the way a component declares props
  (`path: string?;`), with the same types and nullability; `target`, `multiple`
  and `opposite` are reserved for the declaration itself. A value must match its
  property's type, and `null` is allowed only where the property is nullable.
- An `add` may leave a property to a later rule, but by the end of the run every
  annotation, the model's included, must have each non-nullable property set.
  Otherwise the build fails, pointing to that property as the next thing to
  inspect.
- A bare name is never a value: quote text (`path: "orders"`).
- In the model, an annotation is `{ "name": "UiRoute", "path": "orders" }`, in
  the member's `annotations`; a property never set is absent.

## Relations

Roles are annotations: `define relation` declares them, and `relations` sets who
plays the other end.

```css
define annotation {
  entity { target: type; }
}

define relation {
  query {
    opposite: locatable;   /* omit opposite for a one-way role */
    target: type;
  }
  locatable {
    opposite: query;
    target: type;
  }
}

relations {
  query:type.entity { add: $types:is(#(plural($type.name))); }
}
```

- A rule's element is the other end's role, and its filters the member:
  `query:type.entity` is the query end of entity types.
- Multiplicity is declared once, on the role: `add` replaces the other end on a
  single role and appends on a multiple one.
- A role whose `opposite` doesn't name it back is a build error.
- In the model, a role is an annotation whose `of` holds the other end's full
  id, of any kind. Bake writes both ends: after the rule above, `Orders` carries
  `{ "name": "Query", "of": "Order" }` and `Order` carries `{ "name":
  "Locatable", "of": "Orders" }`.
- Relations aren't references: a reference (`x-ref`) is model data that rules
  only read, reached by its field (`$type.base`, `[base.entity]`).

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
  $exec.remote(...)`, `::name`).

## Declarations

Declarations apply to what the rule's selector selects; without an element,
that's the member itself (or `*`, any component rendering it, in UI targets).
`add` and `remove` take the thing to place as their value; every other
declaration edits a property of something that already exists.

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
| `relations`   | member expression | `add: $types:is(#order);`                            |
| `slots`       | member expression | `add: $type.methods:is(.updater);`                   |
| `components`  | component         | `add: button { variant: "primary"; }`                |

**Nested blocks.** Two forms edit inside a rule, following CSS nesting:

- `add: button { ... }` (or `add { ... }` on a typed slot) adds the thing and
  edits it; the block applies only to what this `add` placed.
- A nested rule `button { ... }` only edits: it selects every match under the
  parent selector, like `parent button`.

```css
page.query ::title ::actions {
  add: button {
    label: l($member.name.title());   /* edits the button just added */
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

## Expressions

A value is a literal, a JSON array or object, a `+` concatenation, a function
call (`l()` or a plugin function), or a `$` expression: a few roots, navigated
with `.`, the `@` and `~` shorthands, text conversions and `:is()` filtering.

- **Literals**: strings in double quotes only (`"text"`), numbers (`12`, `-3`,
  `1.5`), `true`, `false`, and `null` to clear a property (`icon: null;`).
- **JSON values**: a `[` or `{` right after a declaration's `:` opens a JSON
  array or object, as strict JSON: `page-sizes: [5, 10, 25];`, `options: {
  "sortable": true };`. A `{` after a value (`add: button { ... }`) or a bare
  `add` opens a block instead.
- **Text conversions**: `.kebab()`, `.snake()`, `.camel()`, `.pascal()`,
  `.constant()`, `.title()`, `.sentence()`, `.upper()` and `.lower()` convert a
  text value: `$member.name.title()` turns `GetUsers` into `Get Users`,
  `$member.name.kebab()` into `get-users` and `$member.name.constant()` into
  `GET_USERS`. The parentheses make it a conversion: `$member@ui-data.title`
  reads the annotation's `title` property, while `$member@ui-data.title.upper()`
  converts it.
- **Localized text**: `l(<expr>)` makes a value a localization key, as in
  `l($member.name)`; `l"Save changes"` is short for `l("Save changes")`. Every
  key hit goes to the `locale` export.
- **Names**: bare words the compiler resolves and checks at build time: kinds,
  roles, annotations, components and functions. `true`, `false` and `null` are
  reserved and never names.
- **`$` expressions**: `$` starts an expression rooted in the run context, and
  the root is whatever that context holds: a model value (`$member`, `$type`,
  `$types`, `$path(...)`) or a builder (`$fetch`, `$exec`).
- `remove:` removes a thing (`remove: button;`); `null` only empties a property.

| Root              | Value                                                            |
| ----------------- | ---------------------------------------------------------------- |
| `$member`         | the member the rule runs for                                     |
| `$type`           | its owning type, or itself when it is a type                     |
| `$types`          | every type in the domain model                                   |
| `$path(selector)` | nearest ancestor segment matching the selector (components only) |

| Form               | Meaning                                               | Example                                             |
| ------------------ | ----------------------------------------------------- | --------------------------------------------------- |
| `.name`            | read a field or collection                            | `$type.name`, `$type.methods`, `$member.parameters` |
| `.annotations(x)`  | an annotation and its properties                      | `$member.annotations(data-table).page-size`         |
| `@x`               | short for `.annotations(x)`                           | `$member@data-table.page-size`                      |
| `.relations(role)` | the member(s) on the other end playing the role       | `$type.relations(locatable)`                        |
| `~role`            | short for `.relations(role)`                          | `$type~locatable`                                   |
| `:is(selector)`    | keep items matching the selector; `,` = or            | `$type.methods:is(.updater)`                        |
| `.member`          | on a path segment, the member it renders              | `$path(page).member.name`                           |
| `#(<expr>)`        | inside a selector, a name computed from an expression | `$types:is(#(plural($type.name)))`                  |

- A role reads four ways. `.role` in a selector is the member's own role.
  `:relation(role)` in a selector, and `.relations(role)` (short `~role`) in an
  expression, are the other end. A role as the element in `relations`
  (`query:type.entity`) is that end, to set. `.annotations(role)` (short
  `@role`) is the annotation itself.
- `.relations()` returns one member or a list, depending on the role's
  multiplicity; `:is()` on a single value returns it or nothing.
- Example: `$type~child:is(#address)`.

## Data and actions

Any prop can take dynamic data, and actions are bound to emits. Both work two
ways: build in place with a `$` builder, or drill into the slot and configure
the data or action like a component.

```css
components {
  /* build in place */
  dialog:property::content > * { data: $fetch.parent(); }
  button:method.ui-action { action: $exec.remote(params: $fetch.parent("row")); }

  /* or drill and configure like a component */
  button:method.ui-action > remote-action { params: $fetch.parent("row"); }
  button:method.ui-action::label > inline-data { value: "Run"; }
}
```

- An emit is an action slot. The reserved one is `@action;` (`action:
  slot(action);`, also `slot(action);`), written `::action`; other emits are
  declared the same way, as in `@click?;` for `click: slot(action)?;`.
- `action` is a family: `slot(action)` takes `remote-action`, `local-action` (a
  composable), `composite-action` (combines two actions) or `publish-action`
  (publishes to the page context, or as an event).
- Data is a family too: `inline-data`, `remote-data`, `parent-data`. Any prop is
  also a slot of the data family, so `::label > inline-data` configures the data
  behind `label`.
- Builders mirror the families: `$exec.remote(...)`, `$exec.local(...)`,
  `$exec.composite(a, b)`, `$exec.publish(...)`; `$fetch.inline(...)`,
  `$fetch.remote(...)`, `$fetch.parent(...)`.
- Builder arguments are positional or named: `$fetch.inline("test")`,
  `$exec.remote(params: $fetch.parent("row"))`.
- Assigning a builder is short for adding into the slot: `action:
  $exec.remote(...)` equals `::action { add: remote-action { ... } }`, and
  `label: $fetch.inline("Run")` equals `::label { add: inline-data { ... } }`.
  It works for any slot, the reserved ones included (`content: ...`, `action:
  ...`), and it's the one place a slot is written like a prop.

## Order

**One sort.** The declarations of every target in a run sort together, by order,
then by where they were written. Every target defaults to `main base`, so
ordering targets against each other is up to the sheets. With all four targets
in one run and a `theme` tier after `main`, UI rules can see what domain rules
did:

```css
config {
  order {
    slots: theme base;
    components: theme base;
  }
}
```

Filters never see component values.

A rule that reads an annotation another rule adds in the same order slot,
written after it, never sees it: only where the two are written would decide.
Bake warns at the filter, `reads .entity, which rules/domain.bake:9:3 adds later
at the same order`; give one of them an order. Different orders, or the adder
written first, work as meant.

**Layers.** Declarations apply by tier, then phase (build before configure),
then level, then position; each tier builds and configures before the next tier
starts. Tiers and levels are layers, defined like CSS's, as a matrix. One tier,
`main`, and one level, `base`, are built in; sheets add the rest:

```css
define layer {
  tier {
    theme { after: main; }
  }
  level {
    infra { before: base; }
    override { at: last; }
  }
}
```

- Any sheet can add to either axis, applied in import order. The built-in
  entries can be placed like any other (`main { after: vendor; }`).
- An entry is placed with `at: first`, `at: last`, `before: <name>` or `after:
  <name>`; with none, it goes last. Placing an existing entry again moves it:
  the last placement wins. A `before:` or `after:` naming no entry warns, and
  places the entry last.
- The phase is never written; the declaration decides it. `add` and `remove`
  build: they decide what exists. Every other declaration configures what
  exists, the block after `add: x { ... }` included. So a later tier's builds
  see the earlier tier's values.

**Orders.** A `!` order goes before `{` on targets and rules, and at the end of
declarations. Its parts are a tier, a level and a position, in that order,
separated by spaces and each optional; everything after `!`, up to `{`, `;` or
the next `!`, is the order. A deeper order inherits the parts it doesn't give:
config, then target, rule, nested rule, declaration.

| Order                                                  | Meaning                             |
| ------------------------------------------------------ | ----------------------------------- |
| `!theme`, `!override`, `!theme override`               | tier, level or both                 |
| `!min`, `!max`                                         | 10 inside the slot's bounds         |
| `!absolutemin`, `!absolutemax`                         | the slot's bounds                   |
| `!+10`, `!-10`                                         | from zero                           |
| `!min+5`, `!max-5`, `!absolutemin+5`, `!absolutemax-5` | from a position                     |
| `!theme override max-5`                                | all three                           |
| `!global absolutemin`, `!global max`, `!global +5`     | ignores tier, phase and level       |

- A position is `min`, `max`, `absolutemin` or `absolutemax`, with an optional
  signed offset right after it, or a signed offset alone, from zero. The four
  words are reserved, so `max-5` is always max minus 5, and tier and level names
  may use dashes freely.
- A slot is a tier, phase and level, and spans 10,000: offsets run from
  `absolutemin` (-5000) to `absolutemax` (+4999), and `min` and `max` sit 10
  inside them, leaving room for what must come first or last. An order past its
  slot's bounds is an error, caught as it's read: `absolutemin-5`,
  `absolutemax+5`, `min-11` and `max+11` never parse.
- Slots are numbered 10,000 apart, with the configure slot of the first tier's
  middle level (the lower of two) at zero: `main base` edit, with only the
  built-in layers. Global orders use the offset alone, across the full 32-bit
  range.
- On equal orders, the later sheet in import order wins, then the later line.
- `min`, `max`, `absolutemin`, `absolutemax`, `global` and `default` are
  reserved; a tier or level can't take those names.
- `!default` isn't an order: it makes a declaration assign only if the property
  is still empty. `default` is reserved for it, and it combines with an order,
  either way round: `title: x !default !theme max;`.
- Declarations of one rule with different orders compile to separate steps, and
  same-order declarations stay one; a rule that builds and configures compiles
  to both.

**Order names.** `bake inspect` names an order most significant part first, as
orders sort: the tier's first letter, the phase (`±` build, `~` configure), the
level's first letter, and the offset as four signed digits. `M±B+0000` is a main
build at base level, at zero; `T~O-4990` a theme configure at override level, at
`min`. A global order shows `???`.

## Grammar

The syntax is defined in [bake.ebnf](bake.ebnf), in W3C EBNF notation. It owns
the syntax only; what each construct means is this document's.

## Build errors

Every mistake below fails the build, pointing at the rule and, when it has one,
its reason. Bake goes on past a mistake, so one build reports them all. After a
syntax error it skips to the next `;` or block and reads on; a mistake found
once a statement is read whole (a `define` entry, an `import` missing its `;`, a
misplaced `!default`) skips nothing. Other sheets are read too; only an unclosed
string or comment ends its sheet. With any syntax error, bake stops before
checking what the sheets mean. Warnings use the same format: a development build
(`--mode development`, the default) reports them and goes on, and a production
build (`--mode production`) fails on them, as on errors.

- An unknown annotation, role, component, slot, kind, tier, level, function,
  setting, export or target name.
- An `import` or a `src` naming no file.
- A model file that isn't valid JSON, or a member without a name.
- A `define model` without a `define metamodel`.
- A metamodel `$ref` outside the document, other than `bake:annotations`.
- A kind named like something bake reserves (`member`, a pseudo-class).
- A reference or an `of` naming two members.
- `export` in an imported sheet.
- A function name that means nothing, or a plugin function named like a built-in
  one.
- A plugin that fails to start, to describe or register its functions, or to
  answer a call within the timeout; a call that fails.
- An order past its slot's bounds.
- A tier or level named `min`, `max`, `absolutemin`, `absolutemax`, `global` or
  `default`.
- A layer placed `before:` or `after:` a name no axis has: a warning, and the
  entry goes last.
- A rule reading an annotation that a rule in the same order slot adds later: a
  warning.
- A role whose `opposite` doesn't name it back.
- An annotation property it doesn't declare, a value of the wrong type, or
  `null` on a non-nullable property.
- An annotation still missing a non-nullable property when the run ends.
- A rule whose kind filter names no kind its annotation targets.
- An `x-ref` naming no kind.
- A component element or slot in `annotations` or `relations`.
- A `slots` path that doesn't end in a slot.
- A declaration other than `add` or `remove` in a rule that ends at a slot.
- A short component name that's still ambiguous, without its `outer--` prefix.
- `> element` after a typed slot naming a type the slot can't hold.
- `add: <component>` on a typed slot naming another component.
- `add` on a component with no unnamed slot that fits (`button { add: dialog;
  }`: button's only unnamed slot takes actions). An element-less compound skips
  such components instead.
- A required slot with no component at its path: a warning; development builds
  render a missing-component placeholder.
- A non-nullable prop that no rule sets on a placed component.
- Nested brackets (`[method[type#order]]`).
- `$path()` outside `components`.

## Example sheet

One sheet using every target: entities get the query type named after their
plural, query types list their updater methods as action buttons, and those
buttons get labels.

```css
define metamodel { src: "./model.schema.json"; }
define model { src: "./model.json"; }
/* plural and is-command come from a plugin:
   bake --functions "node ./plugins/naming.js" */

define annotation {
  updater { target: method; }
  entity { target: type; }
}

define relation {
  query {
    opposite: locatable;
    target: type;
  }
  locatable {
    opposite: query;
    target: type;
  }
}

define layer {
  tier { theme { after: main; } }
}

annotations {
  /* commands that change state are updaters */
  :method:is-command { add: updater; }
}

relations {
  query:type.entity { add: $types:is(#(plural($type.name))); }
}

slots {
  /* updaters show up as title actions */
  page.query ::title page-title:type::actions { add: $type.methods:is(.updater); }
}

components {
  page.query ::title ::actions(:method.updater) {
    add: button {
      label: l($member.name.title());
    }
  }

  page.query ::title ::actions > button:method.updater {
    variant: "primary" !theme max;
    tooltip: $path(page).member.name + " / " + $member.name !default;
  }
}
```

## Real configurations

Two existing baked features, rewritten as sheets. Both assume a base sheet that
gives every member its default component (`column:property { add: text; }`) and
adds the optional actions column where a table has actions (`data-table::actions
{ add; }`). Without it, the column and dialog content they edit would render
missing-component placeholders, and the actions column rules would match
nothing. Both also use a `theme` tier and an `infra` level, defined as in
[Order](#order).

**DescriptionProperty**

```css
define annotation {
  ui-description { target: property, parameter; }
}

annotations !infra {
  :property[name$=description],
  :parameter[name$=description] {
    add: ui-description;
  }
}

components {
  field:property.ui-description { wide: true; }

  data-table::columns(.ui-description) > column !theme { add: dialog; }

  dialog.ui-description::open > button {
    icon: "pi pi-eye";
    label: l($member.name.title());
  }

  :parameter.ui-description { add: textarea; }
  input-group:parameter.ui-description { wide: true; }

  dialog:property::content > * { data: $fetch.parent() !default; }
}
```

**DataTableDefaults**

```css
slots {
  /* assumed navigation to the listed item type */
  data-table:method::columns { add: $member.return-type.properties:is(.ui-data); }
}

components {
  data-table:method {
    rows: 5;
    paginator: true;
  }

  data-table:method action-column {
    frozen: true;
    align-right: true;
    exportable: false;
  }

  data-table::actions remote-action:method.ui-action { params: $fetch.parent("row") !+10; }

  data-table::columns(.ui-data) > column {
    title: l($member@ui-data.label);
    exportable: true;
  }

  data-table::columns(.ui-data) > column::content > * {
    data: $fetch.parent("row." + $member@ui-data.prop) !default !theme max;
  }

  data-table::columns(.ui-data) > column::footer-template > * {
    data: $fetch.parent("data." + $member@ui-data.prop) !default !theme max;
  }

  page#($member~locatable.name) data-table::columns(:property:relation(locatable)) > column {
    hidden: true;
  }

  /* button defaults inside data tables */
  data-table action-column > button,
  data-table::columns ::open > button {
    variant: "text" !+10;
    rounded: true !+10;
    &:has-icon { label: "" !+10; }
  }
}
```

DataTableDefaults now covers everything except the export schema and three
imperative parts with no sheet form yet: reloading on action events, event
scoping, and the locatable label lookup. They wait for rules and plugin
functions that can express them. `:has-icon` is a plugin function checking the
member's icon annotation; `$member.return-type` is a reference.

## Open questions

- `group-by` in slots is left out until a real case appears.
- Naming in navigation: kebab-case like everything else, so a future `-`
  operator would need spaces around it, and lookup would match
  case-insensitively without dashes (`url` finds `URL`). To confirm.
- Scoped slot props: Vue slots hand data to their content (`#body="{ data }"`).
  Could slot props replace the `$fetch.parent("row.")` and
  `$fetch.parent("data.")` strings, and how would a sheet name them?
- Composites: with list slots (the action column's items slot is `slots;`),
  several components share a slot directly, as the data-table actions column
  does with its buttons. Is a composite still needed anywhere, or was it only a
  workaround for single slots?
