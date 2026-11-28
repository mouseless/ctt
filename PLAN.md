# Plan

This week's items, in order: the target tree, before the rest of
[ROADMAP.md](ROADMAP.md); the first is next, the rest planned when they start.

**Pick up here:** ctt: Map Rules, the Closing: Gate probes done, under the
user's review; Grammar probe next.

## ctt: Map Rules

Map rules and the depth-first target build, on ctt: Target Schemas, as
[target.md](lang/target.md#map-rules) and
[transformation.md](lang/transformation.md) have them.

Map rules are done with their trace, as for relations, per rule and node, and
`inspect map` reads it, headed as [inspect.md](docs/inspect.md#the-map) shows,
the source line gray and each attachment yellow, as a value, on a terminal.

### Closing

- [x] **Gate probes:** the iteration's gate per
  [specific.md](.agents/specific.md)'s Parking, read-only agent probes, each on
  a few groups of pages in [lang/](lang/README.md) and their cases in
  `lang/specs/`: a case contradicting the spec, a decision a case relies on that
  the spec doesn't state, and a rule of the pages that no case checks, with bug
  probes beside them; findings reported first and discussed, fixes after, as
  specs, then code.
  - Gaps and decisions, for the user, before the grammar probe:
    - [x] a single primitive refuses nodes (11/911); a list of primitives takes
      them: it refuses any map rule now, `value-in-map`, target.md saying why
    - [x] `auto` with a value attached to a node type builds the nodes, losing
      the value, no error: right, target.md's table says so
    - [x] a single primitive given a value by a map rule fills as if `auto` were
      implied: a map rule on one is `value-in-map` now
    - [x] a hash given values, `keyed: select(::aliases)` on a `string#`:
      each keys by itself, an entry by its key, `auto` implied (11/102)
    - [x] a map call giving values, not nodes: a map rule on a single primitive
      is a build error, `value-in-map`, whatever it gives (11/911)
    - [x] two map rules on one value list add both rules' values: right, a map
      rule writes nothing, it gives target rules what to loop over (target.md)
  - [x] Missing cases: `>` never walking the parent shadow (01/201); a
    misspelled bare name (02/915); `1e3` in a schema literal (09/905); one
    inline name in two types (02/303); no-hit and empty-block on map and target
    rules (07/921, 07/202); orders on target rules (14/001); a custom
    attribute's read (14/021) and a global order inside one (14/007); a custom
    attribute given `select()` (10/937); `content: empty` on `::x` (09/003); a
    block's left-out default (04/912); map `empty` and `none` on a single
    attribute, `auto` then `none`, a target `auto` with no attachment (11/104),
    which found a target `auto` after `empty` or `none` building on the parent's
    source
- [ ] **Grammar probe:** a run per [its
  README](misc/evals/grammar-probe/README.md), on Opus, Sonnet and Haiku, its
  tasks first reaching map rules and `inspect map`; its gaps proposed for this
  item, its answer key brought up to date.
- [ ] **Map and target benches:** the benches reach the target too, not only the
  source (`run_bench.cr` runs on `SourceOnly`, an empty target): shapes with map
  rules attaching source nodes and target rules building on them, `auto` implied
  or written, e.g. 10,000 parents attached to `outers`; Bench run then takes
  their rows.
- [ ] **Bench run:** `make bench`, every bench, its row and a note in
  [speed.md](docs/speed.md) against the last full run on its machine
  (A-2026-11-26, B-2026-11-27-2). A-2026-11-26 read Clear at 15 ms against 8 and
  Keyed at 23 to 24 against 18, steady over two runs while B didn't move: if
  they still read so, trace them and improve.

## ctt: Target Rules

Target rules, `content` and `::x` ending a selector, as
[target.md](lang/target.md#target-rules) and
[declaration.md](lang/declaration.md#content) have them, on what ctt: Calls
built for the source.

ctt: Map Rules already built the smallest target rule: `@target` read, and `x:
auto;` or a key on an attribute's attachments, written or implied. Everything
else is this item's. Its cases run to `06-collection`, as ctt: Map Rules' do,
planned the same way, with `15-transformation`'s target-rule sections, a
primitive, a required `node`, an optional `node`, a list of `node` and
`missing-node-type`, and what ctt: Map Rules' tasks hand over: every "No map
twin" case classed a target rule's, a target hash filled through `content`, in
11-target beside 102 and 103, 06/022's two `::path` entries, 01-tree/921's
declaration, and in 11-target a target rule's `fill-outside-map` through
`select()` reading the source, and its `attr()` of a source-only attribute.

### Gap Leftovers (25)

The gate probes' gaps the grammar probe doesn't wait for, settled here.

- [ ] a ref value's backticks around an ID with no `/` drop the ref;
  selectors take them; a backtick inside backticks is doubled now, in a sheet
  and a ref alike (00/402, 05/003)
- [ ] `->` after a child node or a primitive, or straight from a compound
  (`parent#a -> parent`), never matches, misses saying "expected ... to
  point at it"; an error, or allowed?
- [ ] a re-imported export drops a ref to a generated-ID node after a list
  removal, the ID regenerated by place
- [ ] `@config`'s custom attributes take hash entries (16/002); config.md
  and the grammar don't
- [ ] an out-of-range JSON number is `syntax-error` (01/905), not
  `invalid-json`
- [ ] a target selector's `.x` and `[x]` on a value only warn though typed
  (01/201, 08/003)
- [ ] `source-id` takes the JSON key form too, and an unknown or empty name
  silently
- [ ] `""` as an ID: generated in a list, yet a `duplicate-id`; a hash's
  `""` key generated too
- [ ] a built key equal to a tree node's generated ID rehashes the tree's
- [ ] a block adding to a file's inline type by its full name,
  `data-table--column` (02/302)
- [ ] two JSON keys kebab-casing to one name, `apiUrl` and `apiURL`, mix
  silently
- [ ] schema file shapes with no type, e.g. `"type": "strng"`, a missing
  `$ref`, an array with no `items`, load untyped
- [ ] `"a"*`, `3#`, `true*`: a list typed by a literal is taken, the literal
  dropped
- [ ] wrong-kind matchers, `[rank="3"]` on a number, miss silently; `.rank`
  fails at check
- [ ] a list no map rule fills is left out, not `[]` (15/201, 15/301)
- [ ] map `auto` on an optional list gives `[]` and asks nothing (11/104)
- [ ] "missing a value at 'sizes' 1" counts from 1; a list numbers from 0
- [ ] a target rule's no-hit has no hint, `inspect target` unbuilt
- [ ] an unexpected character ends its sheet, as an unclosed string does,
  though errors.md says so of strings and comments only (09/905)
- [ ] `first(auto)`, `attr(x, empty)`: the grammar takes `auto`, `none` and
  `empty` as a call's `<value>`, the tool says "'auto' stands alone, not in
  a list" and takes `none`; what each means there, or a syntax error
- [ ] `mark(json)` says `not-supported`, as if it would come; a mark takes
  a primitive or a literal, and `json` is one unbuilt
- [ ] `@config` custom attributes take `foo`, `none`, `select()`, `attr()`
  silently, `foo` and `auto` as text; config.md allows literals, `empty`
  and JSON: what each other fails with
- [ ] a comment parted from its rule by a blank line is still its reason,
  block or line; sheet.md says "right before a rule"
- [ ] a global offset inward, `!global min+20000`, is never range-checked;
  no page says how wide the global range is
- [ ] `parent:root` names two types; the tool checks its declarations
  against `cttl`, then it hits nothing: an error, or which wins

### To Plan (9)

- [ ] in the cases below, a target rule finds a built node by the source its
  case's map rules attached (ctt: Map Rules); a loaded one keeps no source, and
  only its node type selects it
- [ ] their trace, and `inspect target` reading it, as `inspect map` does
  - 00-sheet/001-entry-sheet: inspect.yml asks about the target's `Unchanged`
    node too, beside the source's
  - 00-sheet/101-require: `inspect target` showing its target rule's file,
    `base.ctts`
  - 00-sheet/102-later-sheet-wins: a target rule in each sheet, on the same
    node, `inspect target` showing the later sheet's winning
  - 00-sheet/301-line-comment: its source rules' comments on target rules,
    `inspect target` showing each reason
  - 00-sheet/402-backtick-names: its backticked selectors on target rules,
    `inspect target` showing each as written
  - 01-tree's ID cases (101-id, 102-ref-id, 103-generated-id, 105-id-prefix,
    106-shadow-id, 107-nested-generated-id, 108-shared-id-prefix): their ID
    selectors on target rules, on the target trees ctt: Target Schemas set up,
    `inspect target` answering where the case asks, and for the nodes
    104-missing-id, 109-generated-id-clash and 401-merging ask about
  - 01-tree/201-parent and 202-inline-parent: their parent selectors on target
    rules
  - 02-schema/301-node-types: `inspect target` showing a node's type, as the
    source's answer does
  - 98-output's other cases roll onto `inspect target` where a target rule gives
    what they show, and each target-only behaviour gets its transcript, as
    014-custom-attribute's inherited custom attribute, passed down the target
    tree
  - 98-output: a layout case for `inspect target`'s answer, as
    [inspect.md](docs/inspect.md#the-target) shows it, text, styled and every
    field
  - 98-output/901-error-hint: the target's `required-missing` gains its hint,
    `cttt inspect target ...`
- [ ] with `inspect target`, so it adds no fourth copy of the search and doesn't
  build on `Output::Question` sitting in `run/`: an inspection class taking a
  `Result` (the question's selector parsed, ref IDs, hints, the explainer),
  `Result` keeping tree, history, replay and checks; the question as plain data
  in `diagnostics/`, errors carrying the tree name; `History`'s miss snapshots
  and rank tables extracted for the replay only; and one `Search` in
  `selectors/` that `Program`, `Ending` and `Result#nodes` share
- [ ] only if this item's new step kinds turn out awkward to add, each behaviour
  unchanged:
  - `Step`, the run state a step needs and `Action` in `declarations/`; the run
    state as methods (report an error, request an attribute, record a change,
    build or drop a node, a function context), its fields private; the history's
    "start, compare, edit, record" written once in `AttributeStep`; an order
    object (sort key, name, tier, phase) for the 12-field constructor, `name`
    and `name_id` derived, `function` pushed down to `ValueStep`
  - one object per attribute type (Abstract Factory) giving the checker, the
    step and the phase, chosen once per declaration, the ref checker picked
    there, not inside `ValueChecker`, one abstract `check`; a compile context
    (schema, custom attributes, warnings) built whole, replacing
    `SelectorChecker` as the carrier and its `custom_attributes` setter,
    `Functions::Checking` on it; the kind answering the
    `ref?`/`node_type?`/`mark?` tests elsewhere, and
    `Attribute#child_type(schema)` for the child lookup copied in `TreeExport`,
    `TreeInputs` and `TreeTypeCheck`
  - `Selector`, `Compound` and the combinators in `selectors/`, `syntax/`
    keeping records; the combinators carrying their own `miss`, `unmatched`,
    `reached`, `owner?`, the simple selectors their schema check and reads, no
    `is_a?` switches in `SelectorChecker`, `OrderWarnings`, `NodeIndex`;
    `places`/`placed_owner` with the content rewrite in its own class out of
    `Compiler`
- [ ] `auto` with and without attachments: on attachments it builds from each
  one's source ([target.md](lang/target.md#auto)); on an attribute with none, it
  works as on the source, a child node built with its defaults, a value given
  its default
- [ ] settle then: the error a target rule's `remove(select(...))` gives, since
  only source and map rules take it
- [ ] `fill-outside-map` for a target rule giving found nodes to a child node
  list, its case beside ctt: Calls' source one
- [ ] last, the target tree's export ([export.md](lang/export.md)), `@export
  target` written as the source's is; the UI sheet's real runs come later (ctt:
  UI Sheet Runs)
  - 00-sheet/001-entry-sheet: base.ctts's commented `@export target tree` comes
    back, beside the source's
  - two exports naming one file, a source and a target one: the one read last
    wins ([export.md](lang/export.md)), checked in
    `tool/cli/spec/cli/run_spec.cr` as only the CLI sees written files
  - 00-sheet/001-entry-sheet: `@export target {}` read, its warning gone
- [ ] the existing cases, target rules melted into them:
  - 00-sheet/001-entry-sheet: `@target {}` read, its warning gone
  - 00-sheet/103-folder-glob: a target rule in each sheet, tree.yml showing the
    folder's two ran in path order and the nested one didn't
  - 00-sheet/104-nested-glob: a target rule in each sheet, tree.yml showing the
    subfolder's ran before `z-last.ctts`'s, paths sorted as text
  - 00-sheet/105-required-once: a target rule in `base.ctts` and in
    `cleanup.ctts`, tree.yml showing base's ran once
  - 00-sheet/106-nested-require: a target rule in `common.ctts` and in
    `base.ctts`, tree.yml showing common's ran before base's
  - 00-sheet/107-require-in-place: a target rule before the require, one in
    `later.ctts` and one after it, tree.yml showing the sheet applied where its
    require stands
  - 00-sheet/401-names: its names on target rules, digits, `any` and escapes,
    tree.yml showing each hit
  - 00-sheet/901-sheet-errors: another of its three rule syntax errors moved
    into an `@target` block, so the three sit in `@source`, `@map` and
    `@target`, one each
  - 00-sheet/931-unclosed-comment: its unclosed rule block an `@target` one,
    so 902, 903 and 931 roll across `@map`, `@target schema` and `@target`
  - 00-sheet/941-invalid-names: some of `attribute-dashes.ctts`'s `--` rule
    lines moved into an `@target` block, so its rule lines roll across
    `@source`, `@map` and `@target`
  - 01-tree/911-id-edited: a target rule giving a node its ID, `id-edited`
  - 01-tree/921-parent-only: its lines in an `@target` block, the same
    `unknown-attribute`s
  - 01-tree's `3xx`, the Target tree section's target cases: selectors and
    `attr()` reading a node's source, and a node written in place, with no
    source, never matched by a selector testing one
  - 02-schema's cases 001 to 004, 101, 102 and 301 to 303: their rules as target
    rules on the target twins, giving what the target schema declares
  - 02-schema's unknown node types (911, 912, 913, 931-own-defs,
    934-inline-short-name): a rule naming one in an `@target` block, the message
    listing the target schema's node types, not the source's
  - 99-not-supported/110-target-read goes, its `@export target` built now
  - 16-config/904-source-id-edited: a target rule giving the attribute
    `target-id` names, `id-edited`

## ctt: Map and Target Cases

The corpus groups ctt: Target Schemas left out, `07-rule` to `10-function`,
`13-export`, `14-layer` and `16-config`, get their target, map and target-rule
versions, melted into their cases as `00-sheet`'s to `02-schema`'s were;
`03-attribute` to `06-collection` have no target twin yet but 05/907, each
gaining its own with its ctt: Map Rules task, their rule versions held by ctt:
Map Rules and ctt: Target Rules:

- cases on a schema or a tree: a target twin
- a case with an `inspect source` entry: an `inspect map` and an `inspect
  target` one beside it
- cases on what all rules share, not on the source alone: an `@map` and an
  `@target` version
- a syntax-only error: no version per rule kind, it rolls across `@source`,
  `@map` and `@target`, while one parser reads it for all
- cases on what the source alone holds, marks, refs and relations: no
  counterpart, but for what a map or target rule reads of them
- export cases and CLI specs: a target version
- `07-rule`: nesting, selector lists and written order roll, the parser
  resolving them for every rule kind; `!optional`, `no-hit`, an empty block and
  a rule not seeing its own writes are twinned, as the target's run goes node by
  node
- `08-selector`: its syntax errors roll; matching is twinned thinly, one twin
  per kind of selector (`#x`, `.x`, `[x]`, a combinator), as only the node a
  selector reads differs on the target; the matcher details (`^=`, `$=`, `~=`)
  run the same code on either node, so they get no twin, said in a NOTE line;
  its On a target section, `:source-type()`, `:target-is()` and positions, waits
  for ctt: Selectors in [ROADMAP.md](ROADMAP.md), mostly unbuilt on the source
  too
- `09-declaration`: its syntax errors roll; `auto`, `none`, `empty`, phases and
  building child nodes are twinned on `@target`, where the build order differs,
  `content` above all; map rules have almost nothing there, taking only what
  `select()` gives
- `10-function`: its syntax errors and `902-argument-counts` roll, the registry
  checking counts for every rule kind; functions that only compute from values,
  `first()`, `keys()`, the text and list functions, run the same code whoever
  calls them, so no twin, said in a NOTE line; the ones reading the tree are
  twinned, as they read something else on the target: `attr()` the node's
  source, `select()` starting from it, `content()`, `key()` and `value()` the
  attachment's source, `var()` walking the target node's own ancestors; the list
  writers, `remove(select(...))` and `move()`, are twinned on `@map`, where the
  list holds source nodes, a target rule taking neither (ctt: Target Rules
  settles its error), 98-output/006-multiple holding the map removal's layout
  already; `make run`'s node show rolls onto it
- `13-export`: the target's export cases; `14-layer`: orders on map and target
  rules; `16-config`: custom attributes set and read in map and target rules,
  `target-id` done with ctt: Target Schemas; `12-import` has nothing left, no
  rules and its target twins done
- these groups are mainly coverage: the `00-sheet` to `06-collection` cases
  already force what a map rule can't run without, selecting by the source's ID,
  `!optional`, `select()` from a node's source, `first()`, `key(content())`
- the baked coverage check ([its README](misc/evals/baked-coverage/README.md)):
  whatever map rules, target rules and the target export left waiting, as each
  of those items makes its part live when it lands

## ctt: Roadmap Check

The pages in [lang/](lang/README.md) and the docs, read against
[ROADMAP.md](ROADMAP.md), the milestone's last step: everything they describe
that isn't built has an item there, and a missing one is proposed. The check was
made before, and details slipped past it since, e.g. a target heading's path
past 80 columns in [inspect.md](docs/inspect.md#the-map), which no item held.

- each page's "Not built yet" warning, [unbuilt.md](lang/agents/unbuilt.md) and
  `99-not-supported`: every part named there is in an item
- past the warnings, page by page, section by section: a rule or a sample no
  case checks and no item names, the docs in `docs/` included
- what this milestone's items settled or left as "to settle": nothing still open
  in [PLAN.md](PLAN.md) leaves with its item
- findings are proposed first, one by one, then written as items or as lines in
  the item they belong to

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
- `!default` on a custom attribute waits for custom attributes, from ctt: Calls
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
