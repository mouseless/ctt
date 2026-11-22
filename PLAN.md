# Plan

The item in progress, from the language maturization milestone of
[ROADMAP.md](ROADMAP.md).

**Pick up here:** settle this item's plan with the user (its tasks, spec first),
then the first task.

## ctt: Other Gaps

- global orders against baked's: in the language, `!global min` runs before
  every order that isn't global and `!global max` after every one
  ([layer](lang/layer.md#run-flow)). baked's don't: its attribute
  conventions (`SetMethodAttribute` and the like) run in a pass of their own,
  before every other convention (`DomainModelPostBuilder`), so
  `Global.AbsoluteMin` opens the second pass, as `InitApiModelConvention` does,
  after `ApiAction` is set at `Max` in the first. Settle whether the language
  needs that, a global order within a phase, or whether `!infra absolutemin`
  (rest.ctts) is enough. Then a
  global order's label in inspect: `M±B+0000` keeps four digits, but a global
  offset spans 32 bits (`!global max` would print `+2147483637`), so it needs
  its own eight-character form, something like `########`
- `inspect --misses` without `::x` doesn't say why a node type was skipped. A
  rule whose selector names no type (`#cancel { entity: auto; }`, `entity` a
  mark of types only) skips a method `Order.Cancel` by design
  ([attribute.md](lang/attribute.md)), so
  `inspect source '#cancel' --misses` reads `(no rules hit or missed)`; with
  `::entity` it already says `(method has no entity)`. Say it without `::x` too,
  under the rule's line: `! entity is on type, not method`
- allow import to import a file into an existing root path. idea is, to allow
  cttt to import what it exports. for instance, the export can export per page,
  but import can't import multi page json files into a tree under pages
  attribute
- create another coverage to challenge the language for any given tree (in
  json) to any tree, especially object to array, array to object conversions

---

milestone: language maturization

---
