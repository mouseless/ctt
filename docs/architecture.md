# Architecture

How the `cttt` command in `tool/` is built. What the language does is in
[lang/](../lang/README.md), how the command runs in [cli.md](cli.md); this page
is about the code's shape and the decisions behind it.

cttt applies the sheets' rules to a JSON tree and writes JSON:

```text
sheets ───────┬─▶ cttt ─▶ .ctt/source.json
source tree ──╯
```

The code builds a sheet's source side. The target side parses, warns that it
isn't supported yet, and is skipped.

## The four stages

Every run goes through four stages, in order:

```text
sheets ─▶ Parse ─▶ Prepare ─┬─▶ Program ─┬─▶ Run ─▶ Result ─▶ Write
                            ╰─▶ Tree ────╯
```

| Stage   | What it does                                   | Touches      |
| ------- | ---------------------------------------------- | ------------ |
| Parse   | turns each sheet's text into a syntax tree     | nothing      |
| Prepare | reads everything the sheets name and checks it | disk         |
| Run     | applies the rules to the tree                  | nothing      |
| Write   | writes the exports, or answers `inspect`       | disk, stdout |

**Errors come early.** Prepare checks every name, node type, attribute and
tier, so Run never stops halfway on a typo. A stage that fails still carries the
warnings found before it, in its `Errors`, so the CLI reports both.

**Each stage can be used alone.** A `Program` and a `Tree` built in memory run
without sheet text: a test or another tool drives cttt that way.

**Nothing streams.** A late rule can change what an early one did, so nothing is
final until Run ends; Write starts after it.

`Project` drives the stages. The CLI builds one from the entry sheet, and the
spec runner one per corpus case, so tests run exactly like real projects:

```text
main.ctts ─▶ Bundle ─┬─▶ Settings ──┬─▶ Compiler ─▶ Program ─┬─▶ Result ─▶ CLI
                     ├──────────────┤                        │
                     ├─▶ Sources ─┬─╯                        │
                     │            ╰─▶ Tree ──────────────────╯
                     ╰─▶ Exports
```

## Parse

A tokenizer turns a sheet into tokens, and parsers turn the tokens into a
`Sheet`: at-rules holding rules, selectors and declarations.

Nesting ends with parsing. The parsers return a flat list of rules, one per rule
written, a nested rule's selectors joined to its parent's, so nothing after
Parse knows about nesting. A node's `{ ... }` is a rule of its own on the node
its attribute holds. A rule keeps all its declarations, each counting where it's
written, and one holding only nested rules is marked so:

```text
class {                             class { rank: 1; ui-route: {}; note: "y"; }
  rank: 1;                          class::ui-route > * { path: "x"; }
  ui-route: { path: "x"; }    ─▶    class > method { dangerous: true; }
  > method { dangerous: true; }
  note: "y";
}
```

The grammar, [cttl.ebnf.md](../lang/cttl.ebnf.md), decides where each
nonterminal lives, counted over the whole grammar, built or not:

| A nonterminal ...                  | Becomes                            |
| ---------------------------------- | ---------------------------------- |
| that is an at-rule                 | a parser of its own                |
| read by two or more railroads, and | a parser of its own                |
| more than tokens                   |                                    |
| of tokens only, read by several    | a method of `TokenNonterminals`,   |
| parsers                            | which they include                 |
| any other                          | a method of the parser reading it  |

So a parser exists because the sheet or another parser calls it, and its parts
move out only when the grammar gives them a second reader. The grammar's tokens
a parser expects, `NAME`, `NUMBER` and `STRING`, come from `TokenParser`. The
parsers share one cursor and find each other through `ParserRegistry`. Where a
parser picks what to read by a word, a table maps the word to its reader, so a
new type word or at-rule adds an entry, not a branch. `@import` and `@export`
share their trees' shape, which the grammar can't name as one rule, through
`TreesParser`, each handing it what a tree holds as a block.

Parsing recovers from a syntax error and goes on, so one run reports every
mistake.

## Prepare

Prepare reads what the sheets name and compiles the rules:

```text
Bundle ─┬─▶ the sheets, in require order
        ├─▶ Settings                   @config
        ├─▶ Exports                    every @export
        ╰─▶ Sources                    the source schema and tree

@import source schema ─▶ Schema ◀── @source schema { ... }
@import source tree ──┬─▶ check ─▶ merge, by ID ─▶ Tree
@source tree { ... } ─╯
```

Each loading step, the schema then the tree, collects every error it finds and
stops the run after it, so a broken schema never reads the tree. Each tree text
is checked against the schema before the merge, so an error points at its own
file or block. An import's placement block shapes each file into tree JSON
first, keyed by what its glob's wildcards matched, so a placed file is checked
and merged as any tree file.

A node type holds an `Attribute` per key, as the language has it: its
attribute type (a data type, a mark, a node type or a ref), its collection
(single, a list or a hash), its data types, default and whether it's required.
Checks and the run fetch the attribute once and ask it, never the node type
field by field, and the run picks the code applying a step by its attribute
type.

`Schema` alone says whether a JSON value fits a data type, a whole number
fitting `number` and `integer` alike, so the tree's checks and the rules' agree;
a schema file's defaults pass the tree's check as the file loads, and trees are
checked for duplicate IDs again after each merge.

`Tree` keeps the JSON as read and wraps each node's object in a `Node`. Nothing
is copied, so editing a node edits the JSON that Write exports. The node type,
not a constant, knows which attribute holds a node's ID, as `source-id` may
name any.

The root is a node of its own, built from the tree's top object and owning the
top-level nodes, but outside the node list: selectors match it and rules write
its attributes.

A hash of child nodes is the one exception: inside the run it's a list, each
key the node's ID, so selectors, IDs and child steps treat it as any list, and
only the export turns it back into an object keyed by ID. A hash of values or
marks stays an object throughout.

`Compiler` checks every rule against the schema and turns each declaration into
a `Step`, placed by its order, then by where it's written, its at-rule's block
first, then its line, and sorts the steps into a `Program`:

```text
class#order { note: "sold"; }   ─▶   Step: edit note on what class#order finds, M~B+0000
```

A source rule on `::x` giving `content` compiles as a rule on its owner giving
`x`, one per place a selector list names, and one on a hash's entries runs once
per entry, each rewritten from its key and value. A step edits a value, gives a
mark, builds a child node, or links refs. A value a call gives, `attr()` or
`keys()`, alone or in a hash's entry, is read on each node when the step runs,
as earlier steps left it, so the step holds the call, not a value.

A custom attribute is a step of its own, in a phase before its tier's builds,
keeping its value on the node; `var()` reads it from the node, then up its
owners, then from the root, which owns no node, then from `@config`, which the
program carries for every node.

A step is one of five kinds, by the attribute type it gives: a `ValueStep` (a
data type or a mark), an `EntryStep` (a hash's entries), a `ChildNodeStep`, a
`RefStep` or a `CustomAttributeStep`. The compiler checks each declaration with
its kind's checker, `ValueChecker`, `ChildNodeChecker`, `RefChecker` or
`CustomAttributeChecker`, then builds the step. The program calls
`step.run(node, state)` on each node it hits; every kind but the custom
attribute's extends `AttributeStep`, which looks up the node's attribute first
and skips a node whose type lacks it. From the sorted steps,
`OrderWarnings` finds each rule reading what's given only after it runs.

A call gives nodes, values, or either, as `select(> #key)` does. Each function
says which as the rules are checked, its `Given`, and evaluates to a `Result` as
the step runs, holding nodes, a value, or the error that stopped it. Each
checker judges the `Given`, and each step the `Result`, against what the
attribute takes, data, a ref or child nodes. Both ask the `Given` what it shows
where it doesn't fit (`shown_misfit`), so a node where data goes fails the same
way whichever call gave it:

```text
select(> method)  ─▶  Given: nodes (method)  ─▶  'title' takes a string, not a method
select(> #k)      ─▶  Given: either          ─▶  Result at the run ─▶  ValueStep
```

Each checker but `RefChecker` extends `Declarations::Checker`, which holds the
rule, the declaration and the selectors, and wraps each of its values once in a
`Declarations::Value`, its parts too. The value answers what the checks ask of
it: whether it's `auto`, a word that needs quotes, a call computing it, or a
literal that fits the data types, `rank: "1";` on a number. The checks pass it
on into each function's `check`. `Syntax::Value` stays the parser's record of
what the sheet wrote, which `given` and `evaluate` read.

What a selector's end reaches, nodes, an attribute's values after `::x` or a
hash's entries after `> #key`, is `Ending`'s, which `select()` and `inspect`
share. Its `search` finds a selector's nodes from where the call stands,
stepping from the left, so `>` reads only children and never the subtree.

## Run

`Program#run` applies the steps in order and returns a `Result`: the edited
tree and its checks.

The run collects the rules' errors as they come, and the checks at its end:
each rule, by where it's written, hit a node (`Hits`), and every required
attribute has a value. Inspect checks only the rules' errors, so it still
answers a run failing at its end, a rule hitting nothing included.

For `inspect`, the run also records a `History`; other commands record
nothing. The history holds a `HistoryLine` per change, with its rule, order,
value and action, and a copy of the tree before the run. The action, `Action`,
belongs to the history, and output only words it, so the run never reaches
into `Output`. For `--misses`, `Replay`
runs the program again on that copy and records how each rule found only the
nodes asked about. So a miss judges a rule as it ran, and recording every node
instead, rules × nodes, isn't needed: it ran out of memory at 10,000 rules on
11,000 nodes. A rule's location with `--misses` replays the nodes the rule could
reach, those of its node type, so it explains the rule against each.

A hash's entry has no `Node`: a selector ending on `> #key` names the entry's
node, its hash and its key, and the answer reads the entry's history out of the
hash's history, keeping the lines that touched the key.

## Write

The CLI is the last stage: it writes each export, or prints `inspect`'s answer
as text, JSON or YAML. Each export streams into a file beside its own, renamed
over it, so a failed write leaves the last good one. A table maps each command's
name to its run, as a parser's word maps to its reader. `CLI` takes its
arguments, streams and working folder as parameters and returns an exit code, so
specs call it directly; `tool/src/cli.cr` only starts it.

## Pieces used across stages

**Simple selectors** match a node and can also say why one doesn't, so
`inspect --misses` explains with the same code that matches.

**Layers** turn an order into a number to sort steps by and the name
[inspect](inspect.md) shows.

**Output** keeps data and text apart: `Explainer` answers `inspect` as records,
which `AnswerText` renders as text and `AnswerJson` as JSON, so both carry the
same data; `YamlText` writes any JSON document as YAML. `Paint` styles text for
a terminal, or leaves it plain.

**Help** compiles the docs into the binary with Crystal's `read_file` macro, so
they stay the only copy and cttt needs no files. It converts the markdown as it
prints, for people or for agents.

## Where things live

Each folder of `tool/src/ctt/` is one namespace. A folder per concept of the
[language](../lang/README.md) holds that concept's checks and its run, in the
spec's order; the rest is what any language's tool needs:

| Folder          | Holds                                                 |
| --------------- | ----------------------------------------------------- |
| `sheets/`       | the sheets in require order, search paths, names      |
| `trees/`        | the tree, its nodes and IDs, merging, the tree checks |
| `schemas/`      | the schema, node types, schema blocks and files       |
| `attributes/`   | values and marks, and what an attribute takes         |
| `extensions/`   | child nodes                                           |
| `cross_links/`  | references                                            |
| `collections/`  | a hash's entries                                      |
| `rules/`        | which rules hit                                       |
| `selectors/`    | simple selectors and the selector checks              |
| `declarations/` | a declaration as written, its step, its places        |
| `functions/`    | the language's functions, a file each                 |
| `imports/`      | the source schema and tree, read and placed           |
| `exports/`      | the export plan and the tree written                  |
| `layers/`       | orders and the order warnings                         |
| `transforming/` | the compiler, program, run state, history and result  |
| `config/`       | settings and custom attributes                       |
| `parsing/`      | the tokenizer and the parsers                         |
| `syntax/`       | what parsing produces: sheets, rules, selectors       |
| `diagnostics/`  | errors, warnings and "did you mean" hints             |
| `output/`       | styling, answers and next steps as text, JSON or YAML |
| `cli/`          | the command line's options, arguments and commands    |

`CLI`, `Help`, `Project`, `Position` and `Error` sit at the root, with
`string.cr`, which gives every `String` a `naming`: a name's kebab, camel and
pascal forms, its interned ID and its "did you mean", from `Sheets::Naming`; and
`path.cr`, whose `Path#shown_from` shows a file relative to a folder.
