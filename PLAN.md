# Plan

The item in progress, from the language maturization milestone of
[ROADMAP.md](ROADMAP.md).

**Pick up here:** every gap is closed, and every decision is written into
lang/ and its ROADMAP item. Next, the closing tasks below, top to bottom.

No grammar probe at the last three parkings: the built changes, `->` across the
parent, bare node types (`paginator;`), and nine specced functions now reported
as not supported instead of unknown, no probe task reaches yet; the next run
extends a task to reach them, as E and B2 did.

## ctt: Target Gaps

Settle the UI questions in the coverage check's
[README](misc/evals/baked-coverage/README.md#ui-questions), as for the source.
baked is heading the same way (its PBIs "Simplify Component Schemas" and
"Provide PT", 2026-11-02): no schema and component distinction, inline data as
the literal itself, slots as real Vue slots with single components among them,
built automatically, required ones with or without a default, and pass-through
(PT) from a component to the parts under it (`TabbedPage` to `Tab`). Take that
as given.

### Tasks

#### Closing

- [x] **Missing cases**: a probe run finding cases the current build should
  have, without adding new specs; it may find bugs too.
  Run 2026-11-23; bugs one by one for a decision, then missing cases in bulks.
  Missing cases:
  - 01-tree: hash entries holding their parent under a multi-word type
  - 04-extension: a later rule filling a required attribute a block or `auto`
    left out
- [ ] **Grammar probe**: a run per its
  [README](misc/evals/grammar-probe/README.md), its gaps added here.
- [ ] **Performance**: `make bench`, compared with `docs/speed.md`, any slowdown
  fixed, the result recorded there.

---

milestone: language maturization

---
