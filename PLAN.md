# Plan

This week's items, in order: finishing the source tree, then the target tree,
before the rest of [ROADMAP.md](ROADMAP.md); the first is in progress, the rest
planned when they start.

**Pick up here:** Parked 2026-11-24 on A. Next, ctt: Calls' judgement calls,
reviewed with the user one at a time, each settled into the pages or PLAN;
then its Closing tasks, top to bottom. No grammar probe ran at parking though
built behaviour changed: it's a Closing task, and it spawns agents, so it waits
for the user's go.

## ctt: Calls

Let calls hand nodes to each other, not only values, so a rule reads across the
tree: a method reads its class's ID. The target builds on this.

### Judgement calls

Calls made without the user, for the review at the item's end, each with where
it shows:

- The root is a node of its own for rules and searches, holding the tree's top
  JSON, its children the top-level nodes, but outside the node list, so `*`
  never matches it and top-level nodes keep no owner: ref IDs and parents stay
  as they are (`08-selector/013-root`).
- Inspect names the root, which no page specs: its heading in text is `:root`,
  and its `node` in JSON or YAML its ref ID, empty, as tree.md's ref IDs start
  under `:root` (`08-selector/013-root`'s inspect ask).
- The root's `type` in JSON or YAML is `(root)`, the schema's name for its root,
  which no page names (`98-output/013-root`, a new layout case for the root's
  heading, as the existing cases' sheets have no root attribute).
- A node a rule builds on `:root` is a top-level node, its owner none, as the
  tree's own top-level nodes are.
- A search from `:root` went into `10-function/007-select-ampersand`, its CASE
  widened to where `select()` starts, `&` or `:root`, as `select()` comes after
  `08-selector`.
- `parent:root` left `99-not-supported/080-selector-read` with no line of its
  own elsewhere: it hits no node, `no-hit` as any rule matching nothing.
- A rule on hash entries giving `content` a new key replaces the entry, rather
  than adding one beside it as `texts: "Invoice" "Facture"` does; no page says
  which, so no case gives a new key yet (`003-content` and `013` keep theirs).
- `key()` of a value is `call-failed`, `'key()' takes a hash entry or a node,
  not a string`, and `value()`'s `takes a hash entry` (`913-content-errors`).
- A `::x` rule takes only `content` on the source; any other declaration there
  stays `not-supported` as `::x` is today, no page saying what it means.
- A rule on entries whose `content` gives no key or value, as `value()` of a
  node does, writes nothing for that entry, dropping it; no case reaches it.
- A call with no arguments, `content()`, parses with an empty argument list, as
  `item()` will; before, only `select()` parsed so, by its own parser.
- `content: content()` on a place owning child nodes, `parent::children` or a
  hash of nodes' entries, is `fill-outside-map`, `content()` giving the place's
  nodes as any call does, though declaration.md shows `content: content()` as
  changing nothing; no page says which wins, and no case reaches it.
- A selector list naming two places, `parent::flag, parent::children`, stays
  not built, selector.md's warning and `081-selector-check` saying so: one
  rule would give two attributes.
- A custom property reading what its tier configures warns `reads-later` in
  the build's words, adapted, which no page gives:
  `reads 'rank', which main.ctts:22:3 edits after this custom property, in the
  configure phase; set it in a later tier`
  (`14-layer/011-reads-later-in-configure`).
- A custom property's line in inspect shows its order as a configure's,
  `M~B+0000`, though it has no phase, as inspect.md's sample has it.
- `98-output/014-custom-property` checks `@config`'s answer, `inherited from
  @config` and its `##INIT##` line, in text only: its YAML, the history entry
  for a value `@config` sets, isn't specced beyond `inherited-from: config`.
- A custom property's name keeps its `--` when names are compared, so `--rank`
  and `rank` never meet, as every other name drops its dashes.
- An `@config` list of several values, `--sizes: 5, 10;`, where one value goes
  is a `type-mismatch` naming a list at the check, its size known there, while
  a `select()`'s list meets the one-value rule as the rule runs
  (`16-config/906-custom-property-errors`).
- A custom property reading another that a rule sets later at the same order
  reads none, with no warning, though inspect shows the later one inherited;
  layer.md sorts custom properties by order, then where they're written, while
  function.md's "as in CSS" suggests order wouldn't matter, and errors.md's
  `reads-later` names no custom property read by another.
- A rule on `::--x` stays not built, `081-selector-check` saying so: only
  inspect takes `::--x`, and such a rule would set a name `var()` never knew.
- Coverage: `model.ctts`'s `@config { --base-namespace: ...; }` is live; the
  three `@config` blocks with `!default` wait for it, and
  `initializable-via-method-name.ctts`'s route rule for a transient type.
- A custom property reading a mark its own tier builds reads none, as layer.md
  says, but whether it warns `reads-later` no page says: errors.md names only a
  configure in its tier for a custom property. The code doesn't warn; no case
  reaches it (`parent { entity: auto; }` with `parent { --e: attr(entity); }`).

### Closing

- [ ] **Agent docs gap:** [language.md](lang/agents/language.md) holds the
  constructs this item built as prose bullets only, so
  `tool/spec/agent_docs_spec.cr` runs none of them: `select()` giving values
  (`::x`, `> #key`, `::x` holding nodes), `remove()` of a `select()`'s values,
  `attr()` with `of` and on a ref, child node or parent, `first()` and `last()`.
  Give each a ```` ```cttl ```` sample there, run on the examples' schema
  (`lang/examples/source.schema.json`) and the spec's small tree, which may
  need nodes so that every rule hits one (`no-hit`). Also add "a key call giving
  several texts", collection.md's unbuilt construct, to
  [unbuilt.md](lang/agents/unbuilt.md), and check each page changed in this
  item against its agent version, the docs/agents/ ones included.
- [ ] **Gate probes:** the iteration's gate per
  [specific.md](.agents/specific.md)'s Parking, read-only agent probes, each on
  a few groups of pages in [lang/](lang/README.md) and their cases in
  `lang/specs/`: a case contradicting the spec, a decision a case relies on
  that the spec doesn't state, and a rule of the pages that no case checks;
  findings reported first and discussed, fixes after, as specs, then code.
- [ ] **Grammar probe:** a run per
  [its README](misc/evals/grammar-probe/README.md), as built behaviour changed
  (`select()` giving values, `attr()` with `of`, `first()`, `last()`,
  `fill-outside-map`); its gaps proposed for this item, its answer key brought
  up to date.
- [ ] **Bench run:** `make bench`, every bench, its row and a note in
  [speed.md](docs/speed.md) against the last full run (A-2026-11-23-2), the
  function refactor and the stepped search between them.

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
- a map rule attaches what `select()` reaches, a position per node, value or
  entry ([target.md](lang/target.md#hashes)), and target rules build each one;
  it never gives data, so `Takes` (`transforming/takes.cr`) gets a map check of
  its own, never the source's data check: `texts: select(:root ::l)` in
  `80-locale` attaches each `l` entry to `texts`, where the source's check
  would refuse a list in a hash

## ctt: Target Rules

Target rules, `content` and `::x` ending a selector, as
[target.md](lang/target.md#target-rules) and
[declaration.md](lang/declaration.md#content) have them, on what ctt: Calls
built for the source.

- their trace, and `inspect target` reading it, as `inspect map` does
- settle then: the error a target rule's `remove(select(...))` gives, since only
  source and map rules take it
- `fill-outside-map` for a target rule giving found nodes to a child node list,
  its case beside ctt: Calls' source one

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
