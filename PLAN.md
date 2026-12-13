# Plan

This week's items, in order. The rest is in [ROADMAP.md](ROADMAP.md).

**Pick up here:** ctt: Rules Go Live - I, planned on 2026-12-13: Bench rows.

## ctt: Rules Go Live - I

The coverage check's rules that ctt: Node Unions through ctt: Schema Blocks
freed run, tested with real runs. The sheets catch up here, before the next
items build on.

Read on 2026-12-13: the item's notes, [speed.md](docs/speed.md), the benches,
the coverage check's waits and the probes' pages. Freeing in a copy every rule
waiting for ctt: Schema Blocks or the pages alone, the twelve members load
clean, and the check fails twelve times, each a sheet's own error or question.
The first bench runs before any fix, so a later speed-up can't hide a drift.

### Bench

- [ ] **Bench rows:** a row for each shape no bench has: a map rule attaching
  thousands of values to a `string | child*` list, call-given keys by the
  thousand, as `split(...) label`, a position selector over a long item list,
  a `mark | string` call on many nodes, single and listed, `inspect` on a long
  split list, a `select` of a long mixed list of deep nodes, and a relation's
  role taken back from a node thousands of refs reach.
- [ ] **First bench:** `make bench`, two runs, before any fix; its row and a
  note in [speed.md](docs/speed.md), the machine named.
  - `inspect source 'method'`: B's 9 ms against 3, and A's 4 or 10 to 12 at any
    commit since A-2026-11-30-2, traced
  - the rows above read against what ctt: Node Unions and ctt: Any Child Nodes
    made linear without timing; a fix only where one shows, each its own task
  - Compile against B-2026-12-05's: `ShortNames` now rewrites every rule once,
    splitting and joining names per type selector and value, even in a schema
    with no inline type

### Coverage

- [ ] **Components:** `components.ctts` uncommented whole, its twelve members
  among them `data-table` with its `column`.
- [ ] **Sheet fixes:** the freed rules' own errors, fixed in their sheets:
  - `theme/default.ctts`: `#title-403` and its kin take backticks, as a word
    never starts with a digit; `page page-title` is `*page page-title`
  - `playground/theme/custom.ctts:90` names `error-infos` as a node type
- [ ] **Freed rules:** every rule waiting for ctt: Schema Blocks or the pages
  alone uncommented in
  [misc/evals/baked-coverage/](misc/evals/baked-coverage/README.md), each
  hitting a node of its `model.json`, `tree.yml` extended. A wait naming
  another item too is narrowed to it: `ux/data-table-defaults.ctts:87`,
  `ux/labels-are-frozen.ctts:15`, `theme/default.ctts:182`, and the 15
  waiting for where the `l` texts live.
- [ ] **Sheet questions:** reported first, each with its sample, then fixed as
  the user decides; the rule stays commented, its wait naming the question,
  until then:
  - `*::actions(.ui-action) { content: button; }` reaches `data-table`'s
    `actions`, a `data-table--column?`
  - a page's `title: page-title`, where every page's `title` is
    `string | data`
  - `attr(... of attr(label))`, four times: `label` is a mark, not a node
  - `app { error: error-page }`: `error` takes a `component`, not a page
  - `error-infos: "403" { ... }`: `error-info` declares no ID, as the three
    sheet questions below

### Gaps

- [ ] **Gaps met:** the gaps between a rule and its page met above, reported
  first, a line each by harm; fixes as specs, then code, each a task on the
  user's yes. Already met, from ctt: Schema Blocks:
  - a rule of several selectors, `a, b { first: column; }`: a value's or a
    `select()`'s short name reads after every selector's types together; the
    pages don't say which wins
  - a value whose name is both an enum's and an inline type's short name, as
    `enum(column)` beside `data-table--column`, reads as the node type
  - a bug: a `$ref` to a whole file, `"common.json"`, says "define common.json
    in this file"

### Probes

- [ ] **Gate and bug probes:** on what ctt: Build Relations through ctt: Schema
  Blocks built ([specific.md](.agents/specific.md#parking)); findings reported
  first, fixes as specs, then code, each a task on the user's yes.
- [ ] **Grammar probe:** a run on Opus, Sonnet and Haiku, the first since
  2026-12-12-7, its rows in the
  [grammar probe](misc/evals/grammar-probe/README.md).

### Closing

- [ ] **Final bench:** `make bench`, two runs, against the first: no fix above
  slower; its row and note in [speed.md](docs/speed.md).

### Notes

No tasks: what the read on 2026-12-13 found.

- `layout#default`, in `theme/default.ctts`, gives `side-menu` and `header`,
  which `modal-layout` lacks: it takes `!allow-unknown-attribute`, or names
  `default-layout`. Found planning ctt: Families.
- 8 waits name the API target and stay until ctt: More Targets. `TestPage` and
  `RequireUser` wait for `model.json` to grow.
- three sheet questions, from reading the waits on 2026-12-13: a key on a
  member declaring no ID (`"login" login-page`, `"default" default-layout`,
  `"back"` on `alias`, enum data's `label` and `remote`), a map rule filling
  `inline`'s `value`, an `any`, and an input's `default` from a JSON
  `default-value`.
- the playground's pages are what a rule is read against, baked's
  `ui/playground/.baked/`. `model.json` is a slice, so `tree.yml` grows by what
  the slice builds.
- the check here is `cttt check` alone: a freed rule's run, and what it builds,
  wasn't tried.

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
  (`binding/rest.ctts`) and have no API target schema: it's written here. 8
  `// waits for:` lines name the API target, the item's first rules.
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

- make `lang/specs/80-locale` pass, the locale as baked writes it, and take it
  out of `IGNORED_FIXTURES`: the last item it needs
- settle where the `l` texts live. Baked gives a text only where it builds the
  component. The coverage sheets give them on the source, to every member, so
  111 of 144 aren't in `locale.en.json`. A source rule can't see the target. So
  either target rules give them on the component node, or the locale export
  takes only the texts a built component reads. No new syntax either way. Two
  more wait on the same: `ux/data-table-defaults.ctts` renames an action's
  event, and baked does it only in a table's actions.
  `ux/actions-as-buttons.ctts` gives a `back` alias, for a form page's title
  only.

### To plan w/ Fable

- `80-locale` stops today at its `@export target tree { ... }`, ctt: Export
  Rules'. With that line out it stops at `#(content())` in the rule ending at
  `locale::texts`: `'#(...)' takes a string, not a node`. A bug or a page gap,
  to read first.
- 16 commented rules wait for where the `l` texts live, "as baked gives a text
  only with its component". They go live with what's settled.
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
