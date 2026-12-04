# Plan

This week's items, in order: the target tree, before the rest of
[ROADMAP.md](ROADMAP.md); the first is next, the rest planned when they start.

**Pick up here:** ctt: Functions: Functions: Help topics is done, awaiting
review: `cttt help function plural` prints a page, the topics read from
function.md's links. Text functions next. No bench before Closing's Utilities
bench.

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

### Functions (15)

- [x] **Help topics:** each page in `lang/functions/` a `cttt help` topic of its
  own, `function` and its name, as Go's `go help mod tidy` has subtopics (`cttt
  help function plural`), so function.md's links turn into those commands and
  `--search` reaches the pages; `cttt help`'s list of topics shows them under
  `function`, one line of names. The agent docs keep their place
  and style, [language.md](lang/agents/language.md) and
  [unbuilt.md](lang/agents/unbuilt.md) holding the functions as they do, updated
  as they're built; the pages get no agent version, so under an agent help
  refuses them, as it does `function`. A code step, before the functions
  themselves.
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
- [ ] **Article:** `article()`, a text function as [its
  page](lang/functions/article.md) has it, calling `Ctt::Wording.article`, and
  built as the text functions are. Its corpus first, its lines pending, then a
  stop; no code before:
  - `10-function/200-text-functions`: a line per sound the page names, `a
    user`, `an hour`, `an XML`, rolled and dealt as the other text functions
  - `201-text-function-lists`: a list given, each item converted
  - `950-text-function-errors`: a number's type mismatch, twinned on `@source`
    and `@target`, and `11-target/911-map-check-errors`' line for a map rule
  - `902-argument-counts`: its line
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
  ([item.md](lang/functions/item.md)), as it already reads `:some()` and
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
- [ ] **Utilities bench:** a `make bench-utils` run once every `Ctt::Wording`
  change of this item is in, against B-2026-12-04-5 in
  [speed.md](docs/speed.md), its row and note there; no run before this task.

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
