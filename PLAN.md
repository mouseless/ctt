# Plan

The item in progress, from the language maturization milestone of
[ROADMAP.md](ROADMAP.md).

**Pick up here:** Check U10, the first task. No grammar probe at the
last parking: planning only, no built behaviour changed.

## ctt: Target Gaps

Settle the UI questions in the coverage check's
[README](misc/evals/baked-coverage/README.md#ui-questions), as for the source.
baked is heading the same way (its PBIs "Simplify Component Schemas" and
"Provide PT", 2026-11-02): no schema and component distinction, inline data as
the literal itself, slots as real Vue slots with single components among them,
built automatically, required ones with or without a default, and pass-through
(PT) from a component to the parts under it (`TabbedPage` to `Tab`). Take that
as given.

### Tasks

#### Filling positions (6)

- [ ] **Check U10** (2), then drop it: `::actions(#back)` keeps the positions
  whose source matches. report-page-sample's named tabs are groups now; the
  form page's back button sits on its own method, drilled `back`, in baked.
- [ ] **Order** (4), U2: columns and inputs sort by an orderable key, such as
  `ui-data`'s `order`; a map rule fills positions in `select()`'s order, and
  `move()` moves one (`form-sample.ctts`' name input group to the top).

#### Target schema (13)

- [ ] **Families** (4), U16 with U8 and U15: nothing groups node types (a page's
  component, every `*-panel`, `PageSize` as a `Select`). A proposal from
  2026-11-15, named unions:
  - a node type's block holding only `one-of: a | b | ...;` names a union
    once, `action { one-of: remote-action | post-action; }`; members are node
    types, data types or other unions, a field takes it as a type, and a type
    selector naming it matches each member (`panel > ...`); `one-of` beside
    other attributes is an error, a union, not inheritance (decided
    2026-11-08)
  - its nodes carry the type key, each member's schema requiring its own, and
    `json` never holds an object with the type key, so the JSON Schema export
    writes `oneOf`; `anyOf` only under `type-key: none`
  - weighed against it: a closed list in a base schema can't grow with an
    app's own components; members declaring `is: component;` instead keep a
    family open, exported as `$Any`, cttt checking membership
- [ ] **Data in any attribute** (7), U17, as baked heads to. A literal is kept,
  a data node fetched (`title: "Orders";`, `title: remote-data { ... }`), so
  `inline-data` goes and `data` is the fetchable node types; settle how a target
  schema says once that every attribute may also hold a `data` node, the JSON
  Schema export writing each property as a `oneOf` of its type and `Data`. Then
  a less verbose way to give UI components their data nodes (inline, computed,
  ...): new functions only if generic, as `first()`, `select()` and `attr()`
  are; CSS's `@function` on hold, the last resort.
  - Sheets have nothing like C#'s extension methods, which built those data
    nodes in one call; rules can't stand in for them. Discussed, not settled:
    what stays verbose is the `computed-data` shape, `useNuxtRoute`'s too,
    which is baked's page shape; baked heads to any attribute holding a
    literal (`data: "Are you sure?"`).
  - Inline data's value takes many shapes (a string, JSON, a composable's
    options node). `any` as any value written plain, beside a node of any type
    written with its type, was discussed and left vague, its name too.
- [ ] **Reactions** (2), U13, coverage-sheet work: declare baked's reactions in
  `components.ctts`, `reload` and `show` on an event or when a value changes
  (`On`, `When`, `Composite`), then uncomment the rules waiting in `parent.ctts`
  and `form-sample.ctts`. The language has nothing to settle as long as the
  declarations and rules stay short; where they read verbose, that's a language
  gap, raised as a task.

#### Source (8)

- [ ] **Routes** (8), U12, coverage-sheet work: baked's pages come from routes,
  the theme's option, not the dump. Declare a `route` source node type (path,
  title, description, icon, section, parent, menu and header entries, page
  builder) and an `app` root beside `page` and `layout` in the target schema,
  write the playground's routes as source data, then uncomment the 7 rules
  waiting; a menu page's sections group routes by section, as a type's groups
  do its tabs. The language has nothing to settle as long as the declarations and
  the route data stay short; where they read verbose, that's a language gap,
  raised as a task.

#### Selecting (1)

- [ ] **Target ancestors** (1), U11: `:not()` takes paths, but on a target it
  reads the source, so a button can't skip its icon inside a form page. Reading
  the source was a performance-only call (2026-11-08, 2026-11-09), open to
  revisiting.

#### Closing

- [ ] **Pages check**: every value in baked's generated `*.page.json`,
  `locale.*.json`, layouts and `app.json` comes from a rule, as the coverage
  check's Scope says.
- [ ] **Lang versus corpus**: the spec versus corpus gate on the running cases,
  read-only probes reading only the pages in `lang/` and the cases in
  `lang/specs/`, findings reported first.
- [ ] **Missing cases**: a probe run finding cases the current build should
  have, without adding new specs; it may find bugs too.
- [ ] **Grammar probe**: a run per its
  [README](misc/evals/grammar-probe/README.md), its gaps added here.
- [ ] **Performance**: `make bench`, compared with `docs/speed.md`, any slowdown
  fixed, the result recorded there.

#### Gaps

- [ ] **Target node IDs**: no page gives an ID to a node a map rule builds on a
  source node (tree.md's ID: the tree or the building rule gives it), so it's
  generated, yet `80-locale` expects the target `locales` keyed `en` and `fr`.
  Settle that it takes its source's ID, and a node built on a value that value,
  which would merge `81-tabs`' tabs by ID, `tab` declaring one, without
  `distinct()`.

---

milestone: language maturization

---
