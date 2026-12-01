# Plan

This week's items, in order: the target tree, before the rest of
[ROADMAP.md](ROADMAP.md); the first is next, the rest planned when they start.

**Pick up here:** ctt: Map and Target Cases: `09-declaration`'s roll tasks next.
No grammar probe at this parking, though behaviour a task reaches changed
(`circular-rules`, `max-depth-reached`, `nothing-built`, `->` refused in map and
target selectors, a target `attr(cttl)`, a relative `select()` crossing a ref):
a probe runs agents, which wait for the user's go; it's due at the next parking
or the Closing task.

## ctt: Map and Target Cases

Every corpus case that checks something a map or a target rule does too gets its
version, in [lang/README.md](lang/README.md)'s order, a section per corpus group
that still lacks something, so the corpus holds the target tree as it holds the
source. `01-tree`, `02-schema` and `11-target` lack nothing found.

The tasks are written for the model that builds them, which starts cold. A task
names its cases, what to add to each, and what the run must then show. Before
writing a case, read the page it names in [lang/](lang/README.md), and the case
as it stands.

Work one section at a time, in five steps, each stopped for the user's review:
its roll tasks; its twin tasks, NOTEs and target lines; then the rest's pages in
[lang/](lang/README.md), each edit asked of the user; their cases, each one that
fails put in `IGNORED_FIXTURES` (`tool/write/spec/fixtures_spec.cr`) so the
suite stays green; and the code, case by case, each taken off the list as it
goes green, with a refactor after each and no stop until all are green. Where a
case and a page disagree, or a page leaves a case undecided, stop and ask the
user, in one sentence.

Most cases here should pass as written, as the earlier items built what they
need. A case that fails shows a bug or a gap: say which before fixing it.

What the tasks' words mean:

- **A twin** is a case's source rules written again for the target, inside the
  same case, as [specific.md](.agents/specific.md)'s corpus notes have it. The
  case's schema is written again as `@target schema` where it has none, its node
  types named the target's way (`outer` for `parent`, `inner` for `child`,
  `core` for `grandchild`). A first map rule builds the target's nodes into a
  root list of their own, `:root { built: select(parent); }` with
  `built: outer*;`, so each outer stands on a parent and `auto` is implied; a
  child type takes a second, `outer { inners: select(> child); }`. tree.yml
  gains what the target then holds.
- **A map twin** is the source rule's selector on the target type, filling a
  list named after the source rule's attribute,
  `outer.marked { marked-by: select(:root > parent); }` with `marked-by: hit*;`
  and `hit;`, so tree.yml shows which outers it hit.
- **A target twin** is the source rule's declarations in `@target`, on the
  target type, its selector reading the source: `parent#x { flag: true; }`
  becomes `outer#x { flag: true; }`. A twin mirrors every source rule of its
  case unless its task says which lines.
- **A target line**, or a thin twin, is one rule per thing checked, where a full
  twin would only repeat code another case already runs.
- **A roll** gives no version per rule kind, as one code serves every kind
  there: a parser, a checker, a function, the export. A case rolled whole moves
  under the at-rule its task names, its schema, its tree, tree.yml and its
  inspect entries following (`inspect source` becomes `inspect map` or
  `inspect target`). A case rolled by lines keeps its first line in `@source`,
  puts its second in `@map` and its third in `@target`, and so on in turn,
  skipping a kind a line can't be written in: a map rule takes only `select()`,
  `remove(select())`, `auto`, `empty` and `none`, and has no block. Each error
  keeps its code and its message, the node type's name aside.
- **A NOTE** is the line a case left without a twin on purpose carries below its
  CASE line, a blank line between, saying why, written `/* NOTE: ... */`. The
  syntax NOTE reads "no twin on purpose; one parser reads this syntax for every
  tree and kind." A task gives a NOTE's words where they differ.
- An inspect entry beside a source one asks the same question of the map or the
  target: `cttt inspect source 'parent#x::flag' --misses` gains
  `cttt inspect target 'outer#x::flag' --misses`, in the case's `inspect.yml`,
  with the fields [specific.md](.agents/specific.md) says a case keeps.

A task also carries what it changes elsewhere, with no task of its own: a page's
"Not built yet" warning and `99-not-supported` lose what it built, and
`lang/examples/` comments back in what now runs.

### 09-declaration Tasks

`auto`, `none`, `empty`, the phases and building child nodes have their cases in
`03-attribute` and `04-extension`, twinned by ctt: Target Rules,
03-attribute/007-auto above; `content` on attachments is 11-target's. The page
is [declaration.md](lang/declaration.md).

- [ ] **Empty declaration and `error`, rolled:**
  09-declaration/001-empty-declaration moves whole to `@target`, a block and a
  `;;` on a built outer; 002-error-attribute moves whole to `@map`,
  `page { error: select(:root > class); }` filling a list named `error`. Each
  gets the syntax NOTE.
- [ ] **Content on a target:** 09-declaration/003-content gets a target twin.
  Its place lines go on attributes no map rule attached anything to, where
  `::x { content: ...; }` is `x: ...;` as on the source: `outer::note`, a keyed
  node in `outer::tags`, a single node in `outer::single`, the two-place list
  `outer::left, outer::right`, and `empty` on `outer::cleared, outer::aliases`.
  Its entry lines go on a hash whose entries a map rule attached, each found by
  its attachment's source, `outer::texts > #k { content: "k" "z"; }`, one per
  form the source has: a value given, a key replaced, a key moved onto
  another's, no value dropping the entry, `none`, `empty`, `auto`, an entry
  reached from its node, `outer > #e`, and a custom attribute's entry,
  `var(--entry)`. 11-target/103-hashes runs only the rekey.
- [ ] **Node content:** 09-declaration/004-node-content gets a target twin:
  `outer::box > * { content: "inside"; }` giving the box its own `content`
  attribute, `outer > #c` finding an inner by its source's ID, and the list of a
  place and a node.
- [ ] **Value syntax errors, rolled:** 901-bare-value moves whole to `@target`,
  902-unquoted-text whole to `@map`, its unquoted text in a map rule's selector,
  903-bracket-list whole to `@target`; 905-joined-values, 906-standalone-values
  and 907-declaration-outside-rule roll by lines. Each gets the syntax NOTE.
- [ ] **Misplaced declarations, rolled:**
  09-declaration/904-misplaced-declarations rolls by lines between `@source` and
  `@target`, its two entry lines staying the source's.
- [ ] **Entry errors:** the two entry error cases get their lines again in
  `@target`, on a hash whose entries a map rule attached.
  09-declaration/908-missing-entry: a misspelled key, `outer::texts > #greting`,
  failing `no-hit`, and its two lone values where an entry goes,
  `type-mismatch`. 09-declaration/909-entry-value-types: an entry reached from
  its node, `outer > #n`, given a string where its hash takes a number,
  `type-mismatch`, beside one that fits.

### 10-function Tasks (8)

The reading functions, `attr()`, `content()`, `key()`, `value()` and `select()`,
read differently on a target, so their cases gain lines for what 11-target
lacks: it holds most of a target rule's reads, in 201-source-reads (`attr()`,
its fallback and `of`, `select()` from the source and from `:root`), 102-values
and 103-hashes (`content()`, `key()`, `value()` on attachments), 921 and 922
(their errors). Every other function runs the same code whoever calls it, so its
cases roll between `@source` and `@target`; a map rule only maps, and takes none
of them. A target rule's `remove(select(...))` is `fill-outside-map`, held in
11-target too, and `move()` isn't built. The page is
[function.md](lang/function.md).

- [ ] **`attr()`:** 10-function/110-attr gains target lines for what the target
  changes: a target rule giving `name` and a later one reading it,
  `outer { name: "target"; }` then `outer !+10 { copy: attr(name); }`, which
  reads the source's `name`, never the target's; a hash's values where a list
  goes; and an entry's key and value from a call. 111-attr-of gains
  `attr(id of attr(pointed), "none")` through the source's ref, one through its
  child node, and the long form `attr(id of content())`.
- [ ] **`key()`, `content()`, `value()`:** 10-function/140-key gains
  `outer { id-copy: key(content()); }`, the source node's ID. 120-content and
  180-value get the NOTE "no twin on purpose; on a target, content() and value()
  read an attachment's source, in 11-target's 102 and 103."
- [ ] **`select()`:** 10-function/170-select gains target lines for where a
  search starts: `&` in a nested target rule starting from the node's source,
  `inner#a { peer: attr(id of first(select(:root child#b))); }` from the
  source's root, and one testing the root, `:root[ready]`. 171-select-values
  gains one line, a target rule giving found values to a list no map rule
  attached, `outer { codes: select(> child::code); }`; its other lines are
  11-target/102's and 103's, said in a NOTE.
- [ ] **Removal on the map:** 10-function/164-remove-nodes gets its map twin,
  where a list holds source nodes:
  `outer { inners: remove(select(> child#b)); }` taking an attachment out, one
  on an outer lacking the list, `remove(select(> *))` taking out only the list's
  own, and one on a root list; `inspect map 'outer#order::inners'` beside its
  source entry. `make run`'s map show gains a removal, as 98-output/006-multiple
  shows one. 165-list-numbers gets the NOTE "no twin on purpose; a target list's
  items come from map rules, so no target rule frees a number or takes one."
- [ ] **Compute and list functions, rolled:** a function that only computes from
  its values, or edits a list of values, has its cases dealt between `@source`
  and `@target`, each moving whole or staying, with the NOTE "no twin on
  purpose; this function runs the same code in a source rule and a target rule."
  A text or list function built later is dealt the same way.
  - to `@target`, on outers a map rule builds, reading the source's lists and
    hashes through them: 320-first, every form of `first()`, its `none` default
    dropping a value an earlier target rule gave; 350-keys,
    `outer { names: keys(attr(texts)); }`; 162-remove-values, on a list an
    earlier target rule filled, `remove("a", "b")` and an entry's value from
    `select(::texts > *)`; 161-remove-in-block, `append()`, `remove()` and
    `empty` in a block a target rule builds
  - staying in `@source`: 100-append and 160-remove, whose first rule reads the
    list in a selector after the write, which a target selector can't; 360-last,
    giving a node to a ref, which a target can't hold; 163-unchanged-removals,
    two of whose seven removals are a mark's and a ref's, which a target lacks
- [ ] **No custom attribute in a map rule:** a map rule only maps: it neither
  sets a custom attribute nor reads one. The tool takes
  `@map { outer { --from-map: "M"; } }` today, a target rule under it reading
  the value; a map rule's `var()` fails already, as
  [`value-in-map`](lang/errors.md#value-in-map). The pages come first, each edit
  asked of the user: [function.md](lang/function.md#var) has a custom attribute
  pass values down "to map and target rules alike", which becomes target rules
  alone, and the error's section gains the line. Then
  11-target/911-map-check-errors gains it, a map rule setting a custom
  attribute, failing as `value-in-map`, as a map rule giving a literal does,
  with no code of its own, and the code follows. 10-function/190-var holds its
  target twin and gains nothing.
- [ ] **Function errors, rolled:** what the registry or one checker finds for
  every rule kind:
  - by lines among the at-rules: 900-unknown-function, 902-argument-counts,
    903-call-spacing
  - by lines between `@source` and `@target`: 922-key-errors, 928-remove-errors,
    929-remove-alone, 934-value-errors, 938-var-run-errors
  - whole to `@target`: 901-entry-keys and 923-key-run-errors, each reading the
    source through its target node
  - 937-var-errors gains one target line, `inner { label: var(--nothing); }`
- [ ] **Read errors' NOTE lines:** 913-attr-errors, 914-attr-of-run-errors,
  916-content-errors, 931-select-check-errors and 932-select-run-errors: "no
  twin on purpose; a target rule's reads fail in 11-target's 921 and 922, a map
  rule's in 911 and 912." 935-value-run-errors takes it too.

### 12-import Tasks

- [ ] **Generated ID refs' NOTE:** 12-import/006-generated-id-refs gets the NOTE
  "no twin on purpose; a target holds no ref." Every other case of the group
  holds its target part or its NOTE.

### 13-export Tasks

- [ ] **Export tree:** 13-export/001-export-tree gains the target's:
  `sheets/exports.ctts` adds `@export target tree "target.json";`, and the case
  a target schema, a map rule and a target rule, so tree.yml shows the target as
  its rules left it. The CASE line widens to both trees. The page is
  [export.md](lang/export.md#tree).
- [ ] **Generated IDs' NOTE:** 13-export/003-generated-id-refs gets the NOTE "no
  twin on purpose; one export writes both trees, and a target holds no ref."
- [ ] **Command line, rolled:** the command line reads the three rule kinds and
  writes both trees with one code, so its specs roll, none gaining a version. In
  `tool/cli/spec/cli/run_spec.cr`, the export specs divide in turn between a
  source export and a target one: its path in `out-dir`, the `out-dir` `@config`
  sets, `--dry`, a file the group can write, one it can't write, and an export
  from a required sheet. In `inspect_spec.cr`, the specs that aren't about a
  rule kind, `--misses`, `--limit`, `--id`'s hint and the JSON document, divide
  in turn among `source`, `map` and `target`.

13-export/002-export-block and 902-invalid-export-path hold their target lines;
901 is syntax, rolled as it stands.

### 14-layer Tasks (8)

14-layer/001-later-tier-wins and 021-custom-attribute-time hold their versions.
The shared layers are `lang/specs/layers.ctts`: the tier `derived` after `main`,
the levels `infra` first and `override` last. The pages are
[layer.md](lang/layer.md) and
[transformation.md](lang/transformation.md#target-tree), which says orders work
on the target as on the source, each tier building, then configuring, and
`!global max` running after everything.

- [ ] **Orders, rolled:** one compiler sorts every rule kind's orders, so these
  move whole, each with the NOTE "no twin on purpose; one compiler sorts every
  rule kind's orders."
  - 002-override-level moves to `@map`: on a single attribute,
    `outer#overridden !override { held: first(select(> child#a)); }` written
    before `outer { held: first(select(> child#b)); }` still gives the last
    attachment; `inspect map 'outer#overridden::held'`
  - 003-offsets moves to `@target`, its four rules on built outers;
    `inspect target 'outer'`
  - 004-inherited-order moves to `@map`, `@map !derived { ... }` giving its
    rules the tier; `inspect map`
- [ ] **Global on the target:** 14-layer/007-global gets its target twin: its
  twelve steps again as target rules on a built outer, each giving `step`, and
  the global order inside a global one; `inspect target 'outer'` shows them in
  run order, as its source entry does.
- [ ] **Nested orders:** 14-layer/013-nested-orders gets its target twin, as a
  block's order is the child's own rule on the target
  ([transformation.md](lang/transformation.md#target-tree)): each of its six
  forms on a built outer, with its two inspect entries asked of the target.
- [ ] **Phases on the target:** 14-layer/017-phase-before-level gets a target
  twin of what a target shows of it:
  `outer > panel !infra min { note: "seen"; }`, a configure, placed before
  `outer !override max { panel: {}; }`, a build, and the panel still holding its
  note, as a tier's builds run before its configures at any level.
- [ ] **Reads later:** a target rule's custom attribute reading one that a later
  rule at the same order sets warns `reads-later`, as on the source. The tool
  stays silent on a target today, the read giving nothing.
  14-layer/015-reads-later-attr gains the target lines its source has for
  `var()`: `outer { --copy: var(--name); }` before `outer { --name: "given"; }`,
  and an inner reading its outer's the same way. An attribute reading one,
  `copy: var(--name);`, warns on neither tree, a custom attribute being set
  before its tier's builds, which 021-custom-attribute-time holds. The case's
  `attr()` lines get no target line: on a target, `attr()` reads the source,
  which no later rule writes.
- [ ] **Order errors, rolled:** 901-order-out-of-bounds, 902-unknown-layer and
  906-order-syntax-errors roll by lines among the at-rules, an at-rule's own
  order among them, `@map !default { ... }`. 906 gets the syntax NOTE.
- [ ] **Layer NOTE lines:** 005-define-layer, 006-place-built-in and
  008-missing-index-entry: "no twin on purpose; the layers are one matrix for
  every rule kind."
- [ ] **Read NOTE lines:** 009-reads-later-mark, 010-reads-later-child-node,
  011-reads-later-in-configure, 012-why-not-at-its-time, 014-ordered-reads and
  018-reads-later-other-type: "no twin on purpose; a map or target rule reads
  the source once every source rule has run, so no later write reaches it."
  019-required-sheet-order: "no twin on purpose; a required sheet's map and
  target rules are 00-sheet/107's." 020-renew-across-tiers: "no twin on purpose;
  a later tier's block renewing a target node is 11-target/203's."

14-layer's 903, 904, 905 and 907 hold `@layer` alone, with no rule, and 908 a
warning before an error: nothing to add.

### 15-transformation Tasks

15-transformation's 301, 401 and 402 hold map rules alone. The page is
[transformation.md](lang/transformation.md), its Child nodes and In-place and
imported nodes sections.

- [ ] **Required node:** 15-transformation/301-required-node gains target rules
  on its `section`s: one reading each section's source,
  `section { text: attr(id, "none"); }`, giving the page's class's ID on the one
  built by itself, the mapped class's on the mapped one, and the fallback on the
  one whose map rule found nothing; then a later tier's rule and a `!global max`
  one on the same attribute, the last to run winning.
- [ ] **Loaded node:** 15-transformation/401-loaded-node gains target rules: one
  naming the type alone, hitting the loaded outer and the built ones;
  `outer#loaded !optional`, never matching, as `#x` reads a source the loaded
  one lacks; an `attr()` with a fallback, which the loaded one takes; and a
  later tier's rule and a `!global max` one on the loaded outer, by its type.
  Its `inspect map 'outer' --misses` gains its target entry.
- [ ] **Keyed renewal:** 15-transformation/402-keyed-renewal gains a target line
  reading the renewed row's entry, `row { text: content(); }`, on the row a key
  renewed and on the one built beside it.

15-transformation/201-depth-first holds its target rule.

### 16-config Tasks

10-function/190-var holds a rule's custom attributes on the target; these are
`@config`'s.

- [ ] **Target ID:** 16-config/003-target-id gains rules: a map rule building
  outers and a target rule building one with a key,
  `:root { outers: "built" { name: "Built"; } }`, the key landing in
  `routeCode`, the attribute `target-id` names; tree.yml shows it. The page is
  [tree.md](lang/tree.md#id).
- [ ] **Custom attributes:** 16-config/002-custom-attribute gains target lines
  reading each of `@config`'s forms through `var()` on a built outer: the value,
  the empty list, the hash, its values where a list goes, the copy and the
  cleared one.
- [ ] **Custom attribute errors, rolled:** 16-config/906-custom-attribute-errors
  moves its rule line to `@target`, `outer { label: var(--sizes); }`, the same
  `type-mismatch` as the rules compile.
- [ ] **Source ID and mixed errors, rolled:** two cases whose rule lines run the
  same code on either tree roll by lines. 16-config/001-source-id: its `#` rule
  and its `key()` rule move to `@target`, `outer#named { flag: true; }` and
  `outer { key: key(content()); }`, on outers a map rule builds, each reading
  the source's ID by the attribute `source-id` names; its two rules on `id` as a
  plain attribute stay the source's. Its NOTE: "no twin on purpose; one code
  reads a source node's ID for a source rule and a target rule."
  16-config/902-errors-across-blocks: its one rule line moves to `@target`,
  `outer { flg: true; }`, its `unknown-attribute` still reported beside the
  unknown setting. Its NOTE: "no twin on purpose; one run reports a setting's
  error beside any rule kind's."

16-config's 004, 904 and 907 hold what they need, and 905 and 908 their NOTE.

### 98-output Tasks

[specific.md](.agents/specific.md) has a check on map or target answers roll
into the case whose element it shows, a transcript beside the source's, in
`inspect.txt`, its `.styled.txt` twin and `inspect.yml`.

- [ ] **Target answers:** a target transcript beside the source's, where the
  element shows on a target answer too:
  - 005-child-node-notes: a child node a target rule built, under its own
    heading
  - 010-untried-node: a target node no target rule tried, and one left out of
    `--misses`
  - 011-unchanged-removal: a target rule's `none` that hit and changed nothing
  - 012-attribute-elsewhere: a miss naming the source node types that declare
    the attribute a target selector read
  - 013-root: `inspect target ':root'`, headed `cttl`, beside its source and map
    ones

98-output's 004-mark-notes, 008-warnings and 009-id-hint get nothing.

### Closing

- [ ] **Baked coverage:** the coverage sheets' map and target lines go live
  where they now run, each `// waits for:` line narrowed to what still waits.
- [ ] **Agent docs gap:** what this item's cases make live on map and target
  rules in the agents' pages (`cttt help language`, `target`), and `unbuilt`
  narrowed, as the last two items did.
- [ ] **Gate probes:** the iteration's gate per
  [specific.md](.agents/specific.md)'s Parking, read-only agent probes, each on
  a few groups of pages in [lang/](lang/README.md) and their cases in
  `lang/specs/`, with bug probes beside them; findings checked first, fixes
  after, as specs, then code.
- [ ] **Grammar probe:** a run per [its
  README](misc/evals/grammar-probe/README.md), on Opus, Sonnet and Haiku; its
  gaps proposed for this item, its answer key brought up to date.
- [ ] **Profiling:** where each slowdown against A-2026-11-28 on A went, as
  the target build's was found (A-2026-11-30-2 in
  [speed.md](docs/speed.md#notes)). `perf` can't record in the sandbox, so:
  first build the bench at the commits between the two runs and find the one
  that slowed it, each extracted into the scratch folder with `git archive
  <commit> tool`, its `tool/*/lib/ctt_*` links pointed at the copy; then, in
  that copy, wrap the steps in timers by `previous_def`, naming every argument,
  as a bare `previous_def` passes a named one by position; then switch a
  suspect off and time again. A run swings by a third, so read the best of 15:
  - compile: `change_bench.cr`'s prepare of 10,000 rules, 173 to 176 ms on
    A-2026-11-30-2 against 153 to 156
  - keyed: the keyed child built on 20,000 items, 30 to 31 ms against 17 to 28
  - load: loading the list of 20,000 items, 26 to 63 ms against 7 to 25
  - target rules: the target's shapes with target rules, nodes built on every
    action the worst, 229 to 276 ms on 10,000 types against 193 for values
    given; `build_on_attachments` unprofiled
- [ ] **Bench run:** `make bench`, every bench, its row and a note in
  [speed.md](docs/speed.md) against A-2026-11-30-2.
- [ ] **Roadmap check:** the pages in [lang/](lang/README.md) and the docs, read
  against [ROADMAP.md](ROADMAP.md), the milestone's last step: everything they
  describe that isn't built has an item there, and a missing one is proposed.
  The check was made before, and details slipped past it since, e.g. a target
  heading's path past 80 columns in [inspect.md](docs/inspect.md#the-map), which
  no item held.
  - each page's "Not built yet" warning, [unbuilt.md](lang/agents/unbuilt.md)
    and `99-not-supported`: every part named there is in an item
  - past the warnings, page by page, section by section: a rule or a sample no
    case checks and no item names, the docs in `docs/` included
  - what this milestone's items settled or left as "to settle": nothing still
    open in [PLAN.md](PLAN.md) leaves with its item
  - findings are proposed first, one by one, then written as items or as lines
    in the item they belong to

---

milestone: target tree

---
