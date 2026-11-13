# Plan

The item in progress, from the language maturization milestone of
[ROADMAP.md](ROADMAP.md).

**Pick up here:** the first task under Wrap up, the grammar probe's gaps from
the 2026-11-13 run, then its rerun.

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

### Wrap up

- [ ] the grammar probe's gaps (run 2026-11-13, evals/grammar-probe/README.md),
      then a rerun:
      - selector.md says text in an operand is always quoted, but not what an
        unquoted one gives: link it to `unquoted-text`, with an operand line in
        that section's sample (`[name$=description]`)
      - brackets nesting more than one level: a sample, e.g.
        `parameter[method[type#order]]`, the method's own parent tested
      - `bake inspect` takes one selector, not a comma list: say so in
        inspect.md and the agent's, or take a list (the user's call)
      - the agent docs complete, as the language spec is:
        docs/agents/language.md covers every page of docs/language/, unbuilt
        parts too, each marked so, in short (targets, map and target rules,
        functions, custom properties, localizing with `add(--locale-keys,
        ...)`), so an agent needs no human topic; C read eight topics and
        grepped all of them for want of it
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
