# Plan

The item in progress, from the language maturization milestone of
[ROADMAP.md](ROADMAP.md).

**Pick up here:** every gap is closed. Next, the tasks below, top to bottom,
each written into lang/ now and built later: write it, stop for review, then add
it to the ROADMAP item named with it.

No grammar probe at the last three parkings: the built changes, `->` across the
parent, bare node types (`paginator;`), and nine specced functions now reported
as not supported instead of unknown, no probe task reaches yet; the next run
extends a task to reach them, as E and B2 did.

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

#### JSON and any

- [ ] **JSON scalars**, with JSON Values (`attribute.md`, `declaration.md`),
  decided 2026-11-22: a `json` attribute takes any JSON value, a string,
  number or boolean literal too, and `null`, a new keyword, JSON's own; `none`
  stays the special value removing an attribute.
- [ ] **any-value**, with Any Child Nodes (`attribute.md`, `extension.md`),
  decided 2026-11-22: `any` stays a node of any type; `any-value` takes any
  value, a literal or a node, e.g. `inline`'s `value`.
- [ ] **Type key and json**, with Any Child Nodes (`attribute.md`,
  `extension.md`), decided 2026-11-22: `json` never holds an object with the
  type key, so a node in an `any`, `any-value` or family attribute is always
  told apart from free JSON.

#### Selectors

- [ ] **Target ancestors**, with Selectors (`selector.md`'s On a target), U11,
  decided 2026-11-22: `:is()`, `:not()`, `:has()` and `~` read the source, on a
  target too; `:target-is()` and `:target-not()` take a path matched against
  the target's ancestors, its subtype selectors still reading each one's
  source, so `button:target-not(form-page *)` skips a form page's
  buttons; no `:target-has()` or target sibling test, as descendants and
  siblings may come later in the build.

#### Families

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
  level, never inline in a node type. Membership only, no inheritance.
- [ ] **Family selectors** (`selector.md`): a type selector naming a family
  behaves exactly as `:is()` of its members, `panel` as `:is(data-panel,
  data-container)`.
- [ ] **Cross-links to families** (`cross-link.md`): a ref or relation may
  point to a family, `ref(component)`.
- [ ] **Families in schema files**, with Schema Blocks (`schema.md`'s JSON
  Schema), decided 2026-11-22: a top-level `$def` holding only a `oneOf` of
  `$ref`s is a family, and the export writes one so.
- [ ] **Family fields** (`attribute.md`, `extension.md`, `collection.md`): a
  field takes a family by name, `content: component;`, never `any(component)`;
  `|` stays the only union, inline, a family among its types, `title: string |
  data;`; a list or hash of a family works as an `any` one does; its nodes carry
  the type key, each member's schema requiring its own, so a `oneOf` never
  matches two.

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
