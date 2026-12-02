# Plan

This week's items, in order: the target tree, before the rest of
[ROADMAP.md](ROADMAP.md); the first is next, the rest planned when they start.

**Pick up here:** ctt: Selectors, planned with the user on 2026-12-02: Some and
every spec, its first task: its three proposals and its "settle then" asked
first, one at a time, then the pages written, no case or code before their
review. No grammar probe at this parking: no code changed since 2026-12-02's
runs, only sheets, pages and this plan.

## ctt: Selectors

What the domain and REST sheets lean on most ([selector.md](lang/selector.md)).

### Tasks (11)

- [ ] **Some and every spec:** the pages gain `:some(list, selectors)` and
  `:every(list, selectors)`, a list never matched as one value: the first holds
  when the selectors match for some item of the list, the second when they do
  for every item, `item()` giving the item, `method:some(var(--command-names),
  #(item()))`; JavaScript's words, as neither CSS nor Sass has one. Written once
  every gap is closed, before any part is built:
  [selector.md](lang/selector.md), its warning naming both as not built;
  [function.md](lang/function.md#item), whose `item()` reads only a `sort()` key
  today and fails anywhere else; [cttl.ebnf.md](lang/cttl.ebnf.md);
  [unbuilt.md](lang/agents/unbuilt.md); and their lines in
  `99-not-supported/080-selector-read`.
  - settled: the two names, and a list handled where the reader sees it, never
    by `#(...)` or `(...)` alone
  - proposal: `#(...)` and `(...)` take one value, a list there a type mismatch
  - proposal: the item is read by `item()`, the function `sort()`'s key reads
  - proposal: an empty list, or none, matches no node in `:some()` and every
    node in `:every()`
  - settle then: the second argument, selectors each ending at the node, as
    `:is()` takes, or subtype selectors only, as `::x(...)` takes
  - the coverage sheets' three rules reading a list are rewritten with it, their
    waiting lines naming `:some()`
- [ ] **Pseudo-extensions:** `:not()`, `:has()` and `:is()`, as
  [Pseudo-extensions](lang/selector.md#pseudo-extensions) has them.
  - `:is()` and `:not()`: rolled, their lines dealt among `@source`, `@map` and
    `@target`, as one subtype selector serves every kind (`Compound#matches?`),
    its paths always walked on the source
  - `:has()`: rolled the same way, its relative selector going through
    `Search#from` on every kind
  - their check errors: twinned, an error on the source, a warning per source
    type on a target
- [ ] **Pseudo-extensions coverage:** more cases once it's built, the shapes the
  coverage sheets write, each a line of its case:
  - `:not()`'s argument: one test (`:not(.initializer)`, `:not([is-nullable])`,
    `:not(#index)`); a list (`:not([is-abstract], .transient, .scoped)`); two
    tests of one compound (`:not(.transient.locatable)`); a typed compound
    (`*.ui-route:not(menu-route#index)`); a path (`:not([is-enum],
    namespace#system type)`); an extension's or a ref's own tests
    (`:not(.api-parameter([from="route"]))`,
    `:not([base-definition[declaring-type.service]])`)
  - `:has()`'s argument: a child step (`:has(> parameter)`); two (`:has(>
    constructor > parameter[x])`); a pseudo-node
    (`:has(::route-parts(:nth-child(2)))`, with positions); on the node a ref
    points at (`[query-type:has(> method#x)]`); none walks down with a space,
    which the page allows, so a line of the case does
  - `:is()`'s argument: tests of one attribute (`:is([action-name="Update"],
    [action-name="Set"])`); IDs, in backticks too, beside extensions
    (``:is(#uri, #`Guid?`, .primitive)``); one extension with different tests
    (`:is(.api-parameter([from="body"]), .api-parameter([from="form"]))`); a
    ref's nested tests (`:is([property-type#string],
    [property-type[is-enum][name$="Status"]])`); a path in a target rule, walked
    on the source (`input:is(type#report-page-sample method#with
    parameter)::content`)
  - one inside another: `:not(:has(> parameter))`; `:not(:has(>
    parameter:not([is-optional])))`; `:has()` in a `:not()` list
    (`:not([is-static], :has(> x))`); `:is(:not(:has(::x(:nth-child(4)))), .y)`;
    `:has(> method.initializer:has(> parameter))`
  - several on one compound:
    `method:not(.external)[is-public]:not([is-static])`,
    `type:not([is-abstract]):has(> x):has(> y)`, `&:not(.ui-route):is(:has(>
    parameter), .y)`
  - where one stands: the last compound; an earlier one
    (`method:not(.initializer) > api-action`); before a pseudo-node
    (`content:method:not(.x)::content`); after `&` in a nested rule; in
    `select()`, at its end, before `::x` and after `->` (`select(::return-type
    -> type > property:not(.list-of))`); in `::content(...)`
    (`input::content(:is(#string, .primitive))`); beside `:x` on a target
    (`button:method:not(.ui-route):has(> parameter)`)
- [ ] **Range matchers and computed operands:** attribute selectors' range
  matchers (`[value>=100]`) and computed operands.
  - range matchers: rolled among `@source`, `@map` and `@target`, the attribute
    selector's matcher serving every kind
  - their type mismatch: twinned, an error on the source, a warning per source
    type on a target
  - computed operands: twinned on `@source`, `@map` and `@target`, as the rule's
    node is a target node there, `attr()` reading its source
- [ ] **Range matchers and computed operands coverage:** more cases once it's
  built, the shapes the coverage sheets write, each a line of its case:
  - range matchers: only `>=` and `<`, paired on one attribute
    (`enum-value[value>=100][value<200]`); `>` and `<=` get their lines beside
    them
  - computed operands: only after `=`: the rule's node read from two steps down,
    inside `:has()` (`type:has(> constructor >
    parameter[parameter-type[name=(concat("I<", attr(full-name), ">"))]])`); in
    a map rule's `select()`, after `&` (`select(& >
    parameter[section-name=(attr(id))])`); two in one extension's tests
    (`*.ui-route([parent-path=(attr(path of
    attr(ui-route)))][section=(attr(id))])`)
- [ ] **Computed name:** `#(expr)`, the computed `#name`.
  - twinned on `@source`, `@map` and `@target`, as computed operands are
- [ ] **Computed name coverage:** more cases once it's built, the shapes the
  coverage sheets write, each a line of its case:
  - a custom attribute the rule itself sets, read in its `select()`
    (`--plural-name: plural(attr(name)); query-type: first(select(::namespace >
    type#(var(--plural-name)):not(.query)));`)
  - the rule's node read from two steps down, inside nested `:has()`
    (`type:has(> method.initializer:has(> parameter#(camel(attr(name of
    attr(id-property))))))`)
  - on the node a ref or the parent points at (`[query-type:has(>
    method#(x))]`), and on a target with a custom attribute passed down the
    target tree (`page:type { --page-type: attr(name); }`, then
    `data-table--column:property[property-type#(var(--page-type))]`)
- [ ] **Some and every:** `:some()` and `:every()` built as the pages have them
  by then, and `item()` for the two, `sort()`'s own use staying with ctt:
  Functions.
  - twinned on `@source`, `@map` and `@target`, as computed operands are, the
    list computed from the rule's node
- [ ] **Some and every coverage:** more cases once it's built, the shapes the
  coverage sheets write, each a line of its case:
  - a custom attribute's list, set in `@config`: in the last compound
    (`method:some(var(--command-names), #(item()))`), inside `:has()` and after
    `:is()`
  - `:every()`: no sheet writes it, so its lines mirror `:some()`'s
- [ ] **Scope, siblings and positions:** `:scope`, `~` (on source nodes only),
  and a list's positions: `:first-child`, `:nth-child(n of S)` and the rest,
  inside `::x(...)`, which runs without them today, and on a node too (`class >
  method:nth-child(2)`), an attribute that isn't a list counting as a list of
  one.
  - `:scope`: twinned on `@source`, `@map` and `@target`: `select(:scope)` gives
    the node on the source, its source on a target
  - `~`: `@source` cases; on `@map` and `@target` inside `select()` only, and
    its line in the `source-only-selector` case
  - positions, on a node and in `::x(...)`: twinned on `@source`, `@map` and
    `@target`, as the target counts attachments, by other code (`ContentPlace`,
    `Automaton`)
- [ ] **Scope, siblings and positions coverage:** more cases once it's built,
  the shapes the coverage sheets write, each a line of its case:
  - `:scope`: only as `select(:scope)` in a map rule, a target node attaching
    its own source (`inputs: select(:scope);`)
  - `~`: no sheet writes it, so the page's sample is its line
  - positions: only `:first-child` and `:nth-child(n)`, always in `::x(...)`:
    twice down a target path (`tabbed-page::tabs(:first-child) >
    tab::contents(:nth-child(2)) > content`); in a map rule's own selector
    (`form-page::sections(:first-child) > form-page--section`); as "n or more"
    inside `:has()`, on a list of values and one of nodes
    (`:has(::route-parts(:nth-child(2)))`,
    `:not(:has(::enum-values(:nth-child(4))))`); before `->` on a list of refs
    (`::generic-type-arguments(:first-child) -> type`); `:last-child`,
    `:only-child`, `:nth-last-child`, `of S` and a position on a node take the
    page's samples

### Closing

- [ ] **Agent docs gap:** the selectors this item built in the agents' pages
  (`cttt help language`, `target`), and `unbuilt` narrowed, as the last items
  did.
- [ ] **Grammar probe:** a run per [its
  README](misc/evals/grammar-probe/README.md), on Opus, Sonnet and Haiku, its
  tasks reaching the selectors built; its gaps proposed for this item, its
  answer key brought up to date.

---

milestone: language implementation

---
