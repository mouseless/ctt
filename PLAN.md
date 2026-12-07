# Plan

This week's items, in order: the target tree, before the rest of
[ROADMAP.md](ROADMAP.md); the first is next, the rest planned when they start.

**Pick up here:** ctt: JSON Values: the corpus written pending and its calls
settled; the four `99-not-supported` edits wait for the user's go. Then a
section at a time: code and refactor per case, and a stop for code review when
the section is done. No grammar probe at this parking: built behaviour changed
only by the bare `null` going, an `unquoted-text` as any bare word, and Closing
runs one once `json` is built.

## ctt: JSON Values

> [!NOTE]
>
> Discussion: `json()` function is more conventient to make the syntax explicit,
> and allow parser to know what to expect after `{}` in an at-rule. so it's
> `json(null)` not `null` any more.

The `json` type and `json()`, which writes any JSON value in a sheet:
`settings: json({ "rows": 10 });`, `json("compact")`, `json(null)`. It's for
baked's free-form inline data. `json` is a data type as a primitive is: a
value an attribute holds, written in JSON's format inside `json()`. A `json`
attribute takes `json()` alone, or a call that reads JSON. No node is built
from JSON and none is read as JSON. Bare braces, brackets and `null` go, so a
`{` after a declaration's `:` always opens a node's block. Built here: a
`json` attribute, alone, in a list and in a hash; `empty` on it; and `json()`
in a custom attribute, which a `json` attribute reads through `var()`
([config.md](lang/config.md)). A `null` given stays a value, where `none`
removes.

A case's `json` attribute is `data`, declared in the case's own schema block,
as `99-not-supported/030-attribute-read` names it. A write is twinned on the
target, a read in a map rule's and a target rule's selector. An existing case
only gains lines. The four `99-not-supported` cases losing lines are named
under the tasks freeing them, for the user's go at the corpus stop.

### The Type (4)

`Attributes::DataType` gains a `json` type beside the four primitives. It
takes any value and its empty is `{}`. So `Schema` still alone says what fits,
and the tree's checks and the rules' agree.

- [ ] **`json` in a schema block:** `json` leaves
  `SchemaBlockParser::UNBUILT_TYPES`. `data: json;`, `json?`, `json*` and
  `json#` declare it. A block declares no default for one, its defaults being
  literals; a schema file's `default` gives one.
  - a case in `03-attribute/` beside `001-primitives`: required, optional, a
    list and a hash, on both schemas; the tree gives an object, an array, a
    text, a number, a boolean; the export writes each as given, an object's
    keys untouched (`pageSize`)
  - a line in `03-attribute/901-required-missing` for a required `json`
  - `99-not-supported/030-attribute-read` loses line 11, `data: json?`, with the
    user's go
- [ ] **`json` in a schema file:** `DefReader` reads three shapes as `json`: a
  property with no `type`, `{}`; the list of all six types, as
  [attribute.md](lang/attribute.md#values)'s sample writes it; and an array with
  no `items`. A list's `items` and a hash's `additionalProperties` of those
  shapes hold `json` items. `required` alone says whether one is optional. A
  `default` on one is read as any default.
  - lines in `02-schema/935-schema-file-shapes` for each shape, single, in a
    list and in a hash, one in `required` and one left out of it
  - a line in `03-attribute/906-file-defaults`: an object as a default, each
    node getting its own
  - `99-not-supported/031-attribute-load` loses its `untyped: {}`, with the
    user's go
- [ ] **A `json` mark:** `mark(json)` declares a mark holding JSON, with no
  default, as [extension.md](lang/extension.md#marks) has it. A `$Mark` typed
  with all six JSON types is one. It takes `json()` and selects while its JSON
  is truthy. The mark's syntax error names `json` among what it takes.
  - `04-extension/006-json-marks`: a block's and a file's, single and a list,
    a truthy one selecting and a falsy one not, `=json(...)` on one, on both
    trees
  - lines in `04-extension/906-mark-type-syntax` (loses `mark(json)`) and
    `02-schema/903-missing-type`: the message names `json`
  - a line in `09-declaration/904-misplaced-declarations`: a bare literal on
    one
- [ ] **A tree's `json`:** `Trees::Value` holds JSON's null apart from none:
  `JSON::Any#to_value` gives `Trees::NONE` for it today. `TreeReader` keeps a
  `null` on a `json` attribute, and `TreeTypeCheck` takes any value there, a
  `null` item included. `Merge` replaces a `json` whole across trees.
  - lines in the type's case: a `null` attribute, a `null` inside an object,
    a `null` item of a `json` list, each exported as given
  - lines in `01-tree/401-merging`: an object in two trees, the later whole,
    and a later tree's `null` replacing one
  - a line in `13-export/001-export-tree`: an object, and a held `null`
    written as `null`
  - a line in `01-tree/903-tree-type-mismatch`: a `null` item beside a list
    of texts' `null`, which still fails

### Writing (5)

- [ ] **`json()` parsed:** the tokenizer reads strict JSON from `json(` to its
  `)` as the `Json` token. A `Json` token after a declaration's `:` is the
  syntax error [errors.md](lang/errors.md#syntax-error) has, where it's not
  supported today. `ValueParser`'s own calls gain `json`, a value kind and a
  `Declarations::Values` form of its own. Bare JSON fails as
  [errors.md](lang/errors.md) has it.
  - `10-function/140-json`: an object, an array, a text, a number, a boolean
    and `null`, JSON over several lines, a string holding `)`, `"` and a `\u`
    escape, a number as a tree's JSON reads one
  - `10-function/918-json-errors`, between `916-content-errors` and
    `922-key-errors`: invalid JSON, a trailing comma, a comment and a call
    inside the JSON, two arguments, none
  - lines in `09-declaration/903-bracket-list` (brackets on a `json`
    attribute), `902-unquoted-text` (`null`) and `901-bare-value` (`{ "`)
  - `99-not-supported/090-declaration-read` loses line 12, `single: { "id": "x"
    };`, which moves to `901-bare-value`'s lines, with the user's go
- [ ] **A `json` attribute given:** `ValueChecker` takes `json()` and a call
  reading JSON on it, and refuses a bare literal and a call's value of another
  type. `json(null)` stays a value and `none` removes.
  `empty` gives `{}`. `auto` gives its default, else asks. `!default` skips a
  held `null`. `json()` on any other data is a `type-mismatch`.
  - a case in `03-attribute/` beside `005-values`: each JSON kind given,
    replaced by a later rule, `json(null)` then `none`, a required one given
    `json(null)`
  - lines in `009-empty`, `007-auto` and `09-declaration/005-default`
  - lines in `03-attribute/902-declaration-errors`: a bare text, a bare
    number, a text's `attr()`, and `json()` on a text attribute; `flag:
    json(null);`, `'flag' takes a boolean, not JSON`, where the bare `null`
    stood
  - a line in `10-function/902-argument-counts`: `first(attr(codes),
    json(null))`, where the bare `null` stood
  - lines in `04-extension/912-block-errors`, `904-missing-marks`' kind of
    case and `05-cross-link/903-ref-values`: `json()` on a child node, a mark
    and a ref, and `json(attr(x))` of a child node
  - lines in `03-attribute/003-typeless-rule` and `905-fits-no-node`: a rule
    naming no type, its attribute `json` on one type and a text on another
  - a line in `09-declaration/003-content`: `::data { content: json(...); }`
  - a line in `11-target/102-values`: a target rule reading its source's `json`,
    and one in `16-config/905-setting-values`: `json()` as a setting
  - a line in `11-target/911-map-check-errors`: a map rule on a single
    `json`, a `value-in-map`
  - back from Null Cleared: `ValueChecker`'s branch raising `'flag' takes a
    boolean, not null` and `Functions.null_argument`, which found a bare `null`
    nested in a call, went. A `json()` call given to another type is that
    mismatch again, `Value#check` and `#checked_auto?` letting `json` through as
    they let `null` through before. `Syntax::ValueKind::None` is `none`'s kind
    now, so `json(null)` takes a kind of its own, never `None`
- [ ] **A list and a hash of `json`:** items by commas and entries by key.
  `append()`, `remove()`, `insert()`, `first()` and `nth()` take a `json`
  item as any value. A map rule fills one from `select(::x)`.
  - a case in `06-collection/` beside `001-values`: the playground's
    `plugins`, objects of mixed shape in one list, an array as one item, a
    hash's entry renewed by key
  - lines in `06-collection/901-hash-types` and `902-hash-entries`, and in
    `002-hash-addresses`: a rule on one entry giving it `json()`
  - lines in `10-function/941-reorder-check-errors` and
    `951-concat-and-join-errors`: a `json` as a sort key, and given to
    `concat()` and `join()`
- [ ] **A `json` read:** `attr(data)`, `select(::data)` and `content()` on
  `::data` give JSON. `Functions::Given` names it as a type, so every checker
  judges it as [function.md](lang/function.md) and
  [errors.md](lang/errors.md#type-mismatch) say.
  - lines in `10-function/110-attr` and `191-select-values`: read into
    another `json` attribute, an item of a list into a single one,
    `json(attr(name))` of a text, `json(attr(aliases))` giving an array, and
    `json(attr(texts))`, a hash, giving an object
  - lines in `913-attr-errors` and `950-text-function-errors`: given to a
    text attribute, and to `upper()`
- [ ] **A list's type error:** a list's type error, as a rule runs, points at
  the value that's wrong. Today it points at the first value: the run joins
  the values, then checks the list, as in `aliases: "a", var(--c);`, `--c` a
  rule's number. Check walks the values one by one, each error at its own
  value. Keep that walk in one place for both, not a copy in the run.
  - a line in `10-function/938-var-run-errors`: the second of three values
    wrong

### Custom Attributes (1)

- [ ] **JSON in a custom attribute:** `DeclarationParser#parse_custom_values`
  and `CustomAttributeChecker` take `json()`. `@config`'s holds one, as its
  grammar has JSON standing alone, and a rule's a list too. `var()` gives it to
  a `json` attribute. A descendant inherits it, and `source-var()` reads a
  source's on the target. `ConfigParser`'s message names `json()` where it says
  JSON.
  - lines in `16-config/002-custom-attribute` and `10-function/230-var`:
    `@config`'s and a rule's, read into a `json` attribute and a list of
    them, and `json(var(--x))` of a text
  - lines in `16-config/906-custom-attribute-errors`, `937-var-errors` and
    `938-var-run-errors`: given to a text attribute and to a child node,
    `@config`'s as the rules compile and a rule's as it runs; `json(attr(x))`
    in `@config`
  - `16-config/908-custom-attribute-syntax`' message changes, with the user's
    go
  - `99-not-supported/160-config-read` goes whole, with the user's go

### Selectors and Inspect (2)

- [ ] **Selectors on `json`:** `MatcherCheck` takes a `json()` operand on a
  `json` attribute, and `=` compares whole values. Truthiness reads a `json`
  value as [selectors/attr.md](lang/selectors/attr.md#truthiness) says. `.data`,
  `::data ->` and `[data[...]]` fail as [errors.md](lang/errors.md) lists `json`
  already.
  - lines in `08-selector/121-attribute-truthiness`: the six falsy values, a
    missing one, and an object, an array and a text that pass
  - a case in `08-selector/` beside `124-computed-operand`: `=json(null)`
    against a held null and a missing one, an object with its keys in another
    order, an array in another order, `~=` on a list of `json`, an operand read
    by `attr()` from another `json` attribute
  - lines in `125-none-and-empty-operands`: `=none` on a held null and a missing
    one, `=empty` on `json({})` and `json([])`
  - lines in `912-selectors-on-values`: a bare literal operand, `^=` and `<`
    on a `json` attribute, `.data`, `::data ->` and `[data[...]]`
  - lines in `150-source-walks-on-target`: `=json(...)` in a map rule's and a
    target rule's selector
  - back from Null Cleared: `AttributeSelector#literal` turns a computed operand
    that gives none into a `none` operand. A call giving JSON's null gives
    `json(null)` there, a value, so it compares and never matches as `none`
- [ ] **The trace:** the history and the explainers show a `json` value as the
  [inspect.md](docs/inspect.md) says.
  - `inspect.yml` in the Writing cases: a `json` given then replaced,
    `json(null)` then `none`, a list of `json` item by item
  - a line in `98-output/001-tree-values`: a `json` value in the text people
    read, and `--misses` on `[data=json(null)]`

### Closing

- [ ] **Coverage sheets' syntax:** `playground/theme/custom.ctts`' commented
  `plugins` and `i18n` are written with `json()`, still commented. The two
  rules that copied a node, `claim-based.ctts`' and
  `extension-via-locatable-initializer.ctts`' `id-property`, become blocks
  naming each attribute, and wait for nothing. A `waits for:` line naming
  only JSON values names what's left, and `data.ctts`, `actions.ctts`,
  `reactions.ctts`, `components.ctts` and `theme/routes.ctts` lose `json`
  from theirs. Going live is ctt: Rules Go Live's.
- [ ] **Editor:** `misc/editors/nvim/syntax/ctts.vim` highlights what `json()`
  holds as JSON, its `null`, `true` and `false` included.
- [ ] **Architecture:** [architecture.md](docs/architecture.md) says `json()` is
  one token read by a JSON parser, and where JSON's null and none part in a
  node's values.
- [ ] **Agent docs gap:** `json` and `json()` in the agents' pages (`cttt help
  language`, `function`, `target`), `cttt help function json` reading its
  page, and `unbuilt` narrowed, as the last items did.
- [ ] **Grammar probe:** a run per [its
  README](misc/evals/grammar-probe/README.md), on Opus, Sonnet and Haiku, its
  tasks reaching `json()`; its gaps proposed for this item, its answer key
  brought up to date.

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
- a union holding `json`, baked's `json | data?`: whether a bare literal goes
  there or `json()` alone, as on a `json` attribute.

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
- `any` takes JSON: [extension.md](lang/extension.md) has a literal bare there,
  and a tree's object a node when it maps to one, while `json` takes `json()`
  alone and builds no node. A gap for the user.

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
