# Plan

This week's items, in order: the target tree, before the rest of
[ROADMAP.md](ROADMAP.md); the first is next, the rest planned when they start.

**Pick up here:** ctt: Source Rules Live: Closing next. No grammar probe at
this parking: Closing's runs after the agent docs cut, and covers `auto { ... }`
and calls in lists too.

## ctt: Source Rules Live

The coverage check's source rules run, in
[misc/evals/baked-coverage/](misc/evals/baked-coverage/README.md), but those
needing relations or a later item. Its map and target rules stay as they are:
`components.ctts` waits for families, unions and `json`.

Each Sheets Live task, before Defaults or after, goes the same way. A rule is
uncommented and run by `make test`'s `baked-coverage`. It hits a node of
`model.json`; a member a rule names that the slice lacks is added, as baked's
playground has it. `tree.yml` gains what the rule gives, checked by hand against
baked's exports in `../baked`. A `// waits for:` line left names only what still
waits. A gap met, a rule the pages don't back or a page a real rule shows wrong,
is settled in the page first, then in the rule or the code, its case pending and
reviewed before code.

### Closing

- [ ] improve selector.md by moving what might belong to selectors/ pages to
  there and keep the selector.md minimal
  - shorthand versions should move to their long version, e.g., `[]` ->
    `:attr()`
  - the page list per section should go up in the section to catch it quickly
  - merge target only and both pseudo extensions into one section, keep the
    target only info in the table as well as in the corresponding page
  - the prose of target-only section of pseudo-extensions can go under a
    subsection under pseudo-extensions section
  - make the combinators have their own page like others
  - the id format deserves its own page as well
  - operators as well
  - and finally the pseudo nodes on a different page as well
  - that's my findings, you may do your own evaluation as well
- [ ] **What still waits:** every `// waits for:` line of a source rule, read
  once more: each names `rel()`, `opposite()`, JSON values, `@error` or
  the API target, nothing built. The coverage
  [README](misc/evals/baked-coverage/README.md) says what runs now.
- [ ] **Agent docs cut:** the agents' `selector` and `function` cut down:
  their split from `language` raised the tokens an agent reads (grammar probe
  2026-12-04).
- [ ] **Grammar probe:** a run after the cut, B3 gaining items on `!default`,
  its gaps proposed here.
- [ ] **Bench run:** `make bench`, its row and a note in
  [speed.md](docs/speed.md), the first since those two items.
- [ ] **Slowdown:** B-2026-12-05 in [speed.md](docs/speed.md), against
  B-2026-12-02-2: `inspect source 'method'` 9 ms against 3, three times,
  past the run-to-run third; compiling 119 ms against 102 to 103, the target
  92 to 157 against 79 to 134, within it. Rerun first, then trace what grew,
  inspect first; ctt: Selectors and ctt: Functions came between.

---

milestone: language implementation

---
