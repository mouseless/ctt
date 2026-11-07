# Architecture

How the `bake` command in `cli/` is built. What the language does is in
[language/](language/README.md), and how the command is run in [cli.md](cli.md);
this page is about the code.

In one sentence: bake reads sheets and a JSON model, applies the sheets' rules
to the model, and writes JSON.

The language has two phases: enrich (`annotations`, `relations`) works on the
model's members, and compose (`slots`, `nodes`) builds an output tree. The code
builds the `annotations` target; the other targets parse, and say "not supported
yet".

## The four stages

Every run goes through the same four stages, in order:

```mermaid
flowchart LR
    T["sheets"] --> P["Parse"]
    P --> R["Prepare"]
    R --> G["Program"]
    R --> M["Model"]
    G --> U["Run"]
    M --> U
    U --> X["Result"]
    X --> W["Write"]
```

| Stage   | What it does                                   | Touches         |
| ------- | ---------------------------------------------- | --------------- |
| Parse   | turns each sheet's text into a syntax tree     | nothing         |
| Prepare | reads everything the sheets name and checks it | disk, processes |
| Run     | applies the rules to the model                 | the plugin      |
| Write   | writes the exports, or answers `inspect`       | disk, stdout    |

Why it's split this way:

- **Errors come early.** Prepare checks every name (annotations, kinds, tiers,
  exports), so Run never stops halfway on a typo.
- **Each stage can be used alone.** A `Program` and a `Model` built in memory
  run without any sheet text, which is how a test or another tool can drive bake
  directly.
- **Each stage can be timed.** `--timings` prints how long each took, so a
  slowdown points at one stage.
- **Nothing streams.** A rule late in the order can change what an early one
  did, so nothing is final until Run ends; Write starts after it.

## Stage by stage

`Project` drives the stages: `#prepare` runs Parse and Prepare, `#run` runs the
rest, and both record their time. The CLI builds a `Project` from the entry
sheet, and the spec runner builds one per corpus case, so tests run exactly like
real projects.

```mermaid
flowchart LR
    E["main.bake"] --> B["Bundle"]
    B --> S["Settings"]
    B --> O["Sources"]
    B --> X["Exports"]
    B --> C["Compiler"]
    S --> C
    O --> C
    C --> P["Program"]
    O --> M["Model"]
    P --> Z["Result"]
    M --> Z
    Z --> W["CLI"]
```

### Parse

`Tokenizer` turns a sheet into tokens, and the parsers turn tokens into a
`Sheet`: rules, selectors, declarations and definitions.

- A token remembers whether whitespace came before it, since that matters in
  selectors (`a b` versus `a.b`), and the comment before it, which becomes a
  rule's reason.
- Two things are read whole as one token and split later: an order (`!theme
  max-5`) and inline JSON (a `{` that starts with a string). Templates
  (``l`Save` ``) are read like strings, and custom properties
  (`--base-namespace`) like names, each a token kind of its own.
- A compound is a list of filters, and maybe a pseudo-element at its end
  (`Syntax::PseudoElement`, `::name(filters)`). The element is the member's
  kind, so `SelectorParser` turns it into a `KindFilter` (`*` adds none); a kind
  written as a pseudo-class (`:type`) keeps a flag, which the compiler refuses
  in enrich targets. Brackets nest: a reference filter holds any filters,
  brackets included, and `:attr()` is read by the same code, closed by `)`
  instead of `]`.
- A nested `&::name { ... }` becomes a rule of its own: the parent's selectors
  ending at that pseudo-element (`Selector#ending_at`), inheriting the parent's
  order (`Rule#outer`). `RuleParser#parse` returns the rule and those after it.
- `ParserRegistry#composing` marks a compose target's rules, where a
  pseudo-element is a slot, not built yet.
- Every `define`, `config` and `export` block has the same body, read by
  `ConfigParser`: settings, nested entries and bare entries. `DefineParser` then
  decides what a define's settings mean (annotations, layers, a model).
- There is one parser class per construct. They share a `TokenCursor` and find
  each other through `ParserRegistry`, which creates each one when it's first
  needed:

```mermaid
flowchart TB
    Parser -->|builds| ParserRegistry
    ParserRegistry -->|holds| SheetParser
    ParserRegistry -->|holds| DefineParser
    ParserRegistry -->|holds| ConfigParser
    ParserRegistry -->|holds| RuleParser
    ParserRegistry -->|holds| SelectorParser
    ParserRegistry -->|holds| DeclarationParser
    ParserRegistry -->|holds| OrderParser
    SheetParser -->|calls| DefineParser
    SheetParser -->|calls| ConfigParser
    DefineParser -->|calls| ConfigParser
    SheetParser -->|calls| RuleParser
    SheetParser -->|calls| OrderParser
    RuleParser -->|calls| SelectorParser
    RuleParser -->|calls| OrderParser
    RuleParser -->|calls| DeclarationParser
    DeclarationParser -->|calls| OrderParser
```

#### Symbols

The tokenizer's symbols are declared once, in `Bake::Symbols`, and matched
longest first: `::` is never two `:`, `..` never two `.`, `*=` never `*` and
`=`. Names, at-keywords, strings, custom properties, numbers and comments are
read separately, as are orders and inline JSON, above. Anything else is an
`unexpected character`. Where each goes is [bake.ebnf](bake.ebnf)'s:

| Symbol  | Token kind                    | Used for                                                                           |
| ------- | ----------------------------- | ---------------------------------------------------------------------------------- |
| `::`    | `DoubleColon`                 | an attribute itself: `data-table::columns`, `type::locates`                        |
| `:`     | `Colon`                       | a pseudo-class when a name follows directly, an assignment when whitespace follows |
| `{` `}` | `LeftBrace`, `RightBrace`     | blocks, and a node: `ui-data: { ... }`                                             |
| `(` `)` | `LeftParen`, `RightParen`     | arguments, and the filters of a pseudo-class or an attribute's positions           |
| `[` `]` | `LeftBracket`, `RightBracket` | attribute filters                                                                  |
| `;`     | `Semicolon`                   | ends a declaration                                                                 |
| `,`     | `Comma`                       | lists: selectors, values, arguments                                                |
| `.`     | `Dot`                         | a mark or child node filter, `.entity`; an attribute of one, `[ui-data.visible]`   |
| `..`    | `DotDot`                      | a relation filter: `..label`                                                       |
| `#`     | `Hash`                        | a name filter                                                                      |
| `>`     | `Greater`                     | steps into a child; greater than, in a filter: `[rank>3]`                          |
| `>=`    | `GreaterEqual`                | greater or equal, in a filter: `[rank>=3]`                                         |
| `<`     | `Less`                        | less than, in a filter: `[rank<3]`                                                 |
| `<=`    | `LessEqual`                   | less or equal, in a filter: `[rank<=3]`                                            |
| `->`    | `Arrow`                       | crosses a ref or a relation                                                        |
| `~`     | `Tilde`                       | reaches later siblings                                                             |
| `*`     | `Star`                        | any element, any key in a schema, and a list attribute: `page*`                    |
| `&`     | `Ampersand`                   | the parent rule's node                                                             |
| `\|`    | `Pipe`                        | an enum's values: `primary \| danger`                                              |
| `=`     | `Equal`                       | an attribute filter's value: `[name="Order"]`                                      |
| `^=`    | `PrefixEqual`                 | an attribute that starts with: `[name^="Get"]`                                     |
| `$=`    | `SuffixEqual`                 | an attribute that ends with: `[name$="Description"]`                               |
| `*=`    | `SubstringEqual`              | an attribute that contains: `[name*="Total"]`                                      |
| `?`     | `Question`                    | an optional attribute                                                              |

> [!WARNING]
>
> Not read yet: `->` (`Arrow`, never `-` and `>`) and `|` (`Pipe`). Grammar
> symbols not yet here (`#(`) join when a fixture needs them.

A syntax error doesn't stop the parse. `ParserRegistry#recovering` wraps each
statement and declaration: it keeps the error and moves the cursor past the next
`;` or block (`TokenCursor#recover`). `#keeping` wraps checks on what's already
read, such as a `define` entry or a misplaced `!default`: it keeps the error and
skips nothing. Only the tokenizer's errors, an unclosed string or comment, end a
sheet.

A block bake doesn't build yet, a `relations`, `slots` or `nodes` target or a
`define relation` or `define node`, is a warning, not an error
(`ParserRegistry#skipped`). A target is still parsed, so its syntax errors show,
with its "not supported yet" errors dropped (`#unbuilt`); a define is skipped to
its `}` (`TokenCursor#skip_block`). The sheet carries the warnings, and the
program reports them with its own.

### Prepare

Prepare gathers what the sheets name and compiles the rules.

- **`Bundle`** reads the entry sheet and every sheet it imports, each only once,
  in import order. It parses each one as it goes.
- **`Paths`** finds a path written in a sheet: next to the sheet when it starts
  with `./`, `../` or `/`, otherwise in the search paths (`--lib`, `BAKE_LIB`).
- **`Settings`** and **`Exports`** collect `config` and the entry sheet's
  `export`, the last value winning, and reject unknown names.
- **`Sources`** loads the model. It reads the last `define metamodel`, then
  every `define model` (files, globs or inline JSON), merged by id (`Merge`).
- **`Metamodel`** reads the JSON Schema: which `$defs` are kinds (those with a
  `$annotations` property), which fields hold children, every field a kind
  declares, what the defaults are, and the JSON types a field's `type` lists,
  which a rule's edit must match.
- **`Model`** keeps the JSON as read and wraps each member's object in a
  `Member`. Nothing is copied, so editing a member edits the JSON that is later
  exported. It also resolves references: each `x-ref` field's full id becomes
  the member it names, which `[field ...]` filters follow (`Member#related`).
- A member's annotations live in its `$annotations` map, keyed in camelCase, a
  list for a multiple one. `Member` reads each instance into an `Annotation`
  record holding the live properties object, `true` read as an empty one, so
  edits change the model in place; the export writes an empty one back as
  `true`, and drops an empty map.
- **`Compiler`** compiles each `define annotation` into an `AnnotationType`
  (targets, `multiple`, typed properties), checks every rule against them and
  the metamodel, and turns each declaration into a `Step` that adds, removes or
  edits a property, or edits a member's field, placed by its order (see `Layers`
  below). A rule ending at a pseudo-element edits that annotation: its steps
  carry the pseudo-element, which picks the instances they change. Steps are
  sorted into a `Program`. The sorted steps also give the order warnings: a rule
  reading an annotation, a property or a field that's only placed or edited
  after it runs.

### Run

`Program#run` applies the steps one by one, in order, so each sees what the
earlier ones did. An edit from an `add` block configures the very annotation
that `add` placed; an edit's value or `remove;` works on the instances its
pseudo-element picks. It returns a `Result`: the edited model, ready to export.

For `inspect`, it also records every change in a `Trace`: annotations added and
removed, properties and fields edited, each with the rule and order behind it,
the step that made it, the instance it's on, and a value as JSON. It keeps where
each rule first ran in each phase, so a miss sorts among the hits by when its
rule ran, and a copy of the model as it was before the run. A miss judges a rule
as it ran: for `--misses`, `Replay` runs the program again on that copy and,
before the first step of each rule whose match can change during the run (it
reads annotations, or edits one), records how the rule found the members asked
about. Recording every member there would cost rules × members, out of memory at
10,000 rules on 11,000 members. The answer is built from these, so an
explanation always matches what the run did. Other commands record nothing.

### Write

The CLI is the last stage. It writes each export to the path the entry sheet
gives, or prints `inspect`'s answer, as text or, with `--format json`, as one
document. `CLI` takes its arguments, output streams and working folder as
parameters and returns an exit code, so specs call it directly; `cli/src/cli.cr`
only starts it.

## Pieces used across stages

- **`Filter`s** match a member (`type`, `.entity`, `#order`,
  `[name$="Description"]`, `.ui-route([path])`, `[base.entity]` and
  `[property-type[is-enum]]` through a reference) and can also say why a member
  doesn't match. `inspect --misses` reuses them, so its answers come from the
  same code as matching.
- **`Layers`** holds the tiers and levels, resolves an order inherited from
  config down to a declaration, and turns it into a number to sort by and a name
  for output (`M±B+0000`). A layer placed next to one that doesn't exist becomes
  a warning.
- **Errors** are all a `Bake::Error`: `SheetError` points at a file, line and
  column, and `ModelError` at a file only. Each error is its own class holding
  its message, in its folder's `errors.cr`.
- **Output** goes through `Paint`, which renders the same text styled for a
  terminal or plain for everything else. `Explainer` answers `inspect`'s
  `Question` as records (`Answer`): per member, each name with whether the
  member has it and one list of lines, hits and misses, newest first.
  `AnswerText` lays it out as text and `AnswerJson` as JSON, so both carry the
  same data. `Diagnostic` formats errors and warnings, as text or JSON.
  `Document` gathers everything `--format json` or `yaml` prints, and `Yaml`
  writes that data as YAML, with no library.
- **`Help`** carries the docs for `bake help`: the Crystal macro `read_file`
  reads them from `docs/` when bake compiles, so the docs stay the only copy and
  the binary needs no files. Each topic has its human doc and, where
  `docs/agents/` has one, an agent's version, picked by the same detection as
  `--agent`. Links are rewritten as the text prints: one to a carried doc
  becomes the `bake help` command showing it, any other keeps its text. With no
  topic, people get the topic list, and agents the agents table of
  `docs/README.md`, cut to the rows naming a carried doc.

## Where things live

Each folder of `cli/src/bake/` is one namespace:

| Folder         | Holds                                                 |
| -------------- | ----------------------------------------------------- |
| `parsing/`     | the tokenizer and the parsers                         |
| `syntax/`      | what parsing produces: sheets, rules, selectors       |
| `loading/`     | Prepare's reading: sheets, paths, settings, sources   |
| `domain/`      | the metamodel, model, members and naming              |
| `filters/`     | selector filters                                      |
| `baking/`      | the compiler, program, layers, trace and result       |
| `diagnostics/` | errors, warnings and "did you mean" hints             |
| `output/`      | styling, answers and next steps as text, JSON or YAML |

`CLI`, `Help`, `Project`, `Position` and `Error` sit at the root.

## Speed

The target is any run under 100 ms on the reference machine for a mid-size
project. The code is shaped for that from the start; these choices are about
structure, not tuning.

Already in place:

- **Interned names.** Every name becomes a number (`Names`), names that find
  each other sharing one, so matching compares numbers instead of strings.
- **A member index.** For each rule, `MemberIndex` picks the members that could
  match: by the most specific part of the selector's last compound (an id, then
  an annotation, then a kind), or the members below an owner named by id,
  whichever is fewer. Annotation buckets follow the run as rules add and remove.
- **Right-to-left matching.** A selector checks the member itself first, and its
  owners only on a hit; matching never builds the explanation a miss gets in
  `inspect --misses`.
- The model is parsed once and never copied, and its member list is built once.
- The trace is recorded only when asked for, and misses are judged only for the
  members asked about, in a replay.
- An answer stops at 1000 lines (`--limit`), and what's past it isn't built.
- Each stage is timed on its own; `make bench` measures parsing, a run, and
  `inspect`, with and without misses, on 10,000 rules.

Still to come ([ROADMAP.md](../ROADMAP.md)):

- **The plugin in parallel.** One JSON-RPC link to one process: in host mode
  bake starts the plugin right after parsing, while the model loads; in guest
  mode the parent registers before the run. Both sides answer asynchronously, by
  id, and results are cached for the run.
- **Measured** (2026-11-02, in the sandbox: 4 CPUs, not the reference machine;
  release build). `make bench` parses at about 4 µs per rule, linear, and runs
  1,000 rules on 11,000 members in about 2 ms (10,000 rules: 20 ms). A
  dump-shaped model of 3,000 types and about 100,000 members (4.5 MB) with five
  rules takes about 410 ms: prepare 230 (`JSON.parse` 35, building the model
  190), run 55, write 130 for a 40 MB pretty-printed export. Loading and writing
  the model dominate, not rules; `make bench` builds its members in memory, so
  it needs a dump-sized model file to see this. `make build` is a debug build,
  about 4 times slower: measure with `--release`. Nested namespaces cost about
  15% against flat types. Splitting the model into several files saves nothing
  in a cold run, since building members costs more than parsing; it pays in a
  process that stays up (watch, guest mode) and with incremental evaluation. The
  playground, once built, is guessed at 30 to 70 ms (about 3,000 members, 400
  rules, 15 pages): measure it with `--timings` on a full dump.
- **Writing:** compact output, and exports split into files so their readers can
  hash them and skip unchanged ones, as baked does.
- **`:has()`**, which the domain sheets lean on: evaluate its argument once,
  bottom-up, through the index, and mark the owners its combinator allows (the
  parent for `>`, every owner up to the subject for a space): about matches
  times depth, not candidates times subtree. `:not(:has())` is that set's
  complement. Cache the set per argument, invalid once an annotation or field it
  reads changes: the annotation buckets' versions say so, as rules already know
  what they read for the order warnings.
- **`:is()`:** each alternative in its own index bucket, a rule's candidates
  their union; a member path inside it matches right to left against the owners.
  Bloom filters, as browsers use for both, don't pay on a tree this shallow.
- **Shared subtrees within a run:** a method renders the same button and dialog
  on many pages. A subtree's result depends only on its member, its root node,
  and a few yes/no questions about the path above it: each rule reaching inside
  splits, right to left, into an inside part and a context part
  (`data-table::actions button` asks "under data-table::actions?"). Those
  questions are known when rules compile; key a cache on (member, root, the
  answers, any `c(path, ...)` value read, position filters' answers) and copy a
  subtree whose key was seen, as Servo's style sharing cache does with its
  "revalidation selectors". In the output, a subtree whose key occurs more than
  once is written once (`shared/parent-delete-a3f9.json`, named from member,
  root and key) and referenced from pages; automatic, by key, never by an
  unchecked name, which would promise sameness a context rule can break. Needs
  baked's page format to take a reference.
- **Reuse between runs.** A member's result depends only on the member, the
  rules that reach it and its owners' results. When none of those change, the
  result can be reused and its subtree skipped. Today everything is recomputed,
  but the code keeps that shape: rules are found per member, and owners come
  before children.
- **Incremental evaluation,** between runs: record what each node read (its own
  data, owners, children, references, relations, global sets like `c(types)`,
  function results) and what it produced; next run, reuse a node whose reads all
  kept their fingerprint, recompute the rest. Early cutoff: a recomputed node
  with the same result leaves its readers reused. In stages, coarse to fine: per
  file, one hash of all inputs skips the run, and one hash per export file
  leaves an unchanged file unwritten; per page, in a process that stays up,
  since pages are the expensive output; per member, the full table, only if the
  two above aren't fast enough. The dump helps: one model file per assembly,
  rewritten only when its MVID changes.
