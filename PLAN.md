# Plan

This week's items, from the source tree milestone of [ROADMAP.md](ROADMAP.md),
in order; the first is in progress, the rest planned when they start.

**Pick up here:** the tasks below, top to bottom, each spec first; A rule must
hit is built, awaiting review; next, the spec of `inspect` a rule's misses.

Parked 2026-11-23 without a grammar probe run: since the 2026-11-23-2 run, the
only built change is `inspect --misses` naming the node types that declare an
attribute a rule naming no type skipped, which no probe task's question
reaches.

## ctt: Rules Must Hit

Every rule is expected to hit (decided 2026-10-30), so a misspelled `#name`
stops being silent, the probe gap 7 runs hit.

### Tasks

Each spec first (pages, cases pending), stopped for review, then its code.

- [x] **`!optional`**: marks a rule, and its selectors, that may miss,
  inherited like an order from any level (at-rule, rule, nested rule), so a
  package's sheet can opt out whole; `optional` becomes a reserved word, as
  `default` is. No per-selector `!optional`: an order ends at `{`, not at a
  comma, so a selector meant to miss goes in a rule of its own.
- [x] **A rule must hit**: a rule, the selector list with its `{ ... }`, must
  hit at least one node, else a build error in both modes, at the rule:
  `'class#x' hits no node`, its hint coming with `inspect` a rule's misses. The
  fixtures that miss on purpose go red with it, each taking `!optional` to go
  green, never before (decided 2026-11-23: no speculative `!optional`): 20
  cases today, `102-child-node-edit`'s `parent#childless child` among them;
  `07-rule/201-optional-rule`'s rules go red without their `!optional`.
- [ ] **`inspect` a rule's misses**: `cttt inspect <file:line:col> --misses`
  explains the rule at that location against every node it could reach, each
  with its expectation (decided 2026-10-31, replacing a `--why-miss` option);
  today it's `'--misses on a rule' is not supported yet`. It gives "hits no
  node" its hint: `hint: cttt inspect source rules/base.ctts:8:3 --misses`.
- [ ] **A selector must hit**: a selector of a list that hits nothing while the
  rule hits is a warning (so an error in `--mode production`):
  `'class#order-lines' hits no node`; it catches a typo the rule's other
  selectors hide.
- [ ] **A declaration must fit**: a declaration whose attribute no node the rule
  hits has is a build error in both modes, unless the rule is `!optional`:
  `'abstrct' fits no node #order hits`. It catches a typo in a rule naming no
  type, which can't be checked when it compiles (decided 2026-11-10); a hit
  node whose type lacks the attribute stays skipped, as attribute.md says, so
  `#order` on a type and a property is fine.
- [ ] **A hit with no effect counts**: adding what's there, removing what's
  gone, still counts, and never warns for that alone, as `auto`, `remove()` of
  a value that isn't there and a list's repeated value do nothing on purpose
  (decided 2026-11-11); only a `none` that removes nothing while a later step
  at the same order gives the value warns, an order warning as `reads-later`
  is.

### Closing

- [ ] **Agent docs match the spec**: finish the gap between
  [lang/agents/](lang/agents/) and the pages, notes below added as they're
  found.
  - `!optional` goes in [language.md](lang/agents/language.md), built: on an
    at-rule or a rule, after its selectors and before its order, covering what
    an order does, so a selector or a declaration meant to miss goes in a rule
    of its own; its reserved layer names (`min` ... `default`) gain `optional`.
  - `no-hit` joins [language.md](lang/agents/language.md)'s errors once built:
    a rule hitting no node when it runs fails the build, unless `!optional`.
- [ ] **Lang versus corpus**: the spec versus corpus gate on the running cases,
  read-only probes reading only the pages in `lang/` and the cases in
  `lang/specs/`, findings reported first.
- [ ] **Missing cases**: a probe run finding cases the current build should
  have, without adding new specs; it may find bugs too.
- [ ] **Grammar probe**: a run per its
  [README](misc/evals/grammar-probe/README.md), its gaps added here.
- [ ] **Performance**: `make bench`, compared with `docs/speed.md`, any slowdown
  fixed, the result recorded there.

## ctt: Calls

The calls of [function.md](lang/function.md) but the functions themselves:
`select()` anywhere but a ref or `remove()`, `attr()` with `of`, `attr()` giving
the node a ref points at, a child node or the parent's shadow attribute holds,
for `of` to read, the one-value rule, a text function or `attr()` given a list
applying to each item, and custom properties: `var()` and `@config`'s, `add()`
gone from the spec, so from `Functions::DESIGNED` too. Each function is a file
in `functions/`, as Functions says. Specced with ctt: Source Gaps, built here:
`select()` ending on `::x` or a hash's entry giving values, a key two hashes
hold two of them; and `of` none reading none, `attr(x of none, fallback)` giving
the fallback.

`content` on a source pseudo-node, `content()` reading a source rule's own
place, and `key()` and `value()`, as
[declaration.md](lang/declaration.md#content) and
[function.md](lang/function.md#content) have them, so the source side is done
before the target builds on it.

## ctt: Defaults

`!default` on a declaration, editing only if still empty
([declaration.md](lang/declaration.md)).

- the parser already reads it (`TokenNonterminals#read_suffix`) and raises "not
  supported"; the run skips a value, a mark or a child node that's already
  there, in the places `auto` does, the history showing `unchanged`
- settle "still empty" first: missing only, as `auto` reads it, so a tree's `""`
  stays (the lean), or `""`, `0` and `[]` too
- a misplaced `!default` on an at-rule or a rule points at the rule's start
  (`14-layer/906-order-syntax-errors`), while every other error points at its
  token: point it at the `!default` then
- `!default` on a custom property waits for custom properties
  ([Calls](#ctt-calls))

## ctt: Declared Errors

`@error "message";` in a rule's block ([rule.md](lang/rule.md#error)): every
node the rule matches fails the build with the message, code `declared-error`,
once every rule of its pass has run; for baked's build-time checks, such as a
GET action with a body.

## ctt: Locations in JSON

A value's error inside a schema or tree file points at its line and column, and
one inside a tree written in place at its `{` ([errors.md](lang/errors.md));
invalid JSON points at where it breaks, in a file or in place.

## ctt: Unions and Enums

Unions of types and enums of strings (`size: number | "auto";`,
`severity: "low" | "high";`, [attribute.md](lang/attribute.md#values)),
an enum's value given as a string checked against the list, so a typo still
fails; a schema file's `anyOf` and `enum`.

---

milestone: source tree

---
