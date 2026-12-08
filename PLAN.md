# Plan

This week's items, in order: the target tree, before the rest of
[ROADMAP.md](ROADMAP.md); the first is next, the rest planned when they start.

**Pick up here:** ctt: Unions and Enums, planned and its gaps settled with the
user on 2026-12-08, its pages written and its plan checked against them. Settled
with the user on 2026-12-08: a section at a time, test first: the section's
cases written pending and a stop for review, then code and refactor per case,
and a stop for code review when the section is done. The Types, Trees,
Writing, and Selectors and Inspect are built and reviewed; Closing is next, its
merged cases first. No grammar probe at this parking: Closing runs one once
unions and enums are built.

## ctt: Unions and Enums

Unions of types (`size: number | enum(unset);`,
[union.md](lang/data-types/union.md)) and enums written as CSS writes keywords,
`severity: enum(low, high);`, a rule giving the value bare, `severity: high;`,
checked against the list, so a typo still fails; a schema file's `anyOf` and
`enum`. `"low" | "high"` is no enum, the TypeScript way. What a sheet writes is
found by `cttt check`, as the rules compile (stage 4): a name outside the list,
a quoted `"high"`, `empty`, an `enum()` naming one twice; its cases are error
cases a check run reports. Three reads wait for the run, which judges each
node: `enum()`'s text, a rule's custom attribute read by `var()`, and a target
rule's `attr(x)` over source types declaring `x` differently.

A union and an enum are data types, as a primitive is: `Attributes::DataType`
gains an enum and a union of types, and an attribute still holds one. So
`Schema` still alone says what fits, and the tree's checks and the rules' agree.
A value is checked as the rules compile and given as any value is, and the run
holds an enum's name apart from a text, as it holds JSON apart. Where a text
goes, a call's enum's name alone is given as text. `string()`, `number()`,
`boolean()` and `enum()` convert the rest, and nothing else converts by itself.

A case's enum is `enumerated: enum(low, high)` and its union `either: number |
enum(unset)`, as `99-not-supported/031-attribute-load` names them, a literal
leaving the union, declared in the case's own schema block. A write is twinned
on the target, a read in a map rule's and a target rule's selector. An existing
case only gains lines.

### Closing

- [ ] **Merged cases:** every corpus case holds one block per at-rule, merged
  unless it must be split; a split case runs source, map, then target. Each
  merge keeps its lines' results, checked in scratch before it lands.
- [ ] **Editor:** `misc/editors/nvim/syntax/ctts.vim` has `enum` among its types
  already; it highlights `|` between an attribute's types and the names an
  `enum()` lists. `string`, `number`, `boolean` and `enum` are type keywords
  there, so a call of one in a value, `string(...)`, colours as a function.
- [ ] **Architecture:** [architecture.md](docs/architecture.md)'s Prepare says a
  union and an enum are data types an attribute holds, and that a type, never
  its name, is what a check asks.
- [ ] **Agent docs gap:** unions, enums, `enum()`, `string()`, `number()` and
  `boolean()` in the agents' pages (`cttt help language`, `function`,
  `selector`, `target`), `function`'s line on a text function's number among
  them, and `unbuilt` narrowed to what a union doesn't hold yet, as the last
  items did. `language`'s codes a rule allows gain `mixed-type`.
- [ ] **Grammar probe:** a run per [its
  README](misc/evals/grammar-probe/README.md), on Opus, Sonnet and Haiku, its
  tasks reaching an enum and a union; its gaps proposed for this item, its
  answer key brought up to date.

## ctt: Node Unions

A union holding a node type: one of several node types, `content: data-table |
data-panel;`, a value or a child node, `title: string | label;`, and JSON or a
child node, `data: json | button;`. The node is given with its type, as a `node`
attribute takes one ([extension.md](lang/extension.md#child-nodes)), and the
tree's object says it with `"$type"`. `json | node` and `json | data` come after
it, with ctt: Any Child Nodes and ctt: Families.

- a union holding a node splits each declaration on it in two, as `{ ... }`
  does, settled with the user on 2026-12-08. Every declaration competes in the
  build, where the cascade picks one winner: a node builds or renews the node,
  and a value marks the slot as holding one. A winning value is computed in the
  configure, so `attr(caption)` reads what a `string`'s would. Values that lost
  the build never configure.
- a mark in a union, settled with the user on 2026-12-08: `mark(string) |
  button` on the source, as marks are the source's alone, and `mark | string`
  by the same split. `mark(string) | mark(number)` takes the place of a union
  inside `mark()`.

### To plan w/ Fable

- refused once ctt: Unions and Enums is built by `DeclareAttribute`, for a node
  type, `node`, a mark or a family in a union, and by `DefReader`, for an
  `anyOf` holding a `$ref`.
- it comes before ctt: Any Child Nodes, which plans a tree's `"$type"`, a rule
  giving a node its type and `missing-node-type`: this item builds them for a
  union's types, and that one widens them to every type.
- no page says more than the grammar does: what `auto` does, the phase of an
  attribute that's a value or a node, `.title` and `> label` on it, and how the
  target builds it, [transformation.md](lang/transformation.md#child-nodes)'s
  table having no row. Gaps for the user.
- `json | button`: `json()` gives JSON and a node is given with its type, as
  ctt: Unions and Enums settled for `json | string`. Whether a tree's object
  there is a node when its `"$type"` names the type, as
  [extension.md](lang/extension.md#child-nodes) has an `any`'s, isn't on a page.
- the coverage sheets' unions all hold the `data` family (`components.ctts`,
  `data.ctts`, `actions.ctts`, `reactions.ctts`), so no rule goes live here:
  they wait for ctt: Families.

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
- `node` in a union, `json | node` among them, on what ctt: Node Unions built.
- `any` is any value type, settled with the user on 2026-12-08: a literal or
  JSON, never a node, a mark, a ref or a relation. `mark(any)` takes it, and
  `ref(any)` is an `invalid-type`, as `any` in a union is with ctt: Unions and
  Enums.
  [extension.md](lang/extension.md)'s `any`,
  [union.md](lang/data-types/union.md) and [cttl.ebnf.md](lang/cttl.ebnf.md)
  change with it.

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
- an error inside `json()` points at its call, as a tree written in place points
  at its `{`: it gains its own place here.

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
- a `json` attribute writes one of the three shapes `DefReader` reads: which,
  per dialect, isn't on [export.md](lang/export.md).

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
- the grammar probe's cost, from 2026-12-07-4, where Haiku took 70 requests and
  94K output tokens against Opus's 25 and 22K, mostly in retries:
  - the selector page gains a far-end test,
    `type:has(::display -> [name="Name"])`, which Haiku reached after five
    tries
  - Run stats gain requests and output tokens per run, as Net misses the
    reasoning that drives price and time
  - an option for a shorter YAML answer from `inspect`, for later: text output
    is smaller but costs more to parse, so it stays YAML
- a bench run, `make bench`, its row and a note in [speed.md](docs/speed.md),
  with:
  - B's `inspect source 'method'`: a bench run on B, as B-2026-12-05 read 9 ms
    against 3 at B-2026-12-02-2; on A it was noise ([speed.md](docs/speed.md))
  - inspect on A: `inspect source 'method'` read 10 ms in A-2026-12-06-2,
    against 4 in A-2026-11-30-2; it reads 4 or 10 to 12 at any commit since, so
    trace it ([speed.md](docs/speed.md))
  - a relation's role taken back: `Roles#reached_as?` scans every referrer of
    the far end, so a node many refs reach pays that on each unbind; time one
    reached by thousands, and key the role's givers by attribute ID if it
    shows

### To plan w/ Fable

- 104 commented rules wait for `components.ctts`, which waits for families,
  unions, `node`, `any` and json. Families aren't among these items, so those
  rules stay commented unless ctt: Families comes first.
- the rules waiting for the API target (a Locate action, API parameters that
  aren't members) wait past this item too.

---

milestone: language implementation

---
