# Plan

This week's items, in order: the target tree, before the rest of
[ROADMAP.md](ROADMAP.md); the first is next, the rest planned when they start.

**Pick up here:** ctt: Build Relations, planned and its gaps settled with the
user on 2026-12-06, its gaps written into the pages. A section at a time: its
cases written pending at once, and a stop for review; then its code, case by
case with a refactor after each, and a stop for code review. Closing is under
way: the gate's lang-versus-corpus probe running. No grammar probe at this
parking: what changed since the last run is fixes and messages, and Closing
runs one after the relations are built.

## ctt: Build Relations

Build `rel()` and `opposite()` and test the source rules they free with real
runs.

A relation is a ref that sets up its far end in one go: the role there, a
regular mark or child node, and with `opposite()` the ref leading back. The
rest is a ref's. So nothing is written twice: a relation is a ref attribute
carrying its role and its way back, and whatever reads, walks, loads, copies
or exports a ref serves it as it stands. Only the set-up is new, and `..x`,
the one token the selector parser gains. A way back is always to-one, as
[cross-link.md](lang/cross-link.md#relations)'s four kinds have it: no
many-to-many. `rel(node, role)` and a relation to a family wait for their
items, as `ref(node)` and a ref to a family do.

Cases take the corpus's own names (`parent`, `child`, `pointer`). A relation is
the source's alone, so a write has no target twin; a read is twinned in a map
rule's and a target rule's selector. An existing case only gains lines.
[unbuilt.md](lang/agents/unbuilt.md) waits for Closing's Agent docs gap.

### Closing

- [ ] **Lang versus corpus:** the gate per
  [specific.md](.agents/specific.md#parking): read-only agent probes, one at a
  time, on relations alone and the refs they touch, in the pages of
  [lang/](lang/README.md) (cross-link, selectors' `rel`, `attr` and `cross`,
  errors, tree, inspect) and their cases in `lang/specs/`: a case
  contradicting the spec, a decision a case relies on that the spec doesn't
  state, and a rule of the pages no case checks, reporting only what a user
  would hit; findings reported first and discussed, fixes after, as specs,
  then code.
- [ ] **Missing cases and bugs:** then a probe on the same scope finding
  cases the build should have, without new specs, and the bugs they show;
  findings first.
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

### To plan w/ Fable

- the note above is in no page: every page writes JSON bare, and `json()` is
  in none, nor in [cttl.ebnf.md](lang/cttl.ebnf.md). Settling it comes first,
  as it rewrites this item's opening, [declaration.md](lang/declaration.md)'s
  From JSON, [attribute.md](lang/attribute.md#values) and
  [config.md](lang/config.md).
- refused today by `SchemaBlockParser::UNBUILT_TYPES` (`json`), `DefReader` (a
  property with no `type`), `ValueParser` and `DeclarationParser` (`{…}`,
  `[…]`, the lexer's `json` token) and `ValueChecker`.
- it frees `99-not-supported`'s `030-attribute-read` (`data: json?`),
  `031-attribute-load` (`untyped: {}`), `090-declaration-read` (`single: {
  "id": "x" }`) and `160-config-read` whole.
- the coverage rules waiting on it alone: `authorization/claim-based.ctts`,
  `playground/theme/custom.ctts`'s, and
  `coding-style/extension-via-locatable-initializer.ctts`'s `id-property` copy,
  a node read as its JSON and given to a node's place, on a role's node that a
  relation reaches.
- JSON given to a node's place is read "as the tree reads JSON", so a ref and
  a relation in it resolve, bind and conflict as a tree's do (ctt: Build
  Relations' Loading); a node read as its JSON writes them as ref IDs. Cases
  for both.

## ctt: Unions and Enums

Unions of types (`size: number | "auto";`,
[attribute.md](lang/attribute.md#values)) and enums written as CSS writes
keywords, `severity: enum(low, high);`, a rule giving the value bare,
`severity: high;`, checked against the list, so a typo still fails; a schema
file's `anyOf` and `enum`. `"low" | "high"` is no enum, the TypeScript way.
Every enum error a sheet holds is found by `cttt check`, as the rules compile
(stage 4), never at run: a name outside the list, a quoted `"high"`, `empty`,
an `enum()` naming one twice; its cases are error cases a check run reports.

### To plan w/ Fable

- refused today by `SchemaBlockParser` at `|`, and by `DefReader` at `enum`,
  `anyOf` and a `type` list. `oneOf` is a family's, ctt: Families', not this
  item's.
- it frees `030-attribute-read`'s `either: string | number` and `size: "s" |
  "m"`, the case going whole with ctt: JSON Values' line, and
  `031-attribute-load`'s `enumerated`, `two` and `either`.
- `Attribute#data_types` is a list already, and `Given.values` takes several
  types: find what a union needs beyond the schema's reading before planning
  a type for it.
- [selectors/attr.md](lang/selectors/attr.md#matchers) says text is always
  quoted and only numbers and booleans are bare. It doesn't say how a matcher
  writes an enum's name, which a declaration gives bare. A gap for the user.
- the coverage sheets wait for unions only together with families, `node`,
  `any` and json (`components.ctts`, `data.ctts`, `actions.ctts`,
  `reactions.ctts`), so this item alone frees no rule.

## ctt: Any Child Nodes

`node` and `any` on both trees, and `ref(node)` and `rel(node, role)` on the
source, as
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

### To plan w/ Fable

- refused today by `SchemaBlockParser::UNBUILT_TYPES` (`node`, `any`), its
  `parse_ref` (`ref(node)`), and `DefReader` (`$Any`, a `$Ref` with no
  `$type`). After ctt: Build Relations, `rel(node, role)` and a `$Rel` with no
  `$type` are refused beside them.
- it frees `040-extension-read`, `050-cross-link-read` and
  `051-cross-link-load` whole, and `031-attribute-load`'s `$Any`.
- `rel(node, role)`: its role lands on every node type, so ctt: Build
  Relations' far end task gains "every node type" as a far end, and
  `role-conflict` is judged on each. `opposite()` on it stays not supported
  ([cross-link.md](lang/cross-link.md#relations)'s warning).
- calls know "any node" already: `Given::NODE`, and `Given#check_ref`'s
  `concrete`. A `ref(node)` never gets a `wrong-node-type`.
- `"$type"` has two uses: `Schema::REF_NODE_TYPE` is a schema file's key for a
  ref's type, and a tree writes a node's own type with it.
- a node as an operand (`[x=current()]`) on a `ref(node)`: a line in that
  case.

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

### To plan w/ Fable

- refused today by `SchemaBlocks` (`inner { ... }` and `bare;` inside a type);
  it frees `021-schema-load` whole. A schema file's nested `$defs` get a name
  already (`Schema::NAME_NESTED`, `--`), so a block's nested type takes that
  path.
- today an attribute declared again takes its latest declaration whole
  (`02-schema/004-redeclared-attribute`). A relation's far end attributes are
  declared once every block is read, so the merge by key runs first, and
  `role-conflict` judges what it gives.
- the tree merge: a relation's list and a pair's two ends across trees, with
  `relation-conflict` judged after the merge. Lines in its case.
- [schema.md](lang/schema.md)'s warning also lists a `$ref` into another file
  and `items` as a list of schemas: ROADMAP's, not this item's.

## ctt: Declared Errors

`@error "message";` in a rule's block ([rule.md](lang/rule.md#error)): every
node the rule matches fails the build with the message, code `declared-error`,
once every rule of its pass has run; for baked's build-time checks, such as a
GET action with a body.

### To plan w/ Fable

- refused today by `BlockParser` (`error_ahead?`); it frees
  `090-declaration-read`'s second line, the case going whole with ctt: JSON
  Values' line.
- "as its pass leaves it" ([rule.md](lang/rule.md#error)): the source pass is
  `Program#execute`, run by declaration; the target pass walks by node
  (`execute_by_node`), so its check runs after the whole walk. A map rule's
  `@error` isn't on the page.
- the rule matches as any does, so its misses, `no-hit` and `!allow` apply.
  How `inspect` shows it on the node it failed isn't in
  [inspect.md](docs/inspect.md).
- twinned on `@source` and `@target`, and in a node's `{ ... }` block.

## ctt: Locations in JSON

A value's error inside a schema or tree file points at its line and column, and
one inside a tree written in place at its `{` ([errors.md](lang/errors.md));
invalid JSON points at where it breaks, in a file or in place.

- a tree written in place points its errors at the first such tree's `{`, not
  its own: `05-cross-link/906-tree-ref-type`'s `related` is at line 27 and
  expects 16 until this item.

### To plan w/ Fable

- today a schema file's error carries its file alone, as `DefReader`'s
  `UnbuiltTypeError` does, and 12 expectation files hold `line: null`. A
  tree's dangling ref has a place already (`DanglingRefWarning.at` in
  `TreeInputs`): find what gives it before building another way.
- `TreeReader` reads the JSON into nodes once and keeps nothing, so a place
  per value costs load time and memory: the Trees row of
  [speed.md](docs/speed.md) before and after, in the plan.
- every tree error gains its place, ctt: Build Relations' `relation-conflict`
  and a tree's `wrong-node-type` among them. Those files' `line: null`
  change, each needing the user's go.
- JSON written in a sheet (ctt: JSON Values) has the sheet's positions
  already.

## ctt: Export Rules

A tree's export by rules ([export.md](lang/export.md#tree)): `file` per node,
its path made with `concat()` and `attr()`. `<options>` and `<tree-rules>` each
get a parser of their own, as two rules of [cttl.ebnf.md](lang/cttl.ebnf.md)
read each; `ExportParser` skips their blocks until then. Specced, built here:
`::x` writes what it holds, its key left out, a list as an array, a hash as an
object (export.md's File), `locale::texts` a locale's file.

### To plan w/ Fable

- refused today by `ExportParser`; it frees `130-export-read`'s three `tree {
  ... }` lines.
- a rule's `file:` path is a call on a node (`concat()`, `attr()`), so it
  takes the functions' `evaluate` and its checks as a declaration's value
  does.
- a ref or a relation to a node that lands in another file still writes its
  ref ID ([export.md](lang/export.md)); `TreeExport` caches a node's ref ID,
  which per-node files share.
- two exports naming one file: the tree read last wins today
  (`tool/cli/spec/cli/run_spec.cr`); with a file per node the same holds per
  path.

## ctt: Schema Exports

Schema exports, as [export.md](lang/export.md#schema) has them, families
included ([export.md](lang/export.md#type-key)).

- a case for two exports writing one file, the one read last winning
  ([export.md](lang/export.md)), as only these can write it differently

### To plan w/ Fable

- refused today by `ExportParser`; it frees `130-export-read`'s four schema
  lines, the case going whole.
- it writes what `DefReader` reads, so the round trip is its check: `$Mark`,
  `$Ref` and `$Rel` with `$type`, `$role` and `$opposite`, nested names and
  defaults.
- a relation's far end: [export.md](lang/export.md) doesn't say whether the
  role and the way back are written as the far type's properties. Reading the
  file back must give one attribute, never a `role-conflict`. A gap for the
  user.
- families are included, but ctt: Families is ROADMAP's first, after these
  items: it comes before this one, or this one's families wait.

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
  - a relation's role taken back: `RelationWrite#reached_as?` scans every
    referrer of the far end, so a node many refs reach pays that on each
    unbind; time one reached by thousands, and key the role's givers by
    attribute ID if it shows

### To plan w/ Fable

- 104 commented rules wait for `components.ctts`, which waits for families,
  unions, `node`, `any` and json. Families aren't among these items, so those
  rules stay commented unless ctt: Families comes first.
- the rules waiting for the API target (a Locate action, API parameters that
  aren't members) wait past this item too.

---

milestone: language implementation

---
