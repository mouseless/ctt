# Plan

The item in progress, from the language maturization milestone of
[ROADMAP.md](ROADMAP.md).

**Pick up here:** the locale design talk, on [main.ctts](main.ctts), as The
Locale Problematic below hands it over; it's a talk, so nothing is edited
without the user's go. Then Built now: write the specs of its settled tasks, one
bulk at a time, then build them; the locale's open points stay in Spec now,
built later.
Every design point below was settled in talk on 2026-11-18 unless it says
specced; specs wait for the user's go.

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

### The Locale Problematic

The whole case as two sheets, what the language can't do yet in their
comments: [main.ctts](main.ctts), requiring the shared
[locale.ctts](locale.ctts). Every design point is shown as a change to them, and
counts only if they hit it.

The direction tried in talk on 2026-11-18, the user leading, nothing decided:

- The keys are born on the source: a source rule gives each class its
  `translation` nodes, the ID a role (`panel title`), `text-id` the key (`Order
  Line`). Any target place reads the key from its source's translation, the
  page's title and the menu item's label alike.
- A map rule gives every translation to each target locale's `texts`, and a
  target rule on those positions writes the key, then its own locale's `text`
  for it, else the key itself. The position's source is the class's
  translation, so the locale's ID comes down as `--locale`.
- A source locale holds `text` nodes, so `select()` finds one by its ID; the
  target's `texts` is `string#`, as the file is.

Open, each a comment in the sheet:

- can't: `#`; a `text` node read from a bare text; a file imported as `texts`
  of `tr`; `content: key value`; `::texts` written without its key.
- unstated: `attr(x of none, fallback)` giving the fallback, which `Invoice`
  needs.
- unstated, not in the sheet: which node `attr()` reads in a `::x(...)` rule.
  The sheet reads the position's node, as `::labels(:label) { content: attr(id)
  attr(text); }` below does, the user leaning to it; the export's
  `language::texts { file: concat("locale.", attr(id), ".json"); }` reads the
  owner's.

Weighed in that talk:

- A ref from a translation to its `text` can't replace `text-id`: the run drops
  a ref naming no node, losing `Invoice`, and it points into one locale only.
- Import places: `match(n)` is fine, the key-then-block form, `languages:
  match(1) { texts: "..."; }`, is not; its form is open again.

### Built now

- [ ] Spec, then build, `#`, keyed lists, in this item rather than with a later
  one: of values, of marks and of child nodes; `#` on refs and relations an
  error. Specs, then code; the text below was written into lang/ on 2026-11-18,
  then taken back out to wait here.
  - Grammar and attribute.md's railroad: the multiplier gains `#`, `attribute
    ::= NAME ":" WS attribute-type [ "?" | "*" | "#" ] ";" ;`, its comment "A
    question mark after the type makes it optional, `*` a list, and `#` a keyed
    list."; attribute.md's and extension.md's not-built warnings list `#`. The
    railroad already dropped the `any` name; the grammar drops it with this.
  - attribute.md: the opening sample gains `labels: string#; /* a keyed list
    */`, its JSON Schema `"labels": { "type": "object", "additionalProperties":
    { "type": "string" } }`, its example tree `"labels": { "order": "طلب",
    "cancel": "إلغاء" }`. A Keyed lists section after Lists: "`#` makes a keyed
    list, each value under its own key: `labels: string#;`.", a schema sample
    of `locale` with `id` and `labels: string#;`, then "A value's key is data,
    kept as written, e.g. `order` or `OrderLine`, in the order the keys are
    written."
  - extension.md, Marks: the sample gains `labels: mark(string)#;`, its JSON
    Schema `"labels": { "type": "object", "additionalProperties": { "$ref":
    "#/$defs/$Mark", "type": "string" } }`, and after the `keywords` sentence:
    "`labels` is a keyed list of marks, a dictionary built as any mark, and
    takes a type the same way: `mark#` and `mark(false)#` are errors too."
    layer.md's Build: "a mark, a list or a keyed list of marks too".
  - extension.md, Child nodes: the sample gains `tags: tag#;` and `tag { id:
    string; text: string?; }`, its JSON Schema `"tags": { "type": "object",
    "additionalProperties": { "$ref": "#/$defs/Tag" } }` and a `Tag` def; after
    the key sentence: "A keyed list, `tags: tag#;`, keys each node by its ID.";
    the Example's last sentence: "A list of child nodes is an array, each node
    holding its ID, and a keyed list an object keyed by ID."
  - cross-link.md, References: "A ref holds nothing but its ref ID, so a keyed
    list of refs or relations, `ref(class)#`, is an error." errors.md's
    `invalid-type`: a keyed list of marks with no type (`labels: mark#;`,
    "'labels' is a keyed list of marks and needs a type") and a keyed list of
    refs (`callers: ref(method)#;`, "'callers' is a list of refs and can't be
    keyed"). declaration.md's `auto`, `none` and `empty` table gains "keyed
    list, `#` | `{}` | removes it | `{}`" and its Keyed lists link.
  - The notation is `#`, `*` a list and `#` a keyed list, decided 2026-11-18;
    `**`, `+`, `%`, `{}`, `keyed`, `object()`, `key()`, `string(string)` were
    weighed before.
  - `tag*` and `tag#` are the same in every way but the JSON they import and
    export, an array or an object; a node type with no ID takes `#` too, its
    generated IDs the keys. An ID may hold `/` (tree.md's ref ID note), so a key
    may too.
  - A keyed list of values is a map by key in the tree too, unlike a list of
    values; its keys are data, kept as written and in written order.
- [ ] Spec, then build, import places: `tree:` in an `@import` block takes a
  block shaped like the tree, in the declaration form, each file at the
  attribute or entry it fills.
  - `match(n)` gives what the path's nth wildcard matched, counting from 1:
    `tr` for `locales/eu/tr/locale.tr.json` under `./locales/**/locale.*.json`
    with `match(2)`; a `**` match such as `eu/tr` may be a key, as an ID may
    hold `/`. A literal `"*"` key was rejected: a key can't be special.
  - Weighed and dropped: a root declared as a keyed list (`@source schema
    string#;`, `:root: string#;`), not needed once a file imports to a key;
    `import()` inside an `@source tree` block, which stays plain JSON; `at
    "/languages/tr/texts"` and `into language#tr::texts` after the path.
  - Import now sits right before Export in lang/README.md and in `cttt help`'s
    topics (done); the corpus groups numbered after Key Concepts renumber with
    it (`06-import` becomes `11-import`, `07-rule` to `11-target` move up one),
    with .agents/specific.md's group list.
- [ ] Retire `any` as a key from the other pages, as `#` replaces it, giving up
  an object mixing fixed attributes and open keys: `::any`, `part(key)`,
  `from-keys()`, `` `any` `` in sheet.md's names, transformation.md's Any key,
  the locale example in lang/examples/README.md. attribute.md's railroad already
  dropped it, the grammar not yet; `any` as a child node of any type stays.
  - `from-keys(keys, none)` below (G6, a route's `{ "uid": "uid" }` params) also
    goes with `from-keys()`; its need moves to keyed lists.
  - ROADMAP's ctt: Any Keys and Target Gaps' "array to dict" are superseded by
    `#`; update ROADMAP when parking.
- [ ] Spec, then build, the keyed list writes: a rule gives entries as a key,
  then its value, `labels: "order" "Sipariş";`, as a list of child nodes takes a
  key, then its node; each entry adds or renews its key, never replacing the
  list, so no `append()`.
  - The grammar takes `entry ::= key item`, so two texts side by side stop being
    a syntax error, the parser not knowing the schema, and become a type
    mismatch in Prepare on any other attribute:
    `09-declaration/905-joined-values` changes, and errors.md's `"Order" "s"`
    line moves from `syntax-error` to `type-mismatch`.
  - `attr(labels)` gives the keyed list as it is; given to a list, it gives its
    values in order; `keys(attr(labels))` gives its keys, JavaScript's
    `Object.keys`. No `values()`: the assignment converts, and `values` already
    names the docs' `<values>`.
- [ ] Confirm the cells of declaration.md's `auto`, `none` and `empty` table
  derived from rules rather than stated: `auto` on `json` and on a keyed list
  (`{}`), `empty` on a mark (as its primitive), on an `any` child node (an
  error) and `auto` on a relation (asks for a node).

### Spec now, built later

Written into lang/ now, then added to the ROADMAP item named with each, which
builds it:

- [ ] `::x` exports what it holds, its key left out (ctt: Export Rules): to spec
  in export.md's File, with a sample from simple to complex: `:root { file:
  "source.json"; }`, `:root::classes { file: "classes.json"; }`, a file per
  `class`, and `language::texts { file: concat("locale.", attr(id), ".json"); }`
  giving `{ "Order": "Sipariş" }`.
  - A node already writes its attributes, `:root` never `{ ":root": ... }`, so a
    place writing itself under its key repeated what the node gives; the key
    form came from 2026-11-08, to write one root attribute alone, `{ "types": [
    ... ] }` without the locale. No export needs that form: pages export per
    item, and a schema groups what goes together under a node (`domain: { types:
    ... }`), so no name filter (`keys:`) is needed; `attributes:` filters by
    type only.
- [ ] `collect(--name, value)` gives the value and adds it to a custom
  property's list, replacing `add(--name, value)` (ctt: Calls).
  - Resettle how the locale problem is solved, and a less verbose way to give UI
    components their data nodes (inline, computed, ...). A lead kept: a separate
    localization run reading the UI export and the locale; new functions only if
    generic, as `first()`, `select()` and `attr()` are; CSS's `@function` on
    hold, the last resort. Neither `collect()` nor `from-keys()` is wanted.
  - baked today (../baked): each `l(key)` records the key and gives it back;
    after the UI is built, each language's file is those keys, a value from
    `Locales/locale.<lang>.restext` (`key=value` lines, not JSON) where it has
    one, else the key itself; the browser localizes at runtime
    (`useLocalization`), a key with no translation showing as written.
  - Of locale.en.json's 251 keys, 247 sit in the UI export as plain strings
    (titles, labels, enum labels `Type.Value` in inline data, `"Are you sure?"`
    in `useLocalization`'s options); 4 (`Optional`, `Parameter`, `Sort`, `Take`)
    the browser builds from a tag's `localization-prefix` and a runtime value.
    So the UI sheets can write plain strings, with no `add()` or
    `--locale-keys`.
  - The localization run, as far as settled: import the languages with import
    places (`texts: string#`), export each with `language::texts { file: ...;
    }`, a second write merging per key. Open: collecting every key from the
    pages, including several from one node (a route's title and description, a
    page title's actions); which strings are keys, as flags such as
    `localizeTitle` decide some (selectors over the UI's exported schema were
    the lean); a value read by a computed key, the translation else the key
    itself; enum keys from the model.
  - Keyed lists through map and target rules, settled 2026-11-18, to spec with
    ctt: Build the Target: a map rule giving a keyed list to a node list makes a
    node per entry, its key the ID, and `content()` reads the value, replacing
    `part(content)`, so `part()` goes (`content:` writes a place, `content()`
    reads a source's content); a map rule giving nodes to a keyed list makes a
    position per node, and `::labels(:label) { content: attr(id) attr(text); }`
    gives each its pair. Open: an entry acting as a source; collecting several
    entries from one node (a route's title and description); a value read by a
    computed key, a translation else the key itself.
  - Sheets have nothing like C#'s extension methods, which built those data
    nodes in one call (`UseLocalization(key)`); rules can't stand in for them.
    Discussed, not settled: with no `add()`, what stays verbose is the
    `computed-data` shape, `useNuxtRoute`'s too, which is baked's page shape;
    baked heads to any attribute holding a literal (`data: "Are you sure?"`),
    the text localizing itself as a tag does.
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

- [ ] Extension consistency: extension.md's prose, samples and JSON Schema
  blocks agree after the 2026-11-18 moves (keyed lists, child node lists, JSON
  Schema under each sample); e.g. Marks' JSON Schema has a `hidden` mark its
  sample lacks.
- [ ] lang/agents/unbuilt.md isn't kept in step for now (the user's call,
  2026-11-18): bring it back in line with the pages before the gate.
- [ ] The `theme` tier still names samples in errors.md, transformation.md,
  cttl.ebnf.md, lang/agents/language.md and lang/agents/examples.md; layer.md
  uses `derived` since 2026-11-18.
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
