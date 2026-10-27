# Architecture

This describes how the Crystal CLI in `cli/` is built, at a high level. For
exact signatures and algorithms, read the code. For behavior, see
[specs.md](specs.md).

## The pipeline

Many sheets plus one domain model become many emitted files.

```mermaid
flowchart LR
    A["Sheet files<br/>(files, folders, globs)"] --> R[SheetFiles.read]
    R --> B["Bake.bake"]
    M[Model JSON] --> B
    B --> P["*.page.json"]
    B -. opt-in .-> O["model.baked.json<br/>slots.baked.json<br/>trace.json"]
```

`Bake::Project` is a run's settings: rules, model, output folder and emit.
`Bake::CLI` loads it from the nearest `Bakefile.yml`, then lets arguments
override it; the corpus runner builds one per case, from the case's
`Bakefile.yml` or from its `rules/` and `model.json`. Both then call
`Project#run`, so a fixture runs exactly the way a user's project does.
`Bake::CLI` takes its arguments, output streams and working folder as parameters
and returns an exit code, so specs drive it directly; `cli/src/cli.cr` only
calls it. Errors share one base, `Bake::Error`: `SheetError` for a sheet, with
file:line:col, `ConfigError` for settings.

`Bake::SheetFiles.read` expands files, folders and globs into sheets keyed by
path, sorted, so the order a run sees never depends on how its paths were
passed. `Bake.bake` is the single entry point: sheets and a model in, file name
to content out, with `Bake::OPT_IN_FILES` naming what `--emit` can add. It
raises `Bake::SheetError` for anything wrong with a sheet. The `bake` binary
wraps both for the command line and the corpus runner calls them the same way.

Behind `Bake.run`, each stage is one small class:

```mermaid
flowchart LR
    S[sheet text] --> T[Tokenizer] --> P[Parser] --> AST["Sheet<br/>(Rule, Selector, Compound, Filter)"]
    J[model JSON] --> M["Model<br/>(Member tree)"]
    AST --> K[Baker]
    M --> K
    K --> TR[Trace]
    K --> M2[baked Model]
    TR --> E["Explainer<br/>(--why, --why-not)"]
    M2 --> E
```

- `Tokenizer` turns text into one flat list of `Token`s, all one shape with a
  `TokenKind`. Symbols are declared once in `Symbols` and matched longest first;
  the table is [symbols.md](symbols.md).
- Parsing is recursive descent, one small class per construct, all sharing one
  `TokenCursor` and wired lazily through `ParserRegistry`, so parsers that need
  each other (selectors inside expressions, expressions inside selectors) never
  depend on creation order. Parsing only walks the tokens; nothing reaches back
  into the sheet's text.

```mermaid
flowchart TB
    Parser -->|builds| ParserRegistry
    ParserRegistry -->|holds| SheetParser
    ParserRegistry -->|holds| DefineParser
    ParserRegistry -->|holds| RuleParser
    ParserRegistry -->|holds| SelectorParser
    ParserRegistry -->|holds| DeclarationParser
    SheetParser -->|calls| DefineParser
    SheetParser -->|calls| RuleParser
    RuleParser -->|calls| SelectorParser
    RuleParser -->|calls| DeclarationParser
```

- `Tokenizer` also keeps whether whitespace came before each token, which is how
  the descendant combinator and the `: ` rule are told apart, and the comment
  right before it, which becomes a rule's reason.
- Each `Filter` kind (`KindFilter`, `NameFilter`, `AnnotationFilter`) knows both
  how to match a member and how to say why it doesn't, so `--why-not` reuses
  matching instead of re-deriving it.
- `Baker` applies sheets in path order and rules in source order, and logs every
  change into the `Trace` with the rule behind it. `Run` holds the baked model
  and the trace; it emits files and answers `--why` / `--why-not` from the same
  trace, so explanations can't drift from what the run did.

## Performance

Any run has to finish in under 100 ms on a reference machine for a mid-size
project, so evaluation is shaped for memoization from the start: each node's
result depends only on its member, the rules that can reach it and its owners'
results. When none of those changed, the node reuses its previous result and
nothing below it is revisited. The current evaluator recomputes everything; the
seams it keeps (rules applied per member, owners before children) are the ones a
memoizing one needs.
