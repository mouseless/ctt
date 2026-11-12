# Architecture

How the `bake` command in `cli/` is built. What the language does is in
[language/](language/README.md), and how the command is run in [cli.md](cli.md);
this page is about the code.

In one sentence: bake reads sheets and a JSON tree, applies the sheets' rules to
the tree, and writes JSON:

```text
sheets ───────┬─▶ bake ─▶ .baked/source.json
source tree ──╯
```

The code builds the source side of a sheet; the target side parses, warns that
it isn't supported yet, and is skipped. Each [language](language/README.md) page
says what of it isn't built.

## The four stages

Every run goes through the same four stages, in order:

```text
sheets ─▶ Parse ─▶ Prepare ─┬─▶ Program ─┬─▶ Run ─▶ Result ─▶ Write
                            ╰─▶ Tree ────╯
```

| Stage   | What it does                                   | Touches         |
| ------- | ---------------------------------------------- | --------------- |
| Parse   | turns each sheet's text into a syntax tree     | nothing         |
| Prepare | reads everything the sheets name and checks it | disk, processes |
| Run     | applies the rules to the tree                  | the plugin      |
| Write   | writes the exports, or answers `inspect`       | disk, stdout    |

**Errors come early.** Prepare checks every name, node types, attributes and
tiers, so Run never stops halfway on a typo.

**Each stage can be used alone.** A `Program` and a `Tree` built in memory run
without any sheet text: that's how a test or another tool drives bake directly.

**Nothing streams.** A late rule can change what an early one did, so nothing is
final until Run ends, and Write starts after it.

## Stage by stage

`Project` drives the stages: `#prepare` runs Parse and Prepare, `#run` runs the
rest, and both record their time. The CLI builds a `Project` from the entry
sheet, and the spec runner builds one per corpus case, so tests run exactly like
real projects:

```text
main.bake ─▶ Bundle ─┬─▶ Settings ──┬─▶ Compiler ─▶ Program ─┬─▶ Result ─▶ CLI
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
`a.b`, and the comment right before it, which becomes a rule's reason; one on
the line of the token before it is a side note, and is dropped.

Two things are read whole and split later: an order, `!theme max-5`, and inline
JSON, a `{` starting with a string. An at-keyword, `@source`, and a custom
property, `--base-namespace`, are token kinds of their own, and a name in
backticks, `` `List<T>` ``, is a name, kept as written.

A compound selector is a list of simple selectors, maybe ending with a
pseudo-node (`Syntax::PseudoNode`, `::name(subtype-selectors)`). Its type
selector names the node's type, so `SelectorListParser` turns it into a
`TypeSelector`, and `*` adds none. A type written as a pseudo-extension,
`:class`, keeps a flag, which the compiler refuses. It also keeps how it joins
the compound selector before, a space, `>` or `->`, each a record of its own
(`Syntax::Cross`), which matching and `NodeIndex` handle by an overload each.

Brackets nest: an attribute selector on a node holds any selectors, brackets
included, read as a compound selector's, so `[a.b#x]` is `[a#x.b]` and a matcher
follows the attribute alone; `:attr()` is read by the same code, closed by `)`
instead of `]`.

Nesting ends with parsing: `RuleParser#parse` returns a flat list of rules, in
the order they're written. A nested rule's selectors join its parent's
(`Selector#nested_in`), `&` putting them where it stands, else a space or a
leading `>`. A node's `{ ... }` is a rule of its own on the node its attribute
holds, `x::name > *` (`Selector#holding`, `Rule#block`), in a list only the item
it adds (`Selectors::ItemSelector`, `Node#block`). Either takes the orders
around it (`Rule#orders`) and splits its parent's declarations, the rest going
on in a copy of the rule, so each counts where it's written:

```text
class {                             class { rank: 1; ui-route: {}; }
  rank: 1;                          class::ui-route > * { path: "x"; }
  ui-route: { path: "x"; }    ─▶    class > method { dangerous: true; }
  > method { dangerous: true; }     class { note: "y"; }
  note: "y";
}
```

A nonterminal of [bake.ebnf.md](bake.ebnf.md), counted over the whole grammar,
built or not, gets its own parser when it's an at-rule, or when two or more
railroads read it and it's more than tokens. Any other nonterminal is a method
of the parser reading it, named after it; one of tokens only that several
parsers read is a method of `TokenNonterminals`, which they include. So a parser
exists because the sheet or another parser calls it, and its parts move out only
when the grammar gives them a second reader.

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
block reads them. `BlockParser` reports `@error` in a block, not built yet. A
type word with a type of its own, `mark` or `ref`, finds its parser in a table,
and each type is a record of its own (`Syntax::RefType`), so a new type word
adds an entry and a record, not a branch. `ValueParser` finds a call with a
railroad of its own, `<select>`, the same way, `LayerParser` an entry's index
(`Syntax::AfterIndex`), and `SheetParser` each at-rule's parser.

An order with `!default`, and an `<item>`, are tokens only, which every parser
reading one gets from `TokenNonterminals`. A token one parser reads right after
another, a call's `(` or the name after `.`, is the cursor's to check
(`TokenCursor#attached?`, `#expect_attached_name`).

#### Symbols

The tokenizer's symbols are declared once, in `Bake::Symbols`, and matched
longest first: `::` is never two `:`, `..` never two `.`, `*=` never `*` and
`=`. Names, at-keywords, strings, custom properties, numbers and comments are
read separately, as are orders and inline JSON, above. Anything else is an
`unexpected character`. Where each goes is [bake.ebnf.md](bake.ebnf.md)'s; each
one's token kind:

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
> Not read yet: `->` (`Arrow`, never `-` and `>`) and `|` (`Pipe`). Grammar
> symbols not yet here (`#(`) join when a fixture needs them.

#### Mistakes

A syntax error doesn't stop the parse. `ParserRegistry#recovering` wraps each
statement and declaration: it keeps the error and moves the cursor past the next
`;` or block (`TokenCursor#recover`), so one run reports every mistake.

`#keeping` wraps checks on what's already read, such as a `@require` missing its
`;` or a misplaced `!default`: it keeps the error and skips nothing. Only the
tokenizer's errors, an unclosed string or comment, end a sheet: the tokens end
there (`Tokenizer#ended`), the errors before it stand, and none is reported for
what it leaves open. A sheet's errors come by line (`Parser.parse_all`).

An at-rule bake doesn't build yet is a warning, not an error
(`ParserRegistry#skipped`). `@map` and `@target` are still parsed, so their
syntax errors show, with their "not supported yet" errors dropped (`#unbuilt`).
The target's import, schema, tree and export are skipped to their `}` or `;`
(`TokenCursor#skip_block`). The sheet carries the warnings, and the program
reports them with its own.

### Prepare

Prepare reads what the sheets name and compiles the rules:

```text
Bundle ─┬─▶ the sheets, in require order
        ├─▶ Settings                   @config
        ├─▶ Exports                    every @export
        ╰─▶ Sources                    the source schema and tree
```

`Bundle` reads the entry sheet and every sheet it requires, in
[require](language/sheet.md#requires) order, parsing each one as it goes.
`Paths` finds a path written in a sheet, as [Paths](language/sheet.md#paths)
says.

`Settings` collects every [`@config`](language/config.md) and rejects unknown
names, and `Exports` every sheet's [`@export`](language/export.md). `source-id`
reaches the schema, and through it each node type, which knows the attribute
holding its nodes' IDs: where one is read (`NodeType#given_id`), written and
checked, the node type answers, not a constant.

`Sources` loads the source schema, then the source tree:

```text
@import source schema ─▶ Schema ◀── Schema#declare ◀── @source schema { ... }
@import source tree ──┬─▶ JsonText ─▶ type check ─▶ Merge, by ID ─▶ Tree
@source tree { ... } ─╯
```

It starts from the imported schema, or `Schema.empty`, and applies each
`@source schema` block through `SchemaBlocks`, which declares each attribute
with `Schema#declare` by an overload per type, as Crystal picks the method from
the type's record. Each tree file or inline JSON is a `JsonText`, which parses
it and places a JSON error at its line and column. `Tree.mismatches` checks each
text's values against the schema before the merge, so a wrong type points at its
own file or block; the merge matches items by ID only where their type declares
it. Each step, the schema then the tree, collects every error it finds and stops
the run after it (`Errors.fail`), so a broken schema never reads the tree.

`Schema` reads the JSON Schema: its node types, its marks (`$Mark`, single or in
a list), its refs (`$Ref`, with the `$type` it points at), which fields hold
children, a list of them (`NodeType#children`) or one (`NodeType#nodes`), every
field a node type declares, its defaults (filled in on load for required fields
only), the JSON types a field's `type` lists, which a rule's edit must match,
and the fields a node type requires, each with where it's declared. A block's
node types come in through `Schema#define`, every block's before any attribute,
and its attributes through `Schema#declare`. What the language refuses in a
file, an ID not a string or an untyped list of marks, it collects in
`Schema#errors`.

`Tree` keeps the JSON as read, less what each node type doesn't declare and
every `null`, and wraps each node's object in a `Node`. Nothing is copied, so
editing a node edits the JSON that's later exported. It also resolves refs: each
ref ID becomes the node it names, which `[field ...]` selectors follow
(`Node#related`), as they do into a child node, a list's items or the parent,
the shadow attribute named after its type (`Node#parent?`, unless the node's
type declares that name); a ref naming none is dropped.

A node's `Id` is given, or, where its type declares no `id` or the node lacks
one, generated, hashed from its owner's ref ID, the attribute holding it and its
index in a list: FNV-1a, finished by MurmurHash3's mix, so siblings' IDs differ
from the first digit and inspect can show them short (`Id#shown`). The
`NodeIndex` buckets given IDs only, so a `#x` that may be a generated ID's
prefix (`Id.prefix?`) narrows by node type instead.

A rule builds a child node with `Tree#build`, a list's item too, given its
block, last in `nodes`, its required defaults filled in only when `auto` builds
it, and a renewal detaches the old one, which keeps its place there, so a
replay's indexes still match. `exclude()`, `empty` or `none` removes it for good
(`Tree#remove`), dropping it from every ref naming it. A list's item takes the
next number its owner gives the list (`Node#next_number`), never one an item
took before, until the list is emptied.

`Compiler` checks every rule against the schema, `SelectorChecker` its
selectors' node types and subtype selectors, nested ones against the node type
their attribute reaches, and what each attribute holds, a value or a node, a
compound naming no type warning where it meets a value, `ValueChecker` each
declaration's values. It turns each declaration into a `Step`, placed by its
order (`Layers`, below), and sorts the steps into a `Program`:

```text
class#order { note: "sold"; }   ─▶   Step: edit note on what class#order finds, M~B+0000
```

A step edits a node's field, gives a mark (a field in the node type's `marks`,
given in the build phase), or builds, renews or clears a child node
(`Action::Child`), whose checks and run `ChildNodes` holds, for the compiler and
the program alike. A block's rule may give the node its ID, in the build phase,
so build rules find the node by it; its node type is the one the attribute holds
(`SelectorChecker#node_type_of`). A step knows whether it builds (`Step#build`),
which the order warnings read. A rule ending at a pseudo-node gives `content`,
which isn't built yet.

The sorted steps also give the order warnings (`OrderWarnings`): a rule reading
an attribute that's only given or edited after it runs, read as the selector
writes it, across a child node or a ref too (`[held[path]]`), and given by a
field, a mark or a child node's step: at the same order, one written later;
across orders, only a configure in the tier of a build that reads it. A value's
`select()` isn't read, on purpose.

### Run

`Program#run` applies the steps one by one, in order, so each sees what the
earlier ones did. It returns a `Result`: the edited tree, ready to export, and
its checks (`RunChecks`). An `auto` step has no value: it gives a node lacking
the field its default, or else asks for one, which a later `none` cancels. The
rules' errors are collected as they run; then every required attribute a node
lacks fails a build, at where it's declared, and every one an `auto` asked for,
at the `auto`. Inspect checks only the rules' errors, so it still answers a run
failing at its end, as the `required-missing` hint asks.

A list of primitives (`NodeType#items`) is a set: a step's values join it, each
kept once, a list function's step (`Action::Function`, `Step#function`) gives
what its function makes of the list (`Functions::Exclude` takes its values out),
`empty` gives `[]`, which replaces it, and `none` removes it. Several values on
any other attribute fail the run (`TooManyValuesError`), as a function's list
can't be known before it runs. Inspect lets every line since a list was last
emptied stand.

A ref's step (`Action::Ref`) asks a node function (`Functions::NodeFunction`:
`select()`, and `first()` of it, a `>` opening its selector stepping from the
rule's node) for nodes from the rule's node, and `Refs` links them, checking
their number and type, as `ChildNodes` does for child nodes. Each node keeps the
nodes its refs name and those naming it (`Node#link`), so a selector follows a
ref and `->` walks back from where it lands. At the end, each node a ref names
gets its generated ID written, as an exported ref names it.

For `inspect`, it also records every change in a `Trace`: fields edited, marks
and child nodes added and removed, each with its rule and order, its step and
its value as JSON. It keeps where each rule first ran, so a miss sorts among the
hits by when its rule ran, and a copy of the tree as it was before the run.
Other commands record nothing.

A miss judges a rule as it ran. For `--misses`, `Replay` runs the program again
on that copy and, before the first step of each rule whose match can change
during the run (it reads attributes or child nodes), records how the rule found
the nodes asked about. So an explanation always matches what the run did.

Recording every node there instead would cost rules × nodes, out of memory at
10,000 rules on 11,000 nodes.

### Write

The CLI is the last stage. It writes each export to its path under `out-dir`,
`.baked` next to the entry sheet unless a sheet's `@config` sets it, or prints
`inspect`'s answer, as text or, with `--format json`, as one document. `Exports`
keeps one entry per file, the `@export` read last winning, and where it names
the path, which a `write-failed` points at; the parser has already refused a
path leaving `out-dir`.

`CLI` takes its arguments, output streams and working folder as parameters and
returns an exit code, so specs call it directly; `cli/src/cli.cr` only starts
it.

## Pieces used across stages

### Simple selectors

A simple selector matches a node and can also say why one doesn't.
`inspect --misses` reuses them, so its answers come from the same code as
matching:

| Selector                                                         | Class                   |
| ---------------------------------------------------------------- | ----------------------- |
| `class`                                                          | `TypeSelector`          |
| `#order`                                                         | `IdSelector`            |
| `[id$="Description"]`, `[note]`                                  | `AttributeSelector`     |
| `.entity`                                                        | `ExtensionSelector`     |
| `.ui-route([path])`, `[base.entity]`, `[property-type[is-enum]]` | `AttributeNodeSelector` |

### Layers

`Layers` holds the tiers and levels, resolves an order inherited from config
down to a declaration, and turns it into a number to sort by and the name
[inspect](inspect.md) shows. A layer placed next to one that doesn't exist
becomes a warning.

### Errors

Every error is a `Bake::Error`. `SheetError` points at a file, line and column,
and a located error such as `TreeError` at a file only. Each error is its own
class holding its message, in its folder's `errors.cr`.

Its diagnostic carries a code, its section in [errors.md](language/errors.md):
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

An `Answer` holds, per node, each name with whether the node has it and one list
of lines, hits and misses, newest first. A name says whether the node's type
declares it, and each trace entry keeps what the sheet wrote for a word or a
call (`TraceEntry#written`), so text shows `--- none` or `~~~ empty` while JSON
keeps the value.

`Diagnostic` formats errors and warnings, as text or JSON. `Document` gathers
everything `--format json` or `yaml` prints, and `Yaml` writes that data as
YAML, with no library.

### Help

`Help` carries the docs for `bake help`. The Crystal macro `read_file` reads
them from `docs/` when bake compiles, so the docs stay the only copy and the
binary needs no files.

Each topic has its human doc and, where `docs/agents/` has one, an agent's
version, picked by the same detection as `--agent`, which `--human` turns off.
With no topic, people get the topic list, and agents the agents table of
`docs/README.md`, cut to the rows naming a carried doc.

`Help#convert` rewrites a doc as it prints, a pass of regular expressions over
the markdown:

| Markdown                      | For people                         | For agents               |
| ----------------------------- | ---------------------------------- | ------------------------ |
| a link to a carried doc       | the `bake help` command showing it | the same                 |
| any other link                | its text                           | its text                 |
| a table                       | realigned                          | realigned                |
| a paragraph a command widened | refilled to 80 columns             | refilled                 |
| code                          | indented                           | fenced, sheets as `bake` |
| an alert                      | marked by type                     | kept                     |
| a collapsed block             | shown open                         | kept                     |

`cli/spec/help_spec.cr` holds one sample doc and what each reader gets.

## Where things live

Each folder of `cli/src/bake/` is one namespace:

| Folder         | Holds                                                 |
| -------------- | ----------------------------------------------------- |
| `parsing/`     | the tokenizer and the parsers                         |
| `syntax/`      | what parsing produces: sheets, rules, selectors       |
| `loading/`     | Prepare's reading: sheets, paths, settings, sources   |
| `domain/`      | the schema, tree, nodes, IDs and naming               |
| `selectors/`   | simple selectors                                      |
| `functions/`   | the standard library's functions, a file each         |
| `baking/`      | the compiler, program, layers, trace and result       |
| `diagnostics/` | errors, warnings and "did you mean" hints             |
| `output/`      | styling, answers and next steps as text, JSON or YAML |

`CLI`, `Help`, `Project`, `Position` and `Error` sit at the root.
