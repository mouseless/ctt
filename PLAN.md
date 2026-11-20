# Plan

The item in progress, from the language maturization milestone of
[ROADMAP.md](ROADMAP.md).

**Pick up here:** Closing, top to bottom: Bulk 5 of the missing cases' bugs is
fixed, under review, and with it every bug; next, the grammar probe run below.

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
