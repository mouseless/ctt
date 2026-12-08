# Plan

This week's items, in order: the target tree, before the rest of
[ROADMAP.md](ROADMAP.md); the first is next, the rest planned when they start.

**Pick up here:** ctt: Unions and Enums, planned and its gaps settled with the
user on 2026-12-08, its pages written and its plan checked against them: the
corpus next, every case the sections below name written pending, and a stop; no
code before. Then a section at a time, Text From a Call first: code and refactor
per case, and a stop for code review when the section is done. No grammar probe
at this parking: nothing built changed, and Closing runs one once unions and
enums are built.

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
case only gains lines. The two `99-not-supported` cases changing are named in
The Types, for the user's go at the corpus stop.

### Text From a Call (2)

Stepping back first: the pages, the corpus and the code lose "only texts go in"
before an enum is read as a text. A number and a text never convert by
themselves; `string()` and `number()` convert them.

- [ ] **`string()` and `number()`:** both join the functions, as
  [functions/string.md](lang/functions/string.md) and
  [functions/number.md](lang/functions/number.md) have them. The check gives
  `string()` a text and `number()` a number. A number where a text goes, and a
  text where a number goes, keep failing, their messages naming the function.
  The run converts: `string()` writes a number at its shortest, and `number()`
  reads a text as a sheet writes a number.
  - a case each in `10-function/`, their bands to settle with the user, as none
    is free beside `140-json`: `string()` given a number, a whole `2.0`, a text,
    an enum's name, a list and none, on a text attribute, in `concat()`, a hash
    entry's key, `#(...)` and a computed operand; `number()` given a text, a
    negative fraction, a number, a list and none, on a number, an `integer` and
    a computed operand; each twinned on the target
  - an error case beside them: `string()` given JSON and a node, and `number()`
    an enum's name, as the rules are checked; `number()` given `"ten"`, `"1e3"`,
    `"007"` and `" 3"`, and `"2.5"` on an `integer`, as the rule runs; and in
    `11-target/911-map-check-errors` a map rule's
  - the lines where a call's number meets a text stay errors, their messages
    gaining `write string(...)`: `10-function/950-text-function-errors`' 26, 28,
    36 and 38, `951-concat-and-join-errors`' 14 and 17, `913-attr-errors`' 34, a
    fallback, and 45, a key, `902-argument-counts`' 27,
    `11-target/921-target-check-errors`' 53, a default, and
    `938-var-run-errors`' 35, 53 and 61; a call's text on a number attribute
    gains `write number(...)`
  - every other error line where a number meets a text, or a text a number, is
    found by running the suite on the new messages, and listed for the user
    before it moves
  - lines in `10-function/902-argument-counts`: `string()` and `number()` given
    none and two
  - staying, a line each where none is: a literal number on a text attribute and
    in `concat()`, a boolean read into `concat()`, a tree's number on a text
    attribute
- [ ] **`boolean()`:** it joins the functions, as
  [functions/boolean.md](lang/functions/boolean.md) has it, and `string()`
  takes a boolean too. The check gives `boolean()` a boolean. A text where a
  boolean goes, and a boolean where a text goes, keep failing, their messages
  naming the function. The run reads `"true"` and `"false"` alone, and
  `string()` writes `"true"` or `"false"`.
  - a case beside `number()`'s: `boolean()` given a text, a boolean, a list and
    none, on a boolean attribute and a computed operand; `string()` given a
    boolean, on a text attribute and in `concat()`; each twinned on the target
  - lines in the error case beside them: `boolean()` given a number and an
    enum's name as the rules are checked; `"True"`, `"yes"`, `"1"` and
    `" true"` as the rule runs; a map rule's in `11-target/911-map-check-errors`
  - lines in `10-function/902-argument-counts`: `boolean()` given none and two
  - every error line where a boolean meets a text, or a text a boolean, gains
    `write string(...)` or `write boolean(...)`, found by running the suite on
    the new messages and listed for the user before it moves

### The Types (4)

`Attributes::DataType` gains two types: an enum holding its names and their
spellings, and a union holding its types. `Syntax::AttributeType` gains an enum
and a union beside them.

- [ ] **Types, not names:** stepping back first, before any case. Today a type
  travels as its name: `Attribute#data_type_names`, `type_names` and
  `item_names`, `DataType.takes?` and `shown_refused` by names,
  `Value#check_literal`, `TreeTypeCheck` and `TypeMismatchError`'s `types`. An
  enum's list can't ride a name. Each takes `DataType`s, a type saying how a
  message shows it. Nothing built changes: the suite as it stands is its check.
- [ ] **An enum in a schema block:** `enum` joins `SchemaBlockParser`'s
  `@type_word_parsers`, parsed as [cttl.ebnf.md](lang/cttl.ebnf.md)'s `enum`,
  and `DeclareAttribute` declares it, with `enum()`'s names' two errors.
  - a case in `03-attribute/` after `011-json-values`: required, optional and a
    backticked name, on both schemas; the tree's values loaded and exported as
    given
  - a new error case in `03-attribute/` for what a block's type refuses: a name
    twice, each reserved word bare, with
    [errors.md](lang/errors.md#invalid-type)'s messages
  - a line in `05-cross-link/911-role-conflict`: a role named as an enum
    attribute
  - lines in `02-schema/903-missing-type` for `enum()`, in
    `04-extension/906-mark-type-syntax` for `mark(enum(low))`, and in
    `02-schema/933-id-not-string` for an ID typed with one
- [ ] **A union in a schema block:** `SchemaBlockParser#refuse_union` goes, and
  an attribute's type reads its types joined by `|`. `DeclareAttribute` declares
  it, refusing what [union.md](lang/data-types/union.md)'s Errors list.
  - a case beside the enum's: `number | enum(unset)`, `string | number`,
    `enum(low, high) | number`, `json | string`, an optional one and a list, on
    both schemas; the tree giving a value of each type
  - lines in the block's error case: a literal in a union, a type twice, a
    second `enum()`, with [errors.md](lang/errors.md#invalid-type)'s messages
  - `99-not-supported/030-attribute-read`'s line 10 becomes `either: string |
    child;`, its message naming the union, and its target block goes. It gains
    a line each for a mark, a ref and a relation in a union
  - a line in `02-schema/933-id-not-string` for an ID typed as a union
- [ ] **A schema file's unions and enums:** `DefReader` reads the shapes
  [union.md](lang/data-types/union.md#in-a-schema-file) and
  [enum.md](lang/data-types/enum.md#in-a-schema-file) list, and `unbuilt` loses
  `enum`, `anyOf` and a `type` list.
  - a case in `03-attribute/` beside `010-json-file`: the two block cases'
    attributes from a file, each shape single, in `items` and in
    `additionalProperties`; a `null` in a `type` list and in `anyOf`; a
    `default`
  - lines in `02-schema/935-schema-file-shapes` for the four `invalid-type`
    shapes, an `enum` of a number's `'rank' lists 1; an enum holds names` and a
    `const`'s `'size' holds a const; write "enum": ["unset"]` among them, and
    in `03-attribute/906-file-defaults` for a default outside an enum's list
    and one no type of a union takes
  - `99-not-supported/031-attribute-load` loses `enumerated`, `two` and
    `either`, and gains an `anyOf` holding a `$ref`; `either`'s `const` goes to
    `02-schema/935-schema-file-shapes`, an `invalid-type`

### Trees (1)

- [ ] **A tree's values:** `TreeTypeCheck` asks the type, so an enum's value
  outside its list and a union's value no type takes fail as the trees load, a
  list's item and a hash's entry too. The export writes what the node holds.
  - lines in `01-tree/903-tree-type-mismatch`: an enum's value outside the list,
    one in another spelling, a text on a union holding no string, an item of a
    list of enums
  - a line in `13-export/001-export-tree`: a name a rule gives bare, written in
    the schema's spelling

### Writing (6)

- [ ] **An enum given:** a bare name on an enum is looked up in its list, where
  `Value#checked_auto?` refuses every name but `auto` today, and the run gives
  the schema's spelling. `none` removes, `auto` gives a file's default or asks,
  `!default` skips one given, and `empty` is the page's error.
  - a case in `03-attribute/` after the types' cases: given, replaced by a later
    rule, `none`, a backticked name, a required one never given, twinned on the
    target
  - lines in `03-attribute/007-auto` and `09-declaration/005-default`
  - lines in `03-attribute/902-declaration-errors`: a name outside the list, a
    quoted name, a quoted text that's no name, a number, `empty`, with
    [errors.md](lang/errors.md#type-mismatch)'s messages
  - lines in `03-attribute/003-typeless-rule` and `905-fits-no-node`: a rule
    naming no type, its attribute an enum on one type and a text on another
  - a line in `03-attribute/907-ambiguous-name`: `method: get;` on an enum
    listing `Get` and `GET`, with
    [errors.md](lang/errors.md#ambiguous-name)'s message, and a backticked
    `GET` passing
  - a line in `11-target/911-map-check-errors`: a map rule on an enum, a
    `value-in-map`, and one on a union: `'size' is a number or unset, which a
    map rule never fills; give it in a target rule`
- [ ] **A union given:** a value is given when one of the union's types takes
  it, an enum's name among them.
  - a case beside the enum's: each type's value given, a later rule giving
    another type's, `none`, a text and `json()` given to `json | string`,
    twinned on the target
  - a line in `03-attribute/007-auto`: `auto` on a union with a file's default,
    and on one without, which asks for a value
  - lines in `03-attribute/902-declaration-errors`, with
    [errors.md](lang/errors.md#type-mismatch)'s messages: a text where the union
    holds no string, a boolean, a fraction where the union holds `integer`,
    `empty`, and in `09-declaration/901-bare-value` a bare word on a union
    holding no enum
- [ ] **A list and a hash:** items by commas and entries by key, each checked as
  a single value is. A call's argument takes a name where its list holds an
  enum, where `Declarations::Value#check` refuses one today.
  - a case in `06-collection/` after `003-json-items`: a list of enums given,
    then `append()`, `insert()` and `remove()`; a list of a union holding both
    types; a hash of each, an entry renewed by key
  - lines in `06-collection/902-hash-entries`, `10-function/928-remove-errors`
    and `952-insert-errors`: a name outside the list as an item, as an entry's
    value and as a call's argument
  - lines in `11-target/102-values` and `103-hashes`: a list and a hash of enums
    a map rule attached, each filled by `auto`, and an attached text left for a
    target rule
  - a line in `10-function/941-reorder-check-errors`: a `sort()` and a
    `to-sorted()` key giving an enum; in `202-sort-keys`, `concat()` around one;
    in `160-move`, a name moved first; in `510-without`, a name taken out
- [ ] **A call's value:** `Functions::Given` carries the new types, so every
  checker judges a call as the pages say: an enum read as a text, an enum given
  by reading one, a union by its types.
  - lines in `10-function/110-attr`: an enum read into a text attribute and into
    `concat()`, a number read into a union, a union read into its own kind, and
    in `380-upper` an enum's name
  - lines in `11-target/102-values`: a target rule reading its source's enum
    into its own, and in `921-target-check-errors` one sharing no name with it
  - lines in `10-function/913-attr-errors`: a text read into an enum, a text
    read into `number | enum(unset)`, an enum read into one sharing no name
    with it
  - lines in `10-function/937-var-errors`: `@config`'s text given to an enum,
    and its text on a union holding no string, as the rules compile
  - lines in `938-var-run-errors` and `230-var`, as
    [enum.md](lang/data-types/enum.md#description) has the reads that wait: a
    rule's custom attribute carrying a name, and one holding a text, given to an
    enum; a rule's text on a union holding no string
  - a line in `11-target/922-target-run-errors`: `attr()` of an attribute that's
    an enum on one source type and a text on another, given to an enum
  - lines in `10-function/140-json` and `191-select-values`: `json()` around an
    enum's read, and `first(select(...))` of an enum's values given to one
  - lines in `10-function/110-attr`: an enum's name read as a hash entry's key,
    as a child node's key, in `#(...)`, in a computed operand and in `join()`,
    and a list of names read into a list of texts
  - a line in `09-declaration/902-unquoted-text`: a bare name on a rule's custom
    attribute, `--level: high;`
- [ ] **A union read narrow:** `mixed-type` joins the warnings, as
  [errors.md](lang/errors.md#mixed-type) has it. It's raised as the rules
  compile where a call may give a type its attribute takes and one it doesn't: a
  union's read, an enum's read given to a shorter list, and a target rule's
  `attr(x)` over source types declaring `x` differently. The run still judges
  each node, a type that doesn't fit being a `type-mismatch` error.
  - a case in `07-rule/` after `205-allowed-selector-warnings`: `width:
    attr(size);` on `number | enum(unset)` warned, then silenced by
    `!allow-mixed-type` on the rule and on an at-rule; an enum read into one
    listing only some of its names, warned the same way
  - an error case in `07-rule/` beside it: `!allow-mixed-type` on a source
    rule where a node's `size` holds `unset`, a `type-mismatch` as the rule
    runs, and one where a node holds a name the enum given lacks
  - a line in `10-function/913-attr-errors`: a union read where none of its
    types fits, still the error
  - a line in `11-target/921-target-check-errors`: a target rule's `attr(x)`
    over differing source types, warned; and in `922-target-run-errors` a node
    holding the type that doesn't fit, allowed, failing as the rule runs
- [ ] **A text as an enum:** `enum()` joins the functions, its check giving a
  name where an enum goes, and the run finding it in the list.
  - a case for `enum()` in `10-function/`, its band to settle with the user, as
    none is free between `130-current` and `140-json`: a text, a list, a name,
    `var()` and none given, on an enum, a union, a list of enums, a hash entry's
    value and a computed operand, twinned on the target
  - in that case, a text in another case read by its kebab case, as
    `"In Progress"` for `InProgress`, and the exact spelling first where two
    names share one
  - an error case beside it: a number and a boolean given, as the rules are
    checked, a text no name of the list as the rule runs, a text two names
    kebab-case to, `ambiguous-name`, `enum()` where no enum goes, and in
    `11-target/911-map-check-errors` a map rule's
  - lines in `10-function/913-attr-errors`: a text read into an enum, its
    message pointing at `enum()`
  - lines in `10-function/902-argument-counts`: `enum()` given none and two

### Selectors and Inspect (2)

- [ ] **Matchers:** `AttributeSelectorParser` keeps a bare name as an operand,
  where it raises `unquoted-text` today, and `MatcherCheck` judges it: a name of
  the list on an enum, `unquoted-text` anywhere else. A union asks each of its
  types. `08-selector/913-dotted-operator`'s line 17 stands beside syntax
  errors, so it moves to `09-declaration/902-unquoted-text` with the user's go,
  the error now found a stage later.
  - a case in `08-selector/` after `128-json-matchers`: `=` with a name, `~=` on
    a list of enums, a backticked name, an operand read by `attr()`; a bare
    `get` matching both `Get` and `GET`, and a backticked one matching one; on a
    union `=` with each type's value, `>` and `^=`
  - lines in `121-attribute-truthiness` and `125-none-and-empty-operands`: an
    enum and a union present and missing, `=none` on each
  - lines in `912-selectors-on-values`: a name outside the list, a quoted name,
    `^=` and `<` on an enum, the union's three failing matchers, `=empty` on
    each, `.enumerated`. Their messages are
    [errors.md](lang/errors.md#type-mismatch)'s, an enum named by its names and
    a union by its types: `'severity' is low or high, so '=' never matches
    hihg`, a quoted name's ending `; write high` where the text is a name, and
    `'size' is a number or unset, so '=' never matches a string`
  - lines in `150-source-walks-on-target`: `[enumerated=low]` in a map rule's
    and a target rule's selector
  - lines in `912-selectors-on-values` and `921-nothing-to-cross`, as
    [attribute.md](lang/attribute.md#values) has an enum and a union for values:
    `[severity]` on an enum is `'severity' is an enum; '[severity]' tests its
    value`, selectors after an enum, `->` after one, and a compound naming no
    type whose attribute is an enum on one type and a text on another, a
    warning; a message naming a union by its types
  - lines in `912-selectors-on-values` and `150-source-walks-on-target`, as
    [enum.md](lang/data-types/enum.md#matchers) has a bare name's warnings: a
    typeless compound where one type's list lacks the name, and a target
    selector reading source types where one's attribute is no enum; where no
    type's attribute is an enum it stays `unquoted-text`
- [ ] **The trace:** the history and the explainers show an enum's name bare, as
  [inspect.md](docs/inspect.md) has it.
  - `inspect.yml` in the Writing cases: an enum given then replaced, a union
    given a value of each type
  - a line in `98-output/001-tree-values`: an enum's value in the text people
    read, and `--misses` on `[enumerated=high]`

### Closing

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

### To plan w/ Fable

- refused once ctt: Unions and Enums is built by `DeclareAttribute`, for a node
  type, `node`, `any` or a family in a union, and by `DefReader`, for an `anyOf`
  holding a `$ref`.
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
- a mark, a ref or a relation in a union, `flag: mark | string;`: no page says
  what it means. A gap for the user.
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
- the grammar probe's cost, from 2026-12-07-4, where Haiku took 70 requests and
  94K output tokens against Opus's 25 and 22K, mostly in retries:
  - the selector page gains a far-end test,
    `type:has(::display -> [name="Name"])`, which Haiku reached after five
    tries
  - Run stats gain requests and output tokens per run, as Net misses the
    reasoning that drives price and time
  - an option for a shorter YAML answer from `inspect`, for later: text output
    is smaller but costs more to parse, so it stays YAML

---

milestone: language implementation

---
