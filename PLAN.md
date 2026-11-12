# Plan

The item in progress, from the language maturization milestone of
[ROADMAP.md](ROADMAP.md).

**Pick up here:** the first task under Before closing, CSS's words: docs,
corpus and the code's classes, codes, messages and keys are migrated, the suite
green; left, the code's methods, variables and comments still saying `kind` and
`filter`. No grammar probe until the wrap-up, which runs one.

## bake: CSS-ify Schema Syntax

The source and target redesign (2026-11-05), now in the docs but for the points
under Before closing; its sketches are in git history:
`git show 5e0ceff:redesign/next.bake`.

The code moves what it builds to the new syntax, with no dual syntax; `@map`,
`@target`, `rel()`, most expressions and the target exports stay unbuilt blocks,
warned and skipped, for the roadmap's later items.

### Before closing

Each task is a bulk, specs then code, at most five cases, each reviewed; an
expected error or warning carries its [errors.md](docs/language/errors.md) code
and wording. `evals/baked-coverage/` and `agent_docs_spec.cr` stay pending
until Wrap up.

- [ ] CSS's words, as the naming rule asks, settled 2026-11-12 and in the docs
      ([selector.md](docs/language/selector.md)'s table of departures): "kind"
      is "type" ("node type" where a data type could be meant; `TYPE`,
      `<node-type>`, `$type` in a schema file, `type` in inspect's answers);
      "filter" goes for CSS's selector names (type, subtype, ID, extension and
      attribute selectors, `attr-matcher`, pseudo-extension, pseudo-node);
      `:kind()` is `:source-type()`; codes `missing-node-type`,
      `wrong-node-type`, `source-type-on-source`. Specs next: fixtures and
      expectations renamed (`$kind`, inspect's `kind`, error codes and messages,
      case folders named after filters), then code (classes, codes, messages,
      [docs/architecture.md](docs/architecture.md)); the agent docs follow at
      Wrap up
- [ ] `.x` only on a mark, a child node or a ref, an
      [`extension-selector`](docs/language/errors.md#extension-selector) error
      on primitive data (a primitive, a list of them, `json`) or a relation, and
      subtype selectors after what holds a value, a
      [`selector-on-value`](docs/language/errors.md#selector-on-value) error
      (`.entity(...)`, `.tags(...)`, `[rank[...]]`), with cases; `ExtensionSelector`
      takes any attribute today; `json` and relations aren't built, so their
      shapes wait for them
- [ ] the old `006-edit-instances`'s removal that changed nothing, as a case
      (`git show 231bb00:specs/04-extension/006-edit-instances/`)
- [ ] `exclude(select(...))`, removing list items too, each list's numbers never
      reused until it's emptied ([tree.md](docs/language/tree.md#id)), so a
      removal changes no other item's generated ID
- [ ] the parsers of rule, selector, declaration and value split by the parser
      rule in [docs/architecture.md](docs/architecture.md) (`SelectorParser`,
      `SubtypeSelectorParser`, `DeclarationParser`, `ValueParser`), counted over the
      whole grammar; a refactoring, the suite staying green
- [ ] the iteration gate ([.agents/specific.md](.agents/specific.md)'s
      Parking): a spec versus corpus check on the running cases, by read-only
      agent probes, a few groups of pages and their cases each, reading only
      [docs/language/](docs/language/README.md) and `specs/`; findings reported
      first, then fixed as specs, then code
- [ ] the sample grown with what this item built: in `sample/`, nested selectors
      and their misses (`.x(...)`, `[x[...]]`), the parent's shadow attribute
      (`[method#update]`) and `&`, placed or pasting a step (`&::x`), for the
      `inspect` shows to answer; in `sample/showcase/error`, the new syntax
      errors (`&node`, a type before `&` on a parent naming one, a declaration
      outside a rule, `[a.b="x"]`, a space after a marker)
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
      inline node types (`data-table--column`), as baked has such pairs, with no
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
      selector reading the rule's node (G4); every `$def` a node type, so plain
      data is child nodes (G5); `:nth-child(n of S)` and
      `:nth-last-child(n of S)` for counts, not `:count()` (G10, U7); API values
      as API target nodes (G11, in the roadmap's More Targets); calls in a
      target node type, not in JSON (G6's rest); `error:` for assertions (G15);
      edits skipping node types without the attribute (U1); target values never
      read, so written from the members (U3); data node types as target schema
      node types (U9); `add(--locale-keys, ...)` for `l(...)` and runtime lookup
      keys (U14); backticks for exact names, ``
      #`int?` `` (Q3); then `baked-coverage` comes off `IGNORED_FIXTURES`, left
      empty
- [ ] the agent docs, [language.md](docs/agents/language.md),
      [cli.md](docs/agents/cli.md) and [inspect.md](docs/agents/inspect.md), in
      the new syntax, from the settled human docs; then `agent_docs_spec.cr`
      runs again, no longer pending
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
- [ ] a full spec gap run (things that are not tested and potentially find a
      bug)
- [ ] a grammar probe run, its gaps added to the roadmap
- [ ] a perf test: `make bench` (`cli/bench/`) in the new syntax, on a tree of
      thousands of nodes without given IDs in long lists, compared with the run
      before this item: the load's type check and dropping of undeclared
      attributes, generated IDs hashed per node (`Node#id`, memoized), `#x` that
      may be a generated prefix narrowing by node type instead of the name index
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
