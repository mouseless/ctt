# Architecture

How the `cttt` command in `tool/` is built. What the language does is in
[lang/](../lang/README.md), and how the command runs is in [tool.md](tool.md).
This page is about the code's shape and the decisions behind it.

It applies the sheets' rules to a JSON tree and writes JSON:

```text
sheets ───────┬─▶ cttt ─▶ .ctt/*.json, each export
source tree ──┤
target tree ──╯
```

## The shape

The code is five local shards, stacked. Four are the stages a run goes through,
and the command line sits on top:

```text
tool/
  cttt.cr     starts the binary
  cli/        the command line: arguments, streams, files, help
  write/      a result into what is shown or saved
  run/        the rules onto the trees
  prepare/    sheets, schemas and trees into a program
  parse/      a sheet's text into syntax
  utils/      utilities beside the stages, a shard each
```

Each shard names only the one below it, by `path:` in its `shard.yml`. `tool/`
ties them together as a solution does its projects, and holds no code. Its
`shard.yml` carries the version and the binary's target, and names `cli/`.

A utility sits beside the stack, in `utils/`. Wording, in `utils/wording/`,
converts a text word by word. It's a shard as a stage is, with its own
`shard.yml`, `src/` and `spec/`, but it knows nothing of the language. The
stage that needs it names it by `path:`. Its unit specs hold its details.

Three rules keep this shape.

**The same folders in every shard.** A folder is a namespace, one per concept of
the [language](../lang/README.md), plus what any language's tool needs. A shard
has only the folders its stage works on, under the same names. So a type keeps
one name and one path wherever it's read.

**A type is built up.** It's defined in the lowest stage that needs it, with
only what that stage uses. A later stage reopens it at the same path to add its
own part:

```text
                   parse        prepare         run             write
a type selector    as written                   matches a node
a function         its name     check, given    evaluate
a value                         form, check     evaluate
a declaration                   order, values   runs on a node
a node                          ID, children    edit, attach    found by ref ID
a result                                        trees, checks   inspect, export
```

**Up only through an interface.** A lower shard never names a later one. Where
it has to carry what a later stage defines, it declares an empty module or
abstract defs that the later stage implements. For example, a diagnostic's hint
is a `NextStep`, a module Parse declares. The question it stands for is defined
two stages up.

The binary is one program, so the compiler alone doesn't refuse a lower shard
that names a later one. Each shard's own specs do, as they build and run without
the shards above. Parse, Prepare and Run each drive the corpus as far as their
stage goes. Write holds the corpus runner, and the command line its own specs.

## The flow

Every run goes through the four stages, in order:

```text
sheets ─▶ Parse ─▶ Prepare ─┬─▶ Program ─┬─▶ Run ─▶ Result ─▶ Write ─▶ cli
                            ╰─▶ Trees ───╯
```

| Stage   | Takes                 | Gives                    | Touches        |
| ------- | --------------------- | ------------------------ | -------------- |
| Parse   | a sheet's text        | its syntax               | nothing        |
| Prepare | the entry sheet       | a program and both trees | disk, to read  |
| Run     | the program and trees | a result                 | nothing        |
| Write   | the result            | export trees, answers    | nothing        |
| cli     | the arguments         | files, text, an exit     | disk, streams  |
|         |                       | code                     |                |

**Errors come early.** Prepare checks every name, node type, attribute and tier,
so Run never stops halfway on a typo. A stage that fails still carries the
warnings found before it, so both get reported.

**Each stage can be used alone.** A program and a tree built in memory run
without sheet text. A test or another tool drives the stages that way, and a
shard's specs need nothing above it.

**Nothing streams.** A late rule can change what an early one did, so nothing is
final until Run ends. Write starts after it.

`Project` drives the stages, and it's built up like any type. Prepare gives it
`prepare`, and Run gives it `run`. The command line builds one from the entry
sheet. Each spec runner builds one per corpus case, so tests run exactly like
real projects.

## Parse

A tokenizer turns a sheet into tokens, and parsers turn the tokens into a
`Sheet`: at-rules holding rules, selectors and declarations.

Parse knows the language's words and nothing of a run. It knows a selector as
written, a function by its name, and the type names a schema block may use. It
has no schema, no tree and no disk.

Nesting ends with parsing. The parsers return a flat list of rules, one per rule
written. A nested rule's selectors are joined to its parent's, so nothing after
Parse knows about nesting. A node's `{ ... }` is a rule of its own on the node
its attribute holds:

```text
class {                             class { rank: 1; ui-route: {}; note: "y"; }
  rank: 1;                          class::ui-route > * { path: "x"; }
  ui-route: { path: "x"; }    ─▶    class > method { dangerous: true; }
  > method { dangerous: true; }
  note: "y";
}
```

The grammar, [cttl.ebnf.md](../lang/cttl.ebnf.md), decides where each
nonterminal lives, counted over the whole grammar:

| A nonterminal ...                  | Becomes                            |
| ---------------------------------- | ---------------------------------- |
| that is an at-rule                 | a parser of its own                |
| read by two or more railroads, and | a parser of its own                |
| more than tokens                   |                                    |
| of tokens only, read by several    | a method of `TokenNonterminals`,   |
| parsers                            | which they include                 |
| any other                          | a method of the parser reading it  |

Where a parser picks what to read by a word, a table maps the word to its
reader. So a new type word or at-rule adds an entry, not a branch. Parsing
recovers from a syntax error and goes on, so one run reports every mistake.

`json(` starts a token of its own, unless a call follows it. The tokenizer takes
everything up to its own `)` as one `Json` token, past any `)` in a string. The
value parser hands that text to Crystal's JSON parser. It checks the text and
writes it compact. A call inside, as in `json(attr(data))`, is tokens as any
call's.

The diagnostics start here, as every stage reports through them. They're a
position, an error that holds its diagnostic, and the error macros. Each later
stage adds the errors it alone raises.

## Prepare

Prepare reads what the sheets name, checks it, and compiles the rules. It is the
only stage that reads the disk:

```text
Bundle ─┬─▶ the sheets, in require order
        ├─▶ Settings                   @config
        ├─▶ Exports                    every @export
        ╰─▶ TreeInputs                 each tree's schema and tree

@import source schema ──▶ JsonSchema ──▶ SchemaBlock ─╮
@source schema { ... } ─▶ parser ──────▶ SchemaBlock ─┴─▶ SchemaBlocks ─▶ Schema
@import source tree ───▶ JsonText ──▶ Value ─┬─▶ check ─▶ merge, by ID ─▶ Tree
@source tree { ... } ──▶ JsonText ──▶ Value ─╯
```

A schema file comes in the way a schema block does. Its reader builds the
records the parser gives for a block: a `SchemaBlock` of attributes and node
types. `SchemaBlocks` declares them all, the file first. So each schema check is
written once, and a file and a block judge alike.

The records may hold what only some forms can say, such as a required list or
a stored key. They never hold a form's own text or rules. A file's records sit
on line 0, so a diagnostic names the file alone.

Only `JsonSchema` knows JSON Schema. Another schema format would be another
reader beside it.

A tree text comes in the same way. Its `TreeText` reads it into one `Value`,
whatever its format: `JsonText` for JSON. The checks, the placing, the merge
and the nodes all work on values, so none knows the format.

They walk a value one way, the schema's. `Schema#held_items` hands out each
item an attribute holds, with its own node type, its key and its place. It
alone reads `"$type"`. So a union's item is checked, merged, placed and read as
its own type.

A node holds an attribute in one of four shapes: a `Value`, a child `Node`,
`Items` or `Refs`. `Node#held` reads any of them as one list of items, in order.
Each shape lists its own items, so a reader of the items never asks which shape
it got. A map's `select` attaches what an attribute holds this way, as do a
content place's keys.

Each loading step, the schema then the tree, collects every error it finds. It
stops the run after it, so a broken schema never reads the tree. Each tree text
is checked against the schema before the merge, so an error points at its own
file or block.

A `RefFrame` reads each text's refs as the text alone gives them, before the
merge. It works out each node's ref ID as if the text were the whole tree. Once
the merged tree is built, it rewrites them to the nodes' ref IDs there. The
links resolve again only if a ref changed.

So a placed file keeps its refs, and a ref to a generated ID never reaches into
another file.

The target loads the same way as the source. Where the two trees differ, a
`TreeName` decides, and its `Source` and `Target` each answer. Each tree and
node holds its `TreeName`. The rest asks it instead of branching on the tree.

A node type holds an `Attribute` per key, as the language has it. It holds the
attribute type, the collection, the data type, the default and whether it's
required. Checks and the run fetch the attribute once and ask it.

A relation is a ref attribute that also holds its role and its way back. Once
the file and every block are read, each relation declares those on its far
type, so the far end holds them as attributes of its own.

`Schema` alone says whether a value fits a data type, so the tree's checks and
the rules' agree.

A union and an enum are data types, as a primitive is. An attribute still holds
one data type:

- An `EnumType` holds its names. Two enums listing the same names in order are
  equal.
- A `UnionType` holds its types. A check on it asks each of them. It may hold
  a node type, as `string | child`, and its `UnionKind` says what that makes
  it: `Value` with no node type, its types all marks or none, `Extension`
  with node types alone, and `Mixed` with both, or with a mark beside a
  value, as `mark | string`. The attribute's type follows its kind, so a
  union of node types alone is a node attribute.

A check asks the data type what it takes, compares or holds. It never asks the
type's name, so a new data type needs no new branch in the checks.

A `TreeReader` reads the merged value into `Node`s once, and nothing keeps it
after. A node holds each attribute once: a `Value`, its child nodes, or a ref's
target nodes. So a rule's edit is the edit, and the export writes JSON from the
nodes. A ref's IDs are worked out from its targets when read. The root is a node
of its own, outside the node list.

A `Value` holds JSON's null apart from none:

- On a `json` attribute, a tree's `null` reads as JSON's null, in its items too.
  The node holds it, and the export writes it back.
- On any other attribute, a `null` reads as none, as if it were left out.

A rule gives JSON's null with `json(null)`, and none with `none`.

A hash of child nodes is the one exception to "as read". Inside a run it's a
list, with each key as the node's ID. Only the export turns it back.

`Compiler` checks every rule against the schema. It turns each written
declaration into a `Declaration`, placed by its order, then by where it's
written.

It compiles each tree's rules apart: the source's, and the target's map and
target rules. The latter's selectors are checked on the target schema, and their
calls on the source's:

```text
class#order { note: "sold"; }   ─▶   Declaration: edit note on what class#order finds, M~B+0000
```

A declaration here is only its order and its value. What it does to a node is
Run's part.

A call says what it gives as the rules are checked: its `Given`,
which is nodes, values, or either. Each checker judges the `Given` against what
the attribute takes. So a node where data goes fails the same way, whichever
call gave it.

## Run

Run applies the source's declarations to the source, then the target's to the
target. It gives a `Result`: the trees and its checks. Each declaration gets its
`run` here. It edits a value, gives a mark, builds a child node, or links refs.

A selector's simple selectors get their matching here. They can also say why a
node doesn't match, so a miss is explained by the code that matches.

A selector's end reaches nodes, an attribute's values or a hash's entries. They
are found from where the call stands, stepping from the left. So `>` reads only
children and never the subtree. One search serves a rule's candidates, a call's
`select()` and an inspection's nodes alike.

The source's declarations run in order, each over all its hits. The target is
walked depth first, node by node. Entering a node:

1. its build declarations run
2. its required children are built on the source its map rules gave
3. each child's subtree is built
4. the node's configure declarations run

A block that renews a child stamps it with its declaration's place in the run
order. On that child and below it, the walk skips every target rule placed
before it. So a later tier's renewal drops what an earlier tier's rules give the
child, as on the source, though those rules reach the child after its parent.

One automaton matches every target selector top-down on that walk. A node's
state holds the selector prefixes that match at it, and those open below it.
It's built from its parent's by testing only the compound each prefix waits for.
So no selector reads back up the tree.

The walk keeps the situation of each built node on its path: its type, its
source, its automaton state, the renew below which rules are off, and the custom
attributes it inherits.

A built node that repeats an ancestor's would build the same without end. So its
path stops there as a circle. A built node deeper than the limit stops the whole
target build.

A map declaration attaches what its `select()` reaches to a target attribute: a
node, a value or a hash's entry. Each is an `Attachment` that holds its anchor,
the source node, and a value's or entry's attribute, place and value.

A build declaration builds a node per node attachment, and the node then holds
it. A value's attachment fills a list of its type. On the target, a selector's
simple selectors match the anchor, except type, root and item. A call reads from
the anchor too.

Prepare compiles each declaration's values once, a form each: a literal, a call
bound to its function, a `json()` around a call, an entry, a block, `auto`,
`empty` or `none`. A call evaluates to nodes, a value, or the error that stopped
it.

A call is read on each node as earlier declarations left it. Each form gives a
value declaration its value its own way.

A declaration on a `Mixed` union is split in two, sharing a slot on the node:

- a build, a `ValueSlotDeclaration`, that takes the slot, or gives a node or a
  mark
- a configure, a `ValueDeclaration`, that gives the value

The build's winner decides which runs: a configure runs only if its own build
still holds the slot, so a later node or none drops an earlier value. A call
that may give either runs in both, and a mark it gives in the build holds until
its configure gives something else. A list is split per item, each in its
place.

The run collects the rules' errors as they come, and the checks at its end:

- each rule hit a node
- every required attribute has a value
- every value's attachment, and every `auto` a map rule asked for, is filled
- every building declaration on the target built on some node, as the target
  builds nothing without a source

For an inspection, the run also records a history: a line per change, with its
rule, order, value and action. Other runs record nothing.

## Write

Write turns a result into what is shown or saved, and touches nothing itself.

The export tree is the tree as the run left it, with a hash of child nodes
turned back into an object keyed by ID. Its generated IDs are worked out again
from the nodes' places in it, not taken from the run. So an export reads back
the same after a removal shifted a node.

A question is what `cttt inspect` asks: a rule kind, a selector and its flags,
`--id` and `--misses`. An inspection answers one on a result. It finds the nodes
the question names, by selector, ref ID or a rule's location. Then it hands them
to an explainer.

The result keeps only the trees, the history, the replay and the checks.

Inspect's answers keep data and text apart. An explainer answers as records.
One class renders them as text and another as JSON, so both carry the same data.
Diagnostics get their text here too, and a hint gets its wording. Below this
stage a hint is data, a question, never a command. The command line adds the
entry sheet and any `--lib` it was given, so a hint runs as printed.

For misses, a replay runs the program again on a copy of the tree from before
the run. As each rule runs, it snapshots why the rule missed, only on the nodes
asked about. So a miss judges a rule as it ran, without recording every rule on
every node. That ran out of memory at 10,000 rules on 11,000 nodes.

Map and target misses need no replay. Their selectors read the source, which is
final before the target pass starts. They also read the target node's path,
fixed once it's built. So the finished tree judges them as they ran. Each traced
rule keeps its kind, so an answer weighs only the rules of its own.

A hash's entry has no node. A selector that ends on a key names the entry's
node, its hash and its key. The answer reads the entry's history out of the
hash's. Inspect checks only the rules' errors, so it still answers a run that
fails at its end.

## The command line

`cli/` is everything that touches the outside: arguments, options, the
environment, the streams and the files. A table maps each command's name to its
run, as a parser's word maps to its reader.

It writes each export into a file beside its own, then renames it over. So a
failed write leaves the last good one. With `--format`, it wraps a run's files,
diagnostics and answers in one document, as JSON or YAML.

Help compiles the docs into the binary, so they stay the only copy and the
binary needs no files. It converts the markdown as it prints, for people or for
agents.

`CLI` takes its arguments, streams and working folder as parameters, and
returns an exit code. So specs call it directly. `tool/cttt.cr` only starts it.

## Where things live

Each folder is one namespace, and sits in every shard that has a part of it:

| Folder          | Holds                               | P | Pr | R | W | C |
| --------------- | ----------------------------------- | - | -- | - | - | - |
| `parsing/`      | the tokenizer and the parsers       | ● |    |   | ● |   |
| `syntax/`       | what parsing gives: sheets, rules   | ● | ●  | ● | ● |   |
| `diagnostics/`  | errors, warnings, next steps        | ● | ●  | ● | ● |   |
| `sheets/`       | sheets in require order, names      | ● | ●  | ● | ● |   |
| `selectors/`    | simple selectors and their checks   | ● | ●  | ● |   |   |
| `functions/`    | the functions, a file each          | ● | ●  | ● |   |   |
| `declarations/` | a declaration and its values        | ● | ●  | ● |   |   |
| `attributes/`   | values, marks, custom attributes    |   | ●  | ● |   |   |
| `schemas/`      | the schema, node types, its blocks  | ● | ●  |   |   |   |
| `layers/`       | orders and the order warnings       | ● | ●  |   |   |   |
| `trees/`        | trees, names, nodes, IDs, merges    | ● | ●  | ● | ● |   |
| `config/`       | settings                            |   | ●  |   |   |   |
| `imports/`      | schemas and trees, read and placed  |   | ●  |   |   |   |
| `extensions/`   | child nodes                         |   | ●  | ● |   |   |
| `cross_links/`  | references                          |   | ●  | ● |   |   |
| `collections/`  | a hash's entries                    |   | ●  | ● |   |   |
| `rules/`        | which rules hit; the map rules      |   | ●  | ● |   |   |
| `transforming/` | compiler, program, run, result      |   | ●  | ● | ● |   |
| `exports/`      | the export plan, the tree written   |   | ●  |   | ● |   |
| `output/`       | answers and diagnostics as text     |   |    |   | ● | ● |
| `cli/`          | options, arguments, commands        |   |    |   |   | ● |

The columns are the shards: parse, prepare, run, write and cli. A mark low in a
row is often small. Parse has a function's name. Run's `diagnostics/` has the
question an error's hint is made of, and the depth limit's error.

`Position` and `Error` sit at Parse's root, and `Project` and `Prepare` at
Prepare's. `CLI` and `Help` sit at the command line's root. The extensions to
`String` and `Path` sit where they're first used.
