# Plan

The item in progress, from the source tree milestone of
[ROADMAP.md](ROADMAP.md).

**Pick up here:** settle this item's plan with the user (its tasks, spec first),
then the first task.

## ctt: Rules Must Hit

Every rule is expected to hit (decided 2026-10-30), so a misspelled `#name`
stops being silent, the probe gap 7 runs hit:

- a rule, the selector list with its `{ ... }`, must hit at least one node,
  else a build error in both modes, at the rule: `'class#x' hits no node`,
  with `hint: cttt inspect source rules/base.ctts:8:3 --misses`
- a selector of a list that hits nothing while the rule hits is a warning (so
  an error in `--mode production`): `'class#order-lines' hits no node`; it
  catches a typo the rule's other selectors hide
- a hit with no effect (adding what's there, removing what's gone) still counts,
  and never warns for that alone, as `auto`, `remove()` of a value that isn't
  there and a list's repeated value do nothing on purpose (decided 2026-11-11);
  only a `none` that removes nothing while a later step at the same order gives
  the value warns, an order warning as `reads-later` is
- a declaration whose attribute no node the rule hits has is a build error in
  both modes, unless the rule is `!optional`:
  `'abstrct' fits no node #order hits`. It catches a typo in a rule naming no
  type, which can't be checked when it compiles (decided 2026-11-10); a hit node
  whose type lacks the attribute stays skipped, as attribute.md says, so
  `#order` on a type and a property is fine
- `cttt inspect <file:line:col> --misses`, a rule's location, explains it
  against every node it could reach, each with its expectation (decided
  2026-10-31, replacing a `--why-miss` option)
- `!optional` marks a rule, and its selectors, that may miss, inherited like an
  order from any level (at-rule, rule, nested rule), so a package's sheet can
  opt out whole; `optional` becomes a reserved word, as `default` is. No
  per-selector `!optional`: an order ends at `{`, not at a comma, so a selector
  meant to miss goes in a rule of its own
- fixtures that miss on purpose (`102-child-node-edit`'s `Product` rule) take
  `!optional`

---

milestone: source tree

---
