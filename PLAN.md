# Plan

This week's items, in order. The rest is in [ROADMAP.md](ROADMAP.md).

**Pick up here:** ctt: Families, planned with Fable on 2026-12-12 and parked for
Opus: its first task, The pages, with the user's go.

## ctt: Families

Families, in target and source schemas alike, as
[schema.md](lang/schema.md#family), [selector.md](lang/selector.md),
[cross-link.md](lang/cross-link.md),
[extension.md](lang/extension.md#child-nodes) and
[union.md](lang/data-types/union.md) have them. Cases in `02-schema`'s `2xx`;
`lang/specs/82-families` passes with it.

- `auto` on a family asks for a member and builds none, and `auto { ... }` is a
  `type-mismatch`, as on a `node`
  ([declaration.md](lang/declaration.md#building-child-nodes)). A line in that
  error's case.
- a family in a union, baked's `json | data?` among them
  ([union.md](lang/data-types/union.md)), on what ctt: Node Unions built.
- `opposite()` on a relation to a family, an `invalid-type` as on one to `node`
  ([cross-link.md](lang/cross-link.md#relations)). A line in
  `03-attribute/910-block-type-errors` and `02-schema/935-schema-file-shapes`.
- two parts of [schema.md](lang/schema.md#family) wait for ctt: Schema Blocks: a
  member's block inside a block, "as in `data-table--column`", and families
  merging across imported schema files.

Read on 2026-12-12: the pages, the corpus and the code. Nothing waits for the
user. A task is a page to write or the cases of a corpus group; what the code
showed is in Code notes, no task. The pages hold a family whole but for the
three below: the user settled the first two, and the build's behaviour the
third. `82-families` rewritten with unions for its families, and a list of
members for its `panel` rule, runs today and gives its `tree.yml`. A case's are
`piece family { child; tag; }` on the source and `widget family { inner; label;
}` on the target, `other` outside both, with `04-extension/118-node`'s
attributes typed by the family.

### Missing in the pages (3)

- **A family in a selector:** settled 2026-12-12, the user's word: a family's
  name is never a type selector, as [selector.md](lang/selector.md) has it.
  `*NAME` matches a node whose type is a member, a member family's included:
  `*panel`, any panel, as `*` is any node. It reads the tree the rule walks, a
  source node on the source and the target node's own type on a target. `:*NAME`
  matches a target node by its source's, as `:method` does by its type, and `:*`
  alone is any source type, so `data-table:*` is `data-table`. Each is a subtype
  selector, so they chain and follow a type or an ID. Their long forms are
  `:family(NAME)`, `:source-family(NAME)` and `:source-type(*)`. Settled after
  `^`, `##`, `<`, `'`, `<panel>` and `(panel)`, and `.panel`, which would read
  the source on a target.

  ```css
  *piece { name: "x"; }                                    /* a source rule */
  *panel:method[return-type.enumerable]::content { ... }   /* baked's: a target's panel, on a method */
  label:*piece { text: "x"; }                              /* a label built on a member of piece */
  *panel*component { }                                     /* in both families */
  data-panel*component { }                                 /* a type, then a family */
  data-table:* { }                                         /* any source type: data-table */
  :family(piece):source-family(other) { }                  /* the long forms */
  panel { visible: true; }                                 /* unknown node type 'panel' */
  ```
- **A rule on a family:** settled 2026-12-12, the user's word: a rule on
  `*panel` is checked as the list of its members, so it makes sure every member
  has the attribute. A member lacking it is a warning, `unknown-attribute`, and
  is skipped, so `!allow-unknown-attribute` makes it a skip where one is meant.
  [selector.md](lang/selector.md) words a family as `:is()` of its members,
  which is checked on every type having the attribute, `page` here.

  ```css
  page { content: panel; }                              /* schema */
  *panel { content: data-table; }                       /* 82-families: each member */
  data-panel, data-container { content: data-table; }   /* the same, and runs today */
  *panel { title: "x"; }                                /* warning: data-container has no attribute 'title' */
  *panel !allow-unknown-attribute { title: "x"; }       /* data-container skipped */
  :is(data-panel, data-container) { content: ...; }     /* today: type-mismatch on page */
  ```

  Checked on the coverage sheets, which write the family as a type selector
  today: `panel:method[...]::content`, in `ux/list-is-data-table.ctts`, names a
  `content` both members have. `layout#default`, in `theme/default.ctts`, gives
  `side-menu` and `header`, which `modal-layout` lacks: the one rule that takes
  the allow.

- **A file's `oneOf` that's no family:** a schema file's property holding a
  `oneOf` is read as nothing today, in silence, and a rule on it says the
  attribute doesn't exist. [schema.md](lang/schema.md#json-schema) reads a
  `oneOf` as a family alone. The build refuses a file's other wrong shapes as
  `invalid-type` (`02-schema/935-schema-file-shapes`), so this one too, a
  property's saying to write `anyOf`.

### The Pages

- [ ] **The pages:** the two lines missing, and what the pages say of a `node`
  or a node type that holds for a family too.
  - `lang/selectors/family.md` and `lang/selectors/source-family.md`, new,
    shaped as [source-type.md](lang/selectors/source-type.md).
    [selector.md](lang/selector.md): `TYPE` is a node type's name alone, its
    family paragraph and two samples say `*panel`, and its list of selectors
    gains the two, with `*NAME` and `:*NAME` their short forms.
    [cttl.ebnf.md](lang/cttl.ebnf.md): `*NAME` and `:*NAME` among the subtype
    selectors, the compound selector's comment, and the two with a `NAME` among
    the pseudo-extensions, `:source-type` taking `*` too.
    [source-type.md](lang/selectors/source-type.md): `:*`, any source type
  - [errors.md](lang/errors.md): a name no family has after `*`, a node type's
    among them; a family's name as a type selector, its message saying `*NAME`;
    `:*NAME` on a source node, beside
    [source-type-on-source](lang/errors.md#source-type-on-source)
  - a rule on `*NAME` is checked as the list of its members, on the new page. A
    member lacking the attribute is a warning: a line in
    [errors.md](lang/errors.md#unknown-attribute), and "error, warning" in
    [rule.md](lang/rule.md#allowed-codes)'s table, with its sentence below it
  - [schema.md](lang/schema.md#json-schema), with a bullet in
    [errors.md](lang/errors.md#invalid-type): a `oneOf` anywhere but a top-level
    `$def` holding `$ref`s alone
  - [union.md](lang/data-types/union.md): `NAME` is a node type's or a family's;
    a family beside its member, beside `node`, or beside a family sharing a
    member is a type twice; an enum's name a member has is the `invalid-type`
    `enum(label) | label` is; `any` stands beside a family as beside a node
    type; its `not-supported` bullet and its JSON Schema's "one to a family is
    not supported" go. [errors.md](lang/errors.md#invalid-type)'s bullets and
    [cttl.ebnf.md](lang/cttl.ebnf.md)'s comment on a union the same
  - [cross-link.md](lang/cross-link.md#roles): a `rel()` to a family declares
    its role on every member, said of `node` alone today
  - [selectors/attr.md](lang/selectors/attr.md#selectors-on-the-node-it-holds)
    and [attr.md](lang/functions/attr.md)'s Errors: what follows a family
    attribute is checked against its members, said of `node` alone today

### The Types

- [ ] **A family in a schema block:** `NAME family`, with a block of node types
  or a `;`, at the top level of a source and a target schema. Its members are
  counted once every sheet is read, a member family's with them. An attribute is
  typed with one, single, listed, keyed and in a union.
  - the first of `02-schema`'s `2xx`: a member family, a later sheet's member, a
    node type in two families, one written with a block in each, a bare name at
    the top level naming a family, a family declared `;` and filled by a later
    sheet; `holder: piece?`, `holders: piece*`, `keyed: piece#`, `either: string
    | piece?`, `data: json | piece?` and `value: any | piece?` on both schemas,
    and `flagged: mark(string) | piece?` on the source
  - a case in `02-schema/` after `915-misspelled-bare-name` for
    `family-conflict`: each kind first, a later sheet's, a member written with a
    block where its name is a family, and a file's `$def` against a block's
  - a case beside it for `empty-family`: `;`, `{ }`, one holding an empty family
    alone, two naming each other, and a file's `"oneOf": []`
  - a case beside it for a family's block, each a `syntax-error` by
    [cttl.ebnf.md](lang/cttl.ebnf.md)'s rule: an attribute in one, a family in
    one, a family in a node type
  - lines in `03-attribute/910-block-type-errors`: `piece | child`, `piece |
    node`, two families sharing a member, and an enum's name a member has, one
    of them a later sheet's
  - a line in `02-schema/102-keyword-names`: a node type and an attribute named
    `family`; in `933-id-not-string`: an ID typed with a family; in
    `911-unknown-node-type`: a name no node type or family has
  - `99-not-supported/020-schema-read` goes whole, with the user's go, a family
    read now; `021-schema-load` gains a member's block holding a block
- [ ] **A schema file's family:** a top-level `$def` holding only a `oneOf` of
  `$ref`s. A `$ref` to one types a property, in `items`, `additionalProperties`
  and `anyOf` too. Any other `oneOf` is the `invalid-type`.
  - a case beside the block's: its families and attributes from a file, `either`
    and `data` each an `anyOf` holding the family's `$ref`, a `{ "type": "null"
    }` making one optional, a family naming a family, and a block adding a
    member to the file's
  - lines in `02-schema/935-schema-file-shapes`: each `oneOf` that is no family,
    and an `anyOf` holding a family beside its member
  - a line in `03-attribute/906-file-defaults`: an object as the default of
    `holder`, a `type-mismatch`, as on a union
  - `99-not-supported/031-attribute-load` goes whole, with the user's go, a
    file's family read now

### Trees

- [ ] **A tree's member:** a tree's object on a family attribute is read by its
  `"$type"`, a member's alone, and the export writes it back.
  - in the block case and the file case: a node of each member, single, listed
    and keyed, a member family's among them; on `data`, an object naming a
    member read as the node, any other as JSON; twinned in `@target tree`, a
    loaded node
  - lines in `01-tree/903-tree-type-mismatch`: a `"$type"` naming a node type
    outside the family, one naming the family, and none
  - a line in `01-tree/401-merging`: two trees giving one ID two members; in
    `201-parent`: a node under `holder`, its parent tested from two members
  - a line in `13-export/001-export-tree`: a loaded member, and one in `keyed`,
    its key outside and its `"$type"` inside

### Writing

- [ ] **A member given:** a rule gives a family attribute a member by its name,
  as it gives a `node` a node type. Any other node type is a `type-mismatch`.
  - a case in `02-schema/` after the file case: a name alone, a name and a
    block, a key before them; renewed by the same member; replaced by another,
    its ID kept and a ref to it unset; `none`; `!default` skipped on a node
    held; in `holders` and `keyed`, entries of two members, a keyed one renewed;
    on `either`, a text and a member by the split, and on `data`, `json({ ...
    })` and `child { ... }`; twinned on the target, where the node stands on its
    parent's source
  - lines in `04-extension/912-block-errors`: a node type outside the family, a
    `type-mismatch`; the family's own name, no node type's; `{ ... }`, `"main"`
    and `auto { ... }` on `holder`; in `913-block-ids`, a key on a member
    declaring no ID
  - lines in `03-attribute/007-auto`: `auto` asking on `holder` and building
    none, and `none` after it; in `009-empty`, `empty` on it; in
    `901-required-missing`, a required one never given and an asked one never
    named, on the source
  - a line in `09-declaration/005-default`: `!default` on a family attribute; in
    `13-export/001-export-tree`: a member a rule built

### Reading

- [ ] **`*NAME`, a family in a selector:** it matches a node of any member, a
  member family's too, in tree order. A family's name as a type selector is an
  error.
  - a case in `08-selector/` after `220-is`: `*piece`, a family holding a
    family, `parent > *piece`, `parent::holders > *piece`, `#a*piece`,
    `child*piece` and `other*piece`, a type beside it, in `:is()`, `:not()`,
    `:has()` and `select()`, a node a rule builds found by it, two chained,
    `*piece*other-family`, on a node type in two families, and `:family(piece)`,
    the long form, once
  - `inspect.yml` there: `inspect source '*piece'`, and `--misses` on a node
    outside it
  - a case in `08-selector/` after `953-bare-pseudo-typo`: `*nope`, `*child`, a
    node type's name, `* piece`, a space between, `piece { }`, a family's name
    as a type selector, and `:family(nope)`, `:family` and `:family()`, the long
    form with no family
- [ ] **A rule on a family:** a rule on `*NAME` is checked as the list of its
  members. A declaration, a compound's subtype selectors and its step are
  checked on each member. A member lacking the attribute is the warning, and is
  skipped. A type beside it, `child*piece`, is checked on that type alone.
  - in the selector case: an attribute every member has, a nested rule, and
    `*piece[name]`, `*piece.main`, `*piece::holder > *`; an attribute one member
    lacks, its warning and the member skipped, and the same rule under
    `!allow-unknown-attribute`
  - lines in `03-attribute/902-declaration-errors`: an attribute no member has,
    and a value suiting one member and not another; in
    `07-rule/203-allowed-codes`: the allow on a family's rule
  - lines in `08-selector/911-unknown-selector-attribute` and
    `951-unknown-step`: an attribute and a step no member has
- [ ] **What follows a family attribute:** a step from a family attribute goes
  into its members, and what follows is checked against each, as from a `node`
  into every type.
  - lines in `08-selector/121-attribute-truthiness` and
    `127-attr-pseudo-extension`: `[holder]` and `.holder`, on a node and on none
  - lines in `126-nested-selectors`: `[holder[name]]` and `.holder(#x)`, failing
    on a node whose member lacks `name`
  - lines in `160-child-combinator`, `161-list-items` and `501-attribute-step`:
    `parent > child`, `parent::holders > tag` and `parent::holder > *`
  - a line in `200-positions`: a position over `holders`, its items of two
    members; in `150-source-walks-on-target`: each of them in a map rule's and a
    target rule's selector
- [ ] **A call's node:** a read of a family attribute gives a node whose type
  only the run knows, as a read of a `node` does.
  - a line in `10-function/111-attr-of`: `attr(name of attr(holder))` on nodes
    of two members, none where the member lacks it
  - a line in `10-function/913-attr-errors`: `of` naming an attribute no member
    has; in `914-attr-of-run-errors`: `attr(holder)` given to a typed ref, on a
    node of another member

### Cross-links

- [ ] **`ref()` to a family:** it points at a node of any member. A call naming
  one node type is judged as the rules compile, one naming a family or no type
  as it runs ([errors.md](lang/errors.md#wrong-node-type)).
  - lines in `05-cross-link/001-ref` and `005-file-ref`: `owner: ref(piece)?`
    and `owners: ref(piece)*`, from a block and from a file, the tree naming
    nodes of two members by ref ID
  - lines in `008-ref-by-rule`: `first(select(...))` of each member, of the
    family, and of no type; in `006-ref-walk`: `::owner -> child`, `::owner ->
    *` and `[owner[name]]`; in `011-ref-dropped-below`: one dropped with its
    node
  - lines in `905-ref-nodes` and `906-tree-ref-type`: a call naming a node type
    outside the family, a `select()` only the run resolves, and a tree's ref ID,
    each a node outside it; in `902-unknown-ref-type`: a name no node type or
    family has
  - a line in `10-function/110-attr`: `attr(holder)` read into a `ref(piece)`
- [ ] **`rel()` to a family:** its role lands on every member, as `rel(node,
  role)`'s does on every type. `opposite()` on it is the `invalid-type`.
  - lines in `05-cross-link/020-relations` and `022-relation-file`: `related:
    rel(piece, relative)*`, a to-one beside it, and a `rel(piece)` with no role,
    the tree and a rule each reaching nodes of two members
  - lines in `021-relation-roles`: each member `.relative`, a member family's
    and a later sheet's too, and `other` never; `*piece.relative` in a map
    rule's selector
  - lines in `911-role-conflict`: a member declaring `relative` as a text, and a
    relation named as its role on a member
  - lines in `03-attribute/910-block-type-errors` and
    `02-schema/935-schema-file-shapes`: `opposite()` on a relation to a family

### The Target

- [ ] **`*NAME` on a target, and `:*NAME`:** in a target rule and a map rule,
  `*widget` matches the target node's own type and `:*piece` its source's. What
  follows `:*NAME` is checked against its members, as what follows
  `:source-type()` against its type.
  - in the selector case: `*widget { ... }` as a target rule and as a map rule,
    `outer > *widget`, `*widget:child` and `label:*piece[name]`, two chained,
    and `:source-family(piece)`, the long form, once; in `:is()` there, which
    reads the source, `*piece`
  - a line in `11-target/202-target-rules`: a member's own rule beside its
    family's, the later one winning by order; in `201-source-reads`: `:*piece`
    beside `:source-type()`, and `label:*` and `label:source-type(*)`, each
    matching what `label` does
  - a line in `08-selector/941-source-type-on-source`: `:*piece` and `:*` on a
    source node; in the family's error case: `*piece` on a target, a
    source family's name, `:*widget`, a target's, and `label:piece`, the short
    `:source-type()` with a family's name
  - a line in `05-cross-link/021-relation-roles`: `*widget.relative` in a target
    rule's selector
- [ ] **A member given by a target rule:** a family attribute waits for a target
  rule to give it a member, as a `node` does. A required one no rule gives is a
  `missing-node-type`.
  - a case in `15-transformation/` after `302-union-node`: a required `holder:
    widget` given `inner`, on its parent's source, `inner`'s own rules and
    `widget`'s configuring it; an optional one a rule gives, and one no rule
    does, left missing; `auto` in one tier and its member in a later one; a
    loaded node keeping its `"$type"`
  - lines in `15-transformation/932-union-unbuilt`: a required family no rule
    gives, and one `auto` asks for that no rule names, each `missing-node-type`
  - a line in `11-target/921-target-check-errors`: a node type outside the
    family given by a target rule
- [ ] **A list's items:** a target rule's `content:` names each attachment's
  member, on a list and a hash of a family.
  - lines in `11-target/105-union-attachments`: nodes attached,
    `::holders(:child) { content: inner; }` and another member for the rest; one
    no rule names, left out; on `eithers: string | widget*`, a value attached
    filled by the implied `auto` beside a node given its member
  - a line in `09-declaration/004-node-content`: `content: inner;` on a family's
    item, and `content: other;`, the error

### Coverage

- [ ] **`82-families`:** its `panel` rule is written `*panel`, and it leaves
  `IGNORED_FIXTURES`, its `tree.yml` and `inspect.yml` as written.
- [ ] **Real combinations:** lines in the cases above, each as a coverage sheet
  or a page writes it.
  - `headers: json | data?` on `remote`, itself a member of `data`, and
    `fragments: data*` on `merged`: a member holding its own family, as
    `data.ctts` has it
  - `constraint: constraint?`, an attribute named as the family it holds, with
    `::constraint > is` stepping into it, as `reactions.ctts` has it
  - `post-action: action?` and `steps: action*`, a member chaining its family,
    as `actions.ctts` has it
  - `*:method { data: remote; }` and `*:method.ui-action { action: request; }`,
    a rule naming no type giving a member, and `query: merged { fragments:
    use-nuxt-route { ... }; }`, a member in a member, as `theme/default.ctts`
    has them
  - `*panel:method[return-type.enumerable]::content { content: data-table; }`,
    as `ux/list-is-data-table.ctts` has it, and `*layout#default` under
    `!allow-unknown-attribute`, as `theme/default.ctts` needs it
  - `:root::pages(:method) { content: form-page; }`, a list of a family, each
    item given its member, as `theme/default.ctts` has it
  - `page { content: text { value: "Orders"; } }`, as
    [extension.md](lang/extension.md#child-nodes) has it, and `shown-as:
    ref(component)?`, as [cross-link.md](lang/cross-link.md#references) has it

- [ ] **Baked coverage:** what runs with families is uncommented in
  [baked-coverage](misc/evals/baked-coverage/README.md), each live rule hitting
  a node of `model.json` and `tree.yml` growing by it. What still waits keeps
  its `// waits for:` line, narrowed to that.
  - `data.ctts`, `actions.ctts` and `reactions.ctts`, whole: each waits for
    families, unions and `any` alone
  - `components.ctts`, its families and every member that writes no node type
    inside its block. `data-table`'s `column` and eleven more are ctt: Schema
    Blocks', and they and what names them stay
  - the five rules naming a family as a type selector, rewritten with `*`, live
    or commented: `panel:method[...]` in `ux/list-is-data-table.ctts`,
    `layout#default` and `page:type` in `theme/default.ctts`, and `page:type`
    twice in `ux/data-table-defaults.ctts`
  - the rules those free: `theme/routes.ctts`' three blocks waiting for
    `component`, and each of the 114 lines naming `components.ctts` or families,
    read again, as most also name what was built since
- [ ] **Read as built:** the "Not built yet" warnings, once all above runs.
  [schema.md](lang/schema.md)'s and [selector.md](lang/selector.md)'s lose their
  family line, and those of [extension.md](lang/extension.md),
  [cross-link.md](lang/cross-link.md), [union.md](lang/data-types/union.md),
  [transformation.md](lang/transformation.md) and [target.md](lang/target.md) go
  whole.

### Code notes

No tasks: what the scan on 2026-12-12 found, for whoever writes the code.

- the block: `SchemaBlockParser#refuse_family` raises the `not-supported` today.
  `SchemaBlocks#declare` reads every block, defines every node type, then
  declares the attributes, then the relations. So every family's members are
  known after the define pass, before an attribute is.
- an attribute's node types: `NodesMember` has two kinds, `NodeMember` and
  `EveryNodeMember` (`attributes/union_member.cr`). `node` alone is declared as
  a one-member union, so the run, `missing-node-type`, `TreeExport`,
  `TreeReader` and `TreeTypeCheck` go by `attribute.union`. A family fits as a
  third kind.
- a schema file: `BlockReader` collects the `$defs` holding a `oneOf` in
  `@families` and reports `UnbuiltTypeError`. `ShapeReader#unbuilt?` refuses a
  `$ref` to one in `anyOf`. A property's `oneOf` is dropped in silence there.
- a selector's reads: `TypeSelector#matches?` is `node.keyword_id == id`, so on
  a target a type selector reads the target node's own type, where a
  pseudo-extension reads its source. `*NAME` reads the node itself there, as the
  type selector does, and `:*NAME` its source, as `:source-type()`.
  `SubtypeSelectorParser::NOT_BUILT` lists the pseudo-extensions refused today.
  `NodeIndex` buckets by `keyword_id`: `candidates` sorts merged buckets by
  index, `reaching` gives one bucket, `remove` marks stale keys.
- a rule's check: `SelectorChecker#named_type_of` and `node_type_of` give a
  `NodeType?`, `nil` for any type. `Schema#node_types_for(nil)` is every node
  type and the root, and `given_on` walks them. One type or every type, where a
  family is some. A selector list is checked a type at a time already. Their
  readers: `Compiler`, `Compiling::Declared`, `Declarations::Checker`,
  `ValueChecker`, `UnionChecker`, `ChildNodeChecker`, `CustomAttributeChecker`,
  `MapChecker`, `OrderWarnings`, `Functions::Ending`.
- `unknown-attribute` is an error wherever it's raised today, and allowed only
  on a rule naming no type ([rule.md](lang/rule.md#allowed-codes)). The warning
  on a family's member is its first.
- refs and relations: `DeclareAttribute#pointing` gives the `NodesMember`.
  `RefChecker`, `ResolveRefs` and `RefDeclaration` ask `pointing.holds?`.
  `DeclareRelations` declares a role on every type in `attribute.node_types`.
  `OppositeFarError` is `opposite()` on `node`.
- a call: `Functions::Given` names one keyword or `Given::NODE`. A union of
  several node types reads as `NODE`, judged as it runs.
- `82-families` is in `IGNORED_FIXTURES` (`tool/write/spec/fixtures_spec.cr`).
- probed on today's build: `data-panel, data-container { title: "x"; }` is
  "data-container has no attribute 'title'"; the same under `:is()` passes;
  `:is()`, `*`, `#a > *` and `page > *` giving `content: data-table` are each a
  `type-mismatch` on `page`'s `content`.

### Closing

- [ ] **Editor:** `misc/editors/nvim/syntax/ctts.vim` has `family` after a name
  already. It's checked on the item's samples, a member's bare name,
  `ref(piece)`, `*piece`, `:*piece` and their long forms, and gains a line only
  where one isn't coloured.
- [ ] **Architecture:** [architecture.md](docs/architecture.md) says what a
  family adds, as built.
- [ ] **Examples:** nothing in [examples](lang/examples/README.md) waits for a
  family. The spec running the pages' sheets is checked for a sample it skips
  for one, and takes it.
- [ ] **Agent docs gap:** families in the agents' pages (`cttt help language`,
  `attribute`, `selector`, `target`): declaring one, a member given with its
  type, `*NAME` with its warning and allow, `:*NAME`, their long forms named
  once, a ref to one. `unbuilt` and `target` lose their family lines.
- [ ] **Grammar probe:** none here. The user closed its runs on 2026-12-12,
  until ctt: Rules Go Live - I ([specific.md](.agents/specific.md#parking)).

## ctt: Target Selectors

`:target-is()` and `:target-not()`, as
[selector.md](lang/selector.md#pseudo-extensions-target-only) has them.

### To plan w/ Fable

- refused today by `SubtypeSelectorParser::NOT_BUILT`; it frees
  `080-selector-read` whole.
- the target's automaton matches top-down, and no selector reads back up the
  tree ([architecture.md](docs/architecture.md#run)). The walk keeps each
  built node's situation on its path, its type and its source among them. So
  an argument's paths are matched on that path, the node at its end, and
  nothing is read from the tree.
- on each ancestor a type selector reads the target node's type and a subtype
  selector its source, as on the node itself
  ([target-is.md](lang/selectors/target-is.md)). An item built from a value's
  attachment has no source node (`TreeName::Target#match_node_of`).
- an argument is checked on the target schema, as any target selector is, and
  warns per source type the same way.
- `target-only-selector` has a page and no code: on a source rule, and inside
  `select()` on any rule. `SelectorChecker` raises its twin,
  `SourceOnlySelectorError`, for `->` and `~` on a target.
- a map rule takes it, its node's ancestors being built before it.
- `inspect --misses` says why one doesn't match, as `IsSelector#failure` does.
- no twin, being a target's alone. The error's case is on `@source` and in a
  `select()`.
- the coverage sheets use them in five commented blocks: three in
  `theme/default.ctts`, one each in `ux/actions-as-buttons.ctts` and
  `ux/enum-parameter-is-select.ctts`. They go live in ctt: Rules Go Live - I.

## ctt: Rules Go Live - I

The coverage check's rules that ctt: Node Unions through ctt: Target Selectors
freed run, tested with real runs. The sheets catch up here, before the next
items build on:

- a bench run, `make bench`, its row and a note in [speed.md](docs/speed.md),
  with:
  - NOTE: this time we'll run before any gap fixes to make sure perf improvement
    don't cause a drift away by duplication
  - B's `inspect source 'method'`: a bench run on B, as B-2026-12-05 read 9 ms
    against 3 at B-2026-12-02-2; on A it was noise ([speed.md](docs/speed.md))
  - inspect on A: `inspect source 'method'` read 10 ms in A-2026-12-06-2,
    against 4 in A-2026-11-30-2; it reads 4 or 10 to 12 at any commit since, so
    trace it ([speed.md](docs/speed.md))
  - a relation's role taken back: `Roles#reached_as?` scans every referrer of
    the far end, so a node many refs reach pays that on each unbind; time one
    reached by thousands, and key the role's givers by attribute ID if it
    shows
  - ctt: Node Unions' loops made linear on 2026-12-09, by reading the code,
    nothing timed: a list rewritten in one pass (`Items#substitute`),
    attachments found by hash (`place_attached`, `fill_attached`,
    `build_attached`), keys through `KeyedChildren`, an item's position cached
    (`Items#place_of`), inspect's build lines in one pass (`built_end`). And
    a `mark | string` call now runs twice, in the build and the configure
  - no bench has those shapes, so each gains a row: a map rule attaching
    thousands of values to a `string | child*` list, call-given keys, as
    `split(...) label`, by the thousand, a position selector over a long item
    list, a `mark | string` call on many nodes, single and listed, and
    `inspect` on a long split list
  - ctt: Any Child Nodes' `select` of a mixed list or hash: each value is placed
    after the node before it, by walking that node's last children down
    (`Ending#each_placed`), a cost added on 2026-12-11, nothing timed; a row
    for a long mixed list of deep nodes, and walk only when a value follows a
    node if it shows
- a grammar probe run on Opus, Sonnet and Haiku, the first since 2026-12-12-7:
  the user closed its runs until this item
- the gate probes ([specific.md](.agents/specific.md#parking)), with bug probes
  beside them, on what ctt: Build Relations through ctt: Target Selectors
  built; findings reported first, fixes as specs, then code
- the schema sheets, uncommented whole: `components.ctts`, `data.ctts`,
  `actions.ctts` and `reactions.ctts`, which every UI rule builds on
- the coverage check's rules that then run uncommented, in
  [misc/evals/baked-coverage/](misc/evals/baked-coverage/README.md): each hits a
  node of its `model.json`, its `// waits for:` line narrowed to what still
  waits, and its `tree.yml` extended
- the gaps met between a rule and its page: reported first, fixes as specs,
  then code
- a final bench run to make sure above fixes doesn't cause a slowdown

### To plan w/ Fable

- ctt: Families uncomments what runs with families: `data.ctts`, `actions.ctts`
  and `reactions.ctts` whole, `components.ctts` but for the node types it writes
  inside others, `column` in `data-table` and eleven more, ctt: Schema Blocks',
  which comes after this item, and the rules those free. So here it's what
  ctt: Target Selectors frees, and either that part of ctt: Schema Blocks moves
  before this item or the nested types stay commented until then.
- `layout#default`, in `theme/default.ctts`, gives `side-menu` and `header`,
  which `modal-layout` lacks: it takes `!allow-unknown-attribute`, or names
  `default-layout`. Found planning ctt: Families.
- 129 `// waits for:` lines today, 114 of them naming `components.ctts` or
  families. Most also name what was built since they were written (`:not()`,
  `:has()`, `rel()`, the text functions), so each is read again.
- 16 of those wait for where the `l` texts live, "as baked gives a text only
  with its component". ctt: UI Sheet Runs settles it, so they stay commented.
- 8 name the API target and stay commented until ctt: More Targets. `TestPage`
  and `RequireUser` wait for `model.json` to grow.
- the playground's pages are what a rule is read against, baked's
  `ui/playground/.baked/`. `model.json` is a slice, so `tree.yml` grows by
  what the slice builds.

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
- a JSON object in a file or a tree is "a hash" in a `type-mismatch`, as in
  `'name' takes a string, not a hash`. The user finds it odd (2026-12-09):
  "an object" there is a gap for the user.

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
- families are included, ctt: Families being built before this one. A member
  requires its type key ([export.md](lang/export.md#type-key)). A gap for the
  user, found planning ctt: Families: the tree export gives a node no `"$type"`
  where its attribute names its type, as baked's `submit: button` does, and
  `button` is a member of `component`, so the tree fails the schema written
  beside it. The `"$type": { "const": "Text" }` the page writes is refused by
  the schema's own reader today, an `invalid-type` saying to write `enum`.
- a `json` attribute writes one of the three shapes `DefReader` reads: which,
  per dialect, isn't on [export.md](lang/export.md).

## ctt: Rules Go Live - II

The iteration's close, on what ctt: Rules Go Live - I left:

- the iteration's gate probes ([specific.md](.agents/specific.md#parking)), with
  bug probes beside them, on what ctt: Schema Blocks through ctt: Schema
  Exports built, ctt: Rules Go Live - I having taken the items before;
  findings reported first, fixes as specs, then code
- the coverage check's rules that ctt: Schema Blocks through ctt: Schema
  Exports freed, run uncommented as in ctt: Rules Go Live - I
- the grammar probe's cost, from 2026-12-07-4, where Haiku took 70 requests and
  94K output tokens against Opus's 25 and 22K, mostly in retries:
  - the selector page gains a far-end test,
    `type:has(::display -> [name="Name"])`, which Haiku reached after five
    tries
  - Run stats gain requests and output tokens per run, as Net misses the
    reasoning that drives price and time
  - an option for a shorter YAML answer from `inspect`, for later: text output
    is smaller but costs more to parse, so it stays YAML
- a bench run, `make bench`, its row and a note in [speed.md](docs/speed.md)
- "not supported" gone for good, the first release's end: no `not-supported`
  code, no `NotSupportedError` or unbuilt list in the code, no
  `cttt help unbuilt`, no "waits for" or "not supported yet" in the docs, agent
  pages, examples or probes; what's designed and still unbuilt either built or
  taken out of the spec. Later items are fixes and improvements only.

### To plan w/ Fable

- few rules wait for these five items: one `// waits for:` line names an
  `@error`, a GET action with a body in `theme/default.ctts`, and none an
  export or a schema block. So this item is mostly its probes and its bench.
- the coverage folder has no `@export` yet: whether its sheets write the
  playground's files here or in ctt: UI Sheet Runs is open.
- the rules waiting for the API target (a Locate action, API parameters that
  aren't members) wait past this item too, for ctt: More Targets.

---

milestone: language implementation

---

## ctt: More Targets

UI is the first target schema; an API one (controllers, actions, parameters) and
a database one follow with no new mechanism, as the target is the sheet's own
node types and exports. The UI reads API facts through pipelined runs (decided
2026-11-23): the .NET run, baked's .NET tool with cttt in guest mode, exports
the enriched source schema and tree, and the API target for the REST code; the
UI run, baked's npm tool with cttt in guest mode, imports the source schema and
tree. baked's two passes, attribute conventions then the rest, both happen in
the .NET run: `!global min` stands in for the attribute pass while that pass
only builds, and should it ever need its own phases, the .NET side splits into
two runs too. Open:

- .NET-specific API details (binding, route constraints): plain attributes the
  generator interprets
- API values that aren't source nodes, the coverage check's former G11: an
  action's parameters hold entries no method parameter backs (LocateViaId's
  target id, `throwNotFound`, a locatable `child` renamed `childId`), built by
  source rules as source child nodes, which map rules then map, as the target
  never builds without a source

### To plan w/ Fable

- a run holds one source and one target (`TreeContainer`, `TreeName.all`), and
  the pipeline keeps it so: a target more is a run more. Whether the database
  target is a third run, or shares the .NET run's target schema with the API
  one, isn't decided. A gap for the user.
- ctt: Guest Mode is ROADMAP's, after this item. So the two runs here are two
  plain `cttt` runs, the second importing the first's files.
- the UI run reads what the .NET run wrote. So the round trip is this item's
  check: a source tree's marks, refs and relations by rule, exported and
  imported again, beside ctt: Schema Exports' schema.
- a custom attribute is never exported ([export.md](lang/export.md)). What the
  .NET run keeps in one doesn't reach the UI run.
- the coverage sheets hold REST facts as source attributes
  (`binding/rest.ctts`) and have no API target schema: it's written here. 8
  `// waits for:` lines name the API target, the item's first rules.
- baked's KDL exports in the playground's `.baked/` check REST and data
  access ([README.md](misc/evals/baked-coverage/README.md#scope)): baked
  writes them from cttt's JSON, so this item's check is that JSON's content.
- `!global min` stands in for the attribute pass
  ([layer.md](lang/layer.md)): built, so no code is expected for it.

## ctt: UI Sheet Runs

The UI sheet tested with real runs, as for the source: the exports write the
playground's `*.page.json` and `locale.*.json` (baked's
`ui/playground/.baked/`), in baked's new shape, on the built `@export target
tree`.

- make `lang/specs/80-locale` pass, the locale as baked writes it, and take it
  out of `IGNORED_FIXTURES`: the last item it needs
- settle where the `l` texts live. Baked gives a text only where it builds the
  component. The coverage sheets give them on the source, to every member, so
  111 of 144 aren't in `locale.en.json`. A source rule can't see the target. So
  either target rules give them on the component node, or the locale export
  takes only the texts a built component reads. No new syntax either way. Two
  more wait on the same: `ux/data-table-defaults.ctts` renames an action's
  event, and baked does it only in a table's actions.
  `ux/actions-as-buttons.ctts` gives a `back` alias, for a form page's title
  only.

### To plan w/ Fable

- `80-locale` stops today at its `@export target tree { ... }`, ctt: Export
  Rules'. With that line out it stops at `#(content())` in the rule ending at
  `locale::texts`: `'#(...)' takes a string, not a node`. A bug or a page gap,
  to read first.
- 16 commented rules wait for where the `l` texts live, "as baked gives a text
  only with its component". They go live with what's settled.
- the playground's `.baked/` holds `app.json`, `default.layout.json`,
  `locale.en.json` with 251 keys, and a `*.page.json` per page, some in
  folders (`entities/[id].page.json`). So the exports need a path per node
  with a folder in it, and files that aren't pages. `components.js` is
  baked's own.
- "baked's new shape" isn't in the baked checkout the coverage check reads,
  v1.10.1. Where it's written is a question for the user.
- `model.json` is a slice, so its pages are a few of the playground's. Either
  the slice grows to the full dump or the check compares only its pages. The
  full dump also gives [speed.md](docs/speed.md) its playground figure,
  guessed at 30 to 70 ms.
- the check is content, not shape
  ([README.md](misc/evals/baked-coverage/README.md#scope)), until the new
  shape is the one compared.

## ctt: Heavy Probe

The AI benchmark drafted in [misc/evals/README.md](misc/evals/README.md).

### To plan w/ Fable

Notes from the grammar probe's runs, not a plan:

- one run says little. Sonnet's B3 went 100%, 97%, 100% over 2026-12-08's
  three runs, its misses on lines no fix had touched. An arm's figure needs
  several runs before two arms are compared.
- an agent reads whatever it can reach. Each grammar probe transcript is
  checked for reads outside its run folder. Here each arm's folder holds only
  its own input: no sheet in the direct arm, no `.vue` in the rules one.
- cost is requests and output tokens, not net tokens: on 2026-12-07-4 Haiku
  took 70 requests and 94K output tokens against Opus's 25 and 22K, mostly in
  retries. ctt: Rules Go Live - II adds both to Run stats.
- what works for scoring: a reference built once, and a script comparing the
  baked JSON with it (`score/cmp.py`), by-hand keys only where no file says
  it. The rules arm scores that way on its `.page.json`. How the direct arm's
  `.vue` is compared with the same reference is the hard part.
- the agent pages are about 40K characters, near the draft's "about 10,000
  tokens to learn". The grammar probe's agents read `cttt --agent help`, while
  the draft's rules arm takes `docs/` and `lang/`.
- an agent finds a wrong value with `inspect --misses`, and its retries fall
  where a page names no code or no sample. The direct arm has no such tool, so
  time and requests per fix are worth a column.
- it needs ctt: UI Sheet Runs' exports, a backend that stays fixed, baked's
  playground being the one at hand, and the component library's own docs for
  the direct arm.
- ROADMAP's ctt: Skills names its second skill as this probe's "with cttt"
  arm, and ctt: Infer Schema From Tree may move up to right after it. Both
  are after this item today.

---

milestone: target specifics

---
