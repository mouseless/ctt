# Architecture

How the CLI in `cli/` is built, at a high level. Details are in the code;
behaviour is in [specs.md](specs.md).

## The pipeline

Sheets and a model in, files out.

```mermaid
flowchart LR
    A["Sheet files<br/>(files, folders, globs)"] --> R[SheetFiles.read]
    R --> B["Bake.run"]
    M[Model JSON] --> B
    B --> P["*.page.json"]
    B -. opt-in .-> O["model.baked.json<br/>slots.baked.json<br/>trace.json"]
```

- `Project` is a run's settings (rules, model, output, emit). `CLI` loads it
  from the nearest `Bakefile.yml` and applies arguments; the corpus runner
  builds one per case. Both call `Project#run`, so fixtures run like projects.
- `CLI` takes arguments, output streams and a working folder and returns an exit
  code, so specs drive it directly; `cli/src/cli.cr` only calls it.
- `SheetFiles.read` expands files, folders and globs into path-sorted sheets.
- Errors share `Bake::Error`: `SheetError` (with file:line:col) and
  `ConfigError`.

Inside `Bake.run`:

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

- `Tokenizer` makes a flat list of one-shape `Token`s. Symbols are declared once
  in `Symbols`, longest match first ([symbols.md](symbols.md)). Each token keeps
  whether whitespace preceded it (the descendant combinator, the `: ` rule) and
  the comment before it (a rule's reason).
- Parsing is recursive descent, one class per construct, sharing a `TokenCursor`
  and wired lazily by `ParserRegistry`, so mutually dependent parsers never
  depend on creation order. It reads only tokens, never the text.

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

- Each `Filter` knows how to match a member and why it doesn't, so `--why-not`
  reuses matching.
- `Baker` applies sheets in path order and rules in source order, logging every
  change with its rule into the `Trace`. `Run` emits files and answers `--why`
  from that trace, so explanations can't drift from the run.

## Performance

Any run must finish under 100 ms on the reference machine for a mid-size
project, so evaluation is shaped for memoization: a node's result depends only
on its member, the rules reaching it and its owners' results; if none changed,
it reuses its result and skips its subtree. The current evaluator recomputes
everything but keeps those seams (rules per member, owners before children).
