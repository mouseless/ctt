# Plan

This week's items, in order: the target tree, before the rest of
[ROADMAP.md](ROADMAP.md); the first is next, the rest planned when they start.

**Pick up here:** ctt: Functions, planned and its gaps settled with the user on
2026-12-04: Spec Gaps first, each task written into its page as it says, then a
stop for review; then the corpus, its cases pending, and a stop; no code before.
No grammar probe at this parking: no code changed since 2026-12-03's runs, only
this plan.

## ctt: Functions

The text and list functions of [function.md](lang/function.md), and its tree
function `move()`, named the way the [syntax](lang/README.md#about-the-syntax)
says.

Only the logic under the text conversions lives in a utility shard,
`Ctt::Wording`, its every edge a unit spec. `Ctt::Functions` stays the
language's functions, each a file in `functions/`, as `remove()` is, built on a
list of values, one or more, and calling it. The corpus still has cases per
function, for how it meets the language: its usages, its errors, nested calls.
It holds no edge of a conversion.

### Spec Gaps (14)

Every gap is settled with the user. Each task is one settlement, written into
the page it names exactly as said, nothing around it reworded, and no page
naming Humanizer. The pages first, then a stop for review; then the corpus, its
new cases pending, and a stop; no code before.

- [ ] **Plural and singular:** in [function.md](lang/function.md#plural), the
  page's rule stands, the text's last word made plural, the rest as written. It
  gains the rule's edges, a sample each: an irregular word counts only as the
  whole last word (`SalesPerson` gives `SalesPeople`, `German` gives `Germans`);
  an uncountable last word stays (`OrderStaff`); a last word already plural
  stays (`Children`), and for `singular()` one already singular (`Status`); the
  words are the split's, so `order-line` gives `order-lines`.
- [ ] **The nine cases:** in [function.md](lang/function.md)'s Case conversions,
  one split serves the seven that split, the one the section states. It gains a
  table, `GetHTMLPage2` through all nine: `get-html-page2`, `get_html_page2`,
  `getHTMLPage2`, `GetHTMLPage2`, `GET_HTML_PAGE2`, `Get HTML Page2`, `Get HTML
  page2`, `GETHTMLPAGE2`, `gethtmlpage2`, in the railroad's order. So a capital
  run is one word, keeping its capitals wherever the case keeps any, but as
  `camel()`'s first word (`HTMLPage` gives `htmlPage`), and a digit stays with
  the word before it. `upper()` and `lower()` change letters only and split
  nothing, as CSS's `text-transform` does: `upper("get-users")` gives
  `"GET-USERS"` and `lower("GetUsers")` `"getusers"`.
- [ ] **Upper and lower:** `uppercase()` and `lowercase()` become `upper()` and
  `lower()`, losing their case suffix, as `kebab()` and `title()` have none, so
  a call chain stays short. Renamed in [function.md](lang/function.md)'s
  railroad and its `attr()` note's sample, [cttl.ebnf.md](lang/cttl.ebnf.md)'s
  `case` rule and [target.md](lang/target.md)'s `lowercase(content())` sample.
  This departs from CSS's `text-transform: uppercase`, so it gets a row in a
  `CSS`, `Here`, `Why` table in the Case conversions section, as
  [selector.md](lang/selector.md) lists its departures, the reason the short
  chain. [README.md](lang/README.md#about-the-syntax) names Function beside
  Selector where it says who lists departures.
- [ ] **Title's small words:** in [function.md](lang/function.md)'s Case
  conversions, `title()` keeps these lower unless first: a, an, the, and, as,
  but, if, nor, or, so, yet, at, by, for, in, of, off, on, to, up, via.
  `ActionsAsButtons` gives `Actions as Buttons`, and `AsButtons` gives `As
  Buttons`. Only `title()` has the list.
- [ ] **Back from a lowercase text:** in [function.md](lang/function.md)'s Case
  conversions, a kebab, snake or camel text holds no acronym, so
  `title("get-html-page")` gives `Get Html Page`, never `Get HTML Page`; one
  sentence and that sample.
- [ ] **None given:** in [function.md](lang/function.md)'s Text functions'
  opening, a text function given none gives none, so
  `camel(attr(default-value))` on a node with no `default-value` leaves its
  attribute unset.
- [ ] **Concat:** in [function.md](lang/function.md#concat), `concat()` gives a
  list when any argument is a list, one of a single item too, and one text
  otherwise; a none among its arguments is skipped. Samples: `concat("row.",
  attr(id))` gives `"row.Name"`; `concat(split("A.B", "."), "C")` gives three
  items; `concat(kebab(attr(base-route)), attr(route-parts))` with no
  `base-route` gives `route-parts` alone; `concat("{", attr(code), "}")` with no
  `code` gives `"{}"`.
- [ ] **Join:** in [function.md](lang/function.md#join), a separator left out is
  `","`, as JavaScript's `join` has it, where the section says none today. Its
  sample `join(words("GetUsers"))` becomes `"Get,Users"`, and `join(list, "")`
  joins with nothing.
- [ ] **Sort and to-sorted:** JavaScript's pair. In
  [function.md](lang/function.md), today's `sort()` section under List functions
  becomes `to-sorted(list, key)`, its text kept. A new `sort()` section goes
  under Tree functions: `sort(key)` sorts the list or hash its attribute holds,
  in place, as `move()` moves in it; the key is read per item through `item()`,
  ordered as `to-sorted()` orders; it runs in its attribute's phase and never
  takes a list. `item()`'s section names both keys.
  [cttl.ebnf.md](lang/cttl.ebnf.md) gets `sort` with one value, a `to-sorted`
  rule with today's two, and its two comments brought along. In
  [errors.md](lang/errors.md#call-failed), `item()`'s message and fix name both
  keys; the seven lines of `10-function/940-item-errors` follow at the corpus
  stop. The coverage sheets' four commented `sort(select(...), key)` rules
  become `to-sorted()`: `ux/properties-as-fieldset.ctts`,
  `ux/list-is-data-table.ctts` and two in
  `ux/object-with-list-is-data-table.ctts`.
- [ ] **A map rule's functions:** in [target.md](lang/target.md#map-rules), a
  paragraph and a sample. Around `select()` a map rule takes a function keeping
  the found items as they are: `first()`, `last()`, `nth()`, `to-sorted()`,
  `distinct()` and `without()`. What it gives is added after what's attached,
  and an item reached again keeps its place: after a rule attaching `Id`, a
  `to-sorted()` giving `Id`, `Name`, `Total` leaves `Id` first and adds the
  other two in their order. `sort(key)` orders the whole list. A function
  converting the items, a text function, `concat()`, `join()` or `insert()`, is
  an error.
- [ ] **Conversion in map:** `conversion-in-map`, a new section in
  [errors.md](lang/errors.md), in its place by code and in the page's one-sample
  form. Faulty: `@map { page { names: kebab(select(class::aliases)); } }`.
  Message, a proposal, final when it's built: `a map rule only picks and orders
  what select() finds, and kebab() converts it; convert it in a target rule`,
  pointing at the call. Fix: the map rule gives `select(class::aliases)`, and a
  target rule `page::names { content: kebab(content()); }`. `value-in-map` stays
  as it is.
- [ ] **Move and sort in a target rule:** [function.md](lang/function.md#move)
  says a target rule never takes `move()`. It becomes `remove("text")`'s rule,
  for `move()` and `sort(key)` both: a target rule reorders a list of values it
  gave its items, and on what map rules attached it's a
  [fill-outside-map](lang/errors.md#fill-outside-map) as the rule runs. That
  section's sample gains a line for each, melted in, worded as its `'sizes'
  holds what map rules attached` line is.
- [ ] **Inspect:** `move()` and `sort(key)` are an `edit`, `unchanged` when
  nothing moved. [inspect.md](docs/inspect.md)'s table of words gains a row
  each, `~~~ move("d", first)` and `~~~ sort(item())`, "reorders, a call". [Its
  agent version](docs/agents/inspect.md) names them where it says `append()` and
  `remove()` leave the entries before them standing.
- [ ] **Read as built:** [function.md](lang/function.md)'s warning goes down to
  `attr()` on a relation, and [collection.md](lang/collection.md)'s to lists of
  relations. At the corpus stop, `99-not-supported`'s `100-function-read` and
  `061-collection-check` go whole, each holding only this item's lines.
  [unbuilt.md](lang/agents/unbuilt.md) waits for Closing's Agent docs gap.

### Wording Shard

`tool/utils/wording/`, `ctt_wording`, a utility shard, independent as the stage
shards are, with its own `shard.yml`, `src/` and `spec/`, but apart from the
stages and knowing nothing of the language, named by the stage that needs it.
`Ctt::Wording` holds the logic under the text conversions: the word split, the
nine cases, `plural`, `singular`, `without-words`, `replace`, `replace-all` and
`split`. Each task writes its logic with its unit specs.

- [ ] **The shard:** its place in the `Makefile`'s `SHARDS`,
  `shard.override.yml` and CI's build of each shard;
  [specific.md](.agents/specific.md)'s Stack and
  [architecture.md](docs/architecture.md)'s shape keep their five stacked shards
  and gain utilities beside them.
- [ ] **Unit spec rule:** [specific.md](.agents/specific.md)'s rule on unit
  specs gains its exception: a conversion's every edge is a unit spec in the
  shard, and the corpus keeps how a function meets the language.
- [ ] **Existing wording's logic:** the shard starts with the logic the code
  already has, moved from under its methods, each method staying where it is and
  calling `Ctt::Wording`, the suite staying green; its edges written as unit
  specs:
  - the word split and kebab, under `Sheets::Naming#kebab` (`parse/`)
  - pascal and camel of a kebab name, under `Sheets::Naming#pascal` and `#camel`
    (`prepare/`)
  - a or an, under `Sheets::Naming#article`
  - a list in words: "a, b and c" under `Sheets::Naming#joined`, "a, b or c" in
    `token_nonterminals.cr` and `cli/errors.cr`
  - hand-made plurals: `reporter.cr`'s counts, `answer_text.cr`'s line or lines,
    `has_selector.cr`'s value or values, `functions/errors.cr`'s argument or
    arguments, and a type's `s` in `attribute.cr` and `matcher_check.cr`
  - `Sheets::Naming` keeps what knows the language: its caches of kebab and
    camel names, `pascal`'s split at a nested name, `article`'s words for list
    and hash, `unknown_node_type`'s sentence, `id`, `key`, `custom?`, `hint`,
    `same?`, `value_in` and `selector_name`
  - the corpus shrinks where a case only checks an edge: `02-schema`'s
    `303-capital-runs` melts into `302-multi-word-names` as one name, `UIData`,
    and `XMLParser` and `OrderV2` become unit specs.
    `03-attribute/004-attribute-names` and `00-sheet/941-invalid-names` stay,
    being the language's own rules.
- [ ] **Reference table:** generated by running Humanizer (`dotnet` and the
  package are on this machine): every identifier of baked's C#, the playground's
  included, and a word per rule. It checks `plural`, `singular` and `title`'s
  small words; the words where the page's rule departs from Humanizer are listed
  apart, each with its reason.
- [ ] **Word split and cases:** as the page has them: one split, the one
  `Sheets::Naming#kebab` has today, and every word in its case; `title` keeps
  Humanizer's small words lower unless first (a, an, the, and, as, but, if, nor,
  or, so, yet, at, by, for, in, of, off, on, to, up, via), the reference table
  checking it on every name.
- [ ] **Plural and singular:** as the page has them: the text's last word, an
  irregular or uncountable one counting as a whole word, a word already in the
  form asked for staying as it is. Humanizer 3.0.10 (MIT) gives only the English
  rules, its 20 plural and 26 singular rules, 28 irregular pairs and 48
  uncountables; its copyright and licence notice kept in the file.
- [ ] **The other conversions:** the logic under `without-words`, `replace`,
  `replace-all` and `split`, as [function.md](lang/function.md) has them.

### Functions (13)

- [ ] **Text functions:** the case conversions, `words()`, `plural()`,
  `singular()`, `replace()`, `replace-all()`, `split()` and `without-words()`,
  each calling `Ctt::Wording`; a text function given a list applies to each
  item, built with the first one.
  - each function's basics, a line each: rolled, dealt between `@source` and
    `@target`, as one `evaluate` serves every kind, a target rule's context only
    swapping the node for its source; a map rule takes none, its
    `conversion-in-map` error built here, a line per kind of function in its
    error case
  - a list given, each item converted, `words()` and `split()` flattening: a
    line per function, on a list attribute and on a `select()` ending on `::x`
  - none given, and a number's or a node's type mismatch: twinned on `@source`
    and `@target`, a target rule's calls being checked on the source's schema
  - `10-function/902-argument-counts` gains each one's line
- [ ] **Text functions coverage:** more cases once it's built, the shapes the
  coverage sheets write, each a line of its case:
  - where a case conversion stands: on the node's attribute
    (`kebab(attr(name))`); on a ref's node, up to three steps away
    (`camel(attr(name of attr(label of attr(return-type))))`); on a list, a
    later tier rewriting the list it reads (`route-parts:
    kebab(attr(route-parts));`); twice inside `concat()` (`concat(kebab(...),
    ":", kebab(...))`); around `first()` (`pascal(first(attr(route-parts of
    first(select(> method > api-action)))))`); around `replace()`
    (`title(replace(attr(id), "-", "_"))`); as entries' values, two in one
    declaration (`"field" title(attr(name)), "dialog-header"
    title(attr(name))`); in a computed name inside `:has()`
    (`parameter#(camel(current(attr(name of attr(id-property)))))`); on a
    target, reading its source (`label: title(attr(id));`)
  - only `kebab()`, `camel()`, `pascal()` and `title()` are written, so the
    other five, `words()` and `singular()` take the page's samples
  - `plural()`: into a custom attribute a computed name reads (`--plural-name:
    plural(attr(name));`, then `type#(scope(var(--plural-name)))`); rewriting
    the attribute it reads (`group-name: plural(attr(group-name));`); as
    `replace-all()`'s third argument; inside a `concat()` giving a list
  - `replace()`: one inside another, their second arguments `concat()`s
    (`replace(replace(attr(full-name of attr(type)), concat(".", attr(name of
    attr(type))), ""), concat(var(--base-namespace), "."), "")`);
    `replace-all()` on a list, its other two computed
    (`replace-all(attr(route-parts), attr(action-name),
    plural(attr(action-name)))`)
  - `split()`: into a custom attribute a nested rule reads (`--base-route:
    split(attr(value of attr(namespace)), ".");`, then `base-route:
    var(--base-route);`)
  - `without-words()`: on a text and on a list, with one word and with seven, an
    item left `""` then taken out by `without(..., "")`
- [ ] **Key call giving several texts:** an entry for each, none for none
  ([collection.md](lang/collection.md#child-nodes)), built with `split()` in
  hand.
  - twinned on `@source` and `@target`, as a target rule builds its child nodes
    through attachments, by other code; a map rule builds none, so no map twin,
    said in its NOTE
  - a type name and a block after the call go to every entry, and a text given
    twice renews its entry
- [ ] **Key call coverage:** more cases once it's built, the shapes the coverage
  sheets write, each a line of its case:
  - the call is always `distinct(select(...))` ending on `::x`, with a block:
    one step down (`groups: distinct(select(> parameter::section-name)) { key:
    "section"; };`); through an extension's own tests and `:not()`
    (`distinct(select(>
    method.api-action([http-method="GET"]):not(.initializer)::tab-name))`); from
    `:root`, with `scope()` in a computed operand (`distinct(select(:root
    *.ui-route([parent-path=(scope(attr(path of attr(ui-route))))]) >
    ui-route::section))`)
  - `split()` as the key takes the page's sample
- [ ] **Concat and join:** `concat()` and `join()`.
  - rolled between `@source` and `@target`, as the text functions are
  - `concat()` giving a text, a list when any argument is one, a list of one
    item too, and a none among them skipped: lines of its case
  - `join()` on a list attribute, on a `split()`, with `""` and with no
    separator, a `","`
  - in a map rule each is a `conversion-in-map`: a line each in the error case
    the text functions made
- [ ] **Concat and join coverage:** more cases once it's built, the shapes the
  coverage sheets write, each a line of its case:
  - `concat()` of texts: two parts to five, an attribute, a ref's node's,
    `var()` and `content()` among them (`concat("row.", var(--column-prop), ".",
    attr(prop of attr(ui-data of attr(label, attr(id-property)))))`,
    `concat("row.", content())`); as an entry's value (`"footer"
    concat(attr(name), ".FooterLabel")`); into a custom attribute (`--take-key:
    concat(...)`); reading through a `first(select(...))` (`concat("{",
    attr(parameter-name of first(select(> parameter >
    api-parameter[from="route"][route-position=1]))), "}")`)
  - in a selector, inside `:has()`: a computed operand
    (`[name=(concat("IEntityContext<", current(attr(full-name)), ">"))]`) and a
    computed name (`method#(concat("SingleBy", current(attr(name))))`)
  - `concat()` giving a list: a text and a list (`concat(plural(...),
    without(attr(action-name), ""))`, the second empty for an empty name); two
    lists (`concat(kebab(attr(base-route)), attr(route-parts))`, the first
    missing on a type with no namespace)
  - `join()`: only around that `concat()`, with `"/"`; one with no separator, a
    `","`, takes the page's sample
- [ ] **List functions:** `nth()`, `distinct()`, `without()` and `insert()`.
  - on values: rolled between `@source` and `@target`, each only computing
  - around a `select()` of nodes, into a list of refs: twinned on `@source` and
    `@map` for `nth()`, `distinct()` and `without()`, as a map rule turns what a
    call gives into attachments (`MapDeclaration`), other code
  - `insert()` in a map rule is a `conversion-in-map`: its line in that error
    case
  - `insert()`'s positions, each a line: `first`, `last`, `after()`, `before()`,
    a number, past the end, and an item the list lacks
- [ ] **List functions coverage:** more cases once it's built, the shapes the
  coverage sheets write, each a line of its case:
  - `without()`: only taking `""` out, of the list `without-words()` gave and of
    one text (`without(attr(action-name), "")`)
  - `insert()`: only at a number, a custom attribute's text: five rules in a
    row, at 2 to 6, on tiers `max-5` down to `max-1`, each reading the list the
    one before left (`route-parts: insert(attr(route-parts), 2, var(--rp-1));`);
    `first`, `last`, `after()` and `before()` take the page's samples
  - `distinct()`: only as a key call, in Key call coverage
  - `nth()`: no sheet writes it, so the page's sample is its line
- [ ] **Sort:** `to-sorted(list, key)`, a sorted copy, and `sort(key)`, sorting
  the list its attribute holds, a `ListFunction` beside `append()` and
  `remove()`; `item()` reading either key's item
  ([function.md](lang/function.md#item)), as it already reads `:some()` and
  `:every()`'s.
  - `to-sorted()`: twinned on `@source`, `@map` and `@target`: the key is read
    per item, on values and on nodes, and a map rule adds what it gives as
    attachments, after those already there, by other code
  - `sort(key)`: `@source` cases on a list of values, a hash and a list of child
    nodes; a `@map` twin ordering every attachment, an earlier rule's too; on
    `@target`, a list of values the rule gave, and its error's line on
    attachments, whose order only a map rule changes
  - numbers, texts, equal keys keeping their order and a none key going last:
    lines of each one's case
  - a list mixing numbers and texts fails, in its error case
  - `item()`'s message names both keys, the seven lines of
    `10-function/940-item-errors` following
  - `sort(key)`'s line in inspect's history: [inspect.md](docs/inspect.md)'s
    table of calls gains its row, and `98-output` its line
- [ ] **Sort coverage:** more cases once it's built, the shapes the coverage
  sheets write, each a line of its case:
  - only `to-sorted()`, in a map rule, around a `select()` of nodes, its key two
    reads from `item()` with no default, so those without an order go last
    (`to-sorted(select(> property.ui-data([visible])), attr(order of
    attr(ui-data of item())))`)
  - the `select()` reaching through two refs and a position
    (`select(::return-type -> type::generic-type-arguments(:first-child) -> type
    > property.ui-data([visible]))`)
  - a list of values, a key with a default, `item()` itself as the key and
    `sort(key)` take the page's samples
- [ ] **Move:** `move()`, a `ListFunction` beside `append()` and `remove()`, in
  the registry as they are, its `apply` growing past a list of values to a hash
  and a list of child nodes.
  - `@source` cases: a list of values, a hash's entry by its key, a child node
    by text and by `#`, and each position
  - `@map` twin: a map rule's attachments, moved by their source's ID, other
    code (`MapDeclaration`)
  - `@target`: a list of values the rule gave, and its error's line on what map
    rules attached
  - its line in inspect's history: [inspect.md](docs/inspect.md)'s table of
    calls gains its row, and `98-output` its line
- [ ] **Move coverage:** more cases once it's built, the shapes the coverage
  sheets write, each a line of its case:
  - one rule: a map rule's list, two pseudo-node steps down a target path, a
    node by `#` to `first`, at `!override`
    (`form-page:method#new-parent[type#form-sample]::sections(:first-child) >
    form-page--section !override { input-groups: move(#name, first); }`)
  - a hash, a list of values, `last`, `after()`, `before()` and a number take
    the page's samples
- [ ] **Tabs case:** make `lang/specs/81-tabs` pass and take it out of
  `IGNORED_FIXTURES`: the last item it needs, for its `distinct()`.

### Closing

- [ ] **Agent docs gap:** the functions this item built in the agents' pages
  (`cttt help language`, `target`), and `unbuilt` narrowed, as the last items
  did.
- [ ] **Grammar probe:** a run per [its
  README](misc/evals/grammar-probe/README.md), on Opus, Sonnet and Haiku, its
  tasks reaching the functions built; its gaps proposed for this item, its
  answer key brought up to date.
  - a probe gap (2 runs): a query page can't be expressed without `plural()`,
    and which nodes get a page is unsaid; map rules settle the latter, so check
    the probe's task against them
  - B3's opening reworded so it says the items stand on the model's schema:
    Haiku judged item 22 against the given schema alone in every run through
    2026-12-03-3

## ctt: Source Rules Live

The coverage check's source rules run but those needing relations or a later
item, tested with real runs:

- the coverage check's rules that then run uncommented, what ctt: Selectors and
  ctt: Functions built included, as neither touches the sheets; each hits a node
  of its `model.json`, its `// waits for:` line narrowed to what still waits,
  and its `tree.yml` extended
- the gaps met along the way fixed as they're met, a rule the pages don't back
  or a page a real rule shows wrong: settled in the page first, then in the rule
  or the code
- the iteration's gate probes ([specific.md](.agents/specific.md#parking)), with
  bug probes beside them, on what ctt: Selectors and ctt: Functions built too,
  as neither runs them
- then a grammar probe run
- a bench run, `make bench`, its row and a note in [speed.md](docs/speed.md),
  the first since those two items

---

milestone: language implementation

---
