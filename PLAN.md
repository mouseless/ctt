# Plan

This week's items, in order: finishing the source tree, then the target tree,
before the rest of [ROADMAP.md](ROADMAP.md); the first is in progress, the rest
planned when they start.

**Pick up here:** Parked 2026-11-23 on B. Next, ctt: Calls, planned on A; its
first task, Inspect speed.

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

### Tasks

- [ ] **Inspect speed**: since Rules Must Hit, `inspect source 'method'` on
  10,000 rules takes 6 to 10 ms the first time, against 2, and the misses about
  30 ms against 24 ([speed.md](docs/speed.md), B-2026-11-23 and -3). On B, the
  first ask's time is the text render, 5.6 ms once and 1.4 after, and a miss's
  is building the answer, its replay. Find why on A and bring both back.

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

## ctt: Defaults

`!default` on a declaration, editing only if still empty
([declaration.md](lang/declaration.md)).

- the parser already reads it (`TokenNonterminals#read_suffix`) and raises "not
  supported"; the run skips a value, a mark or a child node that's already
  there, in the places `auto` does, the history showing `unchanged`
- settle "still empty" first: missing only, as `auto` reads it, so a tree's `""`
  stays (the lean), or `""`, `0` and `[]` too
- a misplaced `!default` on an at-rule or a rule points at the rule's start
  (`14-layer/906-order-syntax-errors`), while every other error points at its
  token: point it at the `!default` then
- `!default` on a custom property waits for custom properties, from ctt: Calls
  in [PLAN.md](PLAN.md)

## ctt: Declared Errors

`@error "message";` in a rule's block ([rule.md](lang/rule.md#error)): every
node the rule matches fails the build with the message, code `declared-error`,
once every rule of its pass has run; for baked's build-time checks, such as a
GET action with a body.

## ctt: Locations in JSON

A value's error inside a schema or tree file points at its line and column, and
one inside a tree written in place at its `{` ([errors.md](lang/errors.md));
invalid JSON points at where it breaks, in a file or in place.

## ctt: Unions and Enums

Unions of types and enums of strings (`size: number | "auto";`,
`severity: "low" | "high";`, [attribute.md](lang/attribute.md#values)),
an enum's value given as a string checked against the list, so a typo still
fails; a schema file's `anyOf` and `enum`.

---

milestone: language implementation

---
