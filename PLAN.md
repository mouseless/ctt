# Plan

This week's items, in order: the target tree, before the rest of
[ROADMAP.md](ROADMAP.md); the first is next, the rest planned when they start.

**Pick up here:** ctt: Map Rules, Design: Stages as shards is built and waits
for review. Then the tasks after it are gone over, top to bottom, Step contract
down first, each done if still relevant. [architecture.md](docs/architecture.md)
takes the shards once the split is approved. The 00-sheet tasks are built before
planning goes on; Continue planning, at the top of To Plan, says how. What comes
up for a later item goes into that item, ctt: Target Rules or ctt: Map and
Target Cases here, or, rarely, one in [ROADMAP.md](ROADMAP.md). No grammar probe
at this parking, though map rules and `inspect map` are built since
2026-11-26-2's run: the Closing's Grammar probe takes them once the 00-sheet
tasks are in.

## ctt: Map Rules

Map rules and the depth-first target build, on ctt: Target Schemas, as
[target.md](lang/target.md#map-rules) and
[transformation.md](lang/transformation.md) have them.

Map rules are done with their trace, as for relations, per rule and node, and
`inspect map` reads it, headed as [inspect.md](docs/inspect.md#the-map) shows,
the source line gray and each attachment magenta on a terminal.

### 00-sheet Tasks (17)

- [ ] **Design:** object design and architecture changes, before the rest of
  this item, so new code stops adding knots; each behaviour unchanged, `make
  test` green after each. 26 folder pairs depend on each other both ways (a
  `Folder::` count over `tool/src/ctt`, before the split), by a rough read about
  half of them two stages' needs meeting in one type. Stages as shards goes
  first; the tasks after it are then gone over, each done if still relevant.
  Each task names the types it invents whose name or place the conventions don't
  settle, for confirmation first.
  - [x] **Stages as shards:** `tool/` split into a local shard per stage, Parse,
    Prepare, Run and Write, each naming the one below it by `path:` in its
    `shard.yml`. Each keeps the root's folders and the spec's vocabulary, folder
    and type names as they are, and holds only what its stage needs: a type is
    reopened where a later stage adds to it (a simple selector read in Parse,
    its `matches?` added in Run), and what no earlier stage needs starts in its
    own. A stage that has to reach up does it through abstract defs the stage
    above implements (`Trees::TreeContainer` may be one), a helper for the
    implementer staying with it (`Trees::TreePair`). The release build still
    gives the one `cttt` binary, `make build` staying as it is. A knot between
    shards still compiles in that binary, so `make build EACH=1` builds each
    shard alone and runs its own specs, where a lower shard naming an upper one
    fails; it runs in an item's refactor stage, once the code is finished and
    before the item is done, and a workflow check runs the same.
    - to settle first: which stage each type's members go to, and where what
      every stage uses sits (`Position`, `Error`, the diagnostics, `naming`), in
      Parse's shard or one under it
    - proposal: carved from the bottom, Parse first, a stage a step, the suite
      green and reviewed after each
    - a knot inside one stage stays for the tasks below: `trees` and `config`,
      from `Trees::TreeName#id_key(settings)` (pass the ID instead), and
      `config/` holding custom attributes, whose step runs on nodes (moved out,
      `config/` keeping settings only)
  - [ ] **Step contract down:** `Step`, the run state a step needs and `Action`
    in `declarations/`, so that the concept folders depend on it and only
    `transforming/` sits above. The run state as methods (report an error,
    request an attribute, record a change, build or drop a node, a function
    context), its fields private. The history's "start, compare, edit, record"
    written once in `AttributeStep`; an order object (sort key, name, tier,
    phase) for the 12-field constructor, `name` and `name_id` derived,
    `function` pushed down to `ValueStep`.
  - [ ] **Attribute kinds:** one object per attribute type (Abstract Factory)
    giving the checker, the step and the phase, chosen once per declaration; the
    ref checker picked there, not inside `ValueChecker`; one abstract `check`. A
    compile context (schema, custom attributes, warnings) built whole, replacing
    `SelectorChecker` as the carrier and its `custom_attributes` setter;
    `Functions::Checking` on it. The kind answers the
    `ref?`/`node_type?`/`mark?` tests elsewhere (about 35, 15 folders);
    `Attribute#child_type(schema)` for the child lookup copied in `TreeExport`,
    `TreeInputs` and `TreeTypeCheck`.
  - [ ] **Values:** subclasses per value form (literal, call, entry, block),
    each call bound to its function once at compile, each with `check`, `given`
    and `evaluate`; `Declarations::Value` and its `.syntax` unwraps go, and the
    run no longer looks a function up by name per node. The step's value source
    (auto, empty, computed, literal) chosen at compile (Strategy), not a nil
    `value` decoded per node; `ValueStep#give` and `action` split by it. Entry
    evaluation written once (three steps); data types passed as `DataType`s,
    names only in messages, `items` and the `nodes:` flag replaced.
  - [ ] **Selectors:** `Selector`, `Compound` and the combinators in
    `selectors/`, `syntax/` keeping records (syntax <-> selectors); the
    combinators carrying their own `miss`, `unmatched`, `reached`, `owner?`; the
    simple selectors their schema check and reads, no `is_a?` switches in
    `SelectorChecker`, `OrderWarnings`, `NodeIndex`. `Ending` split: a `Search`
    in `selectors/` that `Program`, `Ending` and `Result#nodes` share (functions
    <-> selectors), the typing on the compile context, `places`/`placed_owner`
    with the content rewrite in its own class out of `Compiler`.
  - [ ] **Inspect out of the core:** an inspection class taking a `Result` (the
    question's selector parsed, ref IDs, hints, the explainer), `Result` keeping
    tree, history, replay and checks (output <-> transforming); the question as
    plain data in `diagnostics/`, only Output wording a hint, errors carrying
    the tree name (diagnostics <-> output). `History`'s miss snapshots and rank
    tables extracted for the replay only.
  - [ ] **Tree owns its index:** `Tree` updates `NodeIndex` on build, remove and
    an ID edit, or notifies it (Observer); the steps' five hand syncs gone, node
    JSON edited only through `Node` methods.
  - [ ] **The smaller ones:** the merge as `Trees::Merge` out of `TreeInputs`;
    references (link, unreference, write IDs, resolve) in `cross_links/` with
    `Node` delegating; `AttributeDeclaration` inlined, `SchemaBlocks` building
    the `Attribute`; each `DataType` owning its name (attributes <-> schemas);
    `String#naming` split into interning, case forms and hints; a `Schema`
    always present, empty when none; the `Custom` phase dropped for the sort
    key, as layer.md gives a custom attribute no phase; `glob?` below parsing
    and sheets (parsing <-> sheets); `RunState#requested` and `earlier` as
    objects with an owner.
  - [ ] **Bench run:** `make bench` at the end of Design, its numbers set beside
    the run below, taken on 2026-11-27 before Stages as shards started.

    ```text
        100 rules       202 lines       7 KB      0.37 ms per parse
       1000 rules      2002 lines      67 KB      2.32 ms per parse
      10000 rules     20002 lines     691 KB     21.77 ms per parse
     100000 rules    200002 lines    7107 KB    224.84 ms per parse
       100 types    1100 nodes     100 rules       0.22 ms per run
      1000 types   11000 nodes    1000 rules       1.25 ms per run
      1000 types   11000 nodes   10000 rules      13.59 ms per run
    inspect source 'type#type4 method#method4'              0.24 ms       21 lines
    inspect source 'method'                                 2.04 ms     5879 lines
    inspect source 'type#type1 method#method1::dangerous' --misses     36.68 ms     2003 lines
    inspect source 'type#type3::dangerous' --misses        29.28 ms        3 lines
    inspect source 'type#type1' --misses                   25.98 ms        2 lines
    20000 items, given IDs: load                              18.68 ms
    20000 items, given IDs: run 'item'                         5.93 ms
    20000 items, given IDs: run 'item#item19999'               2.90 ms
    20000 items, given IDs: inspect source 'item'             15.26 ms
    20000 items, generated IDs: load                           4.26 ms
    20000 items, generated IDs: run 'item'                     6.73 ms
    20000 items, generated IDs: run 'item#x4660e9'             6.56 ms
    20000 items, generated IDs: inspect source 'item'         20.11 ms
    compile 10000 rules reading an unwritten attribute: prepare         94.21 ms
    compile 10000 rules reading an unwritten attribute: run             18.66 ms
    clear a list of 20000 items: prepare                                30.14 ms
    clear a list of 20000 items: run                                     6.81 ms
    build a keyed child on 20000 items without an ID: prepare           35.45 ms
    build a keyed child on 20000 items without an ID: run               13.19 ms
    select a sibling by & on 2000 items: prepare                        28.38 ms
    select a sibling by & on 2000 items: run                             4.92 ms
    select from :root on 2000 items: prepare                            28.45 ms
    select from :root on 2000 items: run                                 5.63 ms
    ```
- [x] **Hint indent:** the `hint:` line indented under its diagnostic, and under
  an inspect answer that matches nothing, by two spaces. Specs first, the
  `98-output` transcripts holding a hint, the command line specs expecting one
  and the docs' samples showing one, then `DiagnosticText` and `AnswerText`.
- [ ] **Require order:** 00-sheet's 102 to 107, a single child given a source by
  each sheet, the last one read standing; two fills of a list merge, so a single
  child is `flag`'s counterpart.
  - `@target schema` adds `main: outer?;`, built by `main: auto;`, as an
    optional node waits for a target rule
  - each sheet's source rule gets a map twin on `main`, e.g. 102's
    `sheets/a-base.ctts`: `:root { main: first(select(parent)); }`, and
    `sheets/b-cleanup.ctts`: `:root { main: first(select(parent#later-wins)); }`
  - `inspect map` on `main` shows which source stands and the ones overridden,
    in order, as the tree can't, a built node's ID being generated; or `main:
    key(content());` puts the winner's ID in tree.yml
  - 102-later-sheet-wins: the later sheet's
  - 103-folder-glob: the folder's two in path order, the nested one not read
  - 104-nested-glob: the subfolder's before `z-last.ctts`'s, paths sorted as
    text
  - 105-required-once: `base.ctts`'s once, `cleanup.ctts`'s after it
  - 106-nested-require: `common.ctts`'s before `base.ctts`'s
  - 107-require-in-place: one before the require, `later.ctts`'s, one after it
- [ ] **Nested import:** 00-sheet/202-nested-import, a map rule in `main.ctts`
  beside its source rule, running on the two trees `sheets/data.ctts` imports;
  tree.yml shows what it builds.
- [ ] **Line comment:** 00-sheet/301-line-comment, its source rules' comments on
  map rules, `inspect map` showing each reason.
  - `:root { outers: select(parent); }` first, an outer per parent, as the
    loaded ones have no source
  - each commented source rule gets its twin selecting by the source's ID, e.g.
    `outer#commented { inners: select(> child); }`
  - new: the reason in `inspect map`'s answer
  - to settle: `parent#ordered !+10 // ...`, whose twin needs an order on a map
    rule, not built ([layer.md](lang/layer.md))
- [ ] **Names:** 00-sheet/401-names, its names on map rules, in selectors and as
  the attribute a map rule fills; tree.yml shows each hit.
  - `:root { outers: select(parent); }` first, an outer per parent
  - selectors: `outer#item2`, `outer#order\#line`, `outer#\.hidden`
  - attributes: the case's `@target schema` gives `h1-level3` and `any` to
    attributes a map rule fills, e.g. `h1-level3: inner*;`, `any: inner*;`, then
    `outer#item2 { h1-level3: select(> child); }` and `outer#item2 { any:
    select(> child); }`
  - to settle: the schema has both as strings today, which ctt: Target Rules'
    twin of this case wants
- [ ] **Backtick names:** 00-sheet/402-backtick-names, its backticked selectors
  on map rules, `inspect map` showing each as written.
  - `:root { outers: select(parent); }` first, an outer per parent
  - ``outer#`List<T>` `` hits, and ``outer#`orderline` !optional`` misses, case
    and all
  - new: `!optional` on a map rule
- [ ] **Syntax errors, rolled:** syntax errors roll between rule kinds, never
  repeated, each moved into an `@map` block:
  - 00-sheet/901-sheet-errors: one of its three rule syntax errors, so once
    Target Rules is in, each of the three sits in its own, `@source`, `@map` and
    `@target`
  - 00-sheet/902-unclosed-rule: its unclosed rule block an `@map` one
    (931-unclosed-comment's goes to `@target` with Target Rules,
    903-unclosed-string staying in its `@target schema`)
  - 00-sheet/941-invalid-names: some of `attribute-dashes.ctts`'s `--` rule
    lines

### To Plan (16)

- [ ] **Continue planning:** once the 00-sheet tasks are built, plan `01-tree`
  to `06-collection`, then `15-transformation`, ID cases first, the way 00-sheet
  was planned:
  - plan on Fable, set with `/model`; Opus builds the tasks
  - read every page in [lang/](lang/README.md) and the grammar in full first;
    pieces found by search mislead
  - go in corpus order, a group at a time, its page read beside its cases,
    section by section
  - per case: say what it checks, then work out its map counterpart before
    proposing; one case per message, a few lines and one small sample; a regular
    one is just added, and the talk stops only on what isn't
  - follow necessity: a case brings in only what it forces, and the first case
    forcing a thing holds it as a subtask, its Spec decisions before it
  - never skip a case for how the code is built: a behaviour is tested on map
    rules too
  - wherever a case has an `inspect source` entry, it gets an `inspect map` one
    on its map rules here, and an `inspect target` one with ctt: Target Rules
  - a case's source rule gets its map twin, an incidental one too
    (202-nested-import); a case with no rule has none (201-empty-glob)
  - a twin keeps its source rule's form: a rule selecting by ID twins as one
    selecting by the source's ID, `outer#x { ... }`, on outers a first `:root {
    outers: select(parent); }` builds, never as a `select()` holding the ID
  - where a behaviour needs one thing written twice, a single child node, not
    `remove()`
  - target rules left out wherever `auto` is implied; only the smallest target
    rule is built here
  - `03-attribute` to `06-collection` get their map counterparts in this item,
    each case its target twin with it, as the mappings live there: values and
    required attributes in `03`, child nodes in `04`, lists and hashes in `06`,
    their `inspect map` entries showing value and entry attachments
  - there, a syntax-only error rolls across `@source`, `@map` and `@target`, one
    parser reading it for all (`03-attribute/902-declaration-errors`); a
    behaviour is twinned, as on the target it runs through other code,
    attachments, `auto` and the build, `content`; a case on what the source
    alone holds, marks, refs and relations, has no counterpart, `05-cross-link`
    only in what a map rule reads of them
  - `15-transformation` too, after `06-collection`: it has no case yet, and its
    page is the depth-first build, so its cases are planned with Build order and
    Program per node below
  - ctt: Target Rules then takes the same range for its target counterparts, and
    ctt: Map and Target Cases starts at `07-rule`
  - a case the old list lacked gets its task; what belongs to a later item goes
    into that item
  - a planned task moves from here into its group's Tasks section, in the order
    it's built; decisions go into a Spec decisions subtask, no prose above the
    tasks; a choice the user didn't make is marked "to settle"

The target twins ctt: Target Schemas loaded get no source from a map rule, so
each case below sets up its target as it's planned: its map rules build beside
the loaded nodes, or on a list emptied for it.

- [ ] **ID cases:** 01-tree's 101-id, 102-ref-id, 103-generated-id,
  105-id-prefix, 106-shadow-id, 107-nested-generated-id and 108-shared-id-prefix
  gain their ID selectors on map rules, on the target trees ctt: Target Schemas
  set up, `inspect map` answering where the case asks.
- [ ] **Parent cases:** 01-tree's 201-parent and 202-inline-parent gain their
  parent selectors on map rules.
- [ ] **Target tree:** 01-tree's `3xx`, the Target tree section's map cases: a
  map rule attaching each target node to its source, a single child taking its
  parent's source, a list empty until a map rule fills it, and a node written in
  place merging by ID with what a map rule builds.
- [ ] **Parent only:** 01-tree/921-parent-only gains its parent selectors in an
  `@map` block, the same `unknown-attribute`.
- [ ] **Node lists:** 02-schema/101-node-lists gains a map rule filling its node
  list on the target twin.
- [ ] **Unknown node types:** 02-schema's 911-unknown-node-type,
  912-misspelled-node-type, 913-many-node-types, 931-own-defs and
  934-inline-short-name each gain a rule naming one in an `@map` block, the
  message listing the target schema's node types, not the source's.
- [ ] **Build order:** settle before Program per node whether each tier is a
  whole depth-first pass over the target, and where globals run. Today one list
  of steps runs sorted by `{key, sequence}` (compiler.cr:35), the key
  `Matrix#value(order, phase)` (layers/matrix.cr:76): tier, then phase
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
  its hits" (program.cr:46-60) becomes a method of its own, the flat and the
  depth-first loops calling it. Its traps:
  - `state.earlier`, which lets `attr()` read values as they were before the
    rule (attr.cr:112, content.cr:32), clears when the running rule and key
    change (program.cr:47-49), so going node by node would clear it at each
    node: key it by node, or clear it per rule and node
  - `Hits` records each step over all its hits (program.cr:53-57)
  - `history.snapshot` fires once per rule before its first step, for replayed
    misses (history.cr:61)
  - `History#reach` ranks (history.cr:44) and `OrderWarnings`' reads-later read
    the flat order
  - `index.candidates(step.rule)` matches each step over the whole tree
    (program.cr:52), which One automaton replaces
- [ ] **One automaton:** the build takes the shape the speed work needs
  ([speed.md](docs/speed.md)): selectors matched top-down through one automaton,
  each node's context state and key known on entering it, even before a cache
  uses them.
- [ ] **Map misses:** `inspect map --misses`: where a map rule's miss shows, as
  one attaches nothing to put its line under, settled in
  [inspect.md](docs/inspect.md#the-map) and its agent version first; a 98-output
  case's map transcript and data for it, and `make run`'s attribute show rolling
  onto it.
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
  for entries (functions/ending.cr:102); `Functions::Entry`, `Output::Entry`
  (output/answer.cr:35) and `each_entry`'s triple fold into it, so a map rule
  knows each value's position.
- [ ] **Use cases:** `80-locale`, `81-tabs` and `82-families` stay pending. Run
  each on the binary once this item's code is in, and bring what each still
  waits for up to date in [ROADMAP.md](ROADMAP.md). `80-locale` gains an
  `inspect map` entry on `texts`, its attachments to the `l` hash's entries.
- [ ] **CLI specs:** the command line's side, each with the task that changes
  it:
  - `tool/cli/spec/cli/inspect_spec.cr:103` now expects `inspect target`
    unsupported; `:112`, `inspect map` at a rule's location, stays unsupported
    until that's built, and `inspect map` still gets its own arguments spec
- [ ] **Docs:** what the pages and docs say isn't built, as each part's code
  lands:
  - the "Not built yet" warnings narrow: [target.md](lang/target.md) and
    [transformation.md](lang/transformation.md) (map rules, and of target rules
    `auto` and a key), [declaration.md](lang/declaration.md) and
    [function.md](lang/function.md) (what `content()` and `key()` read on the
    target, once a case forces them), [inspect.md](docs/inspect.md#the-map)
    (`inspect map`)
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
  (A-2026-11-26, B-2026-11-26-2). A-2026-11-26 read Clear at 15 ms against 8 and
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
planned the same way.

- in the cases below, a target rule finds a loaded node by the source its case's
  map rules attached (ctt: Map Rules); one no map rule reached has no source,
  and only its node type selects it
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
versions, melted into their cases as `00-sheet`'s to `06-collection`'s were,
whose rule versions ctt: Map Rules and ctt: Target Rules hold:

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
  settles its error); a map `remove(select(...))` shows in `inspect map` as an
  attachment taken out, `-`, its attach struck below its removal, as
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
