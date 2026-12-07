# Plan

This week's items, in order: the target tree, before the rest of
[ROADMAP.md](ROADMAP.md); the first is next, the rest planned when they start.

**Pick up here:** ctt: JSON Values, planned and its gaps settled with the user
on 2026-12-07: Null Cleared first and whole, before anything of `json`: its
prose, then a stop for review; its case lines, a stop; its code. Then Spec Gaps,
starting at `json()`, each task written into its page as it says, then a stop
for review; then The bands move, its renames staged first; then the corpus,
every case the sections below name written pending, and a stop; no code before.
Then a section at a time: code and refactor per case, and a stop for code review
when the section is done. No grammar probe at this parking: nothing built
changed, and Closing runs one once `json` is built.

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
under Spec Gaps, for the user's go at the corpus stop.

### Null Cleared (1)

First of all, before anything of `json`: the pages, the corpus and the code
lose the bare `null`. The only `null` left is JSON's own, in a tree and a
schema file.

- [ ] **The `null` word goes:** `null` is a bare word like any other, an
  `unquoted-text` wherever it stands. Prose first, then the case lines, then the
  code.
  - [attribute.md](lang/attribute.md#values): the list loses "`null`, JSON's own
    null", the sample its `settings: null;`, and the sentence on `null` on any
    other attribute goes. "`none` isn't JSON's null, since `none` removes the
    attribute" becomes "`none` removes the attribute"
  - [declaration.md](lang/declaration.md): the `<json>` railroad loses its
    `null` branch, and the sample its `defaults: null;` line.
    [cttl.ebnf.md](lang/cttl.ebnf.md)'s `json` rule loses `| "null"`
  - staying, as a tree's and a schema file's: [tree.md](lang/tree.md)'s rule,
    [selectors/attr.md](lang/selectors/attr.md)'s "missing or null", a `null`
    among a property's types, and `JSON-VALUE`
  - `03-attribute/902-declaration-errors`' line 54, `flag: null;`, expects
    `unquoted-text`, with the user's go
  - `10-function/902-argument-counts`' two `null` lines stay as they are, their
    note losing "null is JSON's"
  - the code: `Syntax::Value::WORD_NULL` and `#null?`,
    `Declarations::Value#null?` and `#null_argument`, `Functions.null_argument`,
    and `ValueChecker`'s branch giving `takes a boolean, not null`.
    `Syntax::ValueKind::Null` is `none`'s kind: it's renamed `None`, with every
    `kind.null?`. `AttributeSelector#literal` names a none operand `null`, and a
    removed child node's history reads `"null"` (`ChildNodeDeclaration`,
    `Explainer::EMPTIED`): both say `none`, what inspect shows for them read
    first
  - `misc/editors/nvim/syntax/ctts.vim` loses `null` from its keywords

### Spec Gaps (12)

Each task is one settlement, written into the page it names exactly as said,
nothing around it reworded. A message is a proposal, final when it's built.
What follows from the note or from a page's rule is marked "not asked".

- [ ] **`json()`:** a new page, `lang/functions/json.md`, in the function
  pages' form. Syntax: `json ( JSON-VALUE )` or `json ( <call> )`. The JSON is
  strict, RFC 8259, read by a JSON parser: no comment, no trailing comma, no
  call inside it. Return value: the JSON value. For a call, what it gives as
  JSON: a text, a number or a boolean as itself, a list as an array, a hash as
  an object. Errors: [`invalid-json`](lang/errors.md#invalid-json) pointing
  at the call, as a tree written in place does today; `type-mismatch` for a
  call that gives a node, and where its attribute isn't typed `json`.
  Anything else inside it, nothing, two values or a bare word, is
  `invalid-json` too, and that section's opening names `json()` beside a
  tree.
  [function.md](lang/function.md) gains its row in Tree functions, after
  `current()`, settled 2026-12-07, and names it among the calls taking more
  than values. [cttl.ebnf.md](lang/cttl.ebnf.md): `json ::= "json"
  "(" ( JSON-VALUE | call ) ")"`, a `call` alternative in its alphabetical
  place; `declaration` and `custom-attribute` lose `| json` and the comment
  on braces and brackets; `custom-values` takes `json` in place of
  `JSON-OBJECT | JSON-ARRAY`.
- [ ] **`json()` alone:** settled 2026-12-07.
  [attribute.md](lang/attribute.md#values)'s `json` paragraph and sample. A
  `json` attribute takes `json()`, or a call that reads JSON: `attr(x)` of a
  `json` attribute, `var()` of a custom attribute holding JSON. A bare literal
  and a call's value of another type are each a
  [`type-mismatch`](lang/errors.md#type-mismatch) as the rules are checked,
  a bullet in its section. `json()` around either makes it JSON: `settings:
  json("test");` and `settings: json(attr(name));`, where `settings: "test";`
  and `settings: attr(name);` of a text fail. `none`, `empty` and `auto` stay
  bare. A message names the type JSON: `'settings' takes JSON, not a string;
  write json("test")`.
- [ ] **JSON in the pages:** every sample writing JSON bare takes `json()`,
  and the railroads follow the grammar.
  [declaration.md](lang/declaration.md): `<json>` leaves the railroad, a
  `<call>` covering it. Its sample's line becomes `settings: json({ "rows": 10
  });` and gains `defaults: json(null);`. [config.md](lang/config.md):
  the railroad's `JSON` becomes `json ( ... )`, its bullet and `--sample-data:
  json([1, 2, 3]);`. [extension.md](lang/extension.md): the `any` sample's
  `value: json({ "rows": 10 });`.
- [ ] **Bare JSON:** not asked, the note's. A `{` whose first token is a
  string, after a declaration's `:`, is a
  [syntax error](lang/errors.md#syntax-error): `expected a value, found '{';
  JSON goes in json()`. Brackets are
  [`bracket-list`](lang/errors.md#bracket-list) whatever the attribute's type:
  its section loses "On a list attribute not typed `json`", and its fix gains
  `json([...])` for a `json` attribute. A bare `null` is
  [`unquoted-text`](lang/errors.md#unquoted-text) everywhere, as Null Cleared
  leaves it, its message now ending `JSON's null is json(null)`.
  [attribute.md](lang/attribute.md#values) gains "`json(null)` on any
  attribute but a `json` one is a type mismatch".
- [ ] **No node from JSON:** settled 2026-12-07. `json` is a value only, so
  no node is built from JSON and none reads as it.
  [declaration.md](lang/declaration.md) loses its From JSON section whole.
  [extension.md](lang/extension.md)'s "or JSON" goes from what an attribute
  typed with a node type takes, and "JSON on a child node" from its warning.
  [cttl.ebnf.md](lang/cttl.ebnf.md)'s comments lose "They take it for a node
  too, which is built from it. `{}` is a node." and "A JSON object, or a call
  that gives one, builds a node as the tree reads JSON."
  [errors.md](lang/errors.md#type-mismatch)'s bullet becomes "JSON given to
  an attribute not typed `json`": a child node, a mark and a ref among them.
  `json()` on a call that gives a node is one too, so a node is copied by a
  block naming each attribute.
- [ ] **A tree's `null`:** settled 2026-12-07. [tree.md](lang/tree.md), after
  the sentence on a `null` attribute. On a `json` attribute a tree's `null` is
  JSON's null, held and exported: what `settings: json(null);` gives in a sheet.
  A key left out is what `settings: none;` gives. So `json?` makes the key
  optional and `json` requires it, its value any JSON, `null` included. Not
  asked, following from it: a `null` item of a `json` list and a `null` entry of
  a `json` hash are held too, `!default` skips a held `null`, and `[x]` fails on
  it as on any `null`. In a schema file a `json` property is optional by
  `required` alone: the `null` among its types, as
  [attribute.md](lang/attribute.md#values)'s sample writes `settings`, is a
  value there, where on any other property it makes it optional.
- [ ] **Lists and hashes of `json`:** [collection.md](lang/collection.md)
  gains a sample under its values: `plugins: json*;` written `json({ ... }),
  json({ ... })`, and `json#` by entries, `"auth" json({ ... })`. Not asked,
  following from "lists take commas only": `json([1, 2])` in a `json*` is one
  item, an array. A call's list given bare to a `json` attribute is a
  `type-mismatch`, as any value that isn't JSON is, and `json(attr(aliases))`
  gives one array.
- [ ] **Matchers on `json`:** settled 2026-12-07.
  [selectors/attr.md](lang/selectors/attr.md), a paragraph after the matchers'
  types and a line in Truthiness. `[x]` fails on a missing one and on
  `json(null)`, `json(false)`, `json(0)`, `json("")`, `json([])` and `json({})`.
  `=` compares the whole value with a `json()` operand, so
  `[settings=json(null)]` finds a held null. Not asked, following from it: the
  operand is `json()` or a call that reads JSON, a bare literal there a
  `type-mismatch` as in a declaration; `=none` matches a missing one alone, a
  held null being a value; `=empty` matches `json({})`; `~=` takes a `json()`
  operand on a list of `json`; `^=`, `$=`, `*=` and the four number matchers are
  a `type-mismatch`. Two values are equal as JSON has them: an object's key
  order doesn't count, an array's does.
- [ ] **A custom attribute's JSON:** [config.md](lang/config.md) and
  [functions/var.md](lang/functions/var.md). `json()` goes in `@config` and in a
  rule's custom attribute. `var()`'s Return value names JSON beside a value, a
  list and entries. It suits a `json` attribute alone. Anything else is a
  `type-mismatch`, `@config`'s as the rules compile and a rule's as it runs, as
  var.md has every value. Not asked: one holding a value isn't JSON until
  `json(var(--x))` makes it so, and `json(attr(x))` in `@config` is a syntax
  error, as any call reading a node is there.
- [ ] **A `json` read:** [errors.md](lang/errors.md#type-mismatch)'s bullet on
  JSON given to an attribute not typed `json` covers a call too: `title:
  attr(settings);` fails as the rules are checked, even where the tree's value
  is a text. A text or a list function refuses a `json` argument the same way.
  Not asked, following from the type deciding.
- [ ] **Inspect:** [inspect.md](docs/inspect.md), where a line's value is shown.
  A `json` value shows as a sheet writes it, compact, on one line: `~~~
  json({"rows":10})`, and a held null `json(null)` where a removal reads `none`.
  A miss reads `expected [data=json(null)] but it is json({})`. [Its agent
  version](docs/agents/inspect.md) says the same in a sentence. A proposal,
  final when it's built.
- [ ] **Read as built:** the warnings narrowed to what's left.
  [declaration.md](lang/declaration.md) loses "JSON values",
  [attribute.md](lang/attribute.md) `json` and "`empty` on `json`",
  [schema.md](lang/schema.md)'s list `json`, and [config.md](lang/config.md)
  its warning whole. [docs/README.md](docs/README.md)'s table loses "JSON
  values". At the corpus stop: `030-attribute-read` loses line 11,
  `031-attribute-load` its `untyped: {}`, `090-declaration-read` line 12, its
  `single: { "id": "x" };` moving to the bare JSON lines, and
  `160-config-read` goes whole. [unbuilt.md](lang/agents/unbuilt.md) waits
  for Closing's Agent docs gap.

### The Type (3)

`Attributes::DataType` gains a `json` type beside the four primitives. It
takes any value and its empty is `{}`. So `Schema` still alone says what fits,
and the tree's checks and the rules' agree.

- [ ] **`json` in a schema block:** `json` leaves
  `SchemaBlockParser::UNBUILT_TYPES`. `data: json;`, `json?`, `json*` and
  `json#` declare it. `mark(json)` stays a syntax error. A block declares no
  default for one, its defaults being literals; a schema file's `default`
  gives one.
  - a case in `03-attribute/` beside `001-primitives`: required, optional, a
    list and a hash, on both schemas; the tree gives an object, an array, a
    text, a number, a boolean; the export writes each as given, an object's
    keys untouched (`pageSize`)
  - a line in `03-attribute/901-required-missing` for a required `json`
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

### Writing (6)

- [ ] **The bands move:** stage first, then change: the renames alone, then a
  stop for the user to stage them, and only then any other change. `json()`
  takes band 140 of `10-function`, its place in
  [function.md](lang/function.md)'s table. So `140-key` to `500-without`, 49
  folders, each move up by ten, before any case is written. After the stop,
  every mention of a moved case follows, in PLAN, [ROADMAP.md](ROADMAP.md), the
  pages and `misc/`. The tasks here name those cases as they stand before the
  move.
- [ ] **`json()` parsed:** the tokenizer reads strict JSON from `json(` to its
  `)` as the `Json` token. A `Json` token after a declaration's `:` is the
  gap's syntax error, where it's not supported today. `ValueParser`'s own
  calls gain `json`, a value kind
  and a `Declarations::Values` form of its own. Bare JSON fails as its gap
  says.
  - `10-function/140-json`: an object, an array, a text, a number, a boolean
    and `null`, JSON over several lines, a string holding `)`, `"` and a `\u`
    escape, a number as a tree's JSON reads one
  - `10-function/918-json-errors`, between `916-content-errors` and
    `922-key-errors`: invalid JSON, a trailing comma, a comment and a call
    inside the JSON, two arguments, none
  - lines in `09-declaration/903-bracket-list` (brackets on a `json`
    attribute), `902-unquoted-text` (`null`) and `901-bare-value` (`{ "`)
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
    number, a text's `attr()`, and `json()` on a text attribute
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
  judges it as the gap says.
  - lines in `10-function/110-attr` and `181-select-values`: read into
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
  - lines in `16-config/002-custom-attribute` and `10-function/220-var`:
    `@config`'s and a rule's, read into a `json` attribute and a list of
    them, and `json(var(--x))` of a text
  - lines in `16-config/906-custom-attribute-errors`, `937-var-errors` and
    `938-var-run-errors`: given to a text attribute and to a child node,
    `@config`'s as the rules compile and a rule's as it runs; `json(attr(x))`
    in `@config`
  - `16-config/908-custom-attribute-syntax`' message changes, with the user's
    go

### Selectors and Inspect (2)

- [ ] **Selectors on `json`:** `MatcherCheck` takes a `json()` operand on a
  `json` attribute, and `=` compares whole values. Truthiness reads a `json`
  value as the gap says. `.data`, `::data ->` and `[data[...]]` fail as
  [errors.md](lang/errors.md) lists `json` already.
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
- [ ] **The trace:** the history and the explainers show a `json` value as the
  Inspect gap says.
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
