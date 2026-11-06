# Plan

The item in progress, from the language maturization milestone of
[ROADMAP.md](ROADMAP.md).

**Pick up here:** the first open task below, in
[redesign/next.bake](redesign/next.bake); relations are settled in
[redesign/relations/](redesign/relations/), each file opening with what's
settled for its relation. No grammar probe: no built behaviour changed.

## bake: CSS-ify Schema Syntax

The source and target redesign, sketched in
[redesign/next.bake](redesign/next.bake) (2026-11-05);
[redesign/current.bake](redesign/current.bake) is the same sheet in today's
syntax, with the same input and output. Change both together.

- [ ] settle what `map` puts into a list. Decided: pages go into the root's
      `pages` (`:root { pages: … }`); no `add`/`remove`; `page-title { actions:
      button; }` places at every position,
      `::actions(:source(method.initializer)) { content: button; }` at some.
      `content` sets what any place holds, so no kind has a `content` field
- [ ] `map` rules take the same two forms, with `select(selectors)` as values:
      `page-title { actions: … }` and `page-title::actions { content: … }`. They
      merge: each rule adds its entries, in order, a source node reached twice
      getting one position (target rules: the last value wins). A later rule
      takes entries out with `exclude(select(…))`, or at positions picked by
      their source, `::columns(:source(…)) { content: none; }`. `include` for
      sheets becomes `@require`, JavaScript's word, so it doesn't pair with
      `exclude`
- [ ] settle a target node's link to its source. Decided: `:source(…)` filters a
      node or position by its source; what `attr()` and `.label` read on a
      target node is still open
- [ ] settle anchoring `map` entries. Decided: an entry is relative to the
      owner's source, as inside `:has()` (`select(> method)`); one starting with
      `:root` searches from the source's root
- [ ] settle `@export`'s forms. Decided (2026-11-06): keyed by side, as `@define
      schema` is (`@export { source: "…"; target { page: "…"; } }`), a whole
      side or nodes of a kind. A run does only what its exports need, while
      syntax is checked whole. No export: nothing runs. Source exports only:
      source rules only. A `page` export: source rules, then the maps making a
      `page`, drilling down, each drill running the target rules it reaches. To
      consider: inline JSON in a target, the mirror of `@import`, merged with
      what maps build, and run through the target rules too. The page path
      concatenates by juxtaposition (`"out/pages/" attr(path) …`), which doesn't
      work there: find its form.
- [ ] settle localization: `localize()` and the locale export
- [ ] settle expressions: calls are prefix now (`localize(title(attr(name)))`);
      the functions spec still chains. Decided: `c()`, `context()`, `sibling()`
      and `source()` go. `select(selectors)` gives source nodes in model order,
      relative to `:scope`, the rule's own node, or from `:root`, `->` allowed,
      which reverses the functions spec's "selectors stay out of expressions";
      `select(&)` is the parent rule's node, and `&` is `:scope` in a rule that
      isn't nested. `first()` picks one; a to-one given several is an error.
      `attr(name of node, fallback)` reads any node's field, `of` defaulting to
      `:scope`, the fallback where CSS has it; nesting walks (`attr(title of
      attr(ui-data))`). `get` gives none when nothing matches, and a ref given
      none stays unset. Every list field merges: each rule adds, `exclude()`
      takes out, `none` empties; a single value's last write wins. `var()`
      inherits along the path the selector walked, refs included, a deeper value
      overriding it there; variables have no phase, both phases see them
- [ ] `@define schema` takes a file, inline JSON Schema, or a CSS-like syntax
      simpler than JSON Schema, to settle: kinds, flags, refs, relations, enums,
      `?` and `*` (`type { entity: flag; label: rel(property, label)?; }`;
      relations as [redesign/relations/](redesign/relations/) settles them). A
      kind can be inline, named after its field. `@define schema`, `@import` and
      `@export` are keyed by side: `source: "…";` for a whole side, `source {
      type { … } }` per kind; rules stay in `@source`, `@map` and `@target`
- [ ] several schemas merge as JSON: objects by key, arrays by union
- [ ] `flag`: `auto` (stored `active`) or `none`, placed in the build phase.
      `auto` marks any flag, node or ref present; a ref marked `auto` waits for
      a rule to give it its target, and one left `auto` is an error
- [ ] a field names its kind directly for an owned node (`title: page-title;`,
      `component: any;`), and `ref(kind)` for a link, an id a space never walks
      (`label: ref(property)?;`); in arrays too
- [ ] values: a node field takes `auto` (its one kind, empty), `{ … }` (built,
      then configured), `kind;` or `kind { … }` (where it allows any kind) and
      `none`. The field's type decides the phase: flags, nodes and refs build,
      plain values configure; writing a ref is a build. A long list may span
      lines, an item per line, against the one-line style for a single
      declaration
- [ ] selectors: `.x` is short for `[x]`, for flags and nodes; `..x` is short
      for `:rel(x)`, a node having relation x (`type..label`). `::x` is field x
      itself, alone only for `content` or a list's positions; `>` steps into an
      owned node and `->` crosses a ref or a relation, both one step, the
      compound after either filtering where it lands (`query::of ->
      type.entity`); a space walks owned descendants, never across refs; spaces
      around `->` are optional, spaced by style; `->` has no long form, as `>`
      hasn't, so `:relation()` goes. `~` is CSS's sibling combinator, later
      siblings only, in `:has()` too. A list's positions are its children:
      `:first-child`, `:last-child` and `:nth-child(n of S)`, replacing bake's
      `:first`, `:last` and `:nth(n)`
- [ ] top-level statements are at-rules, as in CSS: `@require` (sheets),
      `@config`, `@layer`, `@define`, `@import` and `@export` (JSON), `@source`,
      `@map`, `@target`; so a kind named `source` never clashes
