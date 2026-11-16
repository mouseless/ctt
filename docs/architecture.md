# Architecture

How the `cttt` command in `tool/` is built. What the language does is in
[lang/](../lang/README.md), how the command runs in [cli.md](cli.md); this page
is about the code.

cttt applies the sheets' rules to a JSON tree and writes JSON:

```text
sheets ───────┬─▶ cttt ─▶ .ctt/source.json
source tree ──╯
```

The code builds a sheet's source side. The target side parses, warns that it
isn't supported yet, and is skipped; each [language](../lang/README.md) page
says what of it isn't built.

## The four stages

Every run goes through four stages, in order:

```text
sheets ─▶ Parse ─▶ Prepare ─┬─▶ Program ─┬─▶ Run ─▶ Result ─▶ Write
                            ╰─▶ Tree ────╯
```

| Stage   | What it does                                   | Touches         |
| ------- | ---------------------------------------------- | --------------- |
| Parse   | turns each sheet's text into a syntax tree     | nothing         |
| Prepare | reads everything the sheets name and checks it | disk            |
| Run     | applies the rules to the tree                  | nothing         |
| Write   | writes the exports, or answers `inspect`       | disk, stdout    |

**Errors come early.** Prepare checks every name, node types, attributes and
tiers, so Run never stops halfway on a typo.

**Each stage can be used alone.** A `Program` and a `Tree` built in memory run
without sheet text: a test or another tool drives cttt that way.

**Nothing streams.** A late rule can change what an early one did, so nothing is
final until Run ends; Write starts after it.

## Stage by stage

`Project` drives the stages: `#prepare` runs Parse and Prepare, `#run` the rest,
both recording their time. The CLI builds a `Project` from the entry sheet, the
spec runner one per corpus case, so tests run exactly like real projects:

```text
main.ctts ─▶ Bundle ─┬─▶ Settings ──┬─▶ Compiler ─▶ Program ─┬─▶ Result ─▶ CLI
                     ├──────────────┤                        │
                     ├─▶ Sources ─┬─╯                        │
                     │            ╰─▶ Tree ──────────────────╯
                     ╰─▶ Exports
```

### Parse

`Tokenizer` turns a sheet into tokens, and the parsers turn the tokens into a
`Sheet`, its at-rules holding rules, selectors and declarations:

```text
class#order property { note: "sold"; }

tokens     class  #  order  property  {  note  :  "sold"  ;  }
selector   class#order property       two compounds, a space between
rule       the selector, then its declaration, note: "sold"
```

A token remembers whether whitespace came before it, which tells `a b` from
`a.b`, and the comment right before it:

```text
/* sold orders */          right before the token: a rule's reason
class#order {
  note: "sold"; // aside   on the line of the token before: a side note, dropped
}
```

The tokenizer reads some tokens whole; the parsers split the first two later:

```text
!theme max-5        an order
{"name": "x"}       inline JSON, a { starting with a string
@source             an at-keyword, a token kind of its own
--base-namespace    a custom property, a token kind of its own
`List<T>`           a name in backticks: a name, kept as written
```

A compound selector is a list of simple selectors, maybe ending with a
pseudo-node (`Syntax::PseudoNode`, `::name(subtype-selectors)`). Its type
selector names the node's type: `SelectorListParser` turns it into a
`TypeSelector`, and `*` adds none. A type written as a pseudo-extension,
`:class`, keeps a flag, which the compiler refuses.

A compound also keeps how it joins the one before, a record per join, which
matching and `NodeIndex` take by an overload each:

```text
a b      Syntax::Descendant
a > b    Syntax::Child
a -> b   Syntax::Cross
```

Brackets nest: an attribute selector on a node holds any selectors, brackets
included, read as a compound's, e.g. `[a.b#x]` is `[a#x.b]`; a matcher follows
the attribute alone. `:attr()` shares that code, closed by `)` instead of `]`.

Nesting ends with parsing: `RuleParser#parse` returns a flat list of rules, in
written order. A nested rule's selectors join its parent's
(`Selector#nested_in`) where `&` stands, else after a space or a leading `>`.

A node's `{ ... }` is a rule of its own on the node its attribute holds,
`x::name > *` (`Selector#holding`, `Rule#block`); in a list, only on the item it
adds or renews (`Selectors::ItemSelector`, `Node#blocks`). A key before it,
`"new" { ... }`, is the block value's one arg (`Value#key`).

Either takes the orders around it (`Rule#orders`) and splits its parent's
declarations, the rest going on in a copy of the rule, so each counts where it's
written:

```text
class {                             class { rank: 1; ui-route: {}; }
  rank: 1;                          class::ui-route > * { path: "x"; }
  ui-route: { path: "x"; }    ─▶    class > method { dangerous: true; }
  > method { dangerous: true; }     class { note: "y"; }
  note: "y";
}
```

The grammar decides where each nonterminal of
[cttl.ebnf.md](../lang/cttl.ebnf.md) lives, counted over the whole grammar,
built or not:

| A nonterminal ...                  | Becomes                            |
| ---------------------------------- | ---------------------------------- |
| that is an at-rule                 | a parser of its own                |
| read by two or more railroads, and | a parser of its own                |
| more than tokens                   |                                    |
| of tokens only, read by several    | a method of `TokenNonterminals`,   |
| parsers                            | which they include                 |
| any other                          | a method of the parser reading it, |
|                                    | named after it                     |

So a parser exists because the sheet or another parser calls it, and its parts
move out only when the grammar gives them a second reader.

The parsers share a `TokenCursor` and find each other through `ParserRegistry`,
which creates each one when it's first needed:

```text
Parser ── builds ─▶ ParserRegistry ── holds one of each ─▶ every parser below

SheetParser ─┬─▶ RequireParser                       @require
             ├─▶ ConfigParser                        @config
             ├─▶ LayerParser                         @layer
             ├─▶ ImportParser                        @import
             ├─▶ ExportParser                        @export
             ├─▶ SchemaParser ─▶ SchemaBlockParser   @source schema
             ├─▶ TreeParser                          @source tree
             ╰─▶ RulesParser ─▶ RuleParser           @source, @map, @target

RuleParser ─┬─▶ SelectorListParser ─▶ SubtypeSelectorParser ─▶ AttributeSelectorParser
            ╰─▶ BlockParser ─┬─▶ RuleParser, nested
                             ╰─▶ DeclarationParser ─▶ ValueParser ─▶ SelectParser ─▶ SelectorListParser
```

`SchemaBlockParser` holds `<node-type>` and `<attribute>`, as only a schema
block reads them. `BlockParser` reports `@error` in a block, not built yet.

Some parsers pick what to read by a table, not a branch:

| Parser              | Picks by a table               | e.g.                 |
| ------------------- | ------------------------------ | -------------------- |
| `SchemaBlockParser` | the parser of a type word with | `mark`, `ref`        |
|                     | a type of its own              |                      |
| `ValueParser`       | the parser of a call with a    | `<select>`           |
|                     | railroad of its own            |                      |
| `LayerParser`       | an entry's index               | `Syntax::AfterIndex` |
| `SheetParser`       | each at-rule's parser          | `@require`           |

Each type is a record of its own (`Syntax::RefType`), so a new type word adds
only an entry and a record.

An order with `!default` and an `<item>` are tokens only, so every parser
reading one gets it from `TokenNonterminals`. The cursor checks a token read
right after another, e.g. a call's `(` or the name after `.`
(`TokenCursor#attached?`, `#expect_attached_name`).

#### Symbols

`Ctt::Symbols` declares the tokenizer's symbols once; the tokenizer matches them
longest first, e.g. `::` is never two `:`, `..` never two `.`, `*=` never `*`
and `=`.

The tokenizer reads names, at-keywords, strings, custom properties, numbers and
comments separately, as it does orders and inline JSON, above. Anything else is
an `unexpected character`.

Where each symbol goes is [cttl.ebnf.md](../lang/cttl.ebnf.md)'s; each one's
token kind:

| Symbol  | Token kind                    |
| ------- | ----------------------------- |
| `::`    | `DoubleColon`                 |
| `:`     | `Colon`                       |
| `{` `}` | `LeftBrace`, `RightBrace`     |
| `(` `)` | `LeftParen`, `RightParen`     |
| `[` `]` | `LeftBracket`, `RightBracket` |
| `;`     | `Semicolon`                   |
| `,`     | `Comma`                       |
| `.`     | `Dot`                         |
| `..`    | `DotDot`                      |
| `#`     | `Hash`                        |
| `>`     | `Greater`                     |
| `>=`    | `GreaterEqual`                |
| `<`     | `Less`                        |
| `<=`    | `LessEqual`                   |
| `->`    | `Arrow`                       |
| `~`     | `Tilde`                       |
| `*`     | `Star`                        |
| `&`     | `Ampersand`                   |
| `\|`    | `Pipe`                        |
| `=`     | `Equal`                       |
| `^=`    | `PrefixEqual`                 |
| `$=`    | `SuffixEqual`                 |
| `*=`    | `SubstringEqual`              |
| `~=`    | `IncludesEqual`               |
| `?`     | `Question`                    |

> [!WARNING]
>
> Grammar symbols not yet here (`#(`) join when a fixture needs them.

#### Mistakes

A syntax error doesn't stop the parse, so one run reports every mistake:

| Mistake            | Kept by                     | Then skips              |
| ------------------ | --------------------------- | ----------------------- |
| in a statement or  | `ParserRegistry#recovering` | past the next `;` or    |
| declaration        |                             | block                   |
|                    |                             | (`TokenCursor#recover`) |
| in what's already  | `#keeping`                  | nothing                 |
| read               |                             |                         |
| an unclosed string | `Tokenizer#ended`           | the rest: the sheet's   |
| or comment         |                             | tokens end there        |

`#keeping` wraps checks such as a `@require` missing its `;` or a misplaced
`!default`. Only a tokenizer error ends a sheet: the errors before it stand.
`Parser.parse_all` reports none for what it leaves open and gives a sheet's
errors by line.

An at-rule cttt doesn't build yet is a warning, not an error
(`ParserRegistry#skipped`). `@map` and `@target` still parse, so their syntax
errors show; `#unbuilt` drops their "not supported yet" errors.

`TokenCursor#skip_block` skips the target's import, schema, tree and export to
their `}` or `;`. The sheet carries the warnings, and the program reports them
with its own.

### Prepare

Prepare reads what the sheets name and compiles the rules:

```text
Bundle ─┬─▶ the sheets, in require order
        ├─▶ Settings                   @config
        ├─▶ Exports                    every @export
        ╰─▶ Sources                    the source schema and tree
```

`Bundle` reads the entry sheet and every sheet it requires, in
[require](../lang/sheet.md#requires) order, parsing each one as it goes. `Paths`
finds a path written in a sheet, as [Paths](../lang/sheet.md#paths) says.

`Settings` collects every [`@config`](../lang/config.md) and rejects unknown
names and any value but a string; `Exports` collects every sheet's
[`@export`](../lang/export.md).

`source-id` reaches the schema, and through it each node type, which knows the
attribute holding its nodes' IDs. Where code reads one (`NodeType#given_id`),
writes or checks it, the node type answers, not a constant.

`Sources` loads the source schema, then the source tree:

```text
@import source schema ─▶ Schema ◀── Schema#declare ◀── @source schema { ... }
@import source tree ──┬─▶ JsonText ─▶ type check ─▶ Merge, by ID ─▶ Tree
@source tree { ... } ─╯
```

It starts from the imported schema, or `Schema.empty`, and applies each
`@source schema` block through `SchemaBlocks`. That declares each attribute with
`Schema#declare`, by an overload per type, as Crystal picks the method from the
type's record.

Each tree file or inline JSON is a `JsonText`, which parses it and places a JSON
error at its line and column. `Tree.mismatches` checks each text's values
against the schema before the merge, so a wrong type points at its own file or
block.

The merge matches items by ID only where their type declares it, and two child
nodes of one node holding one ID in one text are an error (`Tree.duplicates`),
so a ref ID names one node. Each step, the schema then the tree, collects every
error it finds and stops the run after it (`Errors.fail`), so a broken schema
never reads the tree.

`Schema` reads the JSON Schema:

- its node types, marks (`$Mark`, single or in a list) and refs (`$Ref`, with
  the `$type` it points at)
- which fields hold children: a list of them (`NodeType#children`) or one
  (`NodeType#nodes`)
- every field a node type declares, and its defaults, filled in on load for
  required fields only
- the JSON types a field's `type` lists, which a rule's edit must match
- the fields a node type requires, each with where it's declared

A block's node types come in through `Schema#define`, every block's before any
attribute, and its attributes through `Schema#declare`. `Schema#errors` collects
what the language refuses in a file, e.g. an ID not a string or an untyped list
of marks.

`Tree` keeps the JSON as read, less what each node type doesn't declare and
every `null`, and wraps each node's object in a `Node`. Nothing is copied, so
editing a node edits the JSON that Write exports.

It also resolves refs: each ref ID becomes the node it names, and a ref naming
none is dropped. `[field ...]` selectors follow (`Node#related`):

- a ref, to the node it names
- a child node, or a list's items
- the parent, by the shadow attribute named after its type (`Node#parent?`),
  unless the node's type declares that name

A node's `Id` is given, or generated where its type declares no `id` or the node
lacks one:

```text
owner's ref ID, attribute, index ─▶ FNV-1a ─▶ MurmurHash3's mix ─▶ x + 16 hex digits
```

A ref ID joins a node's owners' IDs and its own with `/` (`Node#ref_id`), an ID
holding one in backticks (`Id#quoted`), so `Id.split_last` cuts it at its last
`/` outside them.

The mix makes siblings' IDs differ from the first digit, so inspect can show
them short: each owner shortens its children's once, sorted, each against its
neighbours (`Id.shortest`, `Node#shown_ids`), until its children change. The
`NodeIndex` buckets given IDs only, so a `#x` that may be a generated ID's
prefix (`IdSelector#prefix?`, worked out once) narrows by node type instead.

A rule builds a child node with `Tree#build`, a list's item too, given its
block:

- it goes last in `nodes`
- it gets its required defaults only when `auto` builds it
- a key gives it its ID (`Node#give_id`), and in a list renews the item holding
  that ID instead of adding one (`ChildNodes.keyed`); one another attribute's
  child node holds fails (`ChildNodes.taken`)
- a renewal keeps the node, dropping what the tree held for it, its child nodes
  too (`ChildNodes.renew`), while what rules gave it stays (`Node#ruled`,
  `Node#built?`)
- `remove()`, `empty` or `none` removes it for good (`Tree#remove`), dropping it
  from every ref naming it
- a list's item takes the next number its owner gives the list
  (`Node#next_number`), never one an item took before, until the list is emptied

`Compiler` checks every rule against the schema:

- `SelectorChecker` checks its selectors' node types and subtype selectors,
  nested ones against the node type their attribute reaches, and what each
  attribute holds, a value or a node; a compound naming no type warns where it
  meets a value
- `ValueChecker` checks each declaration's values

It turns each declaration into a `Step`, placed by its order (`Layers`, below),
and sorts the steps into a `Program`:

```text
class#order { note: "sold"; }   ─▶   Step: edit note on what class#order finds, M~B+0000
```

A step does one of these:

- edits a node's field
- gives a mark, a field in the node type's `marks`, in the build phase
- builds, renews or clears a child node (`Action::Child`); `ChildNodes` holds
  its checks and run, for the compiler and the program alike

A node takes its ID from its key, in the build phase, so build rules find the
node by it; a rule or a block giving the ID fails as `IdEditedError`, and a key
on a node type declaring no ID as `GeneratedIdError`. A block's node type is the
one the attribute holds (`SelectorChecker#node_type_of`).

A step knows whether it builds (`Step#build`), which the order warnings read. A
rule ending at a pseudo-node gives `content`, which isn't built yet.

From the sorted steps, `OrderWarnings` gives the order warnings, each a rule
reading an attribute that's only given or edited after it runs:

- the read: as the selector writes it, across a child node or a ref too
  (`[held[path]]`)
- the giver: a field's, a mark's or a child node's step
- at the same order: one written later
- across orders: only a configure in the tier of a build that reads it

It skips a value's `select()`, on purpose.

### Run

`Program#run` applies the steps one by one, in order, so each sees what the
earlier ones did. A step tests every candidate node before it writes to any, so
a rule never sees its own writes. It returns a `Result`: the edited tree, ready
to export, and its checks (`RunChecks`).

A value's `select()` starts from the rule's node, or, holding `&`, from the node
`&` stands for: the nearest one the parent rule matches (`Rule#ampersand`,
`Rule#parents`).

An `auto` step has no value:

```text
the node lacks the field, which has a default   ─▶ gives it the default
the node lacks the field, which has none        ─▶ asks for one
                                                   a later none cancels it
```

The run collects the rules' errors as they come. Then every required attribute a
node lacks fails a build, at where it's declared, and every one an `auto` asked
for, at the `auto`.

Inspect checks only the rules' errors, so it still answers a run failing at its
end, as the `required-missing` hint asks.

A list of primitives (`NodeType#items`) takes its last write:

| A step giving it                     | Does                                 |
| ------------------------------------ | ------------------------------------ |
| values                               | replaces it, one value a list of one |
| a list function (`Action::Function`, | gives what the function makes of the |
| `Step#function`)                     | list                                 |
| `empty`                              | gives `[]`, which replaces it        |
| `none`                               | removes it                           |

`Functions::Append`, e.g., adds its values, and `Functions::Remove` takes them
out. Several values on any other attribute fail the run (`TooManyValuesError`),
as a function's list can't be known before it runs. Inspect lets every line
since a list was last given values or emptied stand.

A ref's step (`Action::Ref`) asks a node function (`Functions::NodeFunction`:
`select()`, or `first()` of it) for nodes from the rule's node; a `>` opening
its selector steps from there. `Refs` links them, checking their number and
type, as `ChildNodes` does for child nodes.

Each node keeps the nodes its refs name and those naming it (`Node#link`), so a
selector follows a ref and `->` walks back from where it lands. At the end, each
node a ref names gets its generated ID written, as an exported ref names it.

For `inspect`, the run also records a `Trace`; other commands record nothing. It
holds:

- every change: fields edited, marks and child nodes added and removed, each
  with its rule and order, its step and its value as JSON
- where each rule first ran, so a miss sorts among the hits by when its rule ran
- a copy of the tree as it was before the run

A miss judges a rule as it ran. For `--misses`, `Replay` runs the program again
on that copy. Before the first step of each rule whose match can change during
the run (it reads attributes or child nodes), it records how the rule found the
nodes asked about. So an explanation always matches what the run did.

Recording every node there instead would cost rules × nodes, out of memory at
10,000 rules on 11,000 nodes.

### Write

The CLI is the last stage. It writes each export to its path under `out-dir`, or
prints `inspect`'s answer, as text or, with `--format json`, as one document.
`out-dir` is `.ctt` next to the entry sheet unless a sheet's `@config` sets it.

`Exports` keeps one entry per file, the `@export` read last winning, and where
it names the path, which a `write-failed` points at. The parser has already
refused a path leaving `out-dir`.

`CLI` takes its arguments, output streams and working folder as parameters and
returns an exit code, so specs call it directly; `tool/src/cli.cr` only starts
it.

## Pieces used across stages

### Simple selectors

A simple selector matches a node and can also say why one doesn't.
`inspect --misses` reuses them, so its answers come from the same code as
matching:

| Selector                                    | Class                   |
| ------------------------------------------- | ----------------------- |
| `class`                                     | `TypeSelector`          |
| `#order`                                    | `IdSelector`            |
| `[id$="Description"]`, `[note]`             | `AttributeSelector`     |
| `.entity`                                   | `ExtensionSelector`     |
| `.ui-route([path])`,                        | `AttributeNodeSelector` |
| `[base.entity]`, `[property-type[is-enum]]` |                         |

### Layers

`Layers` holds the tiers and levels. It resolves an order inherited from config
down to a declaration, and turns it into a number to sort by and the name
[inspect](inspect.md) shows. A layer placed next to one that doesn't exist
becomes a warning.

### Errors

Every error is a `Ctt::Error`. `SheetError` points at a file, line and column; a
located error such as `TreeError`, at a file only. Each error is its own class
holding its message, in its folder's `errors.cr`.

Its diagnostic carries a code, its section in [errors.md](../lang/errors.md):
the class's name, or the base class stating a shared one, in
`diagnostics/errors.cr`:

```crystal
sheet_error MissingFileError, path : String, ...           # missing-file
sheet_error UnclosedError < Diagnostics::SyntaxError, ...  # syntax-error
```

### Output

Output goes through `Paint`, which renders the same text styled for a terminal
or plain for everything else. `Explainer` answers `inspect`'s `Question` as
records, so the text and the JSON carry the same data:

```text
Question ─▶ Explainer ─▶ Answer ─┬─▶ AnswerText ─▶ text, styled by Paint
                                 ╰─▶ AnswerJson ─▶ Document ─▶ JSON, or YAML
```

An `Answer` holds, per node, each name with whether the node has it, and one
list of lines, hits and misses, newest first. A name says whether the node's
type declares it.

Each trace entry keeps what the sheet wrote for a word or a call
(`TraceEntry#written`), so text shows `--- none` or `~~~ empty` while JSON keeps
the value.

`Diagnostic` formats errors and warnings, as text or JSON. `Document` gathers
everything `--format json` or `yaml` prints, less, under an agent, each key
holding its default (`Document.lean`), and `Yaml` writes that data as YAML, with
no library.

### Help

`Help` carries the docs for `cttt help`. The Crystal macro `read_file` reads
them from `docs/` and `lang/` when cttt compiles, so the docs stay the only copy
and the binary needs no files.

The same detection as `--agent` tells an agent apart, and `--human` turns it
off:

| `cttt help` | For people     | For agents                                   |
| ----------- | -------------- | -------------------------------------------- |
| a topic     | its human doc  | its version in `docs/agents/` or             |
|             |                | `lang/agents/`; a topic with none is refused |
| no topic    | the topic list | the agents table of `docs/README.md`, cut to |
|             |                | the rows naming a carried doc, then the      |
|             |                | topics an agent opens                        |

`Help#convert` rewrites a doc as it prints, a pass of regular expressions over
the markdown, styled by the CLI's `Paint`, so `--color` decides, as for any
output:

| Markdown                | For people              | For agents               |
| ----------------------- | ----------------------- | ------------------------ |
| a link to a carried doc | the `cttt help` command | the same                 |
|                         | showing it              |                          |
| any other link          | its text                | its text                 |
| a reference link        | written inline first,   | the same                 |
|                         | its definition dropped  |                          |
| a table                 | realigned               | realigned                |
| a paragraph a command   | refilled to 80 columns  | refilled                 |
| widened                 |                         |                          |
| a heading               | kept, bold light blue   | kept                     |
|                         | in colour               |                          |
| code                    | indented, gray in       | fenced, sheets as `cttl` |
|                         | colour                  |                          |
| an inline snippet       | kept, gray in colour    | kept                     |
| an alert                | marked by type,         | kept                     |
|                         | coloured by it          |                          |
| a collapsed block       | shown open              | kept                     |

`tool/spec/help_spec.cr` holds one sample doc and what each reader gets.

`Help#search` cuts each doc the reader can open before every heading, a `#`
line in fenced code being none, keeps the sections holding every word, and
converts each one as a doc of its own, headed by its topic.

## Where things live

Each folder of `tool/src/ctt/` is one namespace:

| Folder          | Holds                                                 |
| --------------- | ----------------------------------------------------- |
| `parsing/`      | the tokenizer and the parsers                         |
| `syntax/`       | what parsing produces: sheets, rules, selectors       |
| `loading/`      | Prepare's reading: sheets, paths, settings, sources   |
| `domain/`       | the schema, tree, nodes, IDs and naming               |
| `selectors/`    | simple selectors                                      |
| `functions/`    | the language's functions, a file each                 |
| `transforming/` | the compiler, program, layers, trace and result       |
| `diagnostics/`  | errors, warnings and "did you mean" hints             |
| `output/`       | styling, answers and next steps as text, JSON or YAML |

`CLI`, `Help`, `Project`, `Position` and `Error` sit at the root.
