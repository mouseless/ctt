# Plan

The item in progress, from the language maturization milestone of
[ROADMAP.md](ROADMAP.md).

**Pick up here:** Closing, top to bottom.

Parked 2026-11-19 without a grammar probe run: hashes, hash writes and
addresses, `attr()`, `keys()` and import blocks are built, and no probe task
reaches them yet; the Closing section's run extends a task to.

## ctt: Source Gaps

Settle in [lang/](lang/README.md) what the coverage check found for them, so
every domain and REST rule of
[misc/evals/baked-coverage/](misc/evals/baked-coverage/README.md) can be written
to run. Built-in functions must be enough, REST-specific ones too: cttt has no
plugins.

### Closing

- [ ] Extension consistency: extension.md's prose, samples and JSON Schema
  blocks agree; e.g. Marks' JSON Schema has a `hidden` mark its sample lacks.
- [ ] lang/agents/unbuilt.md isn't kept in step for now: bring it back in line
  with the pages before the gate.
- [ ] Docs consistency: the spec versus corpus gate on the running cases
  (.agents/specific.md, "Parking"), findings reported first, then fixed as
  specs, then code.
- [ ] Missing cases: a probe run to find any missing cases that we should cover
  with current impl, without adding new specs (future proofing, and finding
  potential bugs)
- [ ] A grammar probe run per its
  [README](misc/evals/grammar-probe/README.md), its gaps added here; extend or
  rotate a task first to reach hashes, their writes and addresses, `attr()`,
  `keys()` and import blocks.
  - two runs, first the current task list (to compare with prev), second a new
    task list to represent the new feature list
  - new task list may have new versions of existing and additional tasks
- [ ] Performance: `make bench`, compared with `docs/speed.md`, any slowdown
  fixed, the result recorded there.

---

milestone: language maturization

---
