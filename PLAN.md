# Plan

This week's items, in order: the target tree, before the rest of
[ROADMAP.md](ROADMAP.md); the first is next, the rest planned when they start.

**Pick up here:** ctt: Map and Target Cases, planned, its judgement calls
settled with the user: `00-sheet`'s task next, its case first. No grammar probe
at this parking: since 2026-11-30's fourth run only a line of the agents'
`language` page and two speed fixes changed, no behaviour a task reaches.

## ctt: Map and Target Cases

Every corpus case that checks something a map or a target rule does too gets its
version, in [lang/README.md](lang/README.md)'s order, a section per corpus group
that still lacks something, so the corpus holds the target tree as it holds the
source. `01-tree`, `02-schema` and `11-target` lack nothing found.

The tasks are written for the model that builds them, which starts cold. A task
names its cases, what to add to each, and what the run must then show. Before
writing a case, read the page it names in [lang/](lang/README.md), and the case
as it stands.

Work one section at a time: first every case of its tasks, each one that fails
put in `IGNORED_FIXTURES` (`tool/write/spec/fixtures_spec.cr`) so the suite
stays green; stop for the user's review of the cases; then the code, case by
case, each taken off the list as it goes green; stop again. Never edit a page in
[lang/](lang/README.md) while doing so. Where a case and a page disagree, or a
page leaves a case undecided, stop and ask the user, in one sentence.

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

### 00-sheet Tasks

- [ ] **Nested import:** 00-sheet/202-nested-import: a target rule beside its
  map one, `outer#nested { flag: true; }` in `main.ctts`, hitting the outer
  built on `Nested`, never the loaded one; tree.yml shows it.

### 03-attribute Tasks (8)

- [ ] **Primitives:** 03-attribute/001-primitives gets its target twin:
  `@target schema` with `built: outer*;` and the five attributes on `outer`,
  `:root { built: select(parent); }`, and its two rules as target rules,
  `outer#all-given { ... }` and
  `outer#required-only { required-text: "value"; }`. Each of its four
  `inspect source` entries gains its `inspect target` one. Its NOTE stays, as it
  speaks of map rules.
- [ ] **Typeless rule:** 03-attribute/003-typeless-rule gains its two rules in
  `@target`: `#shared { flag: true; }` gives `flag` to the outer on `Shared` and
  skips the inner on the child `Shared`, which has none;
  `#shared !optional { flg: true; }` fits no node and may. The page is
  [declaration.md](lang/declaration.md#applies-to).
- [ ] **Attribute names:** 03-attribute/004-attribute-names gains a target rule
  giving a built outer the same four spellings, `is-public`, `is-archived`,
  `api-url` and `` `$weird` ``: its `target.schema.json` gains an `Outer`
  holding `isPublic`, `apiURL` and `$weird` as the source file's `Parent` does,
  a `built` list of them, and `@target schema` adds `is-archived`; a map rule
  builds the outer on `Named`.
- [ ] **Auto:** 03-attribute/007-auto gets its target twin, with no attachment,
  where `auto` works as on the source ([target.md](lang/target.md#auto)'s NOTE):
  on built outers, `auto` gives each default, asks a later rule where there's
  none, and a `none` after it cancels the ask. Its `Kept` lines, `auto` keeping
  a value, read values an earlier rule of the twin gave, never the tree's: a
  loaded target node has no source, so no `#kept` finds it. Its NOTE stays.
- [ ] **Declaration errors, rolled:** 03-attribute/902-declaration-errors rolls
  by lines among `@source`, `@map` and `@target`, its `@target schema` gaining
  what the moved lines name; the map keeps its
  `:root { outrs: select(parent); }`. The messages name the target's node types
  where a line moved.
- [ ] **Unknown type:** 03-attribute/903-unknown-type gains the same line in a
  `@target schema` block, `outer { declared: strng; }`, and its second
  `unknown-name`.
- [ ] **Fits no node:** 03-attribute/905-fits-no-node gains
  `#order { flg: true; }` in `@target`, the third `unknown-attribute`: none of
  the nodes `#order` hits has `flg`.
- [ ] **Required missing, rolled:** 03-attribute/901-required-missing rolls by
  lines between `@source` and `@target`, one check finding a required attribute
  without a value at the end on either tree: its NOTE becomes "no twin on
  purpose; one check finds a required attribute missing on either tree." One of
  the lines moved is a node the tree holds, lacking what its schema requires: on
  the target, an outer written in place in `@target tree`, which has no source,
  so the message names it by its type. 98-output/901-error-hint gains the same
  node, its hint going by type and attribute,
  `cttt inspect target 'outer::path' --misses`, as
  [errors.md](lang/errors.md#required-missing) has it.

03-attribute/906-file-defaults keeps its NOTE and gets nothing.

### 04-extension Tasks (9)

- [ ] **Mark selector:** 04-extension/002-mark-selector gains target rules
  reading the source's marks, beside its map one: `outer.marked { flag: true; }`
  and `outer.late { flag: false; }`, the second hitting the outer on `Unmarked`,
  as source rules marked it before the target is built. Its
  `inspect source 'parent::given' --misses` gains
  `inspect target 'outer::flag' --misses`.
- [ ] **Mark reads:** the other cases where a map rule's `.x` reads a mark get
  its target line too, for symmetry, the same matcher reading the outer's
  source:
  - 04-extension/003-mark-across-sheets: `outer.marked-there { flag: true; }`, a
    mark another sheet's source rule gave; tree.yml shows `flag` on the outer
    built on `Marked` alone
  - 04-extension/004-mark-values: `outer.text { text-selected: true; }` and
    `outer.number { number-selected: true; }`, a typed mark selecting while
    truthy, on two booleans its `@target schema` adds to `outer`; only the outer
    built on `Truthy` holds them
  - 04-extension/006-file-marks: `outer.entity[tags~="sale"] { flag: true; }`
    and `outer.labels { labeled: true; }`, marks a schema file declares,
    `labeled: boolean?;` added to `outer`; its one outer holds both
- [ ] **Child node edit:** 04-extension/102-child-node-edit gets its target
  twin: `path`, `direct` and `named` on `inner`, and its three edits as target
  rules, `outer#edited inner`, `outer#edited > inner` and
  `outer#edited::inner > inner`. Its fourth rule, `!optional` on a node with no
  child, needs an outer with none: the twin adds an optional `spare: inner?;` no
  rule builds, and
  `outer#childless::spare > inner !optional { path: "never"; }`. Its two
  `inspect source` entries gain their `inspect target` ones.
- [ ] **Child node selector:** 04-extension/103-child-node-selector gains its
  three rules in `@target`, each reading the source's child node: `outer.child`,
  `outer.child([path="match"])` and `outer:attr(child[path="match"])`, giving
  three booleans the case's `@target schema` adds.
- [ ] **File child node:** 04-extension/106-file-child-node gets a target twin:
  a `target.schema.json` of its own holding the same shapes, a child node and a
  hash of nodes keyed by ID, a map rule filling the hash from the source's
  `badges`, and target rules building the child by a block and editing
  `tag#new`, found by its source's ID.
- [ ] **Unknown mark:** 04-extension/901-unknown-mark gains a target line,
  `outer.knwn { flag: true; }`, its third `unknown-attribute`, worded as the map
  one: no source node type has `knwn`.
- [ ] **Block IDs, rolled:** 04-extension/913-block-ids rolls by lines between
  `@source` and `@target`, a map rule having no block, on a `@target schema`
  twin, `outer` holding `inners: inner*;`, its ID declared, and `tags: tag*;`,
  with none.
- [ ] **Mark cases' NOTE:** the cases about giving or declaring a mark,
  001-mark, 902-bare-mark-list, 903-file-mark-type, 904-missing-marks and
  905-file-mark-object, get the NOTE "no twin on purpose; a target holds no
  mark."
- [ ] **File marks' number:** 04-extension/006-file-marks becomes
  005-file-marks, taking the number 005-mark-list left free when it moved to
  06-collection, where it's 010-marks today: a pure move of the folder, nothing
  in it changed. This plan's 006 then reads 005, in Mark reads above.

### 05-cross-link Tasks

A target holds no ref, so these check what a target rule reads of the source's.

- [ ] **Ref reads:** a target line beside each map one that reads the source's
  ref, a kind of read in 001, 006 and 007, and 002, 003 and 005 for symmetry,
  the same matcher reading the outer's source:
  - 05-cross-link/001-ref: `outer[pointer.marked] { flag: true; }`, the node the
    source's ref points at tested; its
    `inspect map 'outer::to-marked-by' --misses` gains an `inspect target` one
  - 05-cross-link/002-nested-ref: its three map selectors again,
    `outer[pointer[flag]]`, `outer:attr(pointer :attr(flag))` and
    `outer[pointer.child([path="match"])]`, tests nested across the ref, giving
    `to-flagged`, `long-form` and `to-matching-child`, three booleans its
    `@target schema` adds to `outer`; only the outer built on `ToFlagged` holds
    them
  - 05-cross-link/003-quoted-ref:
    `outer[pointer#dotted\.name] { to-dotted: true; }` and
    `` outer[pointer#`parents/[id]`] { to-slashed: true; } ``, a ref ID escaped
    and quoted, on two booleans added to `outer`; the outers built on `ToDotted`
    and `ToQuotedDotted` hold the first, the one on `ToSlashed` the second
  - 05-cross-link/005-file-ref: `outer[pointer.marked] { to-marked: true; }` and
    `outer[pointers.marked] { list-to-marked: true; }`, a ref and a ref list a
    schema file declares, on two booleans added to `outer`; the outer built on
    `ToMarked` holds both
  - 05-cross-link/006-ref-walk: a target rule's `select()` crossing the ref from
    its node's source,
    `outer#single { reached: attr(id of first(select(::pointer -> parent))); }`,
    on outers a map rule builds, `reached: string?;` added
  - 05-cross-link/007-ref-extension-selector: `outer.pointer { flag: true; }`,
    with an `inspect target` entry beside its map one

06-collection's 030-refs and 031-refs-by-rule keep their map line alone: it
fills a list with a ref list's nodes, which a target rule can't,
[`fill-outside-map`](lang/errors.md#fill-outside-map).

### 06-collection Tasks

- [ ] **Child node selector:** 06-collection/021-child-node-selector gains its
  three rules in `@target`, each reading the source's list:
  `outer.children([first="a"][second="b"])`, `outer.children([second="b"])` and
  the `:attr()` form, giving three booleans.
- [ ] **Hash types:** 06-collection/901-hash-types gains a `@target schema`
  block with its value lines, `sizes: 3#;`, `ranks: 1, "a";`,
  `flags: true, 1*;`, `texts`, `names` and `pairs`, each the same
  `type-mismatch`. Its mark and ref lines stay the source's alone, a target
  declaring one being 05-cross-link/907's error.
- [ ] **Hash entries, rolled:** 06-collection/902-hash-entries rolls by lines
  between `@source` and `@target`, a map rule taking no entry, on a
  `@target schema` twin; its `pointer` line stays the source's, a target holding
  no ref.
- [ ] **Marks:** 06-collection/010-marks gains its two `.x` rules in `@target`,
  as the source has them, for symmetry: `outer.tags { flag: true; }` and
  `outer.labels { flag: true; }`, a mark list and a mark hash selecting while
  not empty, `flag: boolean?;` added to its `outer`. tree.yml shows `flag` on
  the outers built on `Tagged`, `Labeled` and `Written`.

### 07-rule Tasks

- [ ] **Nesting, rolled:** three of the four nesting cases move whole, so the
  four divide among the at-rules, each with the NOTE "no twin on purpose; one
  parser resolves nesting for every rule kind." The page is
  [rule.md](lang/rule.md#nested-rules).
  - 07-rule/101-nested-rule moves to `@target`:
    `outer#nested { flag: true; inner { path: "nested"; } }`, on outers a map
    rule builds, each with an `inner` a target rule's `auto` builds; `Other`'s
    inner stays as built; `inspect target 'inner'`
  - 07-rule/102-nested-lists moves to `@map`:
    `outer#first, outer#second { ... }` holding
    `inner#left, inner#right { found-by: select(:root > parent); }`, four
    selectors, two of them warning `no-hit`, and its two-levels-down rule
    filling a list on `core`; its three inspect entries ask the map, the rule's
    location with `--misses` too
  - 07-rule/103-rule-in-block stays in `@source`, a map rule having no block
  - 07-rule/104-written-order moves to `@map`, where a single attribute's later
    attachment replaces the earlier: on `Before`'s outer,
    `& { held: first(select(> child#a)); }` then
    `held: first(select(> child#b));`, and the other way round on `After`'s;
    `inspect map` of the rule's location
- [ ] **Optional rules:** 07-rule/201-optional-rule gets its map and its target
  twin, every form again: an at-rule's, `@map !optional { ... }` and
  `@target !optional { ... }`; a rule's that hits; a nested one that misses; one
  covering each selector of a list; and one covering its nested rule. The page
  is [rule.md](lang/rule.md#optional-rules).
- [ ] **No hit:** 07-rule/921-no-hit has two map rules and one target rule
  against five source ones. The target gains the rest: a nested rule hitting no
  node under one that hits, a selector of a list warning, `outer#x, outer#y`
  failing once at the rule, and `outer:root`. The map gains the nested one and
  the `#x, #y` pair. Each of its six `inspect source` entries gains its map and
  its target one, a rule's location with `--misses` among them.
- [ ] **After a renew:** 07-rule/922-no-hit-after-renew gets a target twin: a
  loaded outer whose `panel` holds a panel of its own,
  `outer { panel: { note: "renewed"; } }` renewing it, and
  `panel > panel { note: "gone"; }` failing `no-hit`, the renew having dropped
  the inner one before the walk reached it. The pages are
  [declaration.md](lang/declaration.md#a-single-child-node) and
  [transformation.md](lang/transformation.md#target-tree).
- [ ] **Circular rules:** target rules that build without end fail, where the
  run overflows its stack today: a rule building a node of the type it selects,
  `box { inner: auto; }` with `inner: box?;`, or a longer loop, one rule
  building a `table` in a `panel` and another a `panel` in a `table`. Two checks
  catch it, both in the target's depth-first walk, as no check can tell before
  the run:
  - `circular-rules`, the exact one: going down a path, a node whose situation
    equals an ancestor's is a circle. Its situation is its type, the source node
    it stands on, how far each selector has matched on the path, and which
    earlier rules a renew switched off below: all the walk reads to decide what
    runs on a node and what is built under it, so equal situations build the
    same again, without end. A rule ending the build deeper down,
    `panel panel panel panel panel { inner: none; }`, moves its selector's tally
    at every level, so no two levels are equal and nothing fires. What the check
    can't compare counts as different: it may miss a circle, and never reports a
    build that ends.
  - `max-depth-reached`, the safety net: a build going deeper than a limit
    fails, its message naming the limit and its hint how to raise it, the
    command line's `--max-depth <n>`. The default sits far above any real tree
    and below what the stack holds, its number set as the code is written. The
    library takes the limit as a value and gives the hint as data, naming no
    option.
  - each is reported at the rule building the node. After `circular-rules` the
    build goes no further down that path, and the run goes on with the other
    rules, so one run shows every circle beside its other errors.
    `max-depth-reached` ends the target's build at its first hit, every error
    found until then still reported: going on would walk every other branch down
    to the limit, which a node building two children never finishes.
  - the pages come first, each edit asked of the user: both errors' sections in
    [errors.md](lang/errors.md), a line in
    [transformation.md](lang/transformation.md#target-tree), and the option in
    [tool.md](docs/tool.md), its agent version too
  - then the cases: a new 07-rule/901-circular-rules holding the one-rule
    circle, the two-rule one, a third that a deeper rule ends, reporting
    nothing, and another rule's error after them, which the run still reports;
    `tool/cli/spec/cli/run_spec.cr` holds the limit, `--max-depth 2` failing a
    build three levels deep that passes without it, and its hint
  - 07-rule/001-own-writes, whose target form this is, keeps its source rule
    alone, where a rule tests every node before writing to any, and gets the
    NOTE "no twin on purpose; a target rule building the type it selects is
    07-rule/901's error."
  - then the code

07-rule/002-target-rule-source and 202-empty-block hold their versions already.

### 08-selector Tasks (12)

Matching is twinned thinly, one twin per kind of selector, `#x`, `.x`, `[x]` and
a combinator, as only the node a selector reads differs on the target. `#x` has
its twin in 01-tree/101-id, `.x` in 04-extension/002-mark-selector, and
`:source-type()` its case in 11-target/201-source-reads; `:target-is()`,
`:target-not()` and the positions wait for ctt: Target Selectors and ctt:
Selectors in [ROADMAP.md](ROADMAP.md). The page for every task here is
[selector.md](lang/selector.md), its On a target section above all.

- [ ] **Compounds:** 08-selector/001-compounds gets a thin twin, the kind for
  several compounds on a target path: a map line and a target line for
  `outer.marked inner#hit`, each compound a target type on the path, its subtype
  selectors reading that node's source; and `outer#marked.marked` for two
  subtype selectors on one node. Its
  `inspect source 'child::two-compounds' --misses` gains its map and its target
  entry.
- [ ] **Truthiness:** 08-selector/007-attribute-truthiness gains the kind for
  `[x]`: one map line and one target line, `outer[text]`, reading the source's
  value. The rest of the case keeps the NOTE below.
- [ ] **Combinators:** 08-selector/009-child-combinator gets its map and target
  twin, as a combinator walks the target's own path: `outer > inner`,
  `outer inner`, `outer > box inner`, `> box` from the root, `box box`, and the
  nested relative `> box > inner`. Its three inspect entries gain their target
  ones. 08-selector/012-list-items gains a target line for each of its three,
  `>`, a space and `::inners > *`, on a list a map rule fills.
- [ ] **Root:** 08-selector/013-root gets its target twin: `:root`, `cttl` and
  `*:root` each giving the target's root a value, `* > outer` and
  `:root > outer` stepping from it,
  `outer { copied: attr(note of attr(cttl)); }` reading the source's root, and
  `*::built > outer` stepping from its attribute; its map twin is one line,
  `cttl { built: select(parent); }`. Its `inspect source ':root::note'` gains
  its target entry.
- [ ] **Any node:** 08-selector/003-any-node gains its target lines: `* { ... }`
  giving what fits each target type, as its source lines do, and its map lines'
  two selectors again as target rules, each warning per source type, as
  [selector.md](lang/selector.md#on-a-target) has it.
- [ ] **Selector list:** 08-selector/002-selector-list gets its map and its
  target twin, not a roll: one parser reads a list, but its hits are found by
  other code on the target, the top-down walk where the source asks an index.
  The twin's two first map rules build an outer per parent and an inner per
  child; `outer#listed, inner#listed { listed-by: select(:root > parent); }` is
  its map twin, and `outer#listed, inner#listed { listed: true; }` its target
  one, `listed: boolean?;` on both target types. tree.yml shows the outer on the
  parent `Listed` and the inner on the child `Listed` hit, each by its own
  selector of the list, and the two on `Other` left alone. Each of its three
  `inspect source` entries gains its map and its target one, with their `paths`
  and `selectors`.
- [ ] **Ampersand, rolled:** 08-selector/010-ampersand rolls by rules among
  `@source`, `@map` and `@target`, its rule inside a node's block going to
  `@source` or `@target`; its three inspect entries follow their rules.
- [ ] **NOTE lines:** the cases left without a twin say why:
  - 004-nested-selectors, 005-attribute-selectors, 006-attr-pseudo-extension,
    007-attribute-truthiness and 008-list-contains: "no twin on purpose; a
    matcher runs the same code on a source node and on a target node's source."
  - 011-attribute-step: "no twin on purpose; a step on the target is
    11-target/202's, and ::x(...) on attachments 203's."
  - 014-any-entry: "no twin on purpose; a target hash's entries are
    11-target/103's."
  - 904-source-type-on-source: "no twin on purpose; on a target, :source-type()
    matches, in 11-target/201."
- [ ] **Selector syntax errors, rolled:** 905-double-ampersand moves whole to
  `@map`, 908-ampersand-type whole to `@target`, and 907-dotted-operator and
  909-name-after-marker roll by lines; 910-compound-shape is rolled already.
  Each gets the syntax NOTE.
- [ ] **Selector checks:** the errors a checker finds, a target line each beside
  the source's, and a map one where a map rule can hold it:
  - 901-unknown-selector-attribute: `outer[rnak]` in `@map` and in `@target`, no
    source node type having `rnak`, and a step naming an attribute the target
    type lacks, `outer::sub-itm > *`
  - 906-unknown-step: `outer::inerz > *` and `*::inerz > *` in `@target`, as
    [errors.md](lang/errors.md#unknown-attribute)'s sample has them
  - 911-root-errors: `:root { note: 5; }` in `@target`, on a root
    `note: string?;` the case's `@target schema` adds
  - 912-nothing-to-cross: a target rule's `select()` crossing a child node,
    `outer { found: select(::child -> child); }`, beside its map one
- [ ] **No `->` in a target selector:** a map or a target rule's own selector
  never crosses: `->` there is a build error, `source-only-selector`, as `~` is.
  A target holds no ref, and crossing to a parent tests a target node's
  descendants, `inner::outer -> outer` hitting an outer for holding an inner,
  which no target selector may; the tool takes it today. `->` inside a
  `select()` reads the source, and stays. The pages come first, each edit asked
  of the user: [selector.md](lang/selector.md#on-a-target), where `~` is
  refused, and the error's [section](lang/errors.md#source-only-selector), which
  no code raises yet. Then 08-selector/904-source-type-on-source gains the
  lines, its CASE line widened to a selector written for the other tree:
  `inner::outer -> outer { flag: true; }` in `@target`, and one in `@map`.
  910-compound-shape's `outer::inners > * -> outer` stays a syntax error, read
  before this check. Then the code.
- [ ] **Values under a target selector:** 08-selector/902-selectors-on-values
  gains a target line per kind of mistake, on outers a map rule builds. A target
  selector names no source type, so each is a warning per source type, as a
  source selector naming no type gets: `outer.text`, `.x` on a value,
  `extension-selector`; `outer.marked([id="x"])`, selectors after one,
  `selector-on-value`; and `outer[number="3"]`, a matcher that can't match its
  attribute's type, `type-mismatch`, worded "'number' is a number on parent, so
  '=' never matches a string". A fourth line names the source type,
  `outer:source-type(parent)[number="3"]`, and is an error, as on the source.
  The tool does both today. [selector.md](lang/selector.md#on-a-target) names
  the first two and is silent on the matcher: its line there is asked of the
  user before the case is written.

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

Unions of types (`size: number | "auto";`,
[attribute.md](lang/attribute.md#values)) and enums written as CSS writes
keywords, `severity: enum(low, high);`, a rule giving the value bare,
`severity: high;`, checked against the list, so a typo still fails; a schema
file's `anyOf` and `enum`. `"low" | "high"` is no enum, the TypeScript way.
Every enum error a sheet holds is found by `cttt check`, as the rules compile
(stage 4), never at run: a name outside the list, a quoted `"high"`, `empty`,
an `enum()` naming one twice; its cases are error cases a check run reports.

---

milestone: language implementation

---
