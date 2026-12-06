# Plan

This week's items, in order: the target tree, before the rest of
[ROADMAP.md](ROADMAP.md); the first is next, the rest planned when they start.

**Pick up here:** ctt: Build Relations: JSON Exit next, then the bench run;
the rest planned step by step with the user. No grammar probe at this parking:
what changed since the last run is fixes and messages, and Closing runs one
after the relations are built.

## ctt: Build Relations

Build `rel()` and `opposite()` and test the source rules they free with real
runs.

In this order: JSON Exit, then a bench run.

### JSON Exit

- [ ] **Nodes keep no JSON:** a node keeps its data as a JSON object, and its
  children in a separate node list. `move()` and `sort()` reorder the JSON
  array only, so a later rule's `:first-child` counts the old order: `props:
  move(#y, first);` writes `[y, x]`, then `class::props(:first-child) > prop`
  marks `x`, on a source node list and after `sort()` too. 214-move and
  212-sort pass, as tree.yml reads the JSON. Decided: nodes keep no JSON; JSON
  is only read in and written at export, so one list holds the order, and the
  existing cases check it through tree.yml.

### Bench

- [ ] **Bench run:** `make bench` after JSON Exit, its row and a note in
  [speed.md](docs/speed.md).

### To plan w/ Fable

- relations and their roles, `rel(node, role)` too, per
  [cross-link.md](lang/cross-link.md#relations)
- reading them: `::x ->`, `..x` and `.role`
  ([cross-link.md](lang/cross-link.md#reading)), and `:rel()`
  ([selector.md](lang/selector.md)); `attr()` giving the far node, or a list,
  as a ref's, `attr(id of attr(label))`, with its case beside
  `10-function/111-attr-of`
- `label`, `id-property` and `initializer` are attributes in baked, but the
  coverage sheets reach them as roles, so the node playing the part needs no
  selecting: one-way relations, as its `abstractions.ctts` declares them
  (`label: rel(property, label)?;`)
- every rule of the check's domain and REST sheets live but those waiting for a
  later item, its `tree.yml` holding baked's result for the model slice, and
  cttt's output carrying the values of the playground's KDL exports those rules
  give
- done with its trace, as marks have: per rule, hit or the first failing
  part; per declaration, won or lost to which rule, with file:line, order and
  reason; and `inspect source` reading it
- migrate coverage sheets to use relations where possible
- a `rel()` in a target schema fails as a `ref()` does
  ([cross-link.md](lang/cross-link.md)), a line in that error's case
- a ref against the current node: `coding-style/rich-entity.ctts` finds an
  entity's context by name and module. Baked compares the type itself,
  `.Model == c.Type`. No selector tests that a ref points at the current node;
  `[generic-type-arguments=current()]` matches nothing.
- types before properties: `coding-style/name-based-label.ctts` stays at
  `+20`, baked's `+10`. Baked settles a type before a property reads it at the
  same order. CTT runs same-order rules in sheet order. Only the sheet's
  comment says so.

### Closing

- [ ] **Agent docs gap:** the relations this item built in the agents' pages
  (`cttt help language`, `target`), and `unbuilt` narrowed, as the last items
  did.
- [ ] **Grammar probe:** a run per [its
  README](misc/evals/grammar-probe/README.md), on Opus, Sonnet and Haiku, its
  tasks reaching the relations built; its gaps proposed for this item, its
  answer key brought up to date.

## ctt: JSON Values

> [!NOTE]
>
> Discussion: `json()` function is more conventient to make the syntax explicit,
> and allow parser to know what to expect after `{}` in an at-rule. so it's
> `json(null)` not `null` any more.

The `json` type and its literal values, any JSON value: a literal too, and
braces whose first token is a string, brackets, or `null`, a keyword, which only
an attribute typed `json` takes ([declaration.md](lang/declaration.md),
[attribute.md](lang/attribute.md#values)), for baked's free-form inline data;
`empty` on it; JSON given to a node's place, building the node from it
([declaration.md](lang/declaration.md#from-json)); and JSON in a custom
attribute, `--sample-data: [1, 2, 3];`, which a `json` attribute reads through
`var()` ([config.md](lang/config.md)), its line leaving
`99-not-supported/160-config-read`. A `null` given stays a value, where `none`
removes: `Values::None` owns the removal, and `ValueStep` still reads any other
nil as one, which is what changes.

- a list's type error, as a rule runs, points at the value that's wrong. Today
  it points at the first value: the run joins the values, then checks the
  list, as in `aliases: "a", var(--c);`, `--c` a rule's number. Check walks
  the values one by one, each error at its own value. Keep that walk in one
  place for both, not a copy in the run.

## ctt: Unions and Enums

Unions of types (`size: number | "auto";`,
[attribute.md](lang/attribute.md#values)) and enums written as CSS writes
keywords, `severity: enum(low, high);`, a rule giving the value bare,
`severity: high;`, checked against the list, so a typo still fails; a schema
file's `anyOf` and `enum`. `"low" | "high"` is no enum, the TypeScript way.
Every enum error a sheet holds is found by `cttt check`, as the rules compile
(stage 4), never at run: a name outside the list, a quoted `"high"`, `empty`,
an `enum()` naming one twice; its cases are error cases a check run reports.

## ctt: Any Child Nodes

`node` and `any` on both trees, and `ref(node)` on the source, as
[extension.md](lang/extension.md#child-nodes) and
[cross-link.md](lang/cross-link.md#references) have them. On the target: a
schema's `node` attributes, a tree's `"$type"`, as [tree.md](lang/tree.md)'s and
[target.md](lang/target.md)'s samples write it, and a target rule giving a node
its type, a required, an optional or a listed one
([transformation.md](lang/transformation.md#child-nodes)), with
[`missing-node-type`](lang/errors.md#missing-node-type).

- `auto` and `auto { ... }` on a `node` are a `type-mismatch`, as
  [declaration.md](lang/declaration.md#building-child-nodes) says: no type to
  build. A line in that error's case.

## ctt: Schema Blocks

The rest of a `@source schema` block ([schema.md](lang/schema.md)): inline JSON
Schema, a node type written inside another, named `data-table--column`, and
every imported schema merging by key in require order, the last one winning
today; a single child node in several trees merging key by key
([tree.md](lang/tree.md#merging)).

- lists of values and refs across trees: the merge replaces one whole
  (`names: ["a","b"]` then `["b","c"]` gives `["b","c"]`), while tree.md reads
  as if items merge, "an item with no ID given is added as new". Settle it,
  say it in tree.md, and give it a case.

## ctt: Declared Errors

`@error "message";` in a rule's block ([rule.md](lang/rule.md#error)): every
node the rule matches fails the build with the message, code `declared-error`,
once every rule of its pass has run; for baked's build-time checks, such as a
GET action with a body.

## ctt: Locations in JSON

A value's error inside a schema or tree file points at its line and column, and
one inside a tree written in place at its `{` ([errors.md](lang/errors.md));
invalid JSON points at where it breaks, in a file or in place.

## ctt: Export Rules

A tree's export by rules ([export.md](lang/export.md#tree)): `file` per node,
its path made with `concat()` and `attr()`. `<options>` and `<tree-rules>` each
get a parser of their own, as two rules of [cttl.ebnf.md](lang/cttl.ebnf.md)
read each; `ExportParser` skips their blocks until then. Specced, built here:
`::x` writes what it holds, its key left out, a list as an array, a hash as an
object (export.md's File), `locale::texts` a locale's file.

## ctt: Schema Exports

Schema exports, as [export.md](lang/export.md#schema) has them, families
included ([export.md](lang/export.md#type-key)).

- a case for two exports writing one file, the one read last winning
  ([export.md](lang/export.md)), as only these can write it differently

## ctt: Rules Go Live

The coverage check's rules that the items above freed run, tested with real
runs:

- the iteration's gate probes ([specific.md](.agents/specific.md#parking)), with
  bug probes beside them, on what ctt: Build Relations through ctt: Schema
  Exports built; findings reported first, fixes as specs, then code
- the coverage check's rules that then run uncommented, in
  [misc/evals/baked-coverage/](misc/evals/baked-coverage/README.md): each hits a
  node of its `model.json`, its `// waits for:` line narrowed to what still
  waits, and its `tree.yml` extended
- a bench run, `make bench`, its row and a note in [speed.md](docs/speed.md),
  with:
  - B's `inspect source 'method'`: a bench run on B, as B-2026-12-05 read 9 ms
    against 3 at B-2026-12-02-2; on A it was noise ([speed.md](docs/speed.md))
  - inspect on A: `inspect source 'method'` read 10 ms in A-2026-12-06-2,
    against 4 in A-2026-11-30-2; it reads 4 or 10 to 12 at any commit since, so
    trace it ([speed.md](docs/speed.md))

---

milestone: language implementation

---
