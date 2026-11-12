# Plan

The item in progress, from the language maturization milestone of
[ROADMAP.md](ROADMAP.md).

**Pick up here:** the open item of Corpus and code below, its second bulk:
`08-selector`'s `004-nested-filters`, `006-attr-filter`,
`901-unknown-filter-attribute` and `904-kind-filter-on-source`, its specs
written; the code step is next, after their review: `006` passes as it is,
`004` needs a miss on `.x(filters)` to show the values its filters tested
(`but its child has path="other"`, `its child's path is missing` when it has
none) instead of the child node's generated ID, `901` a filter nested in
`.x(...)` checked against its kind, and `904` its code renamed from
`kind-pseudo` to `kind-filter-on-source`. No grammar probe until the wrap-up,
which runs one.

## bake: CSS-ify Schema Syntax

The source and target redesign (2026-11-05), now in the docs but for the points
under Before closing; its sketches are in git history:
`git show 5e0ceff:redesign/next.bake`.

The code moves what it builds to the new syntax, with no dual syntax; `@map`,
`@target`, `rel()`, most expressions and the target exports stay unbuilt blocks,
warned and skipped, for the roadmap's later items.

### Corpus and code

Case by case, TDD, at most five a bulk, each reviewed, in the docs' page order,
each case built on the earlier ones and with literal names. Cases not yet
rewritten (in `IGNORED_FIXTURES`), `evals/baked-coverage/` and
`agent_docs_spec.cr` stay pending until their turn. An expected error or warning
carries its [errors.md](docs/language/errors.md) code and wording:

- [ ] rule, selector, declaration and function: `none`, values, filters; their
      parsers split by the parser rule in
      [docs/architecture.md](docs/architecture.md) (`SelectorParser`,
      `FilterParser`, `DeclarationParser`, `ValueParser`), counted over the
      whole grammar; `09-declaration/904-misplaced-declarations` drops its `id`
      line, now `01-tree/911-id-edited`; `.x` only on a mark, a child node or a
      ref, primitive data (a primitive, a list of them, `json`), a relation, or
      filters on a list of marks (`.tags(...)`) `dot-filter` with a case:
      `MarkFilter` takes any attribute today; calls beyond `exclude()` (built on
      a list of values: one or more values), each a file in `functions/`
      (`Functions::LISTS`, `ListFunction#apply` growing past a list as they
      need); `exclude(select(...))`, removing list items too, each list's
      numbers never reused until it's emptied
      ([tree.md](docs/language/tree.md#id)), so a removal changes no other
      item's generated ID; the old `006-edit-instances`'s removal that changed
      nothing (`git show 231bb00:specs/04-extension/006-edit-instances/`)

### Before closing

- [ ] the settled points not in the docs yet: in
      [cross-link.md](docs/language/cross-link.md#roles), a far end's attribute
      merging with a role's of the same type (role-conflict covers only another
      type), and a rule's `label: none` on a reached far end sorting with the
      relation's write, the last winning
- [ ] which of the design's reasons the docs give a reader, as plain facts: the
      target built whole, as an export's rules select on the built tree; only a
      relation has an opposite; `~` on the source side only, for performance, no
      re-matching keeping the target build a single pass (revisit if a sheet
      truly needs the target's own structure); inline data free-form JSON;
      inline kinds (`data-table--column`), as baked has such pairs, with no
      better name without magic; numbers and operators waiting for a sheet
      needing them
- [ ] go over every page of [docs/language/](docs/language/README.md) and do
      what can be done before closing this item, refactorings and structure
      changes included

### Wrap up

- [ ] revisit `error:` ([declaration.md](docs/language/declaration.md#error)),
      settled 2026-11-10 for G15 but not sure: a reserved declaration name that
      fails the build, its code `declared-error`
- [ ] the unit specs: only what the corpus can't observe stays, in the new
      vocabulary; the rest becomes cases
- [ ] `evals/baked-coverage/` and the evals' setups in the new syntax. The
      coverage sheets' rules take the answers settled 2026-11-09/10, whose
      numbers they no longer cite: ref lists `ref(type)*` (G2); `attr()` in a
      filter reading the rule's node (G4); every `$def` a kind, so plain data is
      child nodes (G5); `:nth-child(n of S)` and `:nth-last-child(n of S)` for
      counts, not `:count()` (G10, U7); API values as API target nodes (G11, in
      the roadmap's More Targets); calls in a target kind, not in JSON (G6's
      rest); `error:` for assertions (G15); edits skipping kinds without the
      attribute (U1); target values never read, so written from the members
      (U3); data kinds as target schema kinds (U9); `add(--locale-keys, ...)`
      for `l(...)` and runtime lookup keys (U14); backticks for exact names, ``
      #`int?` `` (Q3)
- [ ] the agent docs, [language.md](docs/agents/language.md),
      [cli.md](docs/agents/cli.md) and [inspect.md](docs/agents/inspect.md), in
      the new syntax, from the settled human docs
- [ ] add a `--human` flag to cancel `--agent` or make sure it's human mode even
      if in an agent environment
- [ ] every keyword of [bake.ebnf](docs/bake.ebnf) has its ASCII railroad in
      its concept's file in [docs/language/](docs/language/README.md)
- [ ] the full ASCII railroad of the grammar, every named railroad together,
      next to [bake.ebnf](docs/bake.ebnf)
- [ ] `editors/nvim/syntax/bake.vim` for the new keywords and symbols
- [ ] [docs/architecture.md](docs/architecture.md) for any structural change,
      and [.agents/specific.md](.agents/specific.md)'s corpus and sheet style
      sections
- [ ] sync [ROADMAP.md](ROADMAP.md) with the code: drop what's built, and add an
      item for each construct a page of
      [docs/language/](docs/language/README.md) describes and its "Not built
      yet" warning lists that no roadmap item builds yet (as `any` on the source
      lacked one)
- [ ] audit for leftovers: grep the repo for the old syntax (`define`,
      `annotations {`, `c(`, `..query` as a relation, `source(`, `sibling(`,
      `context(`, `get(`, `:first`, `localize`, `#("`) and for `Gap:` alerts and
      `gap:` comments, and cross-check [ROADMAP.md](ROADMAP.md)
- [ ] the last spec versus corpus check, on the whole corpus, as each
      iteration's gate runs it ([.agents/specific.md](.agents/specific.md)), by
      agent probes reading only [docs/language/](docs/language/README.md) and
      `specs/`: every case respects the spec, and every decision a case relies
      on, worth a reader knowing, is in the spec; each finding fixed in the case
      or the doc; deeper than the gates: an agent per group of cases and its
      page, each expectation it questions backed by the spec line it quotes,
      none quoted a gap
- [ ] a three persona inconsistency probe run
- [ ] a grammar probe run, its gaps added to the roadmap
- [ ] a perf test: `make bench` (`cli/bench/`) in the new syntax, on a tree of
      thousands of nodes without given IDs in long lists, compared with the run
      before this item: the load's type check and dropping of undeclared
      attributes, generated IDs hashed per node (`Node#id`, memoized), `#x` that
      may be a generated prefix narrowing by kind instead of the name index
      (`NodeIndex`), and inspect's short IDs comparing each node with all its
      siblings (`Id#shown`, quadratic in a list's length); a slowdown fixed or
      recorded in [docs/speed.md](docs/speed.md). Measured 2026-11-11, debug
      build: hashing itself is cheap (a `#x1a2b3c` rule over 20,000 items runs
      in 10 ms), but `inspect source 'child'` on one list of 20,000 takes 26 s
      with given IDs and 42 s without, even under its 1,000-line limit:
      `Node#shown_id` maps every sibling's ID for each node, given or not

---

milestone: language maturization

---
