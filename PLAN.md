# Plan

The item in progress, from the language maturization milestone of
[ROADMAP.md](ROADMAP.md).

**Pick up here:** settle the four in "Open from G19 and G20" as design talks,
then the work, lists as values first, spec first.

Parked 2026-11-15 without a grammar probe run: since the last one, built
behaviour changed only in options no probe task reaches (`--version` added;
`--functions`, `--timeout` and `--skip-functions` removed) and in Windows
portability; this session settled designs and edited docs and the coverage
sheets, no code. The Closing section runs one.

## ctt: Source Gaps

Settle in [lang/](lang/README.md) what the coverage check found for them, so
every domain and REST rule of
[misc/evals/baked-coverage/](misc/evals/baked-coverage/README.md) can be written
to run. Built-in functions must be enough, REST-specific ones too: cttt has no
plugins (decided 2026-11-15).

- every gap and question its README held, all settled in the tasks below

G19 and G20 settled 2026-11-15: a list works as any value does, and the
route is built in cttt.

### Open from G19 and G20

- [ ] A gap: no selector or function tests a list's size. AddRemoveChild
  applies only when `RouteParts.Count >= 2`; its waiting rule leaves that out.
- [ ] `insert()` past the end puts the item last, as `GetRoute()` does; into
  its spec.
- [ ] rest.ctts sets `route-parts` at `!max`, after every rewrite at `!infra`,
  so the set wipes the rewrites out; fix the orders.
- [ ] The playground's KDL routes ending in a slash (`DELETE /parents/{id}/`):
  find where baked gets it, and whether the route rules give it.

### Lists as values, built now

What's built changes, so lang/, the specs and the code change together, TDD:

- [ ] A declaration sets a list of values, the last write winning, as for any
  value: `aliases: "en";` replaces what was there.
- [ ] A list of child nodes is an ordered map, as JavaScript's `Map`: keyed by
  ID, in the order items were added, and still written as a JSON array. A block
  sets the entry its key names: `tags: "new" { text: "New"; }` adds or renews
  `new`, `tags: "new";` sets it empty, and `tags: { ... }`, its key generated,
  adds. The key goes before the block, after an `any` list's type (`badge "new"
  { ... }`); an ID inside the block is an error pointing there. `empty` empties
  the list.
- [ ] A list is a list, not a set: it keeps a value given twice.
- [ ] `add(value)` appends to the declaration's own list; `remove(value)` takes
  out every match, as `without()` does, and `remove(select(...))` nodes; both
  stand alone, as `exclude()` does.
- [ ] `exclude()` becomes `remove()`: every sheet, spec, example and doc using
  it moves over, and every list adding across rules or `empty` then a value too.
- [ ] A list keeps a count per value beside its items, in step with every set,
  `add()` and `remove()`, so `[tags~="sale"]` looks it up instead of looping
  (`Array#includes?` in attribute_selector.cr today).
- [ ] `empty` still gives `[]`, `auto` the default `[]`.

### Ref IDs, built now

What's built changes, so lang/, the specs and the code change together, TDD:

- [ ] A ref ID joins its path with `/`, not `.`, so dots in a name need nothing:
  `Baked/Orm/IEntityContext<Baked.Playground.Orm.Parent>` (Q6, settled
  2026-11-15).
- [ ] A name holding a `/` goes in backticks, never escaped:
  `` Routes/`parents/[id]` ``; the `\.` and `\\` escapes go. Stored refs,
  exports, messages (`Order/xd70be5`), inspect labels and `--id` all take the
  new form; tree.md, cross-link.md and the specs showing refs move over.
- [ ] Coverage: model.json's refs move to the new form.

### Spec now, built later

Written into lang/ now, then added to the ROADMAP item named with each, which
builds it:

- [ ] A rule reads a list as earlier orders left it, so it rewrites it in place
  (`attr()`, ctt: Calls).
- [ ] `collect(--name, value)` gives the value and adds it to a custom
  property's list, replacing `add(--name, value)` (ctt: Calls).
- [ ] `insert(list, position, item)`, the position a number, `first`, `last`,
  `before(item)` or `after(item)`: layer.md's `<index>` and a number, one
  definition (ctt: Functions).
- [ ] `distinct(list)` keeps each value once (ctt: Functions).
- [ ] `without-words(text, words...)`, a text function, gives the text without
  those words, one value per item: `GetSettings` less `Get` and `Set` is
  `Settings`, where `replace-all()` gives `tings` (ctt: Functions).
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
- [ ] A grammar probe run per its
  [README](misc/evals/grammar-probe/README.md), its gaps added here.
- [ ] Performance: `make bench`, compared with `docs/speed.md`, any slowdown
  fixed, the result recorded there.

---

milestone: language maturization

---
