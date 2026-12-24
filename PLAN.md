# Plan

This week's items, in order. The rest is in [ROADMAP.md](ROADMAP.md).

**Pick up here:** ctt: More Targets, the bench run.

## ctt: More Targets

The coverage check's sheets split into three runs, each reading what the one
before wrote: api, then ui, then locale. The api run is baked's .NET tool, the
ui run its npm tool; until ctt: Guest Mode both are plain `cttt` runs. No new
mechanism is expected, as a target is the sheet's own node types and exports.

- **api** reads `model.json` and exports one target, holding the data access,
  the API model and the services, beside its source tree and schema.
- **ui** imports that source tree and schema, and exports the UI as today. Its
  pages in files of their own are ctt: UI Sheet Runs'.
- **locale** stays as it is.

### Closing Tasks

- [ ] **A bench run:** a row in [speed.md](docs/speed.md), the fold and the
  split making no run slower.

## ctt: UI Sheet Runs

The UI sheet tested with real runs, as for the source: the exports write the
playground's `*.page.json` and `locale.*.json` (baked's
`ui/playground/.baked/`), in baked's new shape, on the built `@export target
tree`.

- `lang/specs/80-locale` runs since 2026-12-14, its file per locale included
- `misc/evals/baked-coverage`'s `form-sample` page says `row.surname.name` where
  baked's says `row.surname.label`, and lacks its `row.description` and `data`

### To plan w/ Fable

- the playground's `.baked/` holds `app.json`, `default.layout.json`,
  `locale.en.json` with 251 keys, and a `*.page.json` per page, some in
  folders (`entities/[id].page.json`). So the exports need a path per node
  with a folder in it, and files that aren't pages. `components.js` is
  baked's own.
- the locale run then reads those files, pages, layouts and `app.json`, by a
  wildcard import, and `ui.json`, the whole UI in one file, goes, so nothing
  is written twice
- "baked's new shape" isn't in the baked checkout the coverage check reads,
  v1.10.1. Where it's written is a question for the user.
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
  retries. Run stats holds both.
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
