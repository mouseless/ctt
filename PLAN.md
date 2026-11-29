# Plan

This week's items, in order: the target tree, before the rest of
[ROADMAP.md](ROADMAP.md); the first is next, the rest planned when they start.

**Pick up here:** ctt: Target Rules, planned and settled: its first task,
00-sheet Tasks' Entry sheet, starting with Inspect out of the core, code only,
no spec. No grammar probe ran this session: it spawns agents, which wait for the
user's go.

## ctt: Target Rules

Target rules, `content` and `::x` ending a selector, as
[target.md](lang/target.md#target-rules) and
[declaration.md](lang/declaration.md#content) have them, on what ctt: Calls
built for the source.

ctt: Map Rules already built the smallest target rule: `@target` read, and `x:
auto;` or a key on an attribute's attachments, written or implied. Everything
else is this item's, but what [ROADMAP.md](ROADMAP.md) holds: a `node`, a family
and `missing-node-type` (ctt: Any Child Nodes), the positions and the other
selectors (ctt: Selectors), the text functions (ctt: Functions), export rules
and schema exports (ctt: Export Rules, ctt: Schema Exports). A page's sample
needing one of them is written in its case without it: a concrete node type for
a `node`, `attr(id)` for `title(attr(id))`.

A twin here is a case's source rules written again as target rules: the case's
schema again as `@target schema` where it has none, node types named the
target's way; `:root { built: select(parent); }` in `@map`, an outer per parent,
`auto` implied; the rules in `@target`, on `outer#x`, reading the source's ID;
tree.yml gains `target`, and an `inspect source` entry its `inspect target`
beside it. A "no map twin" NOTE stays, as it speaks of map rules. What no task
names is left to ctt: Map and Target Cases below, never added here; `80` to `82`
are kept up as the tasks land.

A task's sub-lines say how far each point is decided:

- `settled:` the user's decision, built as written
- `spec, first:` a page says otherwise today or says nothing: that one edit, as
  the settled line has it, opens the task's pages step; nothing else on the page
  changes
- `proposal:` what the decision implies but the user didn't say: asked, in a
  line, when the task starts, and built only after a yes
- `settle then:` a question left open on purpose, asked when the task starts

Each task carries what it changes elsewhere, with no task of its own: a
98-output case rolls onto `inspect target` where a target rule now gives what it
shows, a transcript beside the source's; the page's "Not built yet" warning and
`99-not-supported` lose what the task built; `lang/examples/` comments back in
what now runs, and [README.md](README.md)'s answers that now run are rerun.

### 00-sheet Tasks

- [ ] **Entry sheet:** 00-sheet/001-entry-sheet, the first `inspect target`
  case; its inspect.yml asks about the target's `Unchanged` node too, beside the
  source's and the map's.
  - [ ] **Inspect out of the core:** before `inspect target`, so it adds no
    fourth copy of the search and doesn't build on `Output::Question` sitting in
    `run/`, each behaviour unchanged, `make test` green: an inspection class
    taking a `Result` (the question's selector parsed, ref IDs, hints, the
    explainer), `Result` keeping tree, history, replay and checks; the question
    as plain data in `diagnostics/`, errors carrying the tree name; `History`'s
    miss snapshots and rank tables extracted for the replay only; and one
    `Search` in `selectors/` that `Program`, `Ending` and `Result#nodes` share.
    Each type it invents whose name or place the conventions don't settle is
    confirmed first.
  - [ ] **Inspect target:** target rules get their trace, per rule and node, as
    map rules have, and `inspect target` reads it: the answer of
    [inspect.md](docs/inspect.md#the-target), a node headed by its path and its
    source line, each attribute's lines newest first; `--misses`, a rule's
    `file:line:col`, `::x`, `*` and `--limit` as on the source and the map.
    - a target rule's selector reads the node's source and its path on the
      target, both final when asked, so its misses need no replay, as a map
      rule's don't; each traced rule keeps its kind, an answer weighing only its
      own
    - [inspect.md](docs/inspect.md)'s two "not built yet" notes go, and
      [agents/inspect.md](docs/agents/inspect.md) gains its target part, the
      answer as data; the usage line and `cttt help` follow
    - settled: `--id` follows `inspect map`: the ref ID is a source node's, the
      answer showing each target node attached to it;
      [inspect.md](docs/inspect.md#the-target) gains the line; a loaded node,
      with no source, is asked by its type
  - [ ] **Target layout:** with it, as the answer's text is built here: a
    98-output layout case for `inspect target`'s answer, as
    [inspect.md](docs/inspect.md#the-target) shows it, text, styled and every
    field of the data, numbered after the map's, `016`;
    98-output/014-custom-attribute gains its target transcript, an inherited
    custom attribute passed down the target tree.
  - [ ] **Error hints:** 98-output/901-error-hint: the target's
    `required-missing` and a target rule's `no-hit` gain their hints, `cttt
    inspect target ...`, as [errors.md](lang/errors.md#no-hit)'s table and
    [tool.md](docs/tool.md#output) have them.
    - settled: a target's `required-missing` hints by type and attribute,
      `cttt inspect target 'page::path' --misses`, a node with a source or
      none, the root's `':root::title'`; a target rule's `no-hit` at its rule,
      `cttt inspect target main.ctts:12:3 --misses`, as a map rule's
    - spec, first: [tool.md](docs/tool.md#output)'s sample hint,
      `'page#order::path'`, becomes `'page::path'`, and
      [errors.md](lang/errors.md#required-missing)'s target lines gain theirs
  - [ ] **Make run:** `make run`'s menu gains a target show, merged into the
    inspect submenu's map one where one command covers both
    ([specific.md](.agents/specific.md)).
- [ ] **Require:** 00-sheet/101-require: `inspect target` asked about one of
  `base.ctts`'s target rules, showing its file, `base.ctts`.
- [ ] **Require order:** 00-sheet's 102 to 107, a target rule in each sheet
  beside its source rule, giving `flag` to the node `main` holds, by its
  source's ID; `:root { main: auto; }` stays.
  - 102-later-sheet-wins: both sheets' rules on the same node, `inspect target`
    showing the later sheet's winning and the earlier struck
  - 103-folder-glob: tree.yml showing the folder's two ran in path order and the
    nested one didn't
  - 104-nested-glob: the subfolder's ran before `z-last.ctts`'s, paths sorted as
    text
  - 105-required-once: one in `base.ctts` and one in `cleanup.ctts`, base's
    running once
  - 106-nested-require: one in `common.ctts` and one in `base.ctts`, common's
    before base's
  - 107-require-in-place: one before the require, one in `later.ctts` and one
    after it, the sheet applied where its require stands
  - settled: where a tree can't tell two orders apart, both rules giving one
    value, each sheet gives its own text to a `from: string?` the case's
    `@target schema` adds, as 101's `base.ctts` does
- [ ] **Line comment:** 00-sheet/301-line-comment: each commented source rule
  gets its target twin, `outer#commented { flag: true; }` and the rest, the
  comments above them, `inspect target` showing each reason; `parent#ordered
  !+10`'s twin carries its order, as target rules take one
  (14-layer/001-later-tier-wins).
- [ ] **Names:** 00-sheet/401-names: its names on target rules, digits, `any`
  and escapes, in selectors (`outer#item2`, `outer#order\#line`,
  `outer#\.hidden`) and as the attributes a target rule gives, `h1-level3` and
  `any`, strings in the case's `@target schema`; tree.yml shows each hit.
- [ ] **Backtick names:** 00-sheet/402-backtick-names: its backticked selectors
  on target rules, ``outer#`List<T>` `` hitting and ``outer#`orderline`
  !optional`` missing, `inspect target` showing each as written.
- [ ] **Syntax errors, rolled:** no twin per rule kind, one parser reading them
  all; each moves into an `@target` block:
  - 00-sheet/901-sheet-errors: another of its three rule syntax errors, so the
    three sit in `@source`, `@map` and `@target`, one each
  - 00-sheet/931-unclosed-comment: its unclosed rule block an `@target` one, so
    902, 903 and 931 roll across `@map`, `@target schema` and `@target`
  - 00-sheet/941-invalid-names: some of `attribute-dashes.ctts`'s `--` rule
    lines, so its rule lines roll across `@source`, `@map` and `@target`

### 01-tree Tasks

- [ ] **ID cases:** 01-tree's 101-id, 102-ref-id, 103-generated-id,
  105-id-prefix, 106-shadow-id, 107-nested-generated-id and
  108-shared-id-prefix: their ID selectors on target rules, on the nodes each
  case's map rules build, a selector reading the source's ID, generated ones by
  prefix too; `inspect target` answers where the case asks `inspect source`.
  - settled: 104-missing-id, 109-generated-id-clash and 401-merging get nothing,
    no rule and no `inspect target`: they show a tree's load, the same code for
    both trees, which their source entries prove
- [ ] **Parent cases:** 01-tree's 201-parent and 202-inline-parent: their parent
  selectors on target rules, each reading the source's parent,
  `inner[parent#x]`, never the target's.
- [ ] **Target tree:** 01-tree's `3xx`, [tree.md](lang/tree.md#target-tree)'s
  section: in 302-built-on-source, a target rule's selectors and `attr()`
  reading a node's source, `#x` included, never the target node, one holding the
  attribute itself too; and a node written in place, with no source, never
  matched by a selector testing one, its type alone selecting it.
- [ ] **ID edited:** 01-tree/911-id-edited: a target rule giving a node its ID,
  `id-edited`; and 16-config/904-source-id-edited, one giving the attribute
  `target-id` names.
- [ ] **Parent only:** 01-tree/921-parent-only: its source lines again in an
  `@target` block, the declaration naming the parent too, the same
  `unknown-attribute`s.

### 02-schema Tasks

- [ ] **Schema cases:** 02-schema's 001 to 004, 101, 102 and 301 to 303: their
  rules as target rules on the target twins, giving what the target schema
  declares; 301-node-types' `inspect target` shows a node's type, as the
  source's answer does. 303-inline-same-name keeps its NOTE and gets none.
- [ ] **Unknown node types:** 02-schema's 911, 912, 913, 931-own-defs and
  934-inline-short-name: a rule naming one in an `@target` block, the message
  listing the target schema's node types, not the source's.

### 03-attribute Tasks

- [ ] **Values:** 03-attribute's 005-values and 006-default, the first
  target-rule twins of a case with no target yet: text, numbers, booleans and
  `none` given by a target rule; a built node starting with its type's defaults,
  until a target rule changes one.
- [ ] **Required later:** 03-attribute/002-required-later on target rules: a
  later rule gives a required attribute's value, and `auto` asks for one a later
  rule answers, per node.
- [ ] **Empty:** 03-attribute/009-empty on target rules: `empty` gives each type
  its empty value, a rule naming no type each node's own.
  - its list lines too, `aliases: empty;`, `codes: none;` then `auto`, a target
    rule giving a list with no attachment as a source rule does
- [ ] **Too many values:** 03-attribute/904-too-many-values on target rules:
  several values on a single attribute fail per node, as the rule runs.

### 04-extension Tasks

- [ ] **Single child node:** 04-extension's 101-child-node, 104-child-node-id,
  105-nested-child-nodes, 107-block-phases, 111-empty-child-node,
  113-renew-keeps-rules and 114-required-given-later on target rules: a block
  builds, renews or clears a single child node, a key gives its ID, a block's
  own blocks build below it, it builds then configures, `empty`, `{}` or a type
  name gives an empty one, and a later rule fills what a block or `auto` left
  out.
  - no attachment here: a child a block builds takes its parent's source
    ([tree.md](lang/tree.md#target-tree)), so a rule on it reads that source;
    one on an attachment is 11-target's
  - 101's and 107's `inspect source` entries get their `inspect target` ones
- [ ] **Block errors:** 04-extension/912-block-errors on target rules, as they
  fail when the rule runs: a required attribute a block leaves out, two blocks
  on a single child, a key another attribute's child holds.

### 06-collection Tasks

- [ ] **Value lists and hashes:** 06-collection/001-values on target rules:
  lists and hashes start from their defaults, rules replace a list, `append()`
  adds, entries add or renew a key.
  - settled: a target rule gives a list or a hash of values its items directly,
    as on the source, while no map rule gave it attachments; most target lists
    are given so
  - spec, first: [target.md](lang/target.md#map-rules)'s "a list or a hash,
    which nothing else gives items" and
    [transformation.md](lang/transformation.md#child-nodes)'s row for a list or
    hash of primitives say otherwise today
- [ ] **Child node lists:** 06-collection's 020-child-nodes and
  023-child-node-values on target rules, with no attachment: keyed child nodes
  add or renew, rules selecting them edit them, and `auto`, `empty` and `none`
  work on child node lists and hashes; 020's `remove(select(...))` lines get
  none, a target rule never taking it.
- [ ] **Child node inspect:** 06-collection/022-child-node-inspect: its two
  `::path` entries, edits to a primitive, asked of the target, `inspect target`
  showing each item's edits.

### 11-target Tasks (11)

- [ ] **Source reads:** a target rule's calls are checked on the source schema,
  as a map rule's are: `attr()` of an attribute only the source declares, its
  fallback and `of`, and `select()` naming source types, from the node's source,
  `:root` from the source's root, on a node with none too. New case
  11-target/201-source-reads, the first of the Target rules section's `2xx`.
  - today a target rule's `attr(name)` fails on the target's node type, `page
    has no attribute 'name'`, and `select(:root prop)` on its node types
  - settled: an attribute no source node type declares fails as a selector's
    does there, `unknown-attribute`, "no source node type has an attribute
    'nmae'"; [errors.md](lang/errors.md#unknown-attribute) gains the `attr()`,
    spec first, its line in 921
- [ ] **Source type:** `:source-type(x)` and its short form `:x`, a target node
  whose source is of that type ([selector.md](lang/selector.md#on-a-target)),
  on a map rule's and a target rule's node and inside `::x(...)`:
  `outer:parent`, `::actions(:method.initializer)`; the language's own
  pseudo-extensions win the short form, so `:root` stays the root. Its lines in
  11-target/201, one inside `::x(...)` added to 102 once Content on attachments
  builds that, and 99-not-supported's 080-selector-read and 081-selector-check
  lose theirs.
  - with it, a map or target selector's `.x` and `[x]` are checked on that type
    rather than on every source type, so 01-tree/921-parent-only's
    `core[parent]` fails before the run, as ctt: Selectors had it
  - a source node, `select()` included, taking one stays
    [`source-type-on-source`](lang/errors.md#source-type-on-source), built
- [ ] **Content on attachments:** `content` and `content()` on the target
  ([declaration.md](lang/declaration.md#content),
  [function.md](lang/function.md#content)): a rule ending on `::x` fills each of
  the attribute's attachments, `content()` reading what that attachment's source
  holds, a value, a node or a hash entry. 11-target/102-values gains its target
  rules: `:root::names { content: content(); }` written out, where `auto` was
  implied; a value of another type given, `::sizes { content: 1; }`; a target
  hash keyed by `content: key(content()) content();`.
  - today the compiler rewrites `::x { content: v; }` into `x: v;` for every
    tree (`Compiler#placed`), and a value step runs once per node, not per
    attachment
  - settled: `::x(...)` is built here, picking the attachments whose source
    passes its subtype selectors, those built today, `.x`, `#x` and `[x]`, so
    `::labels(.label) { content: ...; }` fills some and `::labels` all, and
    `:x` with Source type below; the positions inside it wait for ctt:
    Selectors ([selector.md](lang/selector.md#pseudo-nodes))
  - settled: on the source too, `class::keys(.public) -> property`, keeping the
    items that pass, without descending; its lines in
    08-selector/011-attribute-step, and
    99-not-supported/080-selector-read loses its `::x(...)` one
  - settled: `x: value;` fills every attachment too, one value each, as
    `::x { content: value; }` does, a hash's entry alike
- [ ] **Hashes:** 11-target/103-hashes gains its target rules
  ([target.md](lang/target.md#hashes)): a row built on an entry reads its value,
  `row { text: content(); }`, and its key, `key(content())`; nodes given to a
  hash get each its key and value, `page::labels { content: attr(id) attr(text);
  }`, `value(content())` the long form.
  - settled: `> #key` after a target hash finds an entry by its attachment's
    source, never the entry's own key, as every subtype selector on a target
    reads the source; [selector.md](lang/selector.md#on-a-target) gains it,
    spec first, a line in 103
  - proposal: an entry given directly has no attachment, so no `#key` finds it,
    as no `#x` finds a loaded node
  - settle then: whether a target hash no rule added a key for, a language with
    no text, is written `{}` or left out
    ([examples](lang/examples/README.md#locale)), handed over by ctt: Mapped
    Values, the rest of which ctt: Map Rules built
- [ ] **Blocks on attachments:** a target rule building what a node type's
  attachment holds, where `auto` was implied: a block, a key, a type name on a
  single attribute's attachment and on a list's, the node attached to its
  anchor, so rules below read that source.
  - settled: on a list's attachments a block or a type name builds a node on
    each, as [target.md](lang/target.md#map-rules) has `page-title { actions:
    ... }` fill every attachment
- [ ] **Auto:** 11-target/104-auto against [target.md](lang/target.md#auto)'s
  table, each row given by a target rule's `auto` and implied: a node from a
  node, from an entry, keyed by its key, from a value, the value unplaced; a
  value from a value of its type, keyed by itself in a hash; a value from
  anything else, nothing. The rows 102 to 104 lack are added, and `auto` on an
  attribute with no attachments works as on the source, as 104's `spare` shows.
- [ ] **Target rules:** [target.md](lang/target.md#target-rules)'s section, new
  case 11-target/202-target-rules: a path reads from the outside in,
  `outer::panel > *` the outer's own attribute, `outer ::panel`, with a space,
  any `::panel` below it, one not starting at `:root` matching anywhere; a rule
  reaching a node hits what's there however it got there, loaded, built on an
  attachment or by another rule's block, whenever it's built; a type name before
  a block on a concrete attribute.
  - the sample's `data-table::columns(.label) data-table--column` runs as
    written, `::x(...)` built with Content on attachments and an inline type
    coming from a schema file's nested `$defs`
  - its `page-title::actions(:method.initializer)` runs too, with Source type
- [ ] **Fill outside map:** `fill-outside-map` for a target rule giving found
  nodes to an attribute owning child nodes, a `select()`'s, an `attr()`'s or a
  `content()`'s, checked before the run, as ctt: Calls' source ones are
  (10-function's 913, 916 and 931); its lines in a new
  11-target/921-target-check-errors.
- [ ] **Remove in a target rule:** a target rule's `remove(select(...))` fails
  before the run, `fill-outside-map`, as it goes in a map rule, where the list
  holds what `select()` gives; its line in 921.
  - settled: the code; [errors.md](lang/errors.md#fill-outside-map) and
    [function.md](lang/function.md#remove) gain it, spec first
  - proposal: `remove("text")` on a list of values works as on the source while
    the list holds no attachment, and fails with the same error when it does, as
    giving it several values does
- [ ] **Target errors:** what else a target rule alone gets wrong, 921 for
  what's checked and a new 11-target/922-target-run-errors for what the run
  finds: a key on a node type declaring no ID, `generated-id`, unless 912 holds
  it for a target rule already; an attachment's value of the wrong type,
  `type-mismatch`, through `content()` too; a value's attachment no rule fills
  stays 912's.
  - settled: several values, `sizes: 5, 10;`, or several entries given to a
    list or a hash of values holding attachments fail as the rule runs,
    `fill-outside-map`, per node, as a map rule fills it; its message comes
    with the build, and [errors.md](lang/errors.md#fill-outside-map) gains the
    case, spec first
- [ ] **Step kinds:** only if this item's new step kinds turn out awkward to
  add, each behaviour unchanged:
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

### 13-export Tasks

- [ ] **Target tree export:** the target tree's export by path
  ([export.md](lang/export.md#tree)), `@export target tree "pages.json";`,
  written as the source's is: the tree every `tree.yml` already reads, so the
  parser, the export plan and the command line are what's new.
  - 00-sheet/001-entry-sheet: `@export target {}` read, its warning gone, and
    `base.ctts`'s commented `@export target tree` back, beside the source's
  - two exports naming one file, a source and a target one: the one read last
    wins ([export.md](lang/export.md)), checked in
    `tool/cli/spec/cli/run_spec.cr`, as only the command line sees written files
- [ ] **Not supported:** 99-not-supported/110-target-read goes whole: its path
  line is built, and its `tree { ... }` rules and its `schema` line join
  130-export-read as errors, beside the source's, waiting for ctt: Export Rules
  and ctt: Schema Exports as they do.
  - settled: they're [export.md](lang/export.md)'s now, not
    [target.md](lang/target.md)'s; export.md's warning says so for both trees,
    spec first

### 15-transformation Tasks

- [ ] **A primitive:** [transformation.md](lang/transformation.md#a-primitive)'s
  section, the one target-rule section left here: never built, configured by
  target rules once the node's children are done. 201-depth-first gives each
  page, table and column its `name` so already; it's checked against the section
  and gains a line only where one is missing.

### Closing (8)

- [ ] **Baked coverage:** the coverage sheets' target rules go live where they
  now run, each `// waits for:` line narrowed to what still waits.
- [ ] **Agent docs gap:** target rules in `cttt help language` as built, and
  `unbuilt` narrowed, as for map rules.
- [ ] **Gate probes:** the iteration's gate per
  [specific.md](.agents/specific.md)'s Parking, read-only agent probes, each on
  a few groups of pages in [lang/](lang/README.md) and their cases in
  `lang/specs/`, with bug probes beside them; findings checked first, fixes
  after, as specs, then code.
- [ ] **Target rule values seen:** an agent can't see a target rule's value, as
  `inspect target` and the target's export aren't built; the grammar probe's C
  asks for one once they are (2026-11-28)
- [ ] **Grammar probe:** a run per [its
  README](misc/evals/grammar-probe/README.md), on Opus, Sonnet and Haiku, its
  tasks reaching target rules and `inspect target`; its gaps proposed for this
  item, its answer key brought up to date.
- [ ] **Target benches:** benches with target rules building values and nodes
  on attachments; Bench run then takes their rows.
- [ ] **Bench run:** `make bench`, every bench, its row and a note in
  [speed.md](docs/speed.md) against the last full run on its machine.
- [ ] **Target profiling:** the first profile of the target build, as
  `target_bench.cr` is new: where its 1.3 to 1.8 µs a node goes on 10,000 types
  (A-2026-11-28), `auto` implied against target rules giving values; `perf`
  can't record in the sandbox (`perf_event_paranoid`), so timers wrapped around
  the steps by `previous_def` in a copy under `tool/.tmp`, or a run the user
  starts.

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
- what ctt: Target Rules left of `00-sheet` to `06-collection`, a target line or
  twin where a case has only its map one, rolled where one checker reads every
  rule kind: 00-sheet/202, 01-tree/002, 03-attribute's 001, 003, 004, 007, 902,
  903 and 905, 04-extension's 002, 102, 103, 106 and 913, 05-cross-link's reads
  of refs, 06-collection's 021, 901 and 902; `15-transformation`'s required and
  loaded nodes under target rules, and a tier and `!global` on them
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
