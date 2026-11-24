# Plan

This week's items, in order: the target tree, before the rest of
[ROADMAP.md](ROADMAP.md); the first is next, the rest planned when they start.

**Pick up here:** ctt: Target Schemas, starting with its refactors, the first
regrouping `transforming/`, the move.

## ctt: Target Schemas

The target's schema and tree, `target-id` included, as
[schema.md](lang/schema.md) and [tree.md](lang/tree.md#target-tree) have them;
no rules yet.

### Refactor

The refactors the design probe left (2026-11-24: two Fowler and Uncle Bob pairs,
a Linus pair, Coplien's review), checked against the code by a cold-start agent
the same day; before any target code, behaviour unchanged, `make test` green and
`make bench` within its spread after each,
[architecture.md](docs/architecture.md) following each. Each open choice is the
owner's, settled before its task.

- [ ] **Regroup `transforming/`: the move.** 21 files, 2,539 lines. Files move
  into place with no rewrite, a step of their own per
  [generic.md](.agents/generic.md)'s "move, then rewrite", staged before the
  rewrite. What's there:
  - kinds holding a `check` and a `run`: `Fields`, `ChildNodes`, `Refs`;
    `CustomProperties` runs, its check in `Compiler#custom_step`
    (compiler.cr:185-198); `Entries` is no kind, it's `Fields.run`'s path for
    a hash's entries (fields.cr:99)
  - `Takes` and `ValueChecker` serve both stages: `Fields.run` calls
    `ValueChecker.empty`, `.computed?`, `Takes.data` and `.data_item`,
    `Entries` calls `Takes`, `Refs.run` calls `Takes.ref`
  - the stages already depend both ways, with `functions/` too:
    `Functions::Checking` holds a `SelectorChecker`, `Context` a `NodeIndex`,
    and `append()`, `remove()`, `key()`, `value()` and `attr()` call
    `ValueChecker`
  - open: folders for checking and running, given those two-way ties, or none
- [ ] **A value type for `JSON::Any`.** 265 uses on 223 lines in 44 files,
  `domain/` holding 120 of them. Whether a value is none, a primitive, a list
  or entries is worked out again from `raw.nil?`, `as_a?` and `as_h?`
  (`Takes.data_value`, `Fields.computed`, `Entries.entry`). First step: a
  `Value` for `Functions::Result`'s value, turned back to `JSON::Any` where
  a node's JSON is written (`Fields`, `Entries`, `CustomProperties`, `Refs`,
  `Earlier`, `Context.config`); load and export stay `JSON::Any`.
  - an entry is a tuple, `Functions::Entry = {String, JSON::Any}`, and
    `Entries.entry` takes a one-pair hash for one (entries.cr:56)
  - whether a hash is entries needs the schema: a hash of child nodes is a
    list at the run (`node_type.hash?(field)`, fields.cr:177), so that shape
    stays outside `Value`; `Given` and `GivenShape` are the check's
    counterpart
  - it must never copy: `holds?` tests identity with `same?` (node.cr:219),
    `Tree#detach` uses `json.object_id` (tree.cr:168), and fields.cr:132 and
    entries.cr:70 compare with `==`; `primitive_type` is
    `Schema.primitive_type`, a whole Float an integer
  - open: struct or class; an entry a `Value` variant or still a tuple
- [ ] **Regroup `transforming/`: the rewrite**, on the value type, so `Takes`
  is rewritten once. `CustomProperties` takes its check from `Compiler`;
  `ValueChecker` splits into its syntax half (`describe`, `quoted`, `null?`,
  `auto?`, `given`, `computed?`) and its data-type half, which joins `Takes`.
  Three `takes?` stay apart, each its own rule: `Takes.takes?` (takes.cr:36)
  lets a `number` into an `integer` at the check, judged at the run;
  `Schema.takes?` (schema.cr:56) doesn't; `TreeTypeCheck`'s
  (tree_type_check.cr:72) checks a tree. The merged piece leaves room for
  ctt: Map Rules' map check.
- [ ] **Split `Domain::Node`**, last, the riskiest: `domain/node.cr`, 301
  lines, 32 methods and 17 getters and properties on the node's JSON hash, in
  seven concerns:
  - identity: `given_id`, `given_id_key`, `id`, `free_id`, `ref_id`,
    `shown_ref_id`, `shown_id`, `shown_ids`, `named?`, `give_id`, `label`,
    `node_type_id`
  - list numbering: `next_number`, `keep_numbers`, `restart_numbers`
  - refs and the parent: `references`, `referrers`, `link`, `unreference`,
    `write_referenced_ids`, `referenced`, `referring`, `crossed_from`,
    `related`, `parent?`, `Node.ref_ids`
  - children: `children`, `roots`, `root?`, `children_keyed`,
    `children_changed`, `child`, `items`, `descendants`,
    `self_and_descendants`, `each_descendant`; `Tree` changes them
    (tree.cr:49, 84, 142-143, 161-167)
  - editing: `edit_field`, `field`, `holds?`, `hash?`
  - run state: `attached?`, `built?`, `index`, `blocks`, `custom`, read and
    written by `Tree`, `NodeIndex`, `Search`, `ItemSelector`,
    `CustomProperties` and `var()`
  - first step: identity into a part each node holds, `Node` handing calls on
  - traps: `edit_field` spans refs, identity and children, and `Refs.run`
    relies on its order (refs.cr:83-84); `id` is kept in `@generated` and
    never cleared, so when it's first asked decides the siblings `free_id`
    sees; the root's `children` is `tree.roots`, which every top-level node's
    `@roots` shares (tree.cr:14, 49, 138); `Tree#detach` clears the caches
    before its `reject!` (tree.cr:162, 167); `renew` hands `drop` the
    owner's own `children` array, which `drop` copies (child_nodes.cr:118,
    217); a struct part reached through a getter changes a copy; more objects
    per node, doubled by `Tree#copy` for replays, cost in `make bench`
  - open: a part a class pointing back at its node, or not; where run state
    and `Tree`'s child changes go

### Target Schema and Tree

The process as always: spec prose, then cases, then code, each stopping for
review.

- [ ] **Spec:** read the target's parts of [schema.md](lang/schema.md),
  [tree.md](lang/tree.md#target-tree), [import.md](lang/import.md) and
  [config.md](lang/config.md) (`target-id`) against what the source built, and
  settle what differs before cases: a target node written in place or imported
  has no source, and how the two trees' names and IDs keep apart.
- [ ] **Parse:** `@target schema`, `@target tree`, `@import target` and the
  `target-id` setting, today warned `not-supported` and skipped
  (`Loading::Bundle#targets`), parsed as the source's are.
- [ ] **Load:** a target `Domain::Schema` and `Domain::Tree`, through what loads
  the source (`Loading::Sources`), keyed by tree name, not hard-wired to the
  source: the same checks (types, `duplicate-id`, file defaults,
  `generated-id`, `cttl { ... }`), `target-id` naming its ID as `source-id`
  does.
- [ ] **Project and inspect:** a project holds both trees; `cttt inspect target`
  answers on the loaded target tree, its nodes and the values it was given,
  no rules yet ([inspect.md](docs/inspect.md)).
- [ ] **Cases:** target ones in the groups the concepts give: `02-schema`,
  `01-tree`, `12-import` and `16-config`; `99-not-supported` and
  `00-sheet/001-entry-sheet` narrowed to what still waits (map rules, target
  rules, the target's export). The source's cases' target versions wait for
  ctt: Map and Target Cases.
- [ ] **Docs:** the pages' "not built yet" notes, `lang/agents/unbuilt.md` and
  `language.md`, [architecture.md](docs/architecture.md) for the second tree.

### Closing

- [ ] **Gate probes:** the iteration's gate per
  [specific.md](.agents/specific.md)'s Parking, read-only agent probes, each on
  a few groups of pages in [lang/](lang/README.md) and their cases in
  `lang/specs/`: a case contradicting the spec, a decision a case relies on
  that the spec doesn't state, and a rule of the pages that no case checks,
  with bug probes beside them; findings reported first and discussed, fixes
  after, as specs, then code.
- [ ] **Grammar probe:** a run per
  [its README](misc/evals/grammar-probe/README.md), on Opus, Sonnet and Haiku,
  its tasks first reaching the target schema and tree (B3 asking about them, C
  going further); its gaps proposed for this item, its answer key brought up to
  date.
- [ ] **Bench run:** `make bench`, every bench, its row and a note in
  [speed.md](docs/speed.md) against the last full run on its machine
  (B-2026-11-24), the refactors between them.

## ctt: Map Rules

Map rules and the depth-first target build, on ctt: Target Schemas, as
[target.md](lang/target.md#map-rules) and
[transformation.md](lang/transformation.md) have them.

- `Program` per node, part of this build, not a refactor before it, as nothing
  could test "unchanged" without a target to run: it runs one list of steps
  sorted by `{key, sequence}` (compiler.cr:121), the key
  `Layers#value(order, phase)` (layers.cr:60-69): tier, then phase (`Custom`,
  `Build`, `Configure`), then level and offset, so within a tier the tree builds
  before it configures; a global order's key is its offset alone, outside tiers
  and phases. The target builds depth-first, each node, its subtree, then
  configures it ([transformation.md](lang/transformation.md#target-tree)),
  keeping tiers and `!global max` (transformation.md:36-37, 43-44): settle first
  whether each tier is a whole depth-first pass, and where globals run. The
  source keeps its order, as [layer.md](lang/layer.md) states.
  - traps: `state.earlier`, which lets `attr()` read values as they were before
    the rule (attr.cr:108, content.cr:36), clears when the running rule and key
    change (program.cr:44-48), so going node by node would clear it at each
    node; `Hits` records each step over all its hits (program.cr:52-56);
    `trace.snapshot` fires once per rule before its first step, for replayed
    misses (trace.cr:44-49); `Trace#reach` ranks and `OrderWarnings`'
    reads-later read the flat order; `index.candidates(step.rule)` matches
    each step over the whole tree, which the next bullet's automaton replaces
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
- last, the target tree's export ([export.md](lang/export.md)),
  `@export target` written as the source's is; the UI sheet's real runs come
  later (ctt: UI Sheet Runs)

## ctt: Map and Target Cases

The corpus cases written for the source get their map and target versions, so
what's built for the source is checked on the target too:

- cases on the schema and tree that hold for any tree: a target version
- cases on what all rules share, not on the source alone: an `@map` and an
  `@target` version
- export cases and CLI specs: a target version
- the baked coverage check ([its README](misc/evals/baked-coverage/README.md)):
  every map rule, target rule and target export the sheets wait for that now
  runs goes live, hitting a member of its model; the rest keep their
  `waits for` up to date, the UI questions' counts too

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
