# Plan

This week's items, in order: finishing the source tree, then the target tree,
before the rest of [ROADMAP.md](ROADMAP.md); the first is in progress, the rest
planned when they start.

**Pick up here:** the tasks below, top to bottom, each spec first; A declaration
must fit is built, awaiting review; next, the spec of A hit with no effect
counts.

Parked 2026-11-23 (second time) without a grammar probe run: `!optional`,
`no-hit` and `inspect`'s rule misses are built since the 2026-11-23-2 run, and
a probe's sheets now fail on a rule that hits nothing, but the item's Closing
runs one once its tasks are done.

## ctt: Rules Must Hit

Every rule must hit a node (decided 2026-10-30), so a misspelled `#name` is
caught. Grammar probes hit this gap in 7 runs.

### Tasks

Each task: spec first (pages, then cases, left pending), a review, then code.

- [ ] **A hit with no effect counts**: a rule that hits but changes nothing
  still counts as a hit, and doesn't warn for that alone (decided 2026-11-11).
  `auto` on a value that's there, `remove()` of a value that's gone, and a
  value a list already holds all do nothing on purpose. The one exception: a
  `none` that removes nothing, when a later step at the same order gives the
  value, warns, like `reads-later`.

### Closing

- [ ] **Agent docs match the spec**: bring [lang/agents/](lang/agents/) in line
  with the pages. Notes, added as they're found:
  - [language.md](lang/agents/language.md) gets `!optional`: written on an
    at-rule or a rule, after the selectors, before the order; it covers what
    an order covers. A selector or declaration meant to miss goes in a rule of
    its own. `optional` joins the reserved layer names.
  - [language.md](lang/agents/language.md) gets `no-hit`: a rule that hits no
    node fails the build, unless `!optional`; a selector of a list that hits
    no node warns.
  - [language.md](lang/agents/language.md) gets `empty-block`: a rule with an
    empty block warns.
- [ ] **Coverage sheets**: in
  [misc/evals/baked-coverage/](misc/evals/baked-coverage/README.md), uncomment
  the rules waiting on this item, or move them into `lang/specs/` as use cases.
  `no-hit` now checks that every live rule hits a node of `model.json`, so
  drop the hand check from [.agents/specific.md](.agents/specific.md) and the
  folder's README.
- [ ] **Lang versus corpus**: check the cases against the pages, with read-only
  probes that read only `lang/` and `lang/specs/`. Report findings first.
- [ ] **Missing cases**: a probe run that finds cases the build should have,
  without new specs. It may find bugs too.
- [ ] **Grammar probe**: a run per its
  [README](misc/evals/grammar-probe/README.md); its gaps go here.
- [ ] **Performance**: run `make bench`, compare with `docs/speed.md`, fix any
  slowdown, and record the result there.

---

milestone: source tree

---

## ctt: Calls

The calls of [function.md](lang/function.md) but the functions themselves:
`select()` anywhere but a ref or `remove()`, `attr()` with `of`, `attr()` giving
the node a ref points at, a child node or the parent's shadow attribute holds,
for `of` to read, the one-value rule, a text function or `attr()` given a list
applying to each item, and custom properties: `var()` and `@config`'s, `add()`
gone from the spec, so from `Functions::DESIGNED` too. Each function is a file
in `functions/`, as Functions says. Specced with ctt: Source Gaps, built here:
`select()` ending on `::x` or a hash's entry giving values, a key two hashes
hold two of them; and `of` none reading none, `attr(x of none, fallback)` giving
the fallback.

`content` on a source pseudo-node, `content()` reading a source rule's own
place, and `key()` and `value()`, as
[declaration.md](lang/declaration.md#content) and
[function.md](lang/function.md#content) have them, so the source side is done
before the target builds on it.

## ctt: Root Selector

`:root`, the tree's root, as [selector.md](lang/selector.md) has it: map and
target rules fill the target's root through it, as
[target.md](lang/target.md) and [transformation.md](lang/transformation.md)
write them.

## ctt: Target Schemas

The target's schema and tree, `target-id` included, as
[schema.md](lang/schema.md) and [tree.md](lang/tree.md#target-tree) have them;
no rules yet.

## ctt: Map Rules

Map rules and the depth-first target build, on ctt: Target Schemas, as
[target.md](lang/target.md#map-rules) and
[transformation.md](lang/transformation.md) have them.

- the build and configure phases apart per node: the source runs them as one
  list of steps sorted by tier, then phase (`Layers#value`); the target builds
  each node, its subtree, then configures it
  ([transformation.md](lang/transformation.md#target-tree)), so `Program` needs
  them apart
- built in the shape the speed work needs ([speed.md](docs/speed.md)): selectors
  matched top-down through one automaton, each node's context state and key
  known on entering it, even before a cache uses them
- done with their trace, as for relations, per rule and node, and `inspect map`
  reading it, headed as [inspect.md](docs/inspect.md#the-target) shows, the
  source line's parentheses gray on a terminal

## ctt: Target Rules

Target rules, `content` and `::x` ending a selector, as
[target.md](lang/target.md#target-rules) and
[declaration.md](lang/declaration.md#content) have them, on what ctt: Calls
built for the source.

- their trace, and `inspect target` reading it, as `inspect map` does
- settle then: the error a target rule's `remove(select(...))` gives, since only
  source and map rules take it

## ctt: Target Export

The target tree's export ([export.md](lang/export.md)), as the source's is
written; the UI sheet's real runs come later (ctt: UI Sheet Runs).

## ctt: Map and Target Cases

The corpus cases written for the source get their map and target versions, so
what's built for the source is checked on the target too:

- cases on the schema and tree that hold for any tree: a target version
- cases on what all rules share, not on the source alone: an `@map` and an
  `@target` version
- export cases and CLI specs: a target version

---

milestone: target tree

---
