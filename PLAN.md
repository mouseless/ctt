# Plan

The item in progress, from the language maturization milestone of
[ROADMAP.md](ROADMAP.md).

**Pick up here:** the relations shortcut, first task below, at the define
side in [redesign/relations.bake](redesign/relations.bake); then the rest in
[redesign/next.bake](redesign/next.bake). No grammar probe: no built behaviour
changed.

## bake: CSS-ify Schema Syntax

The source and target redesign, sketched in
[redesign/next.bake](redesign/next.bake) (2026-11-05);
[redesign/current.bake](redesign/current.bake) is the same sheet in today's
syntax, with the same input and output. Change both together.

- [ ] settle a shortcut for relations, worked out in
      [redesign/relations.bake](redesign/relations.bake): a section per
      relation, its verbose form, then a `SHORTCUT` part proposing the same
      output shorter. Decided (2026-11-06): relations are one-way, to one or to
      many, or two-way, one to one or one to many; many to many is two one to
      many through a node between, and a symmetric ref is a many to many on one
      field. Each end has a role: the end holding a ref has it as an inline
      kind holding that ref, named after the far role and kind (`has-label: {
      label-property: ref(property)?; }?`, `has-keys` for a list); an end
      holding none has it as a flag (`label: flag`). So one-way is half of
      two-way, the far role then also holding a ref back, and each end says
      whether it's optional. Either end of a two-way relation gives the other
      its role through a rule per end, `:not()` stopping at an end that has it.
      Tried and dropped: inverse refs in the schema (`ref(type)? query`),
      shared `* { of: … }` rules, `closest(selector)` (variables are the way,
      not specific functions). Proposed, not agreed: the `SHORTCUT` parts (a
      one-ref role takes its ref as its value, `::role ..` crosses it), and
      for the define side, `ref(property.label)` naming the far role, defining
      it and replacing the completion rule; two-way's ref back stays open.
      Open: whether source rules add to a list ref (a part adding itself to
      its whole)
- [ ] settle what `map` puts into a list. Decided: pages go into the root's
      `pages` (`:root { pages: … }`); no `add`/`remove`; `page-title { actions:
      button; }` places at every position,
      `::actions(:source(method.initializer)) { content: button; }` at some.
      `content` sets what any place holds, so no kind has a `content` field
- [ ] `map` rules take the same two forms, with `source(selectors)` as values:
      `page-title { actions: … }` and `page-title::actions { content: … }`. They
      merge: each rule adds its entries, in order, a source node reached twice
      getting one position (target rules: the last value wins). A later rule
      takes entries out with `exclude(source(…))`, or at positions picked by
      their source, `::columns(:source(…)) { content: none; }`. `include` for
      sheets becomes `@require`, JavaScript's word, so it doesn't pair with
      `exclude`
- [ ] settle a target node's link to its source. Decided: `:source(…)` filters a
      node or position by its source; what `attr()` and `.label` read on a
      target node is still open
- [ ] settle anchoring `map` entries. Decided: an entry is relative to the
      owner's source, as inside `:has()` (`source(> method)`); one starting with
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
- [ ] settle expressions: calls are prefix now (`localize(title(attr(name)))`),
      `context()` replaces `c()`; the functions spec still chains. Navigation
      too: `attr(ui-data.title)` reads badly, find a better form. Decided: `get`
      and `sibling(name)` give none when nothing matches, and a ref given none
      stays unset. `source(selectors)` gives source nodes, which reverses the
      functions spec's "selectors stay out of expressions". `var()` inherits
      along the path the selector walked, refs included, a deeper value
      overriding it there; variables have no phase, both phases see them
- [ ] `@define schema` takes a file, inline JSON Schema, or a CSS-like syntax
      simpler than JSON Schema, to settle: kinds, flags, refs, enums, `?` and
      `*` (`type { entity: flag; label: ref(property)?; }`). A kind can be
      inline, named after its field (`locatable: { of: ref(type)?; }?;`: the
      node marks it, its query optional). `@define schema`, `@import` and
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
- [ ] selectors: `.x` is short for `[x]`, flags included. `::x` is field x
      itself, alone only for `content` or a list's positions; `>` steps into an
      owned node and `..` crosses a ref, both one step, the compound after
      either filtering where it lands (`query::of .. type.entity`); a
      space walks owned descendants, never across refs; spaces around `..` are
      optional, spaced by style; `..` has no long form, as `>` hasn't, so
      `:relation()` goes; `~` is CSS's sibling combinator, in `:has()` too
      (`:has(~ type#(var(--x)))`)
- [ ] top-level statements are at-rules, as in CSS: `@require` (sheets),
      `@config`, `@layer`, `@define`, `@import` and `@export` (JSON), `@source`,
      `@map`, `@target`; so a kind named `source` never clashes
