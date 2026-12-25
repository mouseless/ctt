# Architecture

How the code in `tool/` is laid out, and the patterns it's built by. What the
language does is in [lang/](../lang/README.md), and how the command runs is in
[tool.md](tool.md).

The language grows by one more of a kind: a function, a selector, a data type,
an error. So the code is laid out as places that wait for them. This page shows
where each place is, and how a new one fills it.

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

`Project` drives the stages. Prepare gives it `prepare`, and Run gives it `run`.
The command line builds one from the entry sheet. Each spec runner builds one
per corpus case, so a test runs as a real project does.

Three decisions shape the flow:

| Decision                      | Why                                         |
| ----------------------------- | ------------------------------------------- |
| Errors come early             | Prepare checks every name, node type and    |
|                               | attribute, so Run never stops on a typo     |
| Each stage can be used alone  | a program and a tree built in memory run    |
|                               | without sheet text, as a stage's specs do   |
| Nothing streams               | a late rule can change what an early one    |
|                               | did, so Write starts after Run ends         |

## The layout

The code is five local shards, stacked. Four are the stages, and the command
line sits on top:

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
ties them together and holds no code. A utility is a shard of its own, as
`utils/wording/`. It knows nothing of the language.

Inside a shard, a folder is a namespace. There is one per concept of the
language, plus what any language's tool needs. A shard has only the folders its
stage works on, under the same names:

| Folder          | Holds                               | P | Pr | R | W | C |
| --------------- | ----------------------------------- | - | -- | - | - | - |
| `parsing/`      | the tokenizer and the parsers       | ● |    |   | ● |   |
| `syntax/`       | what parsing gives: sheets, rules   | ● | ●  | ● | ● |   |
| `diagnostics/`  | errors, warnings, next steps        | ● | ●  | ● | ● |   |
| `sheets/`       | sheets in require order, names      | ● | ●  |   | ● |   |
| `selectors/`    | simple selectors and their checks   | ● | ●  | ● |   |   |
| `functions/`    | the functions, a file each          | ● | ●  | ● |   |   |
| `declarations/` | a declaration and its values        | ● | ●  | ● |   |   |
| `attributes/`   | data types, values, marks           | ● | ●  | ● | ● |   |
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

The columns are the shards: parse, prepare, run, write and cli. `Position` and
`Error` sit at Parse's root, `Project` and `Prepare` at Prepare's, and `CLI` and
`Help` at the command line's.

So a place is a folder in a shard. `attr()` has three:

```text
tool/parse/src/ctt/functions/attr.cr      its name
tool/prepare/src/ctt/functions/attr.cr    its check, and what it gives
tool/run/src/ctt/functions/attr.cr        its result on a node
```

### A type is built up

A type is defined in the lowest stage that needs it, with only what that stage
uses. A later stage reopens it at the same path, and adds its own part:

```crystal
# parse
struct Attr < ReadingFunction
  NAME = "attr"
end

# prepare
struct Attr
  def check(call : Declarations::Value, checking : Checking) : Nil
  def given(call : Declarations::Value, checking : Checking) : Given?
end

# run
struct Attr
  def evaluate(call : Declarations::Value, context : Context) : Result
end
```

So a type keeps one name and one path wherever it's read:

```text
                   parse        prepare         run             write
a type selector    as written                   matches a node
a function         its name     check, given    evaluate
a value                         form, check     evaluate
a declaration                   order, values   runs on a node
a node                          ID, children    edit, attach    found by ref ID
a result                                        trees, checks   inspect, export
```

### Up only through an interface

A lower shard never names a later one. Where it has to carry what a later stage
defines, it declares an empty module or abstract defs. The later stage fills
them:

```crystal
# parse: a diagnostic's hint is a next step
module NextStep; end

# run: the question a hint stands for
record Question, rule_kind : String, selector : String, ... do
  include NextStep
end
```

The binary is one program, so the compiler doesn't refuse a lower shard that
names a later one. Each shard's own specs do. They build and run without the
shards above.

## The patterns

A place is filled by one of a few patterns. They're the same in every stage.

### The kind does the work

Where the things of one family differ, each is a type of its own. It answers for
itself:

```crystal
abstract struct DataType
  abstract def takes?(value : Trees::Value?) : Bool
end

struct BooleanType < DataType
  def takes?(value : Trees::Value?) : Bool
    value.try(&.raw).is_a?(Bool)
  end
end
```

What uses a data type calls it, and never asks which one it is:

```crystal
types.any?(&.takes?(value))
```

So a new kind is a new type, and what uses the family doesn't change. The
families built this way:

| Family            | Its kinds                          | Each answers        |
| ----------------- | ---------------------------------- | ------------------- |
| a simple selector | type, ID, attribute, `:has()` ...  | does it match, and  |
|                   |                                    | why not             |
| a function        | `attr()`, `select()`, `sort()` ... | its check, result   |
| a data type       | string, number, enum, union ...    | what it takes       |
| a value's form    | literal, call, block, `auto` ...   | its value on a node |
| a declaration     | value, child node, ref, map ...    | its run on a node   |
| a tree's name     | source, target                     | where the two trees |
|                   |                                    | differ              |
| a union's kind    | value, extension, mixed            | what it makes of    |
|                   |                                    | its attribute       |
| a tree text       | JSON                               | its text as a value |
| a schema reader   | JSON Schema                        | its file as a block |

One class may work over a whole family, as `SelectorChecker` does over the
simple selectors. It takes each kind by an overload, and doesn't ask the type:

```crystal
private def value_error(node_type, simple_selector : RelSelector, on)
private def value_error(node_type, simple_selector : AttributeSelector, on)
```

### A word maps to its reader

Where a word in a text picks what happens, a table maps the word to what reads
or runs it:

```crystal
FUNCTIONS = {
  Append::NAME => Append.new.as(Function),
  Attr::NAME   => Attr.new.as(Function),
  ...
}
```

An at-rule maps to its parser the same way, a type word to its reader, and a
command to its run. So a new word adds a line, not a branch.

### Many forms in, one form on

Where one thing can be written several ways, each way has a reader. Every reader
gives the same record, and what comes after works on the record alone:

```text
schema.json ───────────▶ JsonSchema ─╮
@source schema { ... } ─▶ parser ────┴─▶ SchemaBlock ─▶ each schema check, once

tree.json ─────────────▶ JsonText ───╮
@source tree { ... } ──▶ JsonText ───┴─▶ Value ───────▶ each tree check, once
```

So a file and a block are judged alike, and a new format is one more reader.
Two more of the kind:

- A nested rule becomes a flat rule in Parse, so nothing after knows nesting.
- A hash of child nodes is a list inside a run, each key the node's ID. Only the
  export turns it back.

It works the other way at the end. An answer is records, and each output format
renders them:

```text
                         ╭─▶ AnswerText ─▶ text
Explainer ─▶ records ────┤
                         ╰─▶ AnswerJson ─▶ JSON
```

### One walk hands out

Where several parts need the same things, one walk finds them and hands them
out. The parts don't walk on their own:

```crystal
node.held(attribute_key).each { |item| ... }
```

`Node#held` gives what a node holds in an attribute as one list of items. Its
caller doesn't know how the node keeps them. The walks built this way:

| The walk            | Hands out                       | To                   |
| ------------------- | ------------------------------- | -------------------- |
| `Schema#held_items` | each item of a tree text, with  | the checks, the      |
|                     | its node type, key and place    | merge, the reader    |
| `Node#held`         | each item a node holds          | `select()`, a        |
|                     |                                 | place's keys         |
| `Search`            | the nodes a selector finds      | a rule, `select()`,  |
|                     |                                 | an inspection        |
| `Automaton`         | the target selectors that match | the target's walk    |
|                     | a node being built              |                      |

### Data until the end

Below Write, a diagnostic, a hint and an answer are data. Write makes their
text, once:

```text
Run:    Question(rule_kind: "source", selector: "class#order")
Write:  cttt inspect source 'class#order'
```

So text and JSON carry the same, and a hint is a question, never a command line,
until it's printed.

### Collect, then stop

A step collects every error it finds, and the run stops after the step:

```text
schemas ─▶ stop? ─▶ trees ─▶ stop? ─▶ rules ─▶ stop? ─▶ Run ─▶ its checks
```

So one run reports every mistake of a step, and no step works on what an earlier
one refused. A stage that fails still carries the warnings found before it.

## What a new one fills

| A new ...       | Goes in                       | Brings                     |
| --------------- | ----------------------------- | -------------------------- |
| function        | `functions/`, in three shards | its name; its check and    |
|                 |                               | what it gives; its result  |
| simple selector | `selectors/`, in three shards | itself as written; its     |
|                 |                               | check; its matching        |
| data type       | `attributes/`, in Prepare     | what it takes, and its     |
|                 |                               | empty value                |
| value's form    | `declarations/values/`        | its check; its value       |
| declaration     | its concept's folder          | its checker; its `run`     |
| at-rule         | `parsing/`                    | a parser of its own        |
| schema format   | `imports/`, in Prepare        | a reader giving a          |
|                 |                               | `SchemaBlock`              |
| tree format     | `imports/`, in Prepare        | a `TreeText` giving a      |
|                 |                               | `Value`                    |
| error           | its concept's folder, in the  | a line by an error macro   |
|                 | stage that raises it          |                            |
| command         | `cli/`                        | a line in the commands'    |
|                 |                               | table                      |
| output format   | `output/`, in Write           | a class rendering the      |
|                 |                               | records                    |
| utility         | `utils/`                      | a shard                    |

An error is one line, and its code is its name, `append-on-single`:

```crystal
sheet_error AppendOnSingleError < CallFailedError, attribute : String,
  message: "'append()' adds items to a list, and '#{attribute}' isn't one"
```

A new one that needs a change outside its place shows that a place is missing.
The place is made first, by a refactor. The new one then fills it.

## The stages

### Parse

A tokenizer turns a sheet into tokens, and parsers turn the tokens into a
`Sheet`: at-rules holding rules, selectors and declarations. Parse knows the
language's words and nothing of a run. It has no schema, no tree and no disk.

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

Nesting ends with parsing. The parsers return a flat list of rules, one per rule
written. A node's `{ ... }` is a rule of its own, on the node its attribute
holds:

```text
class {                             class { rank: 1; ui-route: {}; note: "y"; }
  rank: 1;                          class::ui-route > * { path: "x"; }
  ui-route: { path: "x"; }    ─▶    class > method { dangerous: true; }
  > method { dangerous: true; }
  note: "y";
}
```

Parsing recovers from a syntax error and goes on.

The diagnostics start here, as every stage reports through them: a position, an
error that holds its diagnostic, and the error macros. Each later stage adds the
errors it alone raises.

### Prepare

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

A schema file's reader builds the records the parser gives for a block. Every
file of a list or glob, and every block, is a `SchemaReader`, read in require
order. `SchemaBlocks` declares them all, so they merge by key, the later one
winning. Only `JsonSchema` knows JSON Schema.

`InlineTypes.flatten` hoists a type written inside another to the top level,
named `outer--inner`, as a file's nested `$def` already is. After every type is
defined, `InlineTypes#named` gives a short name its full one: the nearest
holder's inline type first, by a set lookup, else the name as written.

`ShortNames` rewrites the rules once, before `SelectorChecker`: each type
selector, item and value type, after the types named before it. So the checks
and the run see full names only. An inspection's selector goes through it too,
so `inspect` reads a short name as a rule does.

A tree text is read into one `Value`. The checks, the placing and the merge work
on values, so none knows the format. Each text is checked against the schema
before the merge, so an error points at its own file or block.

A check gives an error a `Place`: the object holding it and the keys after. The
text finds its line and column only then. `JsonPlaces` reads the text again
with a pull parser, so a load with no error never pays for it. The merged value
is checked again for duplicate IDs, each placed in the last text holding it.

The merge matches list items by type and ID through an index, and a hash's
entries and a single child node by type; another type takes the place whole.
The target loads the same way as the source.

A `TreeReader` reads the merged value into `Node`s once, and nothing keeps the
value after. A node holds each attribute once, in `NodeValues`, by its place in
the node type, so a lookup compares numbers, not names:

```crystal
alias NodeValue = Trees::Value | Node | Items | Refs
```

| Shape   | Holds                                                    |
| ------- | -------------------------------------------------------- |
| `Value` | a single value, JSON's null apart from none              |
| `Node`  | a single child node                                      |
| `Items` | a list or a hash, of values, child nodes or both         |
| `Refs`  | the nodes a ref points at                                |

So a rule's edit is the edit, and the export writes from the nodes. A list's
behaviour, as a sort or an entry's rewrite, is written once, on `Items`.

A node type holds an `Attribute` per key: its attribute type, its collection,
its data type, its default and whether it's required. A union and an enum are
data types, as a primitive is. A union may hold a node type, and its `UnionKind`
says what that makes of the attribute.

`any` is a data type too: the union of `string`, `number`, `boolean` and `json`.

An attribute holding nodes holds the node types it lists, or, as `node`, every
one. `SchemaBlocks` defines the node types of every block and file before it
declares an attribute, so the set `node` holds is closed once every sheet is
read:

```text
every SchemaBlock ─▶ define its node types, families ─▶ declare the attributes
                                                        node ─▶ every node type
                                                        family ─▶ its members
```

A family is a set of node types, its members, and holds no attributes. Between
the two passes, `Schema#join_families` gives each member the IDs of its
families, a family's own families included. `*NAME` and `:*NAME` match by
`NodeType#member_of?`, a set lookup.

An attribute typed with a family holds a `FamilyMember`, the third
`NodesMember` beside `NodeMember` and `node`'s `EveryNodeMember`. So the checks,
the run and the exports read it through `attribute.union`, as the other two.

`Compiler` checks every rule against the schema. It turns each written
declaration into a `Declaration`, placed by its order:

```text
class#order { note: "sold"; }   ─▶   Declaration: edit note on what class#order finds, M~B+0000
```

It compiles each tree's rules apart: the source's, and the target's map and
target rules. The latter's selectors are checked on the target schema, and their
calls on the source's.

A declaration's values are compiled once, a form each. A call says what it gives
as it's checked: its `Given`, which is nodes, values or either. Each checker
judges the `Given` against what its attribute takes.

### Run

Run applies the source's declarations to the source, then the target's to the
target. It gives a `Result`: the trees and its checks. Each declaration gets its
`run` here, and each simple selector its matching.

The source's declarations run in order, each over all its hits. A search steps
through a selector from the left, from where it starts. So `>` reads only
children and never the subtree.

The target is walked depth first, node by node. Entering a node:

1. its build declarations run
2. its required children are built on the source its map rules gave
3. each child's subtree is built
4. the node's configure declarations run

One automaton matches every target selector top-down on that walk. A node's
state holds the selector prefixes that match at it, and those open below it.
It's built from its parent's by testing only the compound each prefix waits for.
So no selector reads back up the tree, but for one test.

That test is an `:is()` or `:not()` on a target. `TargetReads` marks each one in
a target or map rule's selector as the target's; `:source-is()` and its kin stay
unmarked and read the source.

A marked one's `match_node` is the target node itself. So its paths walk the
node's built owners, as a source `:is()` walks the source's.

Item tests in a pseudo-node's parentheses read values, so they stay unmarked.

Each compound on that path still reads its own way: a type the target node's,
the rest its source.

The walk keeps the situation of each built node on its path: its type, its
source, its automaton state, the renew below which earlier rules are off, and
the custom attributes it inherits. A built node that repeats an ancestor's stops
its path as a circle. One deeper than the limit stops the build.

A map declaration ties the target to the source. It attaches what its `select()`
reaches to a target attribute, an `Attachment` each:

```text
source                                   target
class#order  ◀─ anchor ─  Attachment  ─▶  page::sections
                                           ╰─▶ a build declaration builds a
                                               section on it
```

A build declaration builds a node per node attachment, and a value's attachment
fills a list. On the target, a selector's simple selectors match the anchor,
except type, root and item. A call reads from the anchor too.

A declaration on a mixed union is split in two that share a slot on the node. A
build takes the slot, or gives a node or a mark. A configure gives the value,
and runs only if its own build still holds the slot.

The run collects the rules' errors as they come, and its checks at its end. For
an inspection it also records a history: a line per change, with its rule,
order, value and action. Other runs record nothing.

### Write

Write turns a result into what is shown or saved, and touches nothing itself.

The export tree is the tree as the run left it, with a hash of child nodes
turned back into an object keyed by ID. Its generated IDs are worked out again
from the nodes' places in it.

A question is what `cttt inspect` asks. An inspection finds the nodes the
question names, and hands them to an explainer. The explainer answers as
records.

For misses, a replay runs the program again on a copy of the tree from before
the run. As each rule runs, it snapshots why the rule missed, only on the nodes
asked about. So a miss judges a rule as it ran, without recording every rule on
every node.

Map and target misses need no replay. Their selectors read the source, final
before the target pass, and the target node's path, fixed once built.

The result keeps only the trees, the history, the replay and the checks.

### The command line

`cli/` is everything that touches the outside: arguments, options, the
environment, the streams and the files.

It writes each export into a file beside its own, then renames it over. So a
failed write leaves the last good one. With `--format`, it wraps a run's files,
diagnostics and answers in one document, as JSON or YAML.

Help compiles the docs into the binary, so they stay the only copy.

`CLI` takes its arguments, streams and working folder as parameters, and returns
an exit code. So specs call it directly, and `tool/cttt.cr` only starts it.
