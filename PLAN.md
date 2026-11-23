# Plan

This week's items, in order: finishing the source tree, then the target tree,
before the rest of [ROADMAP.md](ROADMAP.md); the first is in progress, the rest
planned when they start.

**Pick up here:** the tasks below, top to bottom, each spec first; `inspect` a
rule's misses is built, awaiting review, its gaps left; then the spec of A
selector must hit.

Parked 2026-11-23 (second time) without a grammar probe run: `!optional`,
`no-hit` and `inspect`'s rule misses are built since the 2026-11-23-2 run, and
a probe's sheets now fail on a rule that hits nothing, but the item's Closing
runs one once its tasks are done.

## ctt: Rules Must Hit

Every rule is expected to hit (decided 2026-10-30), so a misspelled `#name`
stops being silent, the probe gap 7 runs hit.

### Tasks

Each spec first (pages, cases pending), stopped for review, then its code.

- [x] **`!optional`**: marks a rule, and its selectors, that may miss,
  inherited like an order from any level (at-rule, rule, nested rule), so a
  package's sheet can opt out whole; `optional` becomes a reserved word, as
  `default` is. No per-selector `!optional`: an order ends at `{`, not at a
  comma, so a selector meant to miss goes in a rule of its own.
- [x] **A rule must hit**: a rule, the selector list with its `{ ... }`, must
  hit at least one node, else a build error in both modes, at the rule:
  `'class#x' hits no node`, its hint coming with `inspect` a rule's misses. The
  fixtures that miss on purpose go red with it, each taking `!optional` to go
  green, never before (decided 2026-11-23: no speculative `!optional`): 20
  cases today, `102-child-node-edit`'s `parent#childless child` among them;
  `07-rule/201-optional-rule`'s rules go red without their `!optional`.
- [ ] **`inspect` a rule's misses**: `cttt inspect <file:line:col> --misses`
  explains the rule at that location against every node it could reach, each
  with its expectation (decided 2026-10-31, replacing a `--why-miss` option).
  It gives "hits no node" its hint:
  `hint: cttt inspect source rules/base.ctts:8:3 --misses`.
  Gaps left:
  - a bad selector after `--misses` reports at `selector:1:6`, as a bad first
    selector does, so the error doesn't say which one is wrong
  - `--limit` on a rule's location stops only between nodes, so a node with
    several attributes can run past it, while a selector's answer cuts inside
    a node
  - `inspect source --misses 'x'`, no selector before it, reads `x` as the
    selector (a CLI spec checks it), but neither [docs/cli.md](docs/cli.md)
    nor [docs/inspect.md](docs/inspect.md) says so
- [ ] **A selector must hit**: a selector of a list that hits nothing while the
  rule hits is a warning (so an error in `--mode production`):
  `'class#order-lines' hits no node`; it catches a typo the rule's other
  selectors hide.
- [ ] **A declaration must fit**: a declaration whose attribute no node the rule
  hits has is a build error in both modes, unless the rule is `!optional`:
  `'abstrct' fits no node #order hits`. It catches a typo in a rule naming no
  type, which can't be checked when it compiles (decided 2026-11-10); a hit
  node whose type lacks the attribute stays skipped, as attribute.md says, so
  `#order` on a type and a property is fine.
- [ ] **A hit with no effect counts**: adding what's there, removing what's
  gone, still counts, and never warns for that alone, as `auto`, `remove()` of
  a value that isn't there and a list's repeated value do nothing on purpose
  (decided 2026-11-11); only a `none` that removes nothing while a later step
  at the same order gives the value warns, an order warning as `reads-later`
  is.

### Closing

- [ ] **Agent docs match the spec**: finish the gap between
  [lang/agents/](lang/agents/) and the pages, notes below added as they're
  found.
  - `!optional` goes in [language.md](lang/agents/language.md), built: on an
    at-rule or a rule, after its selectors and before its order, covering what
    an order does, so a selector or a declaration meant to miss goes in a rule
    of its own; its reserved layer names (`min` ... `default`) gain `optional`.
  - `no-hit` joins [language.md](lang/agents/language.md)'s errors once built:
    a rule hitting no node when it runs fails the build, unless `!optional`.
- [ ] **Coverage sheets**: the rules of
  [misc/evals/baked-coverage/](misc/evals/baked-coverage/README.md) waiting on
  what this item built uncommented, or migrated into `lang/specs/` as use
  cases. `no-hit` now checks the user's rule that every live one hits a node of
  its `model.json`, so the hand check with a one-off script goes from
  [.agents/specific.md](.agents/specific.md) and the folder's README.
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
