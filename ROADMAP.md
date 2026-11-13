# Roadmap

Prototyping; no PRs yet.

**Strategy.** Mature the language against baked's real conventions: settle the
whole spec's gaps first, then build one tree at a time (the source's marks and
relations, then the target). The heavy probe closes that: an agent
generates real Vue pages for a fixed backend API, once with bake and once
without, and its result steers product maturization.

Every eval run adds its agent's spec gaps to this backlog. The item in progress
is in [PLAN.md](PLAN.md), not here.

## bake: Rename to CTT

The project's name becomes CTT: Cihan's Tricky Translator, CSS-like Tree
Transformer, Convention-based Typed Transducer and Cascading Two-pass Traverser,
every reading meant. Everything that carries the name today changes with it: the
repo, the docs' few mentions of it, and the binary, `cttt` (CTT Tool); and
sheets take `.ctt` and `.ctts` alike, the entry sheet `main.ctt` or `main.ctts`.
`.ctt` was MSN Messenger's contact list, defunct since 2013, so nothing current
claims it.

## bake: CI on Windows

Check bake on Windows in CI: the build and the suite run there too, and what
breaks gets fixed.

## bake: Source Gaps

Settle in [docs/language/](docs/language/README.md) what the coverage check
found for them, so every domain and REST rule of
[evals/baked-coverage/](evals/baked-coverage/README.md) can be written to run.
Built-in functions must be enough, but for REST-specific ones (a route,
route-part edits), which are baked's plugin functions (decided 2026-11-03);
plugin functions come after the heavy probe.

- the gaps left (G19, G17, G6, G3, G14 and G16) and question Q6 in its
  [README](evals/baked-coverage/README.md#gaps), ordered there by how many
  waiting rules each holds back

## bake: Target Gaps

Settle the UI questions (U1 to U15; U1, U3, U7, U9 and U14 settled) in the
coverage check's [README](evals/baked-coverage/README.md#ui-questions), as for
the source. baked is heading the same way (its PBIs "Simplify Component Schemas"
and "Provide PT", 2026-11-02): no schema and component distinction, inline data
as the literal itself, slots as real Vue slots with single components among
them, built automatically, required ones with or without a default, and
pass-through (PT) from a component to the parts under it (`TabbedPage` to
`Tab`). Take that as given, then settle the open spec questions in its
[README](evals/baked-coverage/README.md#open-spec-questions).

## bake: Other Gaps

- global orders against baked's: in bake, `!global min` runs before every order
  that isn't global and `!global max` after every one
  ([layer](docs/language/layer.md#run-flow)). Check that baked's global min
  and max do the same, before and after anything, and align bake if not. Then
  a global order's label in inspect: `M±B+0000` keeps four digits, but a
  global offset spans 32 bits (`!global max` would print `+2147483637`), so it
  needs its own eight-character form, something like `########`
- `inspect --misses` without `::x` doesn't say why a node type was skipped. A
  rule whose selector names no type (`#cancel { entity: auto; }`, `entity` a
  mark of types only) skips a method `Order.Cancel` by design
  ([attribute.md](docs/language/attribute.md)), so
  `inspect source '#cancel' --misses` reads `(no rules hit or missed)`; with
  `::entity` it already says `(method has no entity)`. Say it without `::x` too,
  under the rule's line: `! entity is on type, not method`

---

milestone: language maturization

---

## bake: Calls

The calls of [function.md](docs/language/function.md) but the standard
library's: `select()` anywhere but a ref or `exclude()`, `attr()` with `of` and
a fallback, a generated ID read too, the one-value rule, a text function or
`attr()` given a list applying to each item, and custom properties: `var()`,
`add()` and `@config`'s. Each function is a file in `functions/`, as Standard
Library says.

## bake: Defaults

`!default` on a declaration, editing only if still empty
([declaration.md](docs/language/declaration.md)).

- the parser already reads it (`TokenNonterminals#read_suffix`) and raises "not
  supported"; the run skips a value, a mark or a child node that's already
  there, in the places `auto` does, the history showing `unchanged`
- settle "still empty" first: missing only, as `auto` reads it, so a tree's `""`
  stays (the lean), or `""`, `0` and `[]` too
- a misplaced `!default` on an at-rule or a rule points at the rule's start
  (`13-layer/906-order-syntax-errors`), while every other error points at its
  token: point it at the `!default` then
- `!default` on a custom property waits for custom properties
  ([Calls](#bake-calls))

## bake: Declared Errors

`@error "message";` in a rule's block ([rule.md](docs/language/rule.md#error)):
every node the rule matches fails the build with the message, code
`declared-error`, once every rule of its pass has run; for baked's build-time
checks, such as a GET action with a body.

## bake: Locations in JSON

A value's error inside a schema or tree file points at its line and column, and
one inside a tree written in place at its `{`
([errors.md](docs/language/errors.md)); invalid JSON points at where it breaks,
in a file or in place.

## bake: Unions and Enums

Unions of types and enums of strings (`size: number | "auto";`,
`severity: "low" | "high";`, [attribute.md](docs/language/attribute.md#values)),
an enum's value given as a string checked against the list, so a typo still
fails; a schema file's `anyOf` and `enum`.

## bake: JSON Values

The `json` type and its literal values, braces whose first token is a string or
brackets, accepted only on an attribute typed `json`
([declaration.md](docs/language/declaration.md),
[attribute.md](docs/language/attribute.md#values)), for baked's free-form inline
data; `empty` on it; and JSON given to a node's place, building the node from it
([declaration.md](docs/language/declaration.md#from-json)).

## bake: Standard Library

The text and list functions of [function.md](docs/language/function.md), and
`from-keys()`, its set first revised to cover most of what CSS and JavaScript
have, named the way the [syntax](docs/language/README.md#about-the-syntax) says.
`plural`, `singular` and the word split are ported from Humanizer 3.0.10 (MIT,
baked's version), its copyright and licence notice kept in the file; a reference
table generated by running Humanizer (`dotnet` and the package are on this
machine) checks them, every playground name included.

Each function is a file in `functions/`, as `exclude()` is, built on a list of
values, one or more: a list function registers in `Functions::LISTS`, and
`ListFunction#apply` grows past a list as the functions need.

## bake: Any Child Nodes

`any` on the source ([extension.md](docs/language/extension.md#child-nodes)): a
child node of any type, the rule naming it (`badge`, `badge { ... }`), `$Any` in
a schema file, and the tree storing its type under `$type`; export rules'
`type-key` renames that key.

## bake: Any Keys

Key-value objects ([attribute.md](docs/language/attribute.md)): `any` as a name,
a schema file's `additionalProperties`, `` `any` `` naming the key `any`
([sheet.md](docs/language/sheet.md#names)), `::any` matching every key
([selector.md](docs/language/selector.md#pseudo-nodes)) and `part()` giving a
key's name and content ([function.md](docs/language/function.md#part)).

## bake: Schema Blocks

The rest of a `@source schema` block ([schema.md](docs/language/schema.md)):
inline JSON Schema, inline node types (one inside another, or nested in its
`$defs`, named `data-table--column`), and every imported schema merging by key
in require order, the last one winning today; a single child node in several
trees merging key by key ([tree.md](docs/language/tree.md#merging)).

## bake: Export Rules

A tree's export by rules ([export.md](docs/language/export.md#tree)): `file` per
node, `attributes` and `type-key`, once the standard library has `concat()` and
`attr()` for their paths. `<options>` and `<tree-rules>` each get a parser of
their own then, as two rules of [bake.ebnf.md](docs/bake.ebnf.md) read each;
`ExportParser` skips their blocks until then.

## bake: Selectors

What the domain and REST sheets lean on most
([selector.md](docs/language/selector.md)):

- `:not()`, `:has()` and `:is()`
- attribute selectors' range matchers (`[value>=100]`) and computed operands
  (`[id$=(var(--command-suffix))]`)
- `:source-type()` on target nodes (`button:method`)
- `#(expr)`, the computed `#name`, a list matching any of its items: the coding
  styles' name options read a custom property through it
  (`method#(var(--initializer-names))`)
- `:root`, `:scope`, `~` (on source nodes only), and a list's positions:
  `::x(...)`, `:first-child`, `:nth-child(n of S)` and the rest

## bake: Source Rules Live

With what the source gaps settled built, the coverage check's source rules run
but those needing relations, tested with real runs:

- the coverage check's rules that then run uncommented, each hitting a node of
  its `model.json`, and its `tree.yml` extended
- then a grammar probe run

## bake: Build Relations

Build `rel()` and `opposite()` and test every source rule with real runs.

- relations and their roles, per
  [cross-link.md](docs/language/cross-link.md#relations)
- reading them: `::x ->`, `..x` and `.role`
  ([cross-link.md](docs/language/cross-link.md#reading)), and `:rel()`
  ([selector.md](docs/language/selector.md))
- `label`, `id-property` and `initializer` are attributes in baked, but the
  coverage sheets reach them as roles, so the node playing the part needs no
  selecting: one-way relations, as its `abstractions.bake` declares them
  (`label: rel(property, label)?;`)
- every rule of the check's domain and REST sheets live, its `tree.yml` holding
  baked's result for the model slice, and bake's output carrying every value of
  the playground's KDL exports
- done with its trace, as marks have: per rule, hit or the first failing
  part; per declaration, won or lost to which rule, with file:line, order and
  reason; and `inspect source` reading it

---

milestone: source tree

---

## bake: More Targets

UI is the first target schema; an API one (controllers, actions, parameters) and
a database one follow with no new mechanism, as the target is the sheet's own
node types and exports. Open:

- .NET-specific API details (binding, route constraints): plain attributes the
  generator interprets, or plugin logic
- how the UI reads API facts: from an exported source tree (pipelined runs) or
  from the API target
- API values that aren't source nodes, the coverage check's former G11: an
  action's parameters hold entries no method parameter backs (LocateViaId's
  target id, `throwNotFound`, a locatable `child` renamed `childId`), built by
  target rules as nodes with no source

## bake: Rules Must Hit

Every rule is expected to hit (decided 2026-10-30), so a misspelled `#name`
stops being silent, the probe gap 7 runs hit:

- a rule, the selector list with its `{ ... }`, must hit at least one node,
  else a build error in both modes, at the rule: `'class#x' hits no node`,
  with `hint: bake inspect rules/base.bake:8:3 --misses`
- a selector of a list that hits nothing while the rule hits is a warning (so
  an error in `--mode production`): `'class#order-lines' hits no node`; it
  catches a typo the rule's other selectors hide
- a hit with no effect (adding what's there, removing what's gone) still
  counts, and never warns for that alone, as `auto`, `exclude()` of a value
  that isn't there and a list's repeated value do nothing on purpose (decided
  2026-11-11); only a `none` that removes nothing while a later step at the
  same order gives the value warns, an order warning as `reads-later` is
- a declaration whose attribute no node the rule hits has is a build error in
  both modes, unless the rule is `!optional`:
  `'abstrct' fits no node #order hits`. It catches a typo in a rule naming no
  type, which can't be checked when it compiles (decided 2026-11-10); a hit node
  whose type lacks the attribute stays skipped, as attribute.md says, so
  `#order` on a type and a property is fine
- `bake inspect <file:line:col> --misses`, a rule's location, explains it
  against every node it could reach, each with its expectation (decided
  2026-10-31, replacing a `--why-miss` option)
- `!optional` marks a rule, and its selectors, that may miss, inherited like an
  order from any level (at-rule, rule, nested rule), so a package's sheet can
  opt out whole; `optional` becomes a reserved word, as `default` is. No
  per-selector `!optional`: an order ends at `{`, not at a comma, so a selector
  meant to miss goes in a rule of its own
- fixtures that miss on purpose (`102-child-node-edit`'s `Product` rule) take
  `!optional`

## bake: Build the Target

Build the target tree ([transformation.md](docs/language/transformation.md)):
`@target schema`, `@map` and `@target` rules, their orders, `content` and `::x`
ending a selector ([declaration.md](docs/language/declaration.md#content)), and
the target's export, and test the UI sheet with real runs, as for the source:
the exports write the playground's `*.page.json` and `locale.*.json` (baked's
`ui/playground/.baked/`), in baked's new shape.

- a probe gap (2 runs): a query page can't be expressed without `plural()`, and
  which nodes get a page is unsaid; map rules and the standard library settle
  it, so check the probe's task against them
- done with their trace, as for relations, per rule and node, and `inspect map`
  and `inspect target` reading it, headed as
  [inspect.md](docs/inspect.md#the-target) shows, the source line's parentheses
  gray on a terminal
- the build and configure phases apart per node: the source runs them as one
  list of steps sorted by tier, then phase (`Layers#value`); the target builds
  each node, its subtree, then configures it
  ([transformation.md](docs/language/transformation.md#target-tree)), so
  `Program` needs them apart
- built in the shape the speed work needs
  ([speed.md](docs/speed.md)): selectors matched top-down
  through one automaton, each node's context state and key known on entering
  it, even before a cache uses them
- `target-id`, naming the attribute holding a target node's ID, as `source-id`
  does the source's ([tree.md](docs/language/tree.md#id))
- settle then: the error a target rule's `exclude(select(...))` gives, since
  only source and map rules take it; and whether a language no rule added a key
  for writes `{}` or no file ([examples.md](docs/examples.md#locale))

## bake: Heavy Probe

The AI benchmark drafted in [evals/README.md](evals/README.md).

---

milestone: target tree

---

## bake: Schema Exports

`@export source schema` and `@export target schema`, with `attributes` and
`dialect` ([export.md](docs/language/export.md#schema)): `dialect: plain` writes
marks as their value's type and refs and relations as strings, so a reader that
knows nothing of bake gets a plain schema.

## bake: Performance

Any run under 100 ms on the reference machine (i9-11900H, 8 cores / 16 threads,
32 GB) for a mid-size project (size to pin down); measurements and the ideas
still to try are in [docs/speed.md](docs/speed.md), the target's memoized
subtrees and content-addressed exports first.

## bake: Incremental Evaluation

Between runs, coarse to fine: per file, per page, per node
([docs/speed.md](docs/speed.md#incremental-evaluation)).

---

milestone: product maturization

---

## bake: Public Docs URL

With the first release, a public docs URL at the end of `bake --help`, so the
JSON shape and the rest are a link away from the binary.

## bake: Packages

`packages/dotnet/` and `packages/npm/`, per [docs/packages.md](docs/packages.md)
(decided 2026-10-31), with function results cached between runs if a run's
calls cost too much.

## bake: Plugin Functions

> [!NOTE]
>
> This will be implemented if baked adoption needs it

Functions from a plugin, beside the standard library, once the language needs
them: the design in [docs/plugins.md](docs/plugins.md), the language syntax
taken out of the spec until then (decided 2026-11-07). Host mode with the
Crystal test plugin, guest mode, `--timeout`, `--skip-functions` on `check`, the
per-run cache.

## bake: Simplify for baked

When baked adopts bake, simplify what the coverage check mimics on purpose
([evals/baked-coverage/](evals/baked-coverage/README.md#scope)): state
conventions overwrite, such as an action's name, and side effects.

---

milestone: adopt in baked

---

## bake: Crystal Style Rules

In [.agents/crystal.md](.agents/crystal.md), as decided.

## bake: Agent Tools

`--query <selector>`; `--lint` (unmatched rules, always-losing declarations,
`!override` overuse); a diff between two rule sets; a rule's reason (its
comment) in every message about it.

## bake: Setters in Misses

Ask the user: should `inspect --misses` without `::x` also list a child node's
attributes (`ui-route`'s `path` and `title`) under it? Not needed yet.

## bake: Pipelined Runs

One command bakes several entry sheets in turn, `bake model.bake api.bake
ui.bake`, each one's exports becoming the next one's imports. Exports are
written as always; an `@import` naming the same file an earlier sheet
`@export`ed takes its tree from memory instead of reading the file back. It
answers [More Targets](#bake-more-targets)' question of how the UI reads API
facts. Open: how `inspect` follows a node across sheets.

## bake: Runnable Examples

Two outside evaluations (2026-11-11), reading the docs alone, found every page
mixing built and planned features, so an agent learning from them writes sheets
that fail with "not supported yet"; the language README's walkthrough uses
`@map`, `@target` and functions that don't run. A set of examples that run
today, kept apart from the planned ones and checked by `make test`.

## bake: Strict Mode

The same evaluations, judging the design as specified, named silence as the main
risk for agents: an attribute the schema doesn't declare is dropped on load
([tree.md](docs/language/tree.md)), and names match case-insensitively with
dashes dropped ([selector.md](docs/language/selector.md)), so a typo vanishes. A
strict mode turning both into errors.

## bake: Infer Schema From Tree

With no schema in the sheets, the run infers one from the source tree, so a tree
alone is enough to start: a list's key names its items' node type, singular
(`pages` holds `page` nodes), and each attribute takes its values' data type.
Could move up to right after the heavy probe.

---

milestone: later

---

## config-files: Group-Writable Files

`setup-claudedev-sandbox.sh` never makes top-level files group-writable, and
its check only looks at folders.

---

milestone: outside this repo

---
