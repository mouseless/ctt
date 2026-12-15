# Plan

This week's items, in order. The rest is in [ROADMAP.md](ROADMAP.md).

**Pick up here:** ctt: Rules Go Live - I, planned on 2026-12-13: A label's
attributes.

## ctt: Rules Go Live - I

The coverage check's rules that ctt: Node Unions through ctt: Schema Blocks
freed run, tested with real runs. The sheets catch up here, before the next
items build on.

Read on 2026-12-13: the item's notes, [speed.md](docs/speed.md), the benches,
the coverage check's waits and the probes' pages. Freeing in a copy every rule
waiting for ctt: Schema Blocks or the pages alone, the twelve members load
clean, and the check fails twelve times, each a sheet's own error or question.
The first bench runs before any fix, so a later speed-up can't hide a drift.

### Sheet questions (13)

Each reported first, with its sample, then fixed as the user decides; its
rules stay commented until then.

- [ ] **A label's attributes:** `attr(... of attr(label))`, four times:
  `label` is a mark, not a node.
- [ ] **A data panel's remote data:** the schema gives `data` only to
  `publish` and `data-table`, so a data panel's text has no remote data, and
  both caching sheets wait on it.
- [ ] **A `Task`'s list:** `ux/list-is-data-table.ctts` reads a return type as
  is, where baked skips a `Task`, so ReportPageSample's tables don't build.
- [ ] **A row action's button:** no rule makes a table's row action, a
  composite's part, a button, and baked's own conventions fill no composite's
  parts.
- [ ] **TestPage:** `playground/override/domain/test-page.ctts` gave TestPage a
  route baked doesn't give it, so it waits whole: baked builds its page only in
  its own specs.
- [ ] **The slice's missing cases:** `model.json` has no case for 6 rules:
  RequireUser for `authorization/claim-based.ctts`, a required select without
  a default in a data panel, a disabled route, a numeric column, a flags enum
  of four or more, and a query action without a take.
- [ ] **A data container's actions:** no rule fills them, where baked's
  `DefaultThemeFeature.cs:530` edits them.
- [ ] **Writing from the members:** baked edits a component after reading its
  values, which a ctt rule never reads, so four waits are to be rewritten from
  the members: a page title's `localize-title`, a label without text, a
  select's option localization, a button with an icon, and
  `ux/labels-are-frozen.ctts`'s `data-key`.
- [ ] **A lone part:** baked's `+=` on an `IData` merges only from the second
  part, so a remote's query, or a nav link's params, with one part is that
  part alone; the sheets always give a `merged`.
- [ ] **A nav link's route:** baked's nav link reads `c.Type`'s route params
  in a property component; the sheet filters by the column's `[type.ui-route]`
  and reads the params from the nav link's source, the property's type, and
  which of the two baked's `c.Type` is wasn't read.
- [ ] **The index's header:** `menu-page:menu-route { header: page-title; }`
  in `theme/default.ctts` gives the index a header too, where baked's `Menu()`
  builds the index's page with its section alone.
- [ ] **A menu page's lone section:** baked builds one section when the whole
  sitemap, every route grouped by its section, holds one or none, where the
  sheet reads the menu route's own section groups,
  `:not(:has(> group[key="section"]))`, its filter and `filter-event` too.
- [ ] **A link's title:** `menu-page--section > filterable.ui-route` titles
  every link, where baked titles a `Filterable` only on a page with sections;
  the index's links, and a lone section's, have an empty title.

### Gaps

Each met above, reported first, a line each by harm; fixes as specs, then code.

- [ ] **Several selectors' short names:** in a rule of several selectors,
  `a, b { first: column; }`, a value's or a `select()`'s short name reads
  after every selector's types together; the pages don't say which wins.
- [ ] **An enum's and an inline type's short name:** a value whose name is
  both, as `enum(column)` beside `data-table--column`, reads as the node type.
- [ ] **A narrowed declaration:** the check judges a declaration against every
  type that has the attribute, whatever `:target-is()` or `:target-not()`
  narrows, so `:target-is(simple-page, tabbed-page) { title: page-title; }`
  and `*:target-not(data-table)::actions(...)` fail as a `type-mismatch`.
- [ ] **An empty list exported first:** the tree export writes a node's empty
  list before its other attributes, `{ "inputs": [], "label": ... }`.

### Bugs

- [ ] **A child node given again:** a node an earlier rule gives and a later
  one gives again keeps its primitives but loses the child nodes its own rules
  build. With `*:method !min { data: remote; }` before
  `table:method !min { data: remote; }`, `remote:method !min { path: "p";
  query: merged; }` gives the remote its `path` and no `query`. The coverage
  check's data tables lose their merged query to it, as a nav link's path did.
- [ ] **A `$ref` to a whole file:** `"common.json"` says "define common.json in
  this file".
- [ ] **A short name in `inspect`:** `inspect target 'data-table::columns >
  column'` matches nothing, where a rule reads that `column` as
  `data-table--column`.

### Improvements

- [ ] **A typed `auto { ... }`:** to discuss, on the user's word of 2026-12-15:
  on a union or a family, `auto { ... }` is a type mismatch and `request { ... }`
  builds without its defaults, so 84's request writes `method: auto;` inside;
  `request auto { ... }` would build the named type with its defaults.
- [ ] **A filtered declaration:** settled on the user's word of 2026-12-15:
  `reload(#item2): when { ... }` for `&::reload(#item2) { content: when { ... } }`,
  any selector in the parens, as `::x(...)` takes; a keyed entry,
  `reload: "item2" when`, was set aside, as a key adds on the source where
  here it'd only fill.
- [ ] **Target `:is()` and `:not()`:** on the user's word of 2026-12-14, a
  target selector's `:is()` and `:not()` read as the compound around them
  does, the type the target's and the rest the source's:
  `:target-is()` becomes `:is()` and `:target-not()` becomes `:not()`. What
  they are today, their whole argument read on the source, becomes
  `:source-is()` and `:source-not()`, and `:has()` becomes `:source-has()`.
  A target `:has()` isn't supported, as a target rule never reads the
  target. Pages, then cases, then code. Only these two carry `target-` today;
  `:source-type()`, `:source-family()` and `source-var()` carry `source-`
  already. `:target-is()` stands 40 times in the cases and `:target-not()` 22,
  the coverage sheets included; the target `:is()`, `:not()` and `:has()` to
  rename aren't counted yet. `source-type-on-source` says today to write a
  source type plainly inside a target's `:not()`; its words follow the rename.

### Probes

- [ ] **Gate and bug probes:** on what ctt: Build Relations through ctt: Schema
  Blocks built ([specific.md](.agents/specific.md#parking)); findings reported
  first, fixes as specs, then code, each a task on the user's yes.
- [ ] **Grammar probe:** a run on Opus, Sonnet and Haiku, the first since
  2026-12-12-7, its rows in the
  [grammar probe](misc/evals/grammar-probe/README.md).

### Closing

- [ ] **Agent docs:** what `.agents/` lost when the commit of 2026-12-06,
  "park", shortened it, read against its history and restored where it's still
  meant, as the task count, a task's bullets and parking were on 2026-12-14.
- [ ] **Functions legend:** [speed.md](docs/speed.md)'s Functions legend drops
  `with()` on nodes, gone since A-2026-12-06-3, and gains `insert()`.
- [ ] **Coverage at scale:** on the user's word of 2026-12-15, once the sheet
  questions above are fixed, the coverage sheets run on `model.json`'s types
  copied up to a large app's size, on a release build, against a 200 ms budget
  for the run; baked's .NET takes 2 to 3 s on one that size. A sample of
  1,000 types read every list's indices map rule at about 3.7 µs, paid by
  lists with no count too.
- [ ] **Final bench:** `make bench`, two runs, against the first: no fix above
  slower; its row and note in [speed.md](docs/speed.md), and its figures in
  the [README](README.md)'s Benchmarks, which on the user's word of
  2026-12-14 the last run overrides, wherever it ran; B-2026-12-14-2 is there
  now. The indices of `lang/specs/83-data/indices.ctts`, five nodes built on
  every source node, cost 133 ms per 10,000 nodes on B; built once on the root
  since 2026-12-14, on the user's word, a part reading them from there.
  - [ ] **Lookups by key:** fixed on 2026-12-14 for a locale's text by an exact
    key; these still scan, each for the user's word: a map rule's or a
    `:has()`'s entry by key, which needs its place in the list; `#x` not exact
    on a hash, each key named again; a child node by `> #x` in a `select()`,
    though the node keeps its children by key; `::x(#key)` on either tree; and a
    list rebuilt or filtered by its attachments, each found by a walk. Finding
    the locale still binds the computed ID on each one tested, 10% of the
    samples at three locales.
  - [ ] **A keyed child's cost:** on the user's word of 2026-12-14, for an
    improvement: a keyed child built on each of 20,000 items reads 24 ms on B,
    twice the commit of 2026-12-06, spread over each node's build. A lead: the
    attribute, a 288-byte record copied on every lookup by key, which loading a
    tree, at 1.5 times B-2026-12-05's, pays too.
  - [ ] **A rule's types, once:** on the user's word of 2026-12-15, measured
    first: the checks work out the node types a rule naming none may hit
    several times per declaration, a descendant's walking the schema each time;
    kept per selector after the first, if the load gains.

## ctt: Declared Errors

`@error "message";` in a rule's block ([rule.md](lang/rule.md#error)): every
node the rule matches fails the build with the message, code `declared-error`,
once every rule of its pass has run; for baked's build-time checks, such as a
GET action with a body.

### To plan w/ Fable

- refused today by `BlockParser` (`error_ahead?`); it frees
  `090-declaration-read`'s second line, the case going whole with ctt: JSON
  Values' line.
- "as its pass leaves it" ([rule.md](lang/rule.md#error)): the source pass is
  `Program#execute`, run by declaration; the target pass walks by node
  (`execute_by_node`), so its check runs after the whole walk. A map rule's
  `@error` isn't on the page.
- the rule matches as any does, so its misses, `no-hit` and `!allow` apply.
  How `inspect` shows it on the node it failed isn't in
  [inspect.md](docs/inspect.md).
- twinned on `@source` and `@target`, and in a node's `{ ... }` block.

## ctt: Locations in JSON

A value's error inside a schema or tree file points at its line and column, and
one inside a tree written in place at its `{` ([errors.md](lang/errors.md));
invalid JSON points at where it breaks, in a file or in place.

- a tree written in place points its errors at the first such tree's `{`, not
  its own: `05-cross-link/906-tree-ref-type`'s `related` is at line 27 and
  expects 16 until this item.
- a JSON object in a file or a tree is "a hash" in a `type-mismatch`, as in
  `'name' takes a string, not a hash`. The user finds it odd (2026-12-09):
  "an object" there is a gap for the user.

### To plan w/ Fable

- today a schema file's error carries its file alone, as `DefReader`'s
  `UnbuiltTypeError` does, and 12 expectation files hold `line: null`. A
  tree's dangling ref has a place already (`DanglingRefWarning.at` in
  `TreeInputs`): find what gives it before building another way.
- `TreeReader` reads the JSON into nodes once and keeps nothing, so a place
  per value costs load time and memory: the Trees row of
  [speed.md](docs/speed.md) before and after, in the plan.
- every tree error gains its place, ctt: Build Relations' `relation-conflict`
  and a tree's `wrong-node-type` among them. Those files' `line: null`
  change, each needing the user's go.
- an error inside `json()` points at its call, as a tree written in place points
  at its `{`: it gains its own place here.
- a schema file's errors, placeless, come in as raised: those read with the
  file first, then those of the declaring. `02-schema/935-schema-file-shapes`'
  `error.yml` lists `chosen`, `blended`, `loose` and `deep` after `held` for
  that; with places they sort by line, and go back to the file's order.

## ctt: Export Rules

A tree's export by rules ([export.md](lang/export.md#tree)): `file` per node,
its path made with `concat()` and `attr()`. `<options>` and `<tree-rules>` each
get a parser of their own, as two rules of [cttl.ebnf.md](lang/cttl.ebnf.md)
read each; `ExportParser` skips their blocks until then. Specced, built here:
`::x` writes what it holds, its key left out, a list as an array, a hash as an
object (export.md's File), `locale::texts` a locale's file.

### To plan w/ Fable

- refused today by `ExportParser`; it frees `130-export-read`'s three `tree {
  ... }` lines.
- a rule's `file:` path is a call on a node (`concat()`, `attr()`), so it
  takes the functions' `evaluate` and its checks as a declaration's value
  does.
- a ref or a relation to a node that lands in another file still writes its
  ref ID ([export.md](lang/export.md)); `TreeExport` caches a node's ref ID,
  which per-node files share.
- two exports naming one file: the tree read last wins today
  (`tool/cli/spec/cli/run_spec.cr`); with a file per node the same holds per
  path.

## ctt: Schema Exports

Schema exports, as [export.md](lang/export.md#schema) has them, families
included ([export.md](lang/export.md#type-key)).

- a case for two exports writing one file, the one read last winning
  ([export.md](lang/export.md)), as only these can write it differently
- a locale run reads the UI's schema as the app exports it: `80-locale`'s
  `locale/main.ctts` writes it again until then, and the coverage check gets
  its locale run here, on the user's word of 2026-12-14

### To plan w/ Fable

- refused today by `ExportParser`; it frees `130-export-read`'s four schema
  lines, the case going whole.
- it writes what `DefReader` reads, so the round trip is its check: `$Mark`,
  `$Ref` and `$Rel` with `$type`, `$role` and `$opposite`, nested names and
  defaults.
- a relation's far end: [export.md](lang/export.md) doesn't say whether the
  role and the way back are written as the far type's properties. Reading the
  file back must give one attribute, never a `role-conflict`. A gap for the
  user.
- families are included, ctt: Families being built before this one. A member
  requires its type key ([export.md](lang/export.md#type-key)). A gap for the
  user, found planning ctt: Families: the tree export gives a node no `"$type"`
  where its attribute names its type, as baked's `submit: button` does, and
  `button` is a member of `component`, so the tree fails the schema written
  beside it. The `"$type": { "const": "Text" }` the page writes is refused by
  the schema's own reader today, an `invalid-type` saying to write `enum`.
- a `json` attribute writes one of the three shapes `DefReader` reads: which,
  per dialect, isn't on [export.md](lang/export.md).

## ctt: Rules Go Live - II

The iteration's close, on what ctt: Rules Go Live - I left:

- the iteration's gate probes ([specific.md](.agents/specific.md#parking)), with
  bug probes beside them, on what ctt: Declared Errors through ctt: Schema
  Exports built, ctt: Rules Go Live - I having taken the items before;
  findings reported first, fixes as specs, then code
- the coverage check's rules that ctt: Declared Errors through ctt: Schema
  Exports freed, run uncommented as in ctt: Rules Go Live - I
- the grammar probe's cost, from 2026-12-07-4, where Haiku took 70 requests and
  94K output tokens against Opus's 25 and 22K, mostly in retries:
  - the selector page gains a far-end test,
    `type:has(::display -> [name="Name"])`, which Haiku reached after five
    tries
  - Run stats gain requests and output tokens per run, as Net misses the
    reasoning that drives price and time
  - an option for a shorter YAML answer from `inspect`, for later: text output
    is smaller but costs more to parse, so it stays YAML
- a bench run, `make bench`, its row and a note in [speed.md](docs/speed.md)
- "not supported" gone for good, the first release's end: no `not-supported`
  code, no `NotSupportedError` or unbuilt list in the code, no
  `cttt help unbuilt`, no "waits for" or "not supported yet" in the docs, agent
  pages, examples or probes; what's designed and still unbuilt either built or
  taken out of the spec. Later items are fixes and improvements only.

### To plan w/ Fable

- few rules wait for these four items: one `// waits for:` line names an
  `@error`, a GET action with a body in `theme/default.ctts`, and none an
  export. So this item is mostly its probes and its bench.
- the coverage folder has no `@export` yet: whether its sheets write the
  playground's files here or in ctt: UI Sheet Runs is open.
- the rules waiting for the API target (a Locate action, API parameters that
  aren't members) wait past this item too, for ctt: More Targets.

---

milestone: language implementation

---

## ctt: More Targets

UI is the first target schema; an API one (controllers, actions, parameters) and
a database one follow with no new mechanism, as the target is the sheet's own
node types and exports. The UI reads API facts through pipelined runs (decided
2026-11-23): the .NET run, baked's .NET tool with cttt in guest mode, exports
the enriched source schema and tree, and the API target for the REST code; the
UI run, baked's npm tool with cttt in guest mode, imports the source schema and
tree. baked's two passes, attribute conventions then the rest, both happen in
the .NET run: `!global min` stands in for the attribute pass while that pass
only builds, and should it ever need its own phases, the .NET side splits into
two runs too. Open:

- .NET-specific API details (binding, route constraints): plain attributes the
  generator interprets
- API values that aren't source nodes, the coverage check's former G11: an
  action's parameters hold entries no method parameter backs (LocateViaId's
  target id, `throwNotFound`, a locatable `child` renamed `childId`), built by
  source rules as source child nodes, which map rules then map, as the target
  never builds without a source

### To plan w/ Fable

- a run holds one source and one target (`TreeContainer`, `TreeName.all`), and
  the pipeline keeps it so: a target more is a run more. Whether the database
  target is a third run, or shares the .NET run's target schema with the API
  one, isn't decided. A gap for the user.
- ctt: Guest Mode is ROADMAP's, after this item. So the two runs here are two
  plain `cttt` runs, the second importing the first's files.
- the UI run reads what the .NET run wrote. So the round trip is this item's
  check: a source tree's marks, refs and relations by rule, exported and
  imported again, beside ctt: Schema Exports' schema.
- a custom attribute is never exported ([export.md](lang/export.md)). What the
  .NET run keeps in one doesn't reach the UI run.
- the coverage sheets hold REST facts as source attributes
  (`binding/rest.ctts`) and have no API target schema: it's written here. 9
  `// waits for:` lines name the API target, and one its parameter facts, the
  item's first rules.
- baked's KDL exports in the playground's `.baked/` check REST and data
  access ([README.md](misc/evals/baked-coverage/README.md#scope)): baked
  writes them from cttt's JSON, so this item's check is that JSON's content.
- `!global min` stands in for the attribute pass
  ([layer.md](lang/layer.md)): built, so no code is expected for it.

## ctt: UI Sheet Runs

The UI sheet tested with real runs, as for the source: the exports write the
playground's `*.page.json` and `locale.*.json` (baked's
`ui/playground/.baked/`), in baked's new shape, on the built `@export target
tree`.

- `lang/specs/80-locale` runs since 2026-12-14, out of `IGNORED_FIXTURES`; its
  locale run exports the whole tree, the file per locale commented out; here
  that goes live, the locale as baked writes it

### To plan w/ Fable

- the playground's `.baked/` holds `app.json`, `default.layout.json`,
  `locale.en.json` with 251 keys, and a `*.page.json` per page, some in
  folders (`entities/[id].page.json`). So the exports need a path per node
  with a folder in it, and files that aren't pages. `components.js` is
  baked's own.
- "baked's new shape" isn't in the baked checkout the coverage check reads,
  v1.10.1. Where it's written is a question for the user.
- `model.json` is a slice, so its pages are a few of the playground's. Either
  the slice grows to the full dump or the check compares only its pages. The
  full dump also gives [speed.md](docs/speed.md) its playground figure,
  guessed at 30 to 70 ms.
- the check is content, not shape
  ([README.md](misc/evals/baked-coverage/README.md#scope)), until the new
  shape is the one compared.

## ctt: Heavy Probe

The AI benchmark drafted in [misc/evals/README.md](misc/evals/README.md).

### To plan w/ Fable

Notes from the grammar probe's runs, not a plan:

- one run says little. Sonnet's B3 went 100%, 97%, 100% over 2026-12-08's
  three runs, its misses on lines no fix had touched. An arm's figure needs
  several runs before two arms are compared.
- an agent reads whatever it can reach. Each grammar probe transcript is
  checked for reads outside its run folder. Here each arm's folder holds only
  its own input: no sheet in the direct arm, no `.vue` in the rules one.
- cost is requests and output tokens, not net tokens: on 2026-12-07-4 Haiku
  took 70 requests and 94K output tokens against Opus's 25 and 22K, mostly in
  retries. ctt: Rules Go Live - II adds both to Run stats.
- what works for scoring: a reference built once, and a script comparing the
  baked JSON with it (`score/cmp.py`), by-hand keys only where no file says
  it. The rules arm scores that way on its `.page.json`. How the direct arm's
  `.vue` is compared with the same reference is the hard part.
- the agent pages are about 40K characters, near the draft's "about 10,000
  tokens to learn". The grammar probe's agents read `cttt --agent help`, while
  the draft's rules arm takes `docs/` and `lang/`.
- an agent finds a wrong value with `inspect --misses`, and its retries fall
  where a page names no code or no sample. The direct arm has no such tool, so
  time and requests per fix are worth a column.
- it needs ctt: UI Sheet Runs' exports, a backend that stays fixed, baked's
  playground being the one at hand, and the component library's own docs for
  the direct arm.
- ROADMAP's ctt: Skills names its second skill as this probe's "with cttt"
  arm, and ctt: Infer Schema From Tree may move up to right after it. Both
  are after this item today.

---

milestone: target specifics

---
