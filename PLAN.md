# Plan

The item in progress, from the language maturization milestone of
[ROADMAP.md](ROADMAP.md).

**Pick up here:** Data in any attribute (U17), the first task. Then the tasks
below, top to bottom. A decision closes a gap and moves under Built now or Spec
now, built later; nothing goes into specs or code until every gap is closed.

No grammar probe at the last two parkings: the one built change, `->` across
the parent, no probe task reaches yet, the next run extending a task to reach
it, as E and B2 did; this session changed no built behaviour.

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

#### Target schema (9)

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
    options node): `any-value` holds them, settled under Families.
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
  builder) and an `app` root beside the `page` and `layout` families, write the
  playground's routes as source data, then uncomment the 7 rules waiting; a menu
  page's sections group routes by section, as a type's groups do its tabs. The
  language has nothing to settle as long as the declarations and the route data
  stay short; where they read verbose, that's a language gap, raised as a task.

#### Selecting (1)

- [ ] **Target ancestors** (1), U11: `:not()` takes paths, but on a target it
  reads the source, so a button can't skip its icon inside a form page. Reading
  the source was a performance-only call (2026-11-08, 2026-11-09), open to
  revisiting.

#### Gaps along the way

- [ ] **Target node IDs**: no page gives an ID to a node a map rule builds on a
  source node (tree.md's ID: the tree or the building rule gives it), so it's
  generated, yet `80-locale` expects the target `locales` keyed `en` and `fr`.
  Settle that it takes its source's ID, and a node built on a value that value,
  which would merge `81-tabs`' tabs by ID, `tab` declaring one, without
  `distinct()`.

#### Built now

- [ ] **Bare node types** (`schema.md`, the grammar): a bare name in a schema
  block is an empty node type, `number;` as `number { }`, merging as any block.

#### Spec now, built later

From Families (U16, U8, U15), decided 2026-11-22; `lang/specs/82-families`,
pending, shows them.

- [ ] **Family blocks** (`schema.md`, the grammar): a family is declared with
  `family`, in a source or target schema, `panel family { data-panel;
  data-container; }`, called a family after CSS's `font-family`. Its block holds
  its members: a node type defined in it, keeping its own name, a block inside
  that type staying inline, `data-table--column`; or a bare name, a node type
  defined elsewhere or another family, whose members then count too; families
  and node types share one namespace. A bare name, anywhere, adds nothing: it
  takes the kind its name has elsewhere, else it's an empty node type, `number;`
  as `number { }`; inside a node type's block it's an inline one, `data-table {
  check; }` giving `data-table--check`; a misspelled one so becomes a new type,
  accepted, warned only where it causes a problem. Blocks merge by key, so a
  later sheet adds members and a type sits in several families. A family takes
  no attributes and no family defined in it; a block may leave it empty,
  `component family { }` as `component family;`, but a family still empty once
  every sheet merges is an error. A family is declared only at a schema's top
  level, never inline in a node type. In a schema file, a top-level `$def`
  holding only a `oneOf` of `$ref`s is a family, and the export writes one so.
  Membership only, no inheritance.
- [ ] **Family fields** (`attribute.md`, `extension.md`, `collection.md`): a
  field takes a family by name, `content: component;`, never `any(component)`;
  `|` stays the only union, inline, a family among its types, `title: string |
  data;`; a list or hash of a family works as an `any` one does; its nodes carry
  the type key, each member's schema requiring its own, so a `oneOf` never
  matches two, and `json` never holds an object with the type key. `any` stays a
  node of any type; `any-value` takes any value, a literal or a node.
- [ ] **Cross-links to families** (`cross-link.md`): a ref or relation may
  point to a family, `ref(component)`; `ref(any)` exists, as `rel(any ...)`
  does.
- [ ] **Family selectors** (`selector.md`): a type selector naming a family
  behaves exactly as `:is()` of its members, `panel` as `:is(data-panel,
  data-container)`.

#### Closing

- [ ] **Schema syntax versus JSON Schema**: every schema feature the sheet
  syntax has, built or not, families included, has its JSON Schema form settled
  in the spec, for both import and export, so a schema file says what a block
  says and the export writes it back; any feature missing one, or decided only
  one way, is a gap.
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

---

milestone: language maturization

---
