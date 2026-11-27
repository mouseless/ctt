# Plan

This week's items, in order: the target tree, before the rest of
[ROADMAP.md](ROADMAP.md); the first is next, the rest planned when they start.

**Pick up here:** ctt: Map Rules, the 01-tree tasks: Judgements to go over,
one by one with the user, before any task is built. No grammar probe at this
parking: the Closing's Grammar probe takes map rules and `inspect map`.

## ctt: Map Rules

Map rules and the depth-first target build, on ctt: Target Schemas, as
[target.md](lang/target.md#map-rules) and
[transformation.md](lang/transformation.md) have them.

Map rules are done with their trace, as for relations, per rule and node, and
`inspect map` reads it, headed as [inspect.md](docs/inspect.md#the-map) shows,
the source line gray and each attachment yellow, as a value, on a terminal.

### 01-tree Tasks (9)

- [ ] **Judgements to go over:** calls made while planning without the user,
  the ones a question would have gone to them for, reviewed one by one before
  any task below is built. Two reviews of the plan, on Fable and on Opus, are
  folded in; each "to settle" below is listed here too:
  - 002-root-without-tree gets a map rule, though the case has no source rule
  - a twin fills a new list of a leaf type of its own, `found-by: hit*;` with
    `hit;`, never the source rule's attribute, which is a primitive, and never
    a list of the type a twin selects, which would build without end
  - a twin's value is `select(:root > parent)`, every parent, the hit read from
    which nodes hold items
  - the loaded outers stay beside the built ones, no list emptied
  - a case with no rule gets no twin
  - `inspect source ... --id` entries get no map entry, `inspect map --id`
    left to settle
  - 201-parent's `child::parent child !optional` gets no twin, `::parent` on a
    target waiting for ctt: Selectors
  - 201's twins name the source's parent type, `inner[parent#hit]`
  - how a map rule's `.x`, `[x]` and `[x[...]]` are checked before the run,
    the source's type unknown there: inferred from the map rules, left to the
    run, or waiting for `:source-type()`; Parent cases, Parent only, every
    Marks read and Refs in selectors task and 04/901-unknown-mark wait for it
  - `03-attribute` to `06-collection` have no target schema or tree, so each
    twinned case first gains its own, in place
  - marks and refs get twins only where a map rule's selector or `select()`
    reads them, a schema file's too (04/006, 05/005)
  - a default, `empty`, `none`, a block's behaviour, a key and a required
    attribute given later are ctt: Target Rules', no map twin: 03/005, 006,
    009 and 002, 04/104, 107, 111, 113 and 114, 06/023
  - filling a target hash waits for `content` on the target, ctt: Target
    Rules', so only a target list is filled here
  - 01-tree/911-id-edited's map twin: `id-edited`, or a `type-mismatch`
  - a literal in a map rule, `outer { flag: true; }`: which error
  - a number given to `integer*` and an integer to `number*` by implied `auto`
  - a single node attribute given several nodes by one `select()`: an error,
    `too-many-nodes`, or the last one wins
  - a key held in two of a node's lists, built from entries: `duplicate-id`
  - a target hash of child nodes, which
    [transformation.md](lang/transformation.md#child-nodes)'s table has no row
    for
  - 06/020's map `remove(select(...))` is twinned here, not left to ctt: Map
    and Target Cases
  - 301-target-tree's old task said a written node merges by ID with what a
    map rule builds; [transformation.md](lang/transformation.md) says the build
    never merges by ID, so the plan follows the page
  - `15-transformation`'s cases are numbered by its page's sections, `2xx`
    Target tree, `3xx` Child nodes, `4xx` In-place and imported nodes
  - `02-schema` to `06-collection` were classed from each case's intention and
    rule count, then checked by the two reviews against every sheet; each
    sheet is still read when its task starts, and a difference is raised then
- [ ] **Spec decisions:** the map twin's form, to settle with the first task:
  - a twin is its source rule's selector on the target twin's node type,
    filling a list named after the source rule's attribute, added to the
    case's target schema beside the primitive the Target Rules twin keeps
    (`found: boolean?;` stays, `found-by: hit*;` joins it, `hit;` a leaf no
    twin selects), with `select(:root > parent)`, so tree.yml shows the hit by
    which nodes hold items
  - `:root { outers: select(parent); }` comes first, the loaded outers standing
    beside the built ones, no source to match
  - a twin on a child type takes a second first rule, `outer { inners: select(>
    child); }`, and one on a grandchild a third
  - a case with no rule gets no twin
  - a case left without a twin says so in a NOTE line below its CASE line, and
    a NOTE saying "no target twin on purpose" is reworded where a twin comes
    (03/901)
  - to settle: `inspect map <ref ID> --id`, a built target node having only a
    generated ID; until then an `inspect source ... --id` entry gets no map
    one, its `--misses` ones included (103, 108)
  - to settle: how a map selector's `.x` and `[x]` are checked before the run
    ([errors.md](lang/errors.md#unknown-attribute) says "against its source's
    type", which no map selector names while `:source-type()` isn't built);
    `unknown-attribute`, `extension-selector` and `selector-on-value` all need
    it
- [ ] **Root without tree:** 01-tree/002-root-without-tree imports the target
  schema and gains `:root { outers: select(parent); }`: the rule hits the root
  while the source has none, tree.yml showing `outers: []`; the first
  `select()` on an empty source.
- [ ] **ID cases:** each gains its twins per Spec decisions, `#x` and `[id]`
  reading the source's ID:
  - 101-id: all five rules, `outer#two-words`, `outer#twowords !optional`,
    `outer#http-server` hitting two outers, `outer[id="TwoWords"]`,
    `outer[id="twowords"] !optional`
  - 102-ref-id: `outer#dotted\.name`, and an `inspect map 'outer'` entry
    showing the selector as written, beside the source's; its `--id` entries
    stay the source's
  - 103-generated-id: `inner { ... }` by type, hitting loaded and built inners
    alike, and `inner#dropped !optional` missing; `inspect map 'inner'` beside
    `inspect source 'child'`
  - 105-id-prefix: all five, `inner#xb7ecd1` by the source's prefix, 5 digits
    too few, backticks exact, and `outer#xabcdef !optional`; its `--misses`
    entry, asked by selector, on the map too
  - 106-shadow-id: `inner[id^="xb7ecd"]`
  - 107-nested-generated-id: `core { ... }` under two generated sources, three
    first rules; `inspect map 'core'` heading the path by the sources' IDs
  - 108-shared-id-prefix: `inner#x219eaf` hitting both, `inner#x219eaf5` one
- [ ] **Parent cases:** after the selector check is settled; the twins read the
  source's parent, never the target node's:
  - 201-parent: every rule but `child::parent child !optional`, whose `::parent`
    step waits for ctt: Selectors on a target; `inner[parent#hit]` names the
    source's parent type, `parent`, not `outer`; `col[enum-type#t]` and
    `outer[cttl]` too; its `selector-on-value` warning on the map as settled
  - 202-inline-parent: both rules, the source's inline type's parent by last
    word and whole, on `data-table--row--cell`
- [ ] **Tree loading cases:** no twin, each holding no rule, its target twin
  loaded already: 001-undeclared-data, 104-missing-id, 109-generated-id-clash,
  301-target-tree, 401-merging, 402-merge-across-sheets, and the load errors
  901 to 905 and 912 to 914.
- [ ] **Target tree:** new cases `302` on, the Target tree section's: a map
  rule attaching each built node to its source; a list empty until a map rule
  fills it; a loaded node keeping no source, its type alone selecting it; a
  node built without a key standing beside a loaded one; `select()` on a node
  with no source searching from the source's root. `15-transformation` repeats
  none of these.
- [ ] **ID edited:** 01-tree/911-id-edited gains `outer { id: select(parent); }`
  in an `@map` block; to settle: `id-edited`, or a `type-mismatch`, as `id` is
  no node list.
- [ ] **Parent only:** after the selector check is settled:
  01-tree/921-parent-only gains its two parent selectors in an `@map` block,
  `core[inner]` and `core[parent]`, the message naming the type as settled;
  its declaration, `child { parent: "Other"; }`, is ctt: Target Rules', in an
  `@target` block.

### 02-schema Tasks

- [ ] **Schema blocks:** 001-schema-block to 004-redeclared-attribute each gain
  a node list their `@target schema` block declares the way the case checks,
  in a block over a file, in a block alone, after the rules, redeclared, and a
  map rule filling it; the blocks hold only primitives today.
  005-import-after-block has no rule, so no twin.
- [ ] **Node lists:** 02-schema/101-node-lists gains a map rule filling its node
  list on the target twin.
- [ ] **Names:** 102-keyword-names, 301-node-types, 302-multi-word-names and
  303-capital-runs each gain a map rule per name they check, the target's node
  type as the selector's type; each named type gains a node list to fill, as
  `` `string` ``, `` `none` ``, `` `cttl` ``, `data-table--column` and `` `Odd
  Type` `` hold none, and `outer`'s `held`, `kept` and `named` are single.
  301's `inspect source` entries get `inspect map` ones showing the node's
  type.
- [ ] **Unknown node types:** 02-schema's 911-unknown-node-type,
  912-misspelled-node-type, 913-many-node-types, 931-own-defs and
  934-inline-short-name each gain a rule naming one in an `@map` block, the
  message listing the target schema's node types, not the source's.
- [ ] **Schema-only cases:** no twin, no rule kind reading them:
  005-import-after-block, 901-missing-semicolon, 902-redeclared-default,
  914-root-block, 932-external-ref, 933-id-not-string.

### 03-attribute Tasks

After Map check below, as each twin here is a value's attachment. No case here
has a target schema or tree: each twinned one first gains its own, in place.

- [ ] **Value attachments:** 001-primitives gains a target list per primitive
  type, `names: string*;`, `sizes: number*;`, `counts: integer*;`, `flags:
  boolean*;`, each filled by `select(... ::x)`, implied `auto` giving
  `content()`; its `inspect source` entries get `inspect map` ones showing
  value attachments. To settle: a number given to `integer*`, `2.5` and `2.0`,
  and an integer to `number*`, which [target.md](lang/target.md#auto)'s "a
  value of its type" leaves open.
- [ ] **Attribute names:** 004-attribute-names gains a target schema file of
  its own and a map rule per spelling, the kebab name finding the target's
  list key however the file writes it.
- [ ] **Typeless map rules:** 003-typeless-rule and 905-fits-no-node gain a rule
  naming no type, `#x { names: select(...); }`, skipping node types lacking the
  list, and failing as `unknown-attribute` where no node it hits has it.
- [ ] **Implied auto:** 007-auto gains two rows of
  [target.md](lang/target.md#auto)'s table on attachments, a node from a node
  and a value from one of its type; "nothing from another type" ends as
  `required-missing`, so it's 901's.
- [ ] **Empty attachments:** 901-required-missing gains `:root { sizes:
  select(parent::id); }` on `sizes: number*;`, an attachment nothing fills,
  failing as `cttl is missing a value at 'sizes' 1, but this map rule requires
  it`; its NOTE, "no target twin on purpose", is reworded.
- [ ] **Declaration errors:** 902-declaration-errors holds no syntax error, all
  `unknown-attribute` and `type-mismatch`, so nothing rolls; it gains map
  twins: an unknown target attribute, `:root { outrs: select(parent); }`;
  `select()` on a single primitive, `outer { flag: select(parent); }`, "'flag'
  takes a boolean, not a parent"; and a literal in a map rule, `outer { flag:
  true; }`, which the grammar allows and no page names an error for, to
  settle.
- [ ] **No map twin:** 002-required-later, 005-values, 006-default and
  009-empty, each a value, a default, `none` or `empty` a target rule gives
  (ctt: Target Rules); 903-unknown-type and 906-file-defaults, schema-only;
  904-too-many-values, whose errors are values a map rule can't write, its
  nodes' form going to 04/912.

### 04-extension Tasks

No case here has a target schema or tree: each twinned one first gains its own.

- [ ] **Marks read:** after the selector check is settled. Marks are the
  source's alone, so only what a map rule reads of them is twinned:
  002-mark-selector, 003-mark-across-sheets, 004-mark-values and 006-file-marks
  (`parent.entity[tags~="sale"]`, `parent.labels`) each gain `outer.x` and
  `outer[x]` twins reading the source's mark; 901-unknown-mark gains
  `outer.knwn` once the check says what it gives, an error or a `no-hit`;
  001-mark and 902 to 905 get none.
- [ ] **Single child node:** 101-child-node gains a later map rule's attachment
  replacing an earlier one's on a single child node, `inspect map` showing
  both, the earlier struck; a source given and `auto` building it is
  `15-transformation`'s 302.
- [ ] **Child node paths:** 102-child-node-edit and 103-child-node-selector:
  102's paths head map rules on the target, `outer#edited inner`,
  `outer#edited > inner`, `outer#edited::inner > inner` and
  `outer#childless inner !optional`; 103's `.x`, `[x[...]]` and `.x(...)`
  twins read the source's child node, after the selector check is settled.
- [ ] **Nested builds:** 105-nested-child-nodes, its source single nodes
  (`child?`, `leaf?`, `tip?`): a chain of single child nodes three levels
  deep, each given a source by a map rule and built by `auto`; `inspect map`
  shows each level's source, as tree.yml can't show the order of a build.
- [ ] **File child node:** 106-file-child-node gains a target schema file and
  the single child node's twin on its node type.
- [ ] **Map errors on nodes:** 912-block-errors and 913-block-ids gain map
  lines, their block errors staying ctt: Target Rules':
  - 912: a single node attribute given several nodes by one `select()`; to
    settle: `too-many-nodes`, or the last wins, as
    [target.md](lang/target.md#map-rules) says a later rule's replaces
  - 912: a key held in two of a node's lists, built from entries; to settle:
    `duplicate-id`. A key the same list holds renews its entry
    ([collection.md](lang/collection.md#child-nodes)), no error
  - 913: entries given to a list of a node type declaring no ID,
    `generated-id`
- [ ] **No map twin:** 001-mark and 902 to 905, marks only the source holds;
  104-child-node-id, 107-block-phases, 111-empty-child-node,
  113-renew-keeps-rules and 114-required-given-later, a key's, a block's or
  `auto`'s behaviour on a built node (ctt: Target Rules); 911-duplicate-id and
  914-duplicate-id-merged, no rule, their errors a tree's load, which stops
  the run before any rule, their NOTE staying.

### 05-cross-link Tasks

References are the source's alone, so only what a map rule reads of them is
twinned. No case here but 907 has a target schema or tree: each twinned one
first gains its own.

- [ ] **Refs in selectors:** after the selector check is settled: 001-ref,
  002-nested-ref, 003-quoted-ref (`parent[pointer#dotted\.name]`,
  ``parent[pointer#`parents/[id]`]``), 005-file-ref (`parent[pointer.marked]`,
  `parent[pointers.marked]`) and 007-ref-extension-selector each gain
  `outer[x[...]]` and `outer.x` twins across the source's ref; 001's and 007's
  `inspect source` entries get `inspect map` ones, 002 having none.
- [ ] **Refs in `select()`:** 006-ref-walk gains map rules filling a list with
  `select(::x -> type)`, across a ref, a ref list's items and the parent.
- [ ] **No map twin:** 008-ref-by-rule, 010-generated-id-ref,
  011-ref-dropped-below, and the errors 902 to 906 and 908, each a ref a
  source rule or a tree gives; 907-source-only-attribute is the target's
  already.

### 06-collection Tasks

After Map check below. No case here has a target schema or tree: each twinned
one first gains its own.

- [ ] **Lists:** 001-values gains a target list filled from values and from
  entries, an item per attachment, `["Invoice", "Invoice"]`; its `inspect
  source` entry gets an `inspect map` one. Its target hash, attachments giving
  one key merging, waits for `content` on the target (ctt: Target Rules).
- [ ] **Entries:** 002-hash-addresses gains `select(::texts > #key)` giving an
  entry attachment, the target attribute a `string*`, and one `inspect map`
  entry showing it as [inspect.md](docs/inspect.md#map-and-target-answers)
  has; and a node list filled from the hash, `rows: select(::texts)`, a row
  per entry, implied `auto` keying each by its entry's key
  ([target.md](lang/target.md#hashes)). `select(> #greeting)` isn't twinned:
  on `Hashed` it reaches two hashes' entries and a child node at once. Its six
  `inspect source` entries differ only in how the key is written, so the map
  gets one.
- [ ] **Marks read:** after the selector check is settled: 010-marks gains
  `outer.tags` and `outer.labels` twins reading the source's mark list and
  hash; `~=` is 04/006's.
- [ ] **Node lists:** 020-child-nodes gains a node list whose map rules merge,
  a source reached twice attached once, and `remove(select(> child#gone))` on
  it, [target.md](lang/target.md#map-rules)'s own sample; to settle: a target
  hash of child nodes, 020's `keyed: child#`, which
  [transformation.md](lang/transformation.md#child-nodes)'s table has no row
  for. 021-child-node-selector gains its `.x(...)` twin on the source's list,
  after the selector check is settled. 022-child-node-inspect gains one
  `inspect map` entry, on `::children`, every attachment standing; its two
  `::path` entries are edits to a primitive, ctt: Target Rules'.
- [ ] **Ref lists:** 030-refs and 031-refs-by-rule gain a node list filled with
  `select(::pointers)`, a ref list's nodes, each once.
- [ ] **No map twin:** 023-child-node-values, `auto`, `empty` and `none` being
  a target rule's; 902-hash-entries, as a map rule may give a list to a hash
  and entries to a list ([target.md](lang/target.md#values)), which Map check
  must accept; 901-hash-types, 921-child-node-ids and 931-ref-list-nodes,
  schema's or a tree's errors.

### 15-transformation Tasks

New cases, with Build order and Program per node below, numbered by
[transformation.md](lang/transformation.md)'s sections:

- [ ] **Depth first:** `201`, the page's sample cut down to what this item
  builds, a page per class, a required `table` per page, a column per
  property, `select(property)`; `component: query-page`, `:not(.hidden)`,
  `title()` and `plural()` wait for ctt: Target Rules, ctt: Selectors and the
  text functions. `inspect map` shows each node's source; tree.yml can't show
  the order.
- [ ] **A required node type:** `301`, built by itself on its parent's source,
  and on another where a map rule maps one; a map rule finding nothing leaves
  it built, with no source.
- [ ] **An optional node type:** `302`, a map rule alone giving a source and no
  node, `auto` building it.
- [ ] **A list:** `303`, each item a child node on its own source; "empty until
  a map rule fills it" is 01-tree's `302`.
- [ ] **In place and imported:** `401`, a keyed build, from a hash's entries,
  renewing a loaded node holding that ID, and a single child of a loaded node
  having no source; what 01-tree's `3xx` holds isn't repeated.
- [ ] **Target-rule sections:** a primitive, a required `node`, an optional
  `node`, a list of `node` and `missing-node-type` go to ctt: Target Rules, a
  target rule giving each its value or node type.

### Build Tasks (10)

Taken where a group above needs them: Map check before `03-attribute`, Build
order and Program per node before `15-transformation`.

- [ ] **Tree owns its index:** before Program per node, as more builders would
  multiply the five syncs the steps keep by hand today: `Tree` updates
  `NodeIndex` on build, remove and an ID edit, or notifies it (Observer), and
  node JSON is edited only through `Node` methods; each behaviour unchanged.
- [ ] **Values:** before Program per node too, as the run looks a function up by
  name per node: subclasses per value form (literal, call, entry, block), each
  call bound to its function once at compile, each with `check`, `given` and
  `evaluate`; `Declarations::Value` and its `.syntax` unwraps go. The step's
  value source (auto, empty, computed, literal) chosen at compile (Strategy),
  not a nil `value` decoded per node; `ValueStep#give` and `action` split by it.
  Entry evaluation written once (three steps); data types passed as `DataType`s,
  names only in messages, `items` and the `nodes:` flag replaced; each behaviour
  unchanged.
- [ ] **Build order:** settle before Program per node whether each tier is a
  whole depth-first pass over the target, and where globals run. Today one list
  of steps runs sorted by `{key, sequence}` (compiler.cr:57), the key
  `Matrix#value(order, phase)` (layers/matrix.cr:55): tier, then phase
  (`Custom`, `Build`, `Configure`), then level and offset, so within a tier the
  tree builds before it configures; a global order's key is its offset alone,
  outside tiers and phases. The target builds depth-first, each node, its
  subtree, then configures it
  ([transformation.md](lang/transformation.md#target-tree)), keeping tiers and
  `!global max` (transformation.md:36-37, 43-44). The source keeps its order, as
  [layer.md](lang/layer.md) states.
- [ ] **Program per node:** the target's steps run node by node, depth first, in
  the order Build order settled, the first case showing that order forcing it;
  part of this build, not a refactor before it, as nothing could test
  "unchanged" without a target to run. `Program#execute`'s "apply one step to
  its hits" (program.cr:58-72) becomes a method of its own, the flat and the
  depth-first loops calling it. Its traps:
  - `state.earlier`, which lets `attr()` read values as they were before the
    rule (attr.cr:37, content.cr:11), clears when the running rule and key
    change (program.cr:59-61), so going node by node would clear it at each
    node: key it by node, or clear it per rule and node
  - `Hits` records each step over all its hits (program.cr:65-69)
  - `history.snapshot` fires once per rule before its first step, for replayed
    misses (history.cr:56)
  - `History#reach` ranks (history.cr:48) and `OrderWarnings`' reads-later read
    the flat order
  - `index.candidates(step.rule)` matches each step over the whole tree
    (program.cr:64), which One automaton replaces
- [ ] **One automaton:** the build takes the shape the speed work needs
  ([speed.md](docs/speed.md)): selectors matched top-down through one automaton,
  each node's context state and key known on entering it, even before a cache
  uses them.
- [ ] **Map check:** a map rule attaches what `select()` reaches, an attachment
  per node, value or entry ([target.md](lang/target.md#hashes)), and target
  rules build each one; it never gives data, so `ValueChecker`
  (`attributes/value_checker.cr`) gets a map check of its own, never the
  source's data check: `texts: select(:root ::l)` in `80-locale` attaches each
  `l` entry to `texts`, where the source's check would refuse a list in a hash.
  98-output/001-tree-values then gains an entry and a value attachment, as
  [inspect.md](docs/inspect.md#map-and-target-answers) shows them.
- [ ] **Reached place:** at `80-locale`'s map case, one record (node, attribute,
  key or index, value) that `Ending` yields for list values as `each_entry` does
  for entries (functions/ending.cr:19); `Functions::Entry`, `Output::Entry`
  (output/answer.cr:18) and `each_entry`'s triple fold into it, so a map rule
  knows each value's position.
- [ ] **Use cases:** `80-locale`, `81-tabs` and `82-families` stay pending. Run
  each on the binary once this item's code is in, and bring what each still
  waits for up to date in [ROADMAP.md](ROADMAP.md). `80-locale` gains an
  `inspect map` entry on `texts`, its attachments to the `l` hash's entries.
- [ ] **CLI specs:** the command line's side, each with the task that changes
  it:
  - `tool/cli/spec/cli/inspect_spec.cr:103` and `:112` expect `inspect target`
    unsupported, by selector and by a rule's location; `inspect map` still gets
    its own arguments spec
- [ ] **Docs:** what the pages and docs say isn't built, as each part's code
  lands:
  - the "Not built yet" warnings narrow: [target.md](lang/target.md) and
    [transformation.md](lang/transformation.md) (map rules, and of target rules
    `auto` and a key), [declaration.md](lang/declaration.md) and
    [function.md](lang/function.md) (what `content()` and `key()` read on the
    target, once a case forces them)
  - [architecture.md](docs/architecture.md): Run and the build as this item
    shapes it
  - lang/examples: the map rules commented out with `//` come back where they
    now run; its agent version goes with the Agent docs gap task
  - [specific.md](.agents/specific.md)'s corpus section: a map twin's form, a
    first rule building the outers, then rules selecting by the source's ID;
    what rolls, what's twinned and what has no counterpart

### Closing

- [ ] **Baked coverage:** in `misc/evals/baked-coverage/`, uncomment the map
  rules that now run, of the blocks waiting for "map and target rules" ([its
  README](misc/evals/baked-coverage/README.md)): each live rule hits a node of
  `model.json`, `tree.yml` checks what it builds, and its waiting line goes. A
  block whose map rule still waits for a target rule, `content`, a selector or a
  function stays commented, its line naming only what's left; the README's UI
  question counts kept in step.
- [ ] **Agent docs gap:** the map rules in
  [unbuilt.md](lang/agents/unbuilt.md)'s "Targets" move to
  [language.md](lang/agents/language.md), each construct this item built with a
  ```` ```cttl ```` sample, so `tool/cli/spec/agent_docs_spec.cr` runs it on its
  target schema (`AGENT_DOCS_TARGET_SCHEMA`); target rules and the target's
  export stay in "Targets". Also check each page changed in this item against
  its agent version, the docs/agents/ ones included, `inspect map` among them.
- [ ] **Gate probes:** the iteration's gate per
  [specific.md](.agents/specific.md)'s Parking, read-only agent probes, each on
  a few groups of pages in [lang/](lang/README.md) and their cases in
  `lang/specs/`: a case contradicting the spec, a decision a case relies on that
  the spec doesn't state, and a rule of the pages that no case checks, with bug
  probes beside them; findings reported first and discussed, fixes after, as
  specs, then code.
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
twin" case classed a target rule's, a target hash filled through `content`
(06/001, 06/020's nodes into a hash), 06/022's two `::path` entries, and
01-tree/921's declaration.

- in the cases below, a target rule finds a built node by the source its case's
  map rules attached (ctt: Map Rules); a loaded one keeps no source, and only
  its node type selects it
- their trace, and `inspect target` reading it, as `inspect map` does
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
- with `inspect target`, so it adds no fourth copy of the search and doesn't
  build on `Output::Question` sitting in `run/`: an inspection class taking a
  `Result` (the question's selector parsed, ref IDs, hints, the explainer),
  `Result` keeping tree, history, replay and checks; the question as plain data
  in `diagnostics/`, errors carrying the tree name; `History`'s miss snapshots
  and rank tables extracted for the replay only; and one `Search` in
  `selectors/` that `Program`, `Ending` and `Result#nodes` share
- only if this item's new step kinds turn out awkward to add, each behaviour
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
- `auto` with and without attachments: on attachments it builds from each one's
  source ([target.md](lang/target.md#auto)); on an attribute with none, it works
  as on the source, a child node built with its defaults, a value given its
  default
- settle then: the error a target rule's `remove(select(...))` gives, since only
  source and map rules take it
- `fill-outside-map` for a target rule giving found nodes to a child node list,
  its case beside ctt: Calls' source one
- last, the target tree's export ([export.md](lang/export.md)),
  `@export target` written as the source's is; the UI sheet's real runs come
  later (ctt: UI Sheet Runs)
  - 00-sheet/001-entry-sheet: base.ctts's commented `@export target tree` comes
    back, beside the source's
  - two exports naming one file, a source and a target one: the one read last
    wins ([export.md](lang/export.md)), checked in
    `tool/cli/spec/cli/run_spec.cr` as only the CLI sees written files
  - 00-sheet/001-entry-sheet: `@export target {}` read, its warning gone
- the existing cases, target rules melted into them:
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
  settles its error); a map `remove(select(...))` shows in `inspect map` as a
  `---` line naming the attachment, its `+++` struck below it, as
  [inspect.md](docs/inspect.md#the-map) has it, and `make run`'s node show rolls
  onto it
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
