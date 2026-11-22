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

#### Families

From Families (U16, U8, U15), decided 2026-11-22; `lang/specs/82-families`,
pending, shows them.

- [ ] **Family selectors**, with Families (`selector.md`): a type selector
  naming a family behaves exactly as `:is()` of its members, `panel` as
  `:is(data-panel, data-container)`.
- [ ] **Cross-links to families**, with Families (`cross-link.md`): a ref or
  relation may point to a family, `ref(component)`.
- [ ] **Families in schema files**, with Schema Blocks (`schema.md`'s JSON
  Schema), decided 2026-11-22: a top-level `$def` holding only a `oneOf` of
  `$ref`s is a family, and the export writes one so.
- [ ] **Family fields**, with Families (`attribute.md`, `extension.md`,
  `collection.md`): a field takes a family by name, `content: component;`, never
  `any(component)`; `|` stays the only union, inline, a family among its types,
  `title: string | data;`; a list or hash of a family works as a `node` one
  does; its nodes carry the type key, each member's schema requiring its own, so
  a `oneOf` never matches two.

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
