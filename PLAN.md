# Plan

The item in progress, from the language maturization milestone of
[ROADMAP.md](ROADMAP.md).

**Pick up here:** the first open task below, revising the migration plan; the
redesign is settled in [redesign/next.bake](redesign/next.bake), whose opening
comment lists what's settled; relations are settled in
[redesign/relations/](redesign/relations/), each file opening with what's
settled for its relation. No grammar probe: no built behaviour changed.

## bake: CSS-ify Schema Syntax

The source and target redesign, sketched in
[redesign/next.bake](redesign/next.bake) (2026-11-05);
[redesign/current.bake](redesign/current.bake) is the sheet it started from,
in today's syntax; `next.bake` adds a locale source exported per language and
pages in their namespace's folder.

The design is settled: [redesign/next.bake](redesign/next.bake) and each file
in [redesign/relations/](redesign/relations/) open with what's settled. Now
the project moves to it, one step at a time:

- [ ] revise this migration plan: the steps below are a draft
- [ ] scan the spec, [docs/language/](docs/language/README.md) and
      [docs/bake.ebnf](docs/bake.ebnf), against the new design: every
      construct, rule or case the redesign doesn't cover or contradicts,
      listed here as gaps and settled one by one before the rewrite
- [ ] the spec: [docs/language/](docs/language/README.md),
      [docs/bake.ebnf](docs/bake.ebnf), [docs/symbols.md](docs/symbols.md) and
      the agent docs, rewritten from those settled lists
- [ ] the corpus: every case in `specs/` rewritten to the new syntax, the
      changed ones pending until the implementation catches up
- [ ] the implementation, construct by construct, each turning its cases
      green
- [ ] wrap up:
      - remove [redesign/](redesign/) once all of it lives in the spec
      - audit for leftovers: grep the tree for the old syntax (`define`,
        `annotations {`, `c(`, `..query` as a relation, `source(`, `sibling(`,
        `context(`, `get(`, `:first`) and cross-check [ROADMAP.md](ROADMAP.md)
      - `sample/`, `evals/baked-coverage/` and the evals' setups in the new
        syntax; `README.md`'s sample and its real output rerun
      - `editors/nvim/syntax/bake.vim` for the new keywords and symbols
      - [docs/architecture.md](docs/architecture.md) for any structural change
      - a grammar probe run, its gaps added to the roadmap
