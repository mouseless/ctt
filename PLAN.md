# Plan

This week's items, in order. The rest is in [ROADMAP.md](ROADMAP.md).

**Pick up here:** ctt: Rules Go Live - II, planned on 2026-12-22: from File per
locale.

## ctt: Rules Go Live - II

The iteration's close, on what ctt: Rules Go Live - I left.

Read on 2026-12-22: the item's notes, the coverage check's waits, the pages'
warnings, the code's `not-supported` paths and the probes' pages. No coverage
rule waits for ctt: Declared Errors through ctt: Schema Exports. The one wait
left names the API target, ctt: More Targets'. The file per locale, noted as
waiting for ctt: Export Rules, runs in a copy of `80-locale`.

### Coverage

- [ ] **File per locale:** the export rule writing `locale.*.json`, live in
  `80-locale`'s locale run and the coverage check's, their notes on ctt: Export
  Rules gone, and [examples/README.md](lang/examples/README.md)'s line on
  Locale's export with them, on the user's word of 2026-12-22.

### Code Coverage

- [ ] **Enum in a custom attribute:** `--x: enum("low")` fails as the rules are
  checked, as [enum.md](lang/functions/enum.md) says. That check is missing,
  and `AsEnum#converted` is reached only through it.
- [ ] **Hash entry miss:** a selector other than `#x`, `:is()` or `:not()`
  failing on a node built from a hash entry. In `103-hashes`, a
  `row[id="greeting"]` rule took `row#greeting`'s miss away. Covered again or
  removed.
- [ ] **Shifted keyed items:** `KeyedChildren`'s re-scan when a list's items
  shift within one declaration. No mutation found shifts them, so covered by
  one that does or removed.
- [ ] **Untraced lines:** each traced, then covered or removed: run's
  `fill-outside-map` as the rules run, run's `auto` block on a node already
  built, and parse's editing call inside `sort()`'s or `move()`'s arguments
  (`functions/reordering.cr`).

### Probes

- [ ] **Gate and bug probes:** on what ctt: Declared Errors through ctt: Schema
  Exports built ([specific.md](.agents/specific.md#parking)): the groups
  `01-tree`, `02-schema`, `06-collection`, `07-rule`, `13-export`, `14-layer`,
  `75-export-import-combinations`, `80-locale` and `98-output`, and the pages
  they touched. Findings reported first, fixes as specs, then code, each a task
  on the user's yes.

### Probe Cost

- [ ] **Far-end test:** the selector page gains
  `type:has(::display -> [name="Name"])`, which Haiku reached after five tries
  on 2026-12-07-4.
- [ ] **Cost columns:** Run stats gain requests and output tokens per run, as
  Net misses the reasoning that drives price and time.

### Bench

- [ ] **Bench:** `make bench`, its rows in [speed.md](docs/speed.md).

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
  file per locale goes live in ctt: Rules Go Live - II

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
