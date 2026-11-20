# Plan

The item in progress, from the language maturization milestone of
[ROADMAP.md](ROADMAP.md).

**Pick up here:** Closing, top to bottom: the bugs under Missing cases, TDD in
bulks of 5. Per bulk: write the failing cases first and show them red (`make
test`), wait for review; then fix and refactor, green, wait for review. No doc
changes for a bug. Bulk 1 (entry on a child node, tree child-node shapes, a
tree fraction, `match(1.5)`, `a/./`) is done, uncommitted. Bulk 2, its cases
not written yet: the number `@layer` index (melt into
`14-layer/006-place-built-in`, `main { index: 2; }`), `first()`'s default and a
third argument (default into `05-cross-link/008-ref-by-rule`), `attr(holder)`,
the null merge, and `*` after `::x`.

Settled while fixing, beyond the bullets' own "Settled:":

- `check` loads no trees ([docs/cli.md](docs/cli.md)): a tree check goes in
  loading, which `run` reaches; never make `check` load one.
- Bulk 1's messages: a `null` item where a child node goes is `type-mismatch`,
  "not null"; a hash of child nodes given an array, "'keyed' takes an object,
  not an array"; `match(1.5)` is `missing-wildcard`, as `match(0)`; a `.` part
  past the first, "'a/./b.json' has a '.' part".
- The only page touch a bug makes: building nested `$defs` drops its line from
  [lang/agents/unbuilt.md](lang/agents/unbuilt.md).
- A call as a child node's key needs parser work: a bulk of its own.

Parked 2026-11-19 without a grammar probe run: hashes, hash writes and
addresses, `attr()`, `keys()` and import blocks are built, and no probe task
reaches them yet; the Closing section's run extends a task to.

## ctt: Source Gaps

Settle in [lang/](lang/README.md) what the coverage check found for them, so
every domain and REST rule of
[misc/evals/baked-coverage/](misc/evals/baked-coverage/README.md) can be written
to run. Built-in functions must be enough, REST-specific ones too: cttt has no
plugins.

### Closing

- [ ] Missing cases: a probe run to find any missing cases that we should cover
  with current impl, without adding new specs (future proofing, and finding
  potential bugs)
  - bug: a number as an `@layer` index, `second { index: 2; }`, is a
    `syntax-error` ("expected a name, found '2'"), while layer.md's
    `<position>` takes a `NUMBER`.
  - bug: `first(select(child.no), select(child#b))` ignores its default without
    a word, and a third argument passes (function.md: "wrong arguments fail at
    the call").
  - bug: `attr(holder, "fb")` on a child gives the fallback, though its parent
    `holder` is there (tree.md: "`attr()` reads it"); `attr(hodler)` gives no
    "did you mean". Settled: a node where text goes is a `type-mismatch`,
    "'copy' takes a string, not a holder".
  - bug: a call as a child node's key, `children: attr(label) child;`, is a
    `type-mismatch`, "'children' takes a child, not a hash entry", and
    `children: attr(label) { ... }` a `syntax-error` (collection.md takes "a
    call giving text" as a key).
  - bug: merging trees, a later `"note": null` clears an earlier `"first"`,
    while tree.md says "a `null` is missing" (domain/merge.cr's `fold`).
  - bug: `node::child > * { skipped: true; }` is `unknown-attribute` on
    `child`, while declaration.md says a selector naming no type, `*`, skips
    the nodes lacking it; `node { > * { ... } }` skips. Settled: it skips.
  - bug: two `layer-on-both-axes` in one sheet report only the first, while
    errors.md says a stage "reports every error at once".
  - bug: a `@source schema` block's `` `Odd Key`: string?; `` declares `odd
    key`, lowercased, while sheet.md says backticks keep "symbols and case".
  - bug: a call's value is never checked against its attribute's type:
    `rank: attr(name);` gives a number attribute text, `name: attr(texts);` a
    string a whole hash, `codes: keys(...)` texts to `number*`; a fallback too
    (errors.md's `type-mismatch`: "given by a rule").
  - bug: `node { name: "rule"; name: attr(name, "fb"); }` reads its own rule's
    write, "rule", while function.md says `attr()` never reads "its own rule's
    write".
  - bug: an order's parts aren't checked: `!global derived`, `!derived override
    infra`, `!main derived` and `!override derived` all pass (layer.md: "a
    tier, a level and an offset, in that order"; `global` takes an offset).
  - bug: `keys(attr(name))` on a string leaves the attribute unset with no
    error, and `keys(attr(texts), "x")` is `not-supported` (function.md: "wrong
    arguments fail at the call").
  - bug: `@export source tree "";` or `"out/"` passes `check` and fails only on
    write (`write-failed`), and `"a//b.json"` writes `a/b.json`; export.md's
    `<out-path>` takes neither. Settled: each is `invalid-export-path` at
    stage 1, `'' names no file`, `'a//b.json' has an empty part`.
  - bug: a tree's hash of child nodes isn't checked for IDs another attribute
    holds, `"children": [{ "id": "x" }], "keyed": { "x": {} }` loading two `Q/x`
    (collection.md, errors.md's `duplicate-id`: "a tree loading them"); a rule
    giving the same is caught.
  - bug: merging two trees, a hash of child nodes on a type declaring no ID
    merges by the dropped key, one node, where a list adds two (tree.md: "a
    hash of child nodes merging each node as a list item").
  - bug or wording: a schema file's type nested in a type's `$defs`
    (schema.md's `DataTable/$defs/Column`) isn't read: `data-table--column` is
    `unknown-name`, and `columns` loads as opaque data; schema.md's warning
    scopes "nested in its `$defs`" to `@source schema` only. Settled: it's
    built; the code reads it.
  - bug: a type before `&` under a parent of several compounds is written out
    wrong: `parent > * { child& { ... } }` matches right, but inspect writes
    its selector `childparent > *`, not `parent > child` (selector.md: "puts
    the parent's selector there, as written").
  - note: `tool/bin/cttt` (Nov 18) is older than `tool/src`; `make build`
    refreshes it.
- [ ] A grammar probe run per its
  [README](misc/evals/grammar-probe/README.md), its gaps added here; extend or
  rotate a task first to reach hashes, their writes and addresses, `attr()`,
  `keys()` and import blocks.
  - two runs, first the current task list (to compare with prev), second a new
    task list to represent the new feature list
  - new task list may have new versions of existing and additional tasks
- [ ] Performance: `make bench`, compared with `docs/speed.md`, any slowdown
  fixed, the result recorded there.

---

milestone: language maturization

---
