# Plan

This week's items, in order: the target tree, before the rest of
[ROADMAP.md](ROADMAP.md); the first is next, the rest planned when they start.

**Pick up here:** ctt: Unions and Enums, planned and its gaps settled with the
user on 2026-12-08: Spec Gaps first, starting at An enum's spelling, each task
written into its page as it says, on Opus, then a stop for review; then the
corpus, every case the sections below name written pending, and a stop; no code
before. Then a section at a time, Text From a Call first: code and refactor per
case, and a stop for code review when the section is done. No grammar probe at
this parking: nothing built changed, and Closing runs one once unions and enums
are built.

## ctt: Unions and Enums

Unions of types (`size: number | "auto";`,
[attribute.md](lang/attribute.md#values)) and enums written as CSS writes
keywords, `severity: enum(low, high);`, a rule giving the value bare,
`severity: high;`, checked against the list, so a typo still fails; a schema
file's `anyOf` and `enum`. `"low" | "high"` is no enum, the TypeScript way.
Every enum error a sheet holds is found by `cttt check`, as the rules compile
(stage 4), never at run: a name outside the list, a quoted `"high"`, `empty`,
an `enum()` naming one twice; its cases are error cases a check run reports.

A union and an enum are data types, as a primitive is: `Attributes::DataType`
gains an enum, a literal and a union of them, and an attribute still holds one.
So `Schema` still alone says what fits, and the tree's checks and the rules'
agree. A value is checked as the rules compile and given as any value is, and
the run holds an enum's name apart from a text, as it holds JSON apart. One
thing changes for what's built: where a text goes, a call's number is given as
text, as an enum's name is.

A case's enum is `enumerated: enum(low, high)` and its union `either: number |
"auto"`, as `99-not-supported/031-attribute-load` names them, declared in the
case's own schema block. A write is twinned on the target, a read in a map
rule's and a target rule's selector. An existing case only gains lines. The two
`99-not-supported` cases changing are named under Spec Gaps, for the user's go
at the corpus stop.

### Spec Gaps (15)

Every gap is settled with the user, or marked "not asked" where it follows from
a page's rule or from the item's own words. Each task is one settlement, written
into the page it names exactly as said, nothing around it reworded. A message is
a proposal, final when it's built.

- [ ] **An enum's spelling:** settled 2026-12-08: as an ID's.
  [attribute.md](lang/attribute.md#values), after the enum's railroad. A rule's
  name finds the schema's by kebab case, as `#order` finds `Order`, and the tree
  holds the schema's spelling. So a schema file's `"enum": ["InProgress",
  "GET"]` is given `state: in-progress;` and `method: get;`, and the tree reads
  and writes `"InProgress"` and `"GET"`. Backticks match one exactly, ``method:
  `GET`;``, and write one exactly in a block, ``enum(`GET`, `POST`)``. A block's
  bare name is spelled as written, `enum(low, high)` holding `"low"`. A bare
  name is kebab-case wherever it's written, as an ID is, an uppercase letter
  outside backticks being [unexpected](lang/errors.md#unexpected-character). Not
  asked, following from it: a tree's value in another spelling, `"get"`, is a
  `type-mismatch`, as the list holds spellings. Two names of one kebab case are
  an [`ambiguous-name`](lang/errors.md#ambiguous-name) where a rule gives one
  bare, as two keys are, and backticks pick.
- [ ] **A matcher on an enum:** settled 2026-12-08.
  [selectors/attr.md](lang/selectors/attr.md#matchers), a paragraph after
  `json`'s; its `<operand>` and [cttl.ebnf.md](lang/cttl.ebnf.md)'s `operand`
  gain `NAME`, the grammar's comment on it too, and
  [errors.md](lang/errors.md#unquoted-text) says where a selector's is found.
  The operand is the name, bare, as a declaration gives it:
  `badge[severity=high]`, and `~=` on a list of them, `badge[levels~=high]`. A
  call that reads an enum is an operand too, fitting as it fits a declaration.
  Not asked, following from An enum's spelling: two names of one kebab case both
  match a bare one, as `#http-server` matches two IDs, and backticks match one.
  A name outside the list, a quoted `"high"` and every other matcher are a
  `type-mismatch` as the rules compile: `'severity' is an enum, so '=' never
  matches hihg`. A bare word against any other attribute stays
  [`unquoted-text`](lang/errors.md#unquoted-text), found as the rules compile,
  where a name parses, no longer as the sheets are read.
  - not asked, following from the page's compound that names no type: there, and
    in a target selector reading several source types, a bare name is the page's
    warning on each type whose attribute is no enum or whose list lacks the
    name. It's `unquoted-text` only when no type's attribute is an enum
- [ ] **Text from a call:** settled 2026-12-08: implicit, and for a number too.
  [function.md](lang/function.md#text-functions)'s first sentence owns it, and
  [attribute.md](lang/attribute.md#values) gains a paragraph after the enum's.
  What says "only texts" follows it: [concat.md](lang/functions/concat.md)'s and
  [join.md](lang/functions/join.md)'s notes,
  [collection.md](lang/collection.md#hash)'s two sentences on a key a call
  gives, and [errors.md](lang/errors.md#type-mismatch)'s bullet and sample on a
  key that isn't text. Where a text goes, a call's number or enum's name is
  given as text: `title: attr(severity);` gives `"high"`, the tree's spelling,
  and `concat("row-", attr(rank))` gives `"row-3"`, a number as a sheet writes
  it. It holds for a text attribute, a text function's argument, `concat()` and
  `join()` with its separator, a hash entry's key and a child node's, `#(...)`
  and a computed operand against a text. A list converts item by item.
  - not asked, following from "text always takes double quotes": a literal stays
    as written, in a call's argument too, so `title: 3;`, `[title=3]`,
    `remove(1)` on texts and `concat("a", 3)` are still a `type-mismatch`. A
    tree's number on a text attribute is one too
  - not asked: what a call gives is the call's, its fallback and its default
    too, so `attr(name, 1)` and `first(attr(codes), 1)` give a text where one
    goes
  - not asked: a boolean, JSON, a node and a hash aren't converted. `json()`
    around a call makes an enum's name a JSON string, as it makes a text one, a
    word in [json.md](lang/functions/json.md)'s Return value
  - not asked, following from [target.md](lang/target.md#auto)'s table: `auto`
    on a value's attachment, implied or written, still fills only a value of the
    attribute's type, so a number attached to a list of texts is left for a
    target rule. `content: content();` is a call, so it converts
  - not the other way: a text given to an enum is a `type-mismatch` as the rules
    compile, whatever it holds, as a text read into a number is: `severity:
    attr(name);`. A call gives an enum only by reading one whose every name the
    list has, as a target rule's `severity: attr(severity);` does
- [ ] **What waits for the run:** settled 2026-12-08: the run judges what check
  can't tell, as for every type. A paragraph in
  [attribute.md](lang/attribute.md#values) after Text from a call's, and a line
  in [var.md](lang/functions/var.md) and in
  [target.md](lang/target.md#target-rules). What a sheet writes is found by
  `cttt check`: a name, a quoted text, `empty`, a call whose type the schema
  shows. Two reads wait for the run: a rule's custom attribute, and a target
  rule's `attr(x)` where the source's node types declare `x` differently.
  - a value holds a name apart from a text, as it holds JSON apart. So `--level:
    attr(severity);` holds the name, and `severity: var(--level);` gives it
    where the list has it
  - a text never passes for a name as the rules run either: a rule's `--level:
    "high";` given to an enum is the `type-mismatch` there, `'severity' takes
    low or high, not a string`
  - not asked, following from [var.md](lang/functions/var.md): `@config`'s
    custom attribute holds literals only, so its `var()` on an enum is found as
    the rules compile. A custom attribute takes no bare name, having no list:
    `--level: high;` stays `unquoted-text`
- [ ] **What a union holds:** settled 2026-12-08: values here, nodes in ctt:
  Node Unions. [attribute.md](lang/attribute.md#values)'s warning and its union
  paragraph. This item builds a union of values: primitives, literals and enums,
  as in `size: number | "auto";`. A union holding a node type, `node`, `any` or
  a family, as in `content: label | button;` and `title: string | label;`, stays
  [`not-supported`](lang/errors.md#not-supported), and so does one holding a
  mark, a ref or a relation. The page's warning names them in place of "unions
  and enums".
- [ ] **`json` in a union:** settled 2026-12-08: a type as any other.
  [attribute.md](lang/attribute.md#values), after the union's paragraph. `json`
  takes `json()` and a string takes a quoted text, so each value goes to its own
  type: `settings: json | string;` takes `"compact"`, a string, and
  `json("compact")` and `json({ "rows": 10 })`, JSON. Not asked, following from
  it: a call reading the attribute may give JSON or a text, so it fits only what
  takes both. `json` beside a node type is ctt: Node Unions', beside `node` ctt:
  Any Child Nodes', and beside a family ctt: Families'.
- [ ] **`enum()`'s names:** not asked.
  [attribute.md](lang/attribute.md#values)'s enum paragraph, and two bullets in
  [errors.md](lang/errors.md#invalid-type) with a sample line each.
  - a name twice: `'severity' lists 'low' twice`
  - `auto`, `none`, `empty`, `true` or `false` bare, which a declaration reads
    as itself: `'size' lists 'auto', which a rule reads as auto; write it in
    backticks`. In backticks it's a name, in the list and in a rule, as
    [sheet.md](lang/sheet.md#names) has it
  - a block declares no default for an enum, its defaults being literals; a
    schema file's `default` gives one
  - `enum()` with no name and `mark(enum(low))` are syntax errors already, as
    the railroads have them, and an ID typed with an enum or a union is the
    page's `invalid-type`
- [ ] **A union's types:** not asked, following from the grammar.
  [attribute.md](lang/attribute.md#values)'s union paragraph and its sample.
  - a value fits a union when it fits one of its types. Enums and literals mix:
    `enum(low, high) | number`
  - a literal in a union is a type of one value, never a default: `size: number
    | "auto";` starts missing, and a block declares no default for a union
  - `?`, `*` and `#` follow the whole union: `size: number | "auto"?;` is
    optional, and `sizes: number | "auto"*;` is a list whose items are either
  - a type twice, `string | string` or `"s" | "s"`, is an `invalid-type`, as an
    enum's name twice is
- [ ] **Values given:** the item's own words. Bullets and sample lines in
  [errors.md](lang/errors.md#type-mismatch), each found as the rules compile,
  and the same as the trees load.
  - on an enum, a name outside the list: `'severity' takes low or high, not
    hihg`. A quoted name: `'severity' takes low or high, not a string; write
    high`, the hint only where the text is a name
  - on a union, a value no type takes: `'size' takes a number or "auto", not
    "big"`. The value is named where a literal refuses it, as an integer names a
    fraction
  - a bare word on a union holding no enum stays `unquoted-text`
  - `empty` on either is the page's error already, and `auto` and `none` are
    [declaration.md](lang/declaration.md#auto-none-and-empty)'s table's
  - a call fits a union when every type it may give is one of the union's, the
    rule a call's value follows today. `size: attr(rank);`, a number, fits. A
    text's `attr()` doesn't, a `string` not being `"auto"`. `var()` is judged by
    what it holds, `@config`'s as the rules compile and a rule's as it runs, as
    [var.md](lang/functions/var.md) has it; on an enum, as What waits for the
    run settles
- [ ] **Matchers on a union:** not asked, following from "a matcher that can't
  match the attribute's type".
  [selectors/attr.md](lang/selectors/attr.md#matchers), after the enum's
  paragraph. A matcher is judged against each of the union's types, and is a
  `type-mismatch` only when none can match. On `size: number | "auto"`,
  `[size>3]`, `[size="auto"]` and `[size^="a"]` pass, and `[size="big"]`,
  `[size=true]` and `[size~="auto"]` fail. A node whose value is of another type
  fails the matcher, as a missing one does.
- [ ] **A schema file's shapes:** not asked.
  [attribute.md](lang/attribute.md#values)'s "In a schema file" bullets, and a
  bullet in [errors.md](lang/errors.md#invalid-type).
  - an `enum` of strings, with `"type": "string"` or without, is `enum()`, its
    names spelled as the file has them
  - a `type` list is a union, as in `["string", "number"]`, a `null` among them
    making it optional as today
  - `anyOf` is a union of `{ "type": ... }`, `{ "const": ... }`, `{ "enum":
    [...] }` and a `json` shape, and `{ "type": "null" }` among them makes it
    optional
  - in `items` and `additionalProperties` the same shapes make a list and a
    hash, and a `default` is read and checked as any
  - `invalid-type`: an `enum` holding anything but strings, `'rank' lists 1; an
    enum holds names, and literals join in anyOf`; a `const` outside `anyOf`, a
    literal alone being a `default`; `array` or `object` in a `type` list that
    isn't all six; `anyOf` inside `anyOf`
  - `not-supported`: an `anyOf` holding a `$ref`, as What a union holds has it
- [ ] **Lists and hashes:** not asked: an item is written as its value is.
  [collection.md](lang/collection.md#values) gains a section after JSON's:
  `levels: enum(low, high)*;` given `low, high`, and `sizes: number | "auto"#;`
  by entries, `"a" 1, "b" "auto"`. `append()`, `insert()`, `move()`, `remove()`
  and `without()` take a name where the list holds an enum, and one outside the
  list is the `type-mismatch` there too.
  - not asked, following from A matcher on an enum, where `<` never matches: an
    enum has no order. A `sort()` or `to-sorted()` key giving one is
    `call-failed` as the rules are checked, as JSON's is, a line in
    [sort.md](lang/functions/sort.md) and
    [to-sorted.md](lang/functions/to-sorted.md). `concat()` around the key sorts
    by name. A union's keys follow the pages' rule on numbers and texts mixing
  - not asked, following from [target.md](lang/target.md#auto)'s table: a map
    rule attaches a source's enum to a target list or hash of enums, and `auto`
    fills a name the target's list has. Any other value is left for a target
    rule, as a text on a list of numbers is
- [ ] **Named as a value:** not asked: an enum and a union are values, as a
  primitive is. [attribute.md](lang/attribute.md#values) says it once, after the
  union's paragraph: where a page says a primitive, an enum and a union are
  meant too. So a map rule on a single one is a `value-in-map`, `.x` on one an
  `extension-selector`, selectors after one a `selector-on-value`, `->` after
  one `nothing-to-cross`, a role of its name a `role-conflict`, and the target
  configures it, never builds it. No other page changes. A message names an enum
  `an enum` and a union by its types: `'severity' is an enum; '[severity]' tests
  its value`, `'size' is a number or "auto", which a map rule never fills`.
- [ ] **Inspect:** [inspect.md](docs/inspect.md)'s table of values a sheet
  writes as a word gains a row: an enum's name shows bare, `~~~ high`. A miss
  reads `expected [severity=high] but severity is low`, a sentence after the
  `json` matcher's. `--format json` and `yaml` give the name as a text's value
  is given. [Its agent version](docs/agents/inspect.md) says the same in a
  sentence. A proposal, final when it's built.
- [ ] **Read as built:** the warnings narrowed to what's left.
  [attribute.md](lang/attribute.md)'s "unions and enums" becomes What a union
  holds' line, and [schema.md](lang/schema.md)'s list loses "unions, enums". At
  the corpus stop: `030-attribute-read`'s line 10 becomes `either: string |
  child;`, its message naming the union, and its target block goes;
  `031-attribute-load` loses `enumerated`, `two` and `either`, and gains an
  `anyOf` holding a `$ref`. [unbuilt.md](lang/agents/unbuilt.md) waits for
  Closing's Agent docs gap.

### Text From a Call (1)

Stepping back first: the pages, the corpus and the code lose "only texts go in"
before an enum is read as a text.

- [ ] **A call's number as text:** `Functions::Given`'s misfit and the text
  functions' checks take a number where a text goes, and the run writes it as a
  sheet does. Prose first, as its gap says, then the case lines, then the code.
  - leaving their error cases with the user's go, each for its function's
    passing case: `10-function/950-text-function-errors`' lines 26, 28, 36 and
    38, `951-concat-and-join-errors`' 14 and 17, `913-attr-errors`' 34, a
    fallback, and 45, a key, `902-argument-counts`' 27 and
    `11-target/921-target-check-errors`' 53, a default, and
    `938-var-run-errors`' 35, 53 and 61. The first two cases' `CASE` lines lose
    "number", and 938's line 61 keeps what it checks, the error at the second of
    three, on a boolean
  - every other error line where a call's number meets a text is found by
    running the suite on the new check, and listed for the user before it moves
  - lines in `10-function/110-attr`, `230-var`, `240-article`, `270-kebab`,
    `410-concat` and `460-join`, and in `06-collection/024-key-call-entries`: a
    number read into each, a list of numbers into a list of texts, a whole
    number and a fraction
  - lines in `08-selector/110-computed-id` and `124-computed-operand`:
    `#(attr(rank))` and `[title=attr(rank)]`
  - lines in `11-target/102-values`: `content: content();` giving an attached
    number to a list of texts, and `auto` leaving it for a target rule
  - staying, a line each where none is: a literal number on a text attribute and
    in `concat()`, a boolean read into `concat()`, a tree's number on a text
    attribute

### The Types (4)

`Attributes::DataType` gains three types: an enum holding its names and their
spellings, a literal holding one value, and a union holding its types.
`Syntax::AttributeType` gains an enum and a union beside them.

- [ ] **Types, not names:** stepping back first, before any case. Today a type
  travels as its name: `Attribute#data_type_names`, `type_names` and
  `item_names`, `DataType.takes?` and `shown_refused` by names,
  `Value#check_literal`, `TreeTypeCheck` and `TypeMismatchError`'s `types`. An
  enum's list and a literal can't ride a name. Each takes `DataType`s, a type
  saying how a message shows it. Nothing built changes: the suite as it stands
  is its check.
- [ ] **An enum in a schema block:** `enum` joins `SchemaBlockParser`'s
  `@type_word_parsers`, parsed as [cttl.ebnf.md](lang/cttl.ebnf.md)'s `enum`,
  and `DeclareAttribute` declares it, with `enum()`'s names' two errors.
  - a case in `03-attribute/` after `011-json-values`: required, optional and a
    backticked name, on both schemas; the tree's values loaded and exported as
    given
  - a new error case in `03-attribute/` for what a block's type refuses: a name
    twice, each reserved word bare
  - lines in `02-schema/903-missing-type` for `enum()`, in
    `04-extension/906-mark-type-syntax` for `mark(enum(low))`, and in
    `02-schema/933-id-not-string` for an ID typed with one
- [ ] **A union in a schema block:** `SchemaBlockParser#refuse_union` goes, and
  an attribute's type reads its types joined by `|`. `DeclareAttribute` declares
  it, refusing what What a union holds says.
  - a case beside the enum's: `number | "auto"`, `string | number`, `"s" | "m"`,
    `enum(low, high) | number`, `json | string`, an optional one and a list, on
    both schemas; the tree giving a value of each type
  - lines in the block's error case: a type twice, as a primitive and as a
    literal
  - `99-not-supported/030-attribute-read`'s lines, as Read as built has them
- [ ] **A schema file's unions and enums:** `DefReader` reads the shapes its gap
  lists, and `unbuilt` loses `enum`, `anyOf` and a `type` list.
  - a case in `03-attribute/` beside `010-json-file`: the two block cases'
    attributes from a file, each shape single, in `items` and in
    `additionalProperties`; a `null` in a `type` list and in `anyOf`; a
    `default`
  - lines in `02-schema/935-schema-file-shapes` for the four `invalid-type`
    shapes, and in `03-attribute/906-file-defaults` for a default outside an
    enum's list and one no type of a union takes
  - `99-not-supported/031-attribute-load`'s lines, as Read as built has them

### Trees (1)

- [ ] **A tree's values:** `TreeTypeCheck` asks the type, so an enum's value
  outside its list and a union's value no type takes fail as the trees load, a
  list's item and a hash's entry too. The export writes what the node holds.
  - lines in `01-tree/903-tree-type-mismatch`: an enum's value outside the list,
    one in another spelling, a union's text that isn't its literal, an item of a
    list of enums
  - a line in `13-export/001-export-tree`: a name a rule gives bare, written in
    the schema's spelling

### Writing (4)

- [ ] **An enum given:** a bare name on an enum is looked up in its list, where
  `Value#checked_auto?` refuses every name but `auto` today, and the run gives
  the schema's spelling. `none` removes, `auto` gives a file's default or asks,
  `!default` skips one given, and `empty` is the page's error.
  - a case in `03-attribute/` after the types' cases: given, replaced by a later
    rule, `none`, a backticked name, a required one never given, twinned on the
    target
  - lines in `03-attribute/007-auto` and `09-declaration/005-default`
  - lines in `03-attribute/902-declaration-errors`: a name outside the list, a
    quoted name, a quoted text that's no name, a number, `empty`
  - lines in `03-attribute/003-typeless-rule` and `905-fits-no-node`: a rule
    naming no type, its attribute an enum on one type and a text on another
  - a line in `11-target/911-map-check-errors`: a map rule on an enum, a
    `value-in-map`
- [ ] **A union given:** a value is given when one of the union's types takes
  it, an enum's name among them.
  - a case beside the enum's: each type's value given, a later rule giving
    another type's, `none`, a text and `json()` given to `json | string`,
    twinned on the target
  - lines in `03-attribute/902-declaration-errors`: a text that isn't the
    literal, a boolean, a fraction where the union holds `integer`, `empty`, and
    in `09-declaration/901-bare-value` a bare word on a union holding no enum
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
    in `160-move`, a name moved first
- [ ] **A call's value:** `Functions::Given` carries the new types, so every
  checker judges a call as the gaps say: an enum read as a text, an enum given
  by reading one, a union by its types.
  - lines in `10-function/110-attr`: an enum read into a text attribute and into
    `concat()`, a number read into a union, a union read into its own kind, and
    in `380-upper` an enum's name
  - lines in `11-target/102-values`: a target rule reading its source's enum
    into its own, and in `921-target-check-errors` one whose list lacks a name
  - lines in `10-function/913-attr-errors`: a text read into an enum, a text
    read into `number | "auto"`, an enum read into one whose list lacks a name
  - lines in `10-function/937-var-errors`: `@config`'s text given to an enum,
    and its text that isn't a union's literal, as the rules compile
  - lines in `938-var-run-errors` and `230-var`, as What waits for the run
    settles: a rule's custom attribute carrying a name, and one holding a text,
    given to an enum; a rule's text that isn't a union's literal
  - a line in `11-target/922-target-run-errors`: `attr()` of an attribute that's
    an enum on one source type and a text on another, given to an enum
  - lines in `10-function/140-json` and `191-select-values`: `json()` around an
    enum's read, and `first(select(...))` of an enum's values given to one

### Selectors and Inspect (2)

- [ ] **Matchers:** `AttributeSelectorParser` keeps a bare name as an operand,
  where it raises `unquoted-text` today, and `MatcherCheck` judges it: a name of
  the list on an enum, `unquoted-text` anywhere else. A union asks each of its
  types. `08-selector/913-dotted-operator`'s line 17 stands beside syntax
  errors, so it moves to `09-declaration/902-unquoted-text` with the user's go,
  the error now found a stage later.
  - a case in `08-selector/` after `128-json-matchers`: `=` with a name, `~=` on
    a list of enums, a backticked name, an operand read by `attr()`; on a union
    `=` with each type's value, `>` and `^=`
  - lines in `121-attribute-truthiness` and `125-none-and-empty-operands`: an
    enum and a union present and missing, `=none` on each
  - lines in `912-selectors-on-values`: a name outside the list, a quoted name,
    `^=` and `<` on an enum, the union's three failing matchers, `=empty` on
    each, `.enumerated`
  - lines in `150-source-walks-on-target`: `[enumerated=low]` in a map rule's
    and a target rule's selector
  - lines in `912-selectors-on-values` and `921-nothing-to-cross`, as Named as a
    value has them: selectors after an enum, `->` after one, and a compound
    naming no type whose attribute is an enum on one type and a text on another,
    a warning
- [ ] **The trace:** the history and the explainers show an enum's name bare, as
  the Inspect gap says.
  - `inspect.yml` in the Writing cases: an enum given then replaced, a union
    given a value of each type
  - a line in `98-output/001-tree-values`: an enum's value in the text people
    read, and `--misses` on `[enumerated=high]`

### Closing

- [ ] **Editor:** `misc/editors/nvim/syntax/ctts.vim` has `enum` among its types
  already; it highlights `|` between an attribute's types and the names an
  `enum()` lists.
- [ ] **Architecture:** [architecture.md](docs/architecture.md)'s Prepare says a
  union and an enum are data types an attribute holds, and that a type, never
  its name, is what a check asks.
- [ ] **Agent docs gap:** unions and enums in the agents' pages (`cttt help
  language`, `function`, `selector`, `target`), `function`'s line on a text
  function's number among them, and `unbuilt` narrowed to what a union doesn't
  hold yet, as the last items did.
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
