# Plan

This week's items, in order: the target tree, before the rest of
[ROADMAP.md](ROADMAP.md); the first is next, the rest planned when they start.

**Pick up here:** ctt: Map and Target Cases: the Closing tasks next. No grammar
probe at this parking, though behaviour a task reaches changed
(`circular-rules`, `max-depth-reached`, `nothing-built`, `->` refused in map and
target selectors, a target `attr(cttl)`, a relative `select()` crossing a ref):
a probe runs agents, which wait for the user's go; it's due at the next parking
or the Closing task.

## ctt: Map and Target Cases

Every corpus case that checks something a map or a target rule does too gets its
version, in [lang/README.md](lang/README.md)'s order, a section per corpus group
that still lacks something, so the corpus holds the target tree as it holds the
source. `01-tree`, `02-schema` and `11-target` lack nothing found.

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
