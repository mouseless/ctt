# Plan

The item in progress, from the language maturization milestone of
[ROADMAP.md](ROADMAP.md).

**Pick up here:** Spec now, built later, its first task: settle its
sub-bullets' design first, no specs yet; neither `collect()` nor `from-keys()`
is wanted.

Parked 2026-11-17 without a grammar probe run: the item still changes built
behaviour, and this session changed only docs; the Closing section runs one
once it settles.

## ctt: Source Gaps

Settle in [lang/](lang/README.md) what the coverage check found for them, so
every domain and REST rule of
[misc/evals/baked-coverage/](misc/evals/baked-coverage/README.md) can be written
to run. Built-in functions must be enough, REST-specific ones too: cttt has no
plugins (decided 2026-11-15).

- every gap and question its README held, all settled in the tasks below

G19 and G20 settled 2026-11-15: a list works as any value does, and the
route is built in cttt.

### Spec now, built later

Written into lang/ now, then added to the ROADMAP item named with each, which
builds it:

- [ ] `collect(--name, value)` gives the value and adds it to a custom
  property's list, replacing `add(--name, value)` (ctt: Calls).
  - Resettle how the locale problem is solved, and a less verbose way to give
    UI components their data nodes (inline, computed, ...). A lead kept: a
    separate localization run reading the UI export and the locale; new
    functions only if generic, as `first()`, `select()` and `attr()` are; CSS's
    `@function` on hold, the last resort.
  - Sheets have nothing like C#'s extension methods, which built those data
    nodes in one call (`UseLocalization(key)`); rules can't stand in for them.
  - Inline data's value takes many shapes (a string, JSON, a composable's
    options node). `any` as any value written plain, beside a node of any type
    written with its type, was discussed and left vague, its name too.
- [ ] `insert(list, position, item)`, the position a number, `first`, `last`,
  `before(item)` or `after(item)`: layer.md's `<index>` and a number, one
  definition; a number counts from 1, as `nth()` does, and past the end puts
  the item last, as `GetRoute()` does (ctt: Functions). rest.ctts passes a
  route position plus 1, as `GetRoute()` counts from 0.
- [ ] `distinct(list)` keeps each value once (ctt: Functions).
- [ ] `without-words(text, words...)`, a text function, gives the text without
  those words, one value per item: `GetSettings` less `Get` and `Set` is
  `Settings`, where `replace-all()` gives `tings`; every word gone gives `""`,
  which rest.ctts's `without(..., "")` drops (ctt: Functions).
- [ ] `from-keys(keys, none)` gives each key itself, `none` as the object
  meaning no object: a route's `{ "uid": "uid" }` params (G6, settled
  2026-11-15) (ctt: Functions).
- [ ] `:is()` takes paths, as CSS's does: a complex selector inside it ends at
  the node, its ancestors leading down to it, while `:has()` starts at the node:
  `input:is(:type#report-page-sample :method#with :parameter)` (G16, settled
  2026-11-15) (ctt: Selectors).

### Closing

- [ ] Docs consistency: the spec versus corpus gate on the running cases
  (.agents/specific.md, "Parking"), findings reported first, then fixed as
  specs, then code.
- [ ] Missing cases: a probe run to find any missing cases that we should cover
  with current impl, without adding new specs (future proofing, and finding
  potential bugs)
- [ ] A grammar probe run per its
  [README](misc/evals/grammar-probe/README.md), its gaps added here.
- [ ] Performance: `make bench`, compared with `docs/speed.md`, any slowdown
  fixed, the result recorded there.

---

milestone: language maturization

---
