# Plan

This week's items, in order: the target tree, before the rest of
[ROADMAP.md](ROADMAP.md); the first is next, the rest planned when they start.

**Pick up here:** ctt: Build Relations, planned and its gaps settled with the
user on 2026-12-06: Spec Gaps first, starting at A tree's relations, each
task written into its page as it says, then a stop for review; then the
corpus, every case the sections below name written pending, and a stop; no
code before. Then a section at a time: code and refactor per case, and a stop
for code review when the section is done. No grammar probe at this parking:
what changed since the last run is fixes and messages, and Closing runs one
after the relations are built.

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

Cases take the corpus's own names (`parent`, `child`, `pointer`), a new type
name asked of the user first. A relation is the source's alone, so a write has
no target twin; a read is twinned in a map rule's and a target rule's selector.
An existing case only gains lines; the two `99-not-supported` cases losing
lines are named under Spec Gaps, for the user's go at the corpus stop.

### Spec Gaps (8)

Every gap is settled with the user. Each task is one settlement, written into
the page it names exactly as said, nothing around it reworded. A message is a
proposal, final when it's built.

- [ ] **A tree's relations:** in [cross-link.md](lang/cross-link.md#example),
  after the paragraph on what the tree stores. A tree gives either end of a
  pair, or both when they agree, and loading binds them as a rule's write
  does. It needn't store a role: the far end of a tree's relation gets it. Two
  ends that disagree are an [error](lang/errors.md#relation-conflict) as the
  trees load, and so is a part two wholes list. A role the tree's relation
  reaches is the relation's, so a rule removing the relation removes it; a
  `true` no relation reaches is a mark, as a rule's.
- [ ] **Relation conflict:** `relation-conflict`, a new section in
  [errors.md](lang/errors.md), in its place by code and in the page's
  one-sample form. Faulty, a `@source tree` under `locates: rel(class,
  locatable) opposite(queried-by, query)?`: `{ "id": "Order", "locates":
  "Orders" }, { "id": "Orders", "queriedBy": "Invoice" }`. Message: `'locates'
  of 'Order' reaches 'Orders', whose 'queried-by' names 'Invoice'`, at the
  tree, as a tree's `wrong-node-type` is. Fix: the tree writes one end. Its
  second cause in the opening sentence: a part listed by two wholes.
- [ ] **Role conflict's far end:** [errors.md](lang/errors.md#role-conflict)'s
  second sentence, "a far end's attribute of another type than the schema's",
  gains its sample and message beside the first:
  [cross-link.md](lang/cross-link.md#roles)'s `label: string?` on `property`,
  and `'label' is a string on property, and the role 'label' of class gives it`.
  It holds for the way back too, a line in each page: a far end declaring
  `queried-by: string?` under `opposite(queried-by, query)` is the same error.
- [ ] **`..x` on what isn't a relation:**
  [errors.md](lang/errors.md#extension-selector) gains the mirror of `.x` on a
  relation's side, two lines in its sample: `class..rank`, a number, `'rank'
  is a number; '[rank]' tests its value`, and `class..owner`, a ref, `'owner'
  is a ref; '[owner]' selects a class that has one`. With no type named it's a
  warning that skips those types, as the page's other lines are.
  [selectors/rel.md](lang/selectors/rel.md) gains an Errors section naming it
  and `unknown-attribute`.
- [ ] **A node as an operand:** in
  [selectors/attr.md](lang/selectors/attr.md#matchers), `=` on a to-one ref or
  relation and `~=` on a list of them take a call giving a node, and compare
  nodes, not IDs: `class[label=current()]`, and
  `.entity-context[generic-type-arguments~=current()]`, a type among another's
  generic arguments, a line each in the matchers' sample and a paragraph after
  the calls'. A value against a ref, a node against an attribute holding
  values, a node type the ref never holds, `=` on a list and `~=` on a to-one
  are each a `type-mismatch` as the rules compile, the page's Errors entry
  saying "or its operand's" already. `none` and `empty` stay as they are.
- [ ] **Reads later:** [errors.md](lang/errors.md#reads-later)'s first bullet
  names a relation beside a ref, and a role a relation gives later counts as
  the mark or child node it is: a line in its sample, `reads '.label', which
  main.ctts:N:3 marks later at the same order`, the place being the relation's
  declaration.
- [ ] **Inspect:** [inspect.md](docs/inspect.md), after the paragraph on what a
  build shows. A relation's line is a ref's. The declaration giving or
  removing a relation is also the line under what it set up on the far end:
  its role, `+++` when reached and `---` when unbound, and its way back, each
  with that declaration's order, selector, location and reason. A sample: a
  role given by one rule's relation, then struck by a later rule changing the
  relation. A miss on `..x` reads `expected [..label] but it has no label`.
  [Its agent version](docs/agents/inspect.md) says the same in a sentence.
- [ ] **Read as built:** the warnings narrowed to what's left.
  [cross-link.md](lang/cross-link.md)'s list becomes `rel(node, role)`,
  `ref(node)`, and a ref or a relation to a family;
  [schema.md](lang/schema.md)'s line loses "and relations";
  [collection.md](lang/collection.md),
  [selectors/rel.md](lang/selectors/rel.md),
  [selectors/cross.md](lang/selectors/cross.md) and
  [functions/attr.md](lang/functions/attr.md) lose theirs. At the corpus stop,
  `99-not-supported/050-cross-link-read`'s line 7 becomes `parent { related:
  rel(node, owner)*; }`, its message naming `rel(node)`, and
  `080-selector-read` loses its `..query` and `:rel(query)` lines.
  [unbuilt.md](lang/agents/unbuilt.md) waits for Closing's Agent docs gap.

### Schema (4)

`Syntax::RefType` and `Attributes::Attribute` gain the relation's facts (its
role, its way back's name and role), with no `rel` type beside `ref` in either
and `AttributeType::Ref` staying one member, so every `ref?` test serves a
relation unasked.

- [ ] **A relation in a schema block:** `rel` leaves
  `SchemaBlockParser::UNBUILT_TYPES` and joins `@type_word_parsers` beside
  `ref`, parsed as [cttl.ebnf.md](lang/cttl.ebnf.md)'s `rel`, `opposite` and
  `role`; `rel(node ...)` is refused as `ref(node)` is. `declare(type :
  Syntax::RefType)` declares it as it does a ref.
  - a case declaring the page's four kinds and `rel(child) opposite(parent)?`
    with no roles, its tree loaded and exported as given
  - lines in existing cases: `rel(...)#` in `06-collection/901-hash-types`
    (`invalid-type`), an unknown far type in
    `05-cross-link/902-unknown-ref-type`, `rel()` in a target schema in
    `05-cross-link/907-source-only-attribute`
- [ ] **The far end's attributes:** once every schema block is read, each
  relation declares on its far type its role, a mark, or a child node when a
  node type named after the role exists; and with `opposite()` its way back, a
  to-one relation carrying the mirrored facts, so this end's role lands on the
  relation's own type the same way. A far end declaring the name with that
  very type holds one attribute. Declared in any order, across blocks and
  sheets, as `02-schema/003-declared-anywhere` has it.
  - a case: a role as a mark, a role as a node with a default (`label {
    localized: true; }`), a far end declaring its role's own type, an
    `opposite()` with no role, the relation written in a block before its far
    type's
  - a new error case for `role-conflict`: the role sharing its relation's
    name on one type, a far end's role of another type, a far end's way back
    of another type
- [ ] **A relation in a schema file:** `DefReader` reads `"$ref":
  "#/$defs/$Rel"` with `$type`, `$role` and `$opposite`, single and as a
  list's `items`, `$Rel` joining its built-in defs; one with no `$type` is not
  supported, as `051-cross-link-load`'s `$Ref` is.
  - a case mirroring the block's, its schema the page's JSON sample
  - a line in `99-not-supported/051-cross-link-load` for `$Rel` with no `$type`
- [ ] **Phase and order:** a relation's declaration is a build, as a ref's is
  (`Compiler#phase`), and `OrderWarnings` counts it as building its role and
  its way back on the far type.
  - lines in `reads-later`'s case, as the gap says

### Trees (2)

- [ ] **Loading:** `Links.resolve` reads a relation's IDs as a ref's, so a
  dangling one warns and another type's is a `wrong-node-type`, lines in
  `05-cross-link/001-ref`'s kind of case and `906-tree-ref-type`. Then it
  binds what the tree gave: each far end's role, each pair's other end.
  - a case: a tree giving only the relation, only the way back, both agreeing,
    a to-many list with a node twice, a role stored with no relation; its
    `tree.yml` holding both ends and the roles
  - a new error case for `relation-conflict`: a pair disagreeing, a part two
    wholes list
- [ ] **Export:** `TreeExport` writes a relation as the far end's ref ID, a
  list as an array, both ends of a pair, and the role as `true` or its node's
  object. Whatever isn't free from the ref's and the mark's code is built
  here.
  - a case in `13-export/` beside `003-generated-id-refs`: a relation, its
    pair and a role that's a node, to a far end with a generated ID

### Writing (5)

`CrossLinks::RefDeclaration` stays the one declaration: after it links, a
relation's set-up runs, through the node edits a rule's mark, child node and
ref take, so the index, `Earlier` and the history follow with no code of their
own.

- [ ] **A one-way relation:** given, changed and removed; its far end's role
  follows, a mark, or a child node built as `auto` builds one. `auto`, `none`
  and `empty` as [declaration.md](lang/declaration.md#auto-none-and-empty) has
  them, a to-one given several nodes and a node of another type.
  - a case: give, change, `none`, `first()` of no match leaving it unset, a
    role that's a node with its default
  - lines in `903-ref-values`, `904-auto-ref-missing` and `905-ref-nodes`
- [ ] **A to-many relation:** a write adds each node once, `empty` clears,
  `remove()`, `move()` and `sort()` as a list of refs takes them; each item's
  role follows it in and out.
  - cases in `06-collection/` beside `030-refs` and `031-refs-by-rule`, and a
    line in `931-ref-list-nodes`
- [ ] **A pair:** writing either end gives the other; changing or removing one
  unbinds the old far end, its role with it. The way back is a relation too,
  so the same code serves a write from either side.
  - a case: one-to-one given from each side, changed, removed, the page's
    `queried-by` sample among them
  - a case: one-to-many, a part added to another whole's list moving, and its
    `part-of` written doing the same
- [ ] **A pair's order:** a pair's writes sort as one list, by order, then by
  where they're written; the last wins and unbinds what earlier ones bound.
  The run order gives it, so this is its proof and whatever it finds.
  - a case: the two ends written by rules at different orders, both ways
    round, then at one order, the later in the sheet winning
- [ ] **Roles by rule:** a rule marks a role with no relation and edits a
  role's node; removing the relation leaves what a rule wrote, and takes what
  only the relation, a rule's or a tree's, gave; a rule's `none` on a reached
  far end sorts with the relation's write by order, the last winning.
  - a case: the page's Roles sample; a mark by rule then a relation reaching
    it then the relation removed; `none` before and after the relation's
    write; a tree's role going with its relation

### Reading (4)

- [ ] **Across a relation:** `::x ->`, `[x[...]]` and `attr(x)`, the far node,
  or the list on a to-many, `attr(id of attr(label))`; `.role` on the far end.
  A ref's code serves each, so this is the cases and what they find, among
  them `.x` on the relation's side: an `extension-selector` error, a warning
  with no type named.
  - a case in `05-cross-link/` beside `006-ref-walk`: the page's Reading
    sample, from both ends of a pair
  - a case in `10-function/` beside `111-attr-of`, and lines in
    `914-attr-of-run-errors`
  - lines in `08-selector/912-selectors-on-values` and `003-any-node`
- [ ] **`..x` and `:rel(x)`:** `rel` leaves `SubtypeSelectorParser::NOT_BUILT`
  and `..name` its refusal; both forms compile to one selector, matching a
  node whose relation `x` reaches one. Its checks: `unknown-attribute`, and
  the gap's `extension-selector` mirror.
  - a case in `08-selector/` beside `127-attr-pseudo-extension`: both forms,
    on a to-one, a to-many and a way back, inside `:not()` and `:has()`
  - lines in `912-selectors-on-values` and `003-any-node`
- [ ] **A node as an operand:** `=` and `~=` comparing nodes, as the gap says,
  `MatcherCheck` taking a call that gives a node against a ref.
  - a case in `08-selector/` beside `124-computed-operand`: `current()`,
    `scope()` inside a `select()`, and `attr(x)` of another ref, on a ref, a
    list of refs, a relation and a to-many
  - a new error case for its five type mismatches
- [ ] **From a target:** a map rule's and a target rule's selector reading the
  source across a relation.
  - lines in `08-selector/150-source-walks-on-target`: `::x ->`, `..x`,
    `.role` and `[x=current()]`

### Inspect (1)

- [ ] **The trace:** as marks have it: per rule, hit or the first failing
  part; per declaration, won or lost to which rule, with file:line, order and
  reason; `inspect source` reading it. A relation's line is a ref's; its
  declaration is the line under the far end's role and way back too.
  - `inspect.yml` in the Writing cases: a relation, the role it gave and took,
    a pair's two ends, a role a rule and a relation both gave
  - `--misses` on `..x`, `.role` and `[x=current()]`

### Coverage Sheets (4)

`misc/evals/baked-coverage`, run by `make test`. A rule goes live only when it
hits a member of `model.json`, and `tree.yml` gains what baked gives for that
member, read from baked's C# and the playground's KDL exports, never from
cttt's own output.

- [ ] **The relations declared:** `abstractions.ctts`'s commented block goes
  live as written. `label: mark?` and `id-property: id-property?` on
  `property`, `initializer: mark?` on `method` and `locatable: locatable?` on
  `type` stay: the far end declaring its role's own type.
- [ ] **The relations given:** the rules marking a role stay as they are,
  marking with no relation (`name-based-label.ctts`, `type-based-id.ctts`,
  `initializable-via-method-name.ctts`). After each, a rule on the type gives
  the relation from its marked member, `type { label: first(select(>
  property.label)); }`, picking among several as baked's readers of that
  attribute do, each rule proposed to the user before it's written.
- [ ] **The rules freed:** every rule waiting only for `rel()` goes live:
  `extension-via-locatable-initializer.ctts`'s first, third and fourth,
  `unique-via-single-by.ctts`, `query-via-plural-name.ctts`'s three,
  `resource-via-id-initializer.ctts`'s four, and
  `ux/object-with-list-is-data-table.ctts`'s two source rules. One still
  waiting says only what's left: the extension's `id-property` copy (JSON
  values), `theme/default.ctts`'s `[id]` param (a ui-route's params), the map
  and target rules (components). `type..locatable-extension([...])` isn't the
  pages' syntax: it becomes `type[locatable-extension[...]]`.
- [ ] **The sheets migrated:** where a live rule selects the member playing a
  part from its type by the mark, the relation reaches it: `::label ->`,
  `attr(label)`, `..id-property`. `coding-style/rich-entity.ctts` matches
  `[generic-type-arguments~=current()]` in place of the name and the module.
  `README.md`'s Layout and Scope follow what's live.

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

### To plan w/ Fable

- 104 commented rules wait for `components.ctts`, which waits for families,
  unions, `node`, `any` and json. Families aren't among these items, so those
  rules stay commented unless ctt: Families comes first.
- the rules waiting for the API target (a Locate action, API parameters that
  aren't members) wait past this item too.

---

milestone: language implementation

---
