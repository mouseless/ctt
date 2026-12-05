# Plan

This week's items, in order: the target tree, before the rest of
[ROADMAP.md](ROADMAP.md); the first is next, the rest planned when they start.

**Pick up here:** ctt: Build Relations: Leftovers' gate probes next.

## ctt: Build Relations

Build `rel()` and `opposite()` and test the source rules they free with real
runs.

### Leftovers

- gate probes first: the iteration's gate
  ([specific.md](.agents/specific.md#parking)), with bug probes beside them, on
  what ctt: Selectors, ctt: Functions and ctt: Source Rules Live built, as none
  ran them; findings reported first, fixes as specs, then code

### To plan w/ Fable

- relations and their roles, `rel(node, role)` too, per
  [cross-link.md](lang/cross-link.md#relations)
- reading them: `::x ->`, `..x` and `.role`
  ([cross-link.md](lang/cross-link.md#reading)), and `:rel()`
  ([selector.md](lang/selector.md)); `attr()` giving the far node, or a list,
  as a ref's, `attr(id of attr(label))`, with its case beside
  `10-function/111-attr-of`
- `label`, `id-property` and `initializer` are attributes in baked, but the
  coverage sheets reach them as roles, so the node playing the part needs no
  selecting: one-way relations, as its `abstractions.ctts` declares them
  (`label: rel(property, label)?;`)
- every rule of the check's domain and REST sheets live but those waiting for a
  later item, its `tree.yml` holding baked's result for the model slice, and
  cttt's output carrying the values of the playground's KDL exports those rules
  give
- done with its trace, as marks have: per rule, hit or the first failing
  part; per declaration, won or lost to which rule, with file:line, order and
  reason; and `inspect source` reading it
- migrate coverage sheets to use relations where possible
- a `rel()` in a target schema fails as a `ref()` does
  ([cross-link.md](lang/cross-link.md)), a line in that error's case
- a ref against the current node: `coding-style/rich-entity.ctts` finds an
  entity's context by name and module. Baked compares the type itself,
  `.Model == c.Type`. No selector tests that a ref points at the current node;
  `[generic-type-arguments=current()]` matches nothing.
- types before properties: `coding-style/name-based-label.ctts` stays at
  `+20`, baked's `+10`. Baked settles a type before a property reads it at the
  same order. CTT runs same-order rules in sheet order. Only the sheet's
  comment says so.

### Closing

<!-- TODO place the classic closing tasks here -->

- addition to bench run:
  - B's `inspect source 'method'`: a bench run on B, as B-2026-12-05 read 9 ms
    against 3 at B-2026-12-02-2; on A it was noise ([speed.md](docs/speed.md))
  - inspect on A: `inspect source 'method'` read 10 ms in A-2026-12-06-2,
    against 4 in A-2026-11-30-2; it reads 4 or 10 to 12 at any commit since, so
    trace it ([speed.md](docs/speed.md))

---

milestone: language implementation

---
