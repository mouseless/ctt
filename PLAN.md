# Plan

This week's items, in order: finishing the source tree, then the target tree,
before the rest of [ROADMAP.md](ROADMAP.md); the first is in progress, the rest
planned when they start.

**Pick up here:** ctt: Calls, the `:root` task's corpus.

## ctt: Calls

Let calls hand nodes to each other, not only values, so a rule reads across the
tree: a method reads its class's ID. The target builds on this.

### Tasks

Each is its corpus, then code, each stopped for review.

- [ ] **`:root`:** the tree's root, as [selector.md](lang/selector.md) has it;
  map and target rules fill the target's root through it, as
  [target.md](lang/target.md) and [transformation.md](lang/transformation.md)
  write them, built for the source here. `select()` from `:root`: `Search`
  (`functions/search.cr`) steps from where the call stands, so a search from
  `:root` reads the whole tree for every node the rule hits; take its first step
  from `NodeIndex`'s buckets, as rules pick their candidates
  ([speed.md](docs/speed.md)), and add its shape to `change_bench.cr`, measured
  before and after. Then `fill-outside-map`'s case in
  `10-function/909-select-check-errors` takes errors.md's form, another node's
  children, `select(:root parent#other > child)`, in place of a node's own,
  `children: select(> child)`, written so while `:root` wasn't built; the user
  reviews that judgement call here.
- [ ] **`content`, `content()`, `key()` and `value()`:** give or read a place's
  own value, a hash entry's too; the target fills its values this way, so the
  source gets it first, as [declaration.md](lang/declaration.md#content) and
  [function.md](lang/function.md#content) have it:
  `class::note { content: "sold"; }`. Cases in `09-declaration` and
  `10-function`.
- [ ] **Custom properties:** pass a value down the tree, as
  [`var()`](lang/function.md#var), [config.md](lang/config.md) and
  [layer.md](lang/layer.md#phases) have it: `class { --page: attr(id); }`, read
  by its methods with `var(--page)`. Cases in `10-function`, `16-config` and
  `14-layer`, errors: a name no sheet sets, `unknown-name`; a value not suiting
  its attribute, `type-mismatch`, `@config`'s at the check, a rule's at the run;
  a node in one, `type-mismatch`. Inspect lists one set on the node, and asked
  by name `inherited from` (`inherited-from` in YAML), `@config`'s on a
  `##INIT##` line: `98-output`'s transcripts and `inspect.yml`.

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
