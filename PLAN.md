# Plan

The item in progress, from the language maturization milestone of
[ROADMAP.md](ROADMAP.md).

**Pick up here:** Built now: write the specs of its tasks, one bulk at a time,
then build them. Every design point below is settled; specs wait for the user's
go.

Parked 2026-11-18 without a grammar probe run: the only built change took
`part()`, `from-keys()` and `any` as a key out, which no probe task needs; the
Closing section runs one.

## ctt: Source Gaps

Settle in [lang/](lang/README.md) what the coverage check found for them, so
every domain and REST rule of
[misc/evals/baked-coverage/](misc/evals/baked-coverage/README.md) can be written
to run. Built-in functions must be enough, REST-specific ones too: cttt has no
plugins.

### Built now

The case `lang/specs/80-locale`, pending: its `main.ctts`, a main sheet and a
locale sheet split by a comment.

- [ ] Hashes: `*` a list, `#` a hash, its JSON an object instead of an array,
  keys kept as written, in order, `/` allowed.
  - of values, `string#` a string hash; of marks, typed as a list of marks is
    (`mark#` an error); of child nodes, keyed by ID, a generated one where the
    type has none
  - on refs and relations an error
  - `auto` and `empty` give `{}`, `none` removes it
- [ ] Hash writes: an entry is a key, then its value, `l: "page title" "Order
  Line";`, adding or renewing its key, never replacing the hash.
  - two texts side by side become a `type-mismatch` elsewhere, no longer a
    `syntax-error` (`09-declaration/905-joined-values`)
  - `attr(l)` gives the hash, its values where a list goes; `keys()` its keys
- [ ] Import blocks: an import's block places each file it reads, `match(n)`
  giving the nth wildcard's match and `content()` the file: `@import source tree
  "./locale.*.json" { locales: match(1) { texts: content(); } }`. A definition
  on import: nothing is built, then attached.
  - a `**` match such as `eu/tr` may be a key, as an ID may hold `/`
  - the corpus groups after Import renumber (`06-import` becomes `11-import`,
    `07-rule` to `11-target` move up one), with .agents/specific.md's list
- [ ] Stacked suffixes: `*` and `#` stack to any depth, mixed too, `string**` a
  list of lists, `string###` a hash of hashes of hashes, `string*#*###*`; the
  JSON nests the same way, `[["a"]]`, `{ "a": { "b": "x" } }`.
- [ ] Hash addresses: a hash's entries are pseudo-nodes keyed by ID,
  `::texts > #greeting`, reached from the node too, `class > #page-title`, and
  inspect gives an entry's history:
  `cttt inspect source 'class#order-line::l > #page-title'`. Each `#` of a type
  is a `>` step and `*` none, so no address picks one list item:
  `string*#*###*` is `::x > #a > #b > #c > #d`. On a node type the first `#` is
  the node's own ID: `button##` is `::actions > #danger > #save`.

### Spec now, built later

Written into lang/ now, then added to the ROADMAP item named with each, which
builds it:

- [ ] Selected values: `select()` ending on a pseudo-node gives its values,
  `select(> #page-title)`, a key in two hashes a `too-many-values` (ctt:
  Calls).
- [ ] Mapped values: a map rule gives values too, a position per value, holding
  it, a copy rather than an attached source; its `::x` drops the keys it came
  from (ctt: Build the Target).
- [ ] Hash maps: a map rule turns a hash into nodes, and nodes into a hash
  (ctt: Build the Target).
  - A hash given to a node list makes a node per entry, its key the ID,
    `content()` its value: `page { rows: select(:root locale#fr::texts); }`,
    then `row { text: content(); }`.
  - Nodes given to a hash make a position per node, a target rule giving each
    its key and value: `page::labels(:label) { content: attr(id of content())
    attr(text of content()); }`.
- [ ] Position content: `content()` gives the value a position holds, a
  source's content: `content: content() ...;` (ctt: Build the Target).
- [ ] First default: `first(list, default)` gives the default when the list is
  empty: `first(select(...), content())`, the key when the locale has no text
  for it (ctt: Functions).
- [ ] Attr of none: `attr(x of none, fallback)` gives the fallback: `of` none
  reads none (ctt: Calls).
- [ ] Bare exports: `::x` exports what it holds, its key left out, in
  export.md's File: `:root::classes { file: "classes.json"; }`, `locale::texts
  { file: concat("locale.", var(--locale), ".json"); }` giving `{ "Order Line":
  ... }` (ctt: Export Rules).
- [ ] Drop `add()`: `add(--name, value)` goes from the spec, as `l` collects
  what it did, the locale keys (ctt: Calls).
- [ ] Rewrite the locale samples to the case's solution, `l` and the locale
  sheet of `lang/specs/80-locale`: attribute.md, config.md, declaration.md,
  errors.md, export.md, function.md, selector.md, transformation.md and
  lang/examples/README.md's Locale.
  - export.md's opening sample lost its locale line with "Retire any keys",
    `locale > language { file: concat("locale.", part(key), ".json"); }`: give
    it back as the case's `locale::texts { file: concat("locale.",
    var(--locale), ".json"); }`
- [ ] `insert(list, position, item)`, the position a number, `first`, `last`,
  `before(item)` or `after(item)`: layer.md's `<index>` and a number, one
  definition; a number counts from 1, as `nth()` does, and past the end puts
  the item last, as `GetRoute()` does (ctt: Functions).
- [ ] `distinct(list)` keeps each value once (ctt: Functions).
- [ ] `without-words(text, words...)`, a text function, gives the text without
  those words, one value per item: `GetSettings` less `Get` and `Set` is
  `Settings`, where `replace-all()` gives `tings`; every word gone gives `""`
  (ctt: Functions).
- [ ] `:is()` takes paths, as CSS's does: a complex selector inside it ends at
  the node, its ancestors leading down to it, while `:has()` starts at the node:
  `input:is(:type#report-page-sample :method#with :parameter)` (ctt: Selectors).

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
  [README](misc/evals/grammar-probe/README.md), its gaps added here.
- [ ] Performance: `make bench`, compared with `docs/speed.md`, any slowdown
  fixed, the result recorded there.

---

milestone: language maturization

---
