# Plan

This week's items, in order. The rest is in [ROADMAP.md](ROADMAP.md).

**Pick up here:** ctt: Rules Go Live - II, the settled findings of the gate and
bug probes, one by one.

## ctt: Rules Go Live - II

The iteration's close, on what ctt: Rules Go Live - I left.

Read on 2026-12-22: the item's notes, the coverage check's waits, the pages'
warnings, the code's `not-supported` paths and the probes' pages. No coverage
rule waits for ctt: Declared Errors through ctt: Schema Exports. The one wait
left names the API target, ctt: More Targets'.

### Probes

- [ ] **Gate probe:** a second run read the whole corpus. Its 16 findings are
  settled with the user, none built yet. Each starts with a failing case.
  - [x] **select(::x) loses a list.** On a list that may hold texts and nodes,
    it gives nothing in a source or target rule. It gives every item in order,
    as attr(x) does, with the same warning.
  - [x] **List functions lose texts.** On a list holding texts and nodes, nth,
    distinct, without and to-sorted see the nodes alone. They work on every
    item, as first and last do.
  - [x] **Removing a hash's entry.** In a map rule, removing one entry also
    takes the others with the same value. It goes by the key. On a list it
    stays by value.
  - [x] **attr() in a map rule.** It's accepted, and silently attaches nothing
    from a list of texts. It's refused, content() and current() too, except
    inside select() or as a sort key.
  - [x] **A node in a text function.** upper, concat, join and the like
    silently drop a node read from an attribute that may hold a text or a node.
    They warn, then fail on the node, as a plain read does. The coverage sheets
    run first, to see whether any starts to warn.
  - [x] **A list where one value goes.** In replace, replace-all, split and
    join, a list's items spill into the next argument or are ignored. A list of
    one gives its item, a longer one fails.
  - [x] **range() and nth() with a list.** They refuse a list of one number.
    The same rule as above, and a node fails.
  - [x] **Sort keys with no order.** Sorting by a boolean or a node does
    nothing and says nothing. It fails, and the sort pages say so.
  - [x] **A JSON array as a list.** first, last, nth, distinct, without, with
    and to-sorted take a single json value holding an array. They refuse it.
  - [x] **A value held twice.** move and insert see only the first copy of a
    written value. They see every copy, as remove does.
  - [x] **Two missing refs.** Comparing two refs that are both missing doesn't
    match, though two missing numbers do. It matches. One existing case gains
    two lines.
  - [x] **A type in nth-child's "of".** On a target it never matches. The
    source's type is written `:child` there, as in `:is()`, and a bare type is
    refused. The selector page gains a sentence.
  - [x] **A warning no rule can allow.** A bare name compared with an attribute
    that's an enum on one type and a text on another warns as unquoted text. It
    becomes a type mismatch, which a rule can allow. One existing case changes.
  - [x] **empty on marks in inspect.** It shows as a removal. It shows as an
    edit, as on any list. Two existing cases change.
  - [x] **var() in a map rule.** One page says it can't be read there, another
    says it can. It can. Only pages change.
  - [x] **A missing case.** attr() reads what its own rule wrote earlier, across
    an order or a nested rule. The code is right, and it only gets a case.
- [ ] **Bug probe:** it ran three rounds and fixed 20 bugs. What's left is
  settled with the user:
  - [x] **Dropping one entry by a filter.** `parent::texts(#k)` given none drops
    the whole hash. It drops only the entry it picks, as on a list.
  - [x] **The same ID inside and outside a file.** A placed file's ref takes an
    inner node of that ID, even one it can't hold, and fails. It takes the inner
    node only if it can hold its type, and looks outside otherwise. The import
    page gains a sentence.
  - [x] **error on a hash's entry.** It never fires. It fires, naming the
    entry's parent, as it does with a filter. The rule page gains a sentence.
  - [x] **inspect on an error rule.** It says no rule starts there. It says
    it's an error rule, which gives no attribute.
  - [x] **Dropping one value in inspect.** On a list of values, none shows as an
    edit. It shows as a removal, as everywhere else.
  - Noticed by its fixers, not tasks until the user picks them:
    - a position inside `:not()` never leaves out a plain value
    - a schema file's mark with both a type and an enum loses the enum
    - a duplicate ID across two files, and a dangling ref in a file placed
      twice, show no line
- [ ] **Grammar probe:** add tasks for what was built since its last run, then
  run it. Fix the gaps it finds in the agent docs, each on the user's yes.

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
