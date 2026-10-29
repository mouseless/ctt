# Architecture

How the CLI in `cli/` is built, at a high level. Details are in the code;
behaviour is in [specs.md](specs.md), the command line in [cli.md](cli.md).
Types live in one namespace per concern, each a folder of `cli/src/bake/`:
`Parsing`, `Syntax`, `Filters`, `Domain`, `Loading`, `Baking`, `Diagnostics` and
`Output`, with `CLI`, `Project`, `Position` and `Error` at the root.

## Stages

Four layers, each with its own seam, so a `Program` and a `Model` built in
memory run without any syntax, and each stage can be timed on its own
(`--timings`):

```mermaid
flowchart LR
    T["sheets"] --> P["Parse<br/>(tokens, syntax tree)"]
    P --> R["Prepare<br/>(imports, model, metamodel,<br/>plugins, names, selectors, order)"]
    R --> G["Program"]
    R --> M["Model"]
    G --> U["Run"]
    M --> U
    U --> X["Result<br/>(model, pages, locale, trace)"]
    X --> W["Write<br/>(files, or stdout)"]
```

| Stage   | In → out                                                                                                          | Side effects    |
| ------- | ----------------------------------------------------------------------------------------------------------------- | --------------- |
| Parse   | text → tokens → syntax tree, per sheet                                                                            | none            |
| Prepare | follow imports; read model and metamodel; start plugins; resolve every name; compile selectors; sort declarations | disk, processes |
| Run     | `program.run(model)` → `Result`                                                                                   | plugin calls    |
| Write   | `Result` → the export files, or `--why` and `--json` on stdout                                                    | disk, stdout    |

- Every name error is found in Prepare; Run never fails on a name.
- No streaming between stages: orders are global, so nothing is final before
  the last declaration, and `--why` needs the whole trace. Write serializes
  each export straight to its file.
- The code is being moved to this shape ([PLAN.md](../PLAN.md), work order
  step 2); the sections below describe it as it is.

**Speed by design.** Choices of shape, made from the first version:

- Names are interned in Prepare, so matching compares integers; the kebab to
  Pascal mapping runs once per name.
- A rule index buckets rules by the most selective part of their last compound
  (an id, then an annotation, then a kind), as browsers do with CSS; matching
  runs right to left, walking owners only on a hit.
- The model is parsed once and never copied: members wrap their JSON objects.
- Plugins start right after parsing, in parallel with loading the model, and
  calls go in batches.
- The trace is recorded only for `--why` and `--why-not`.

## Today's pipeline

An entry sheet in, files out; the sheets name everything else.

```mermaid
flowchart LR
    E["main.bake"] --> L["Bundle.load<br/>(imports, depth-first)"]
    L --> S["Settings<br/>(config blocks)"]
    L --> B["Bake.run"]
    S --> M[Model JSON] --> B
    B --> O["model.baked.json"]
```

- `Project` is an entry sheet. `CLI` builds one from its argument or
  `main.bake`; the corpus runner builds one per case. Both call `Project#run`,
  so fixtures run like projects.
- `Bundle.load` parses the entry sheet and every sheet it imports, each once,
  into definitions, targets and config blocks in import order.
- `Settings` folds the config blocks, last one winning, over defaults relative
  to the entry sheet, and checks names.
- `CLI` takes arguments, output streams and a working folder and returns an exit
  code, so specs drive it directly; `cli/src/cli.cr` only calls it.
- Errors share `Bake::Error`: `SheetError` carries file:line:col, `ModelError`
  just the model file.

Parsing, in `Bundle.load`, and baking, in `Bake.run`:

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
  the comment before it (a rule's reason). An order (`!theme max-5`) is one
  token, split later by `OrderParser`.
- Parsing is recursive descent, one class per construct, sharing a `TokenCursor`
  and wired lazily by `ParserRegistry`, so mutually dependent parsers never
  depend on creation order. It reads only tokens, never the text.

```mermaid
flowchart TB
    Parser -->|builds| ParserRegistry
    ParserRegistry -->|holds| SheetParser
    ParserRegistry -->|holds| DefineParser
    ParserRegistry -->|holds| ConfigParser
    ParserRegistry -->|holds| LayerParser
    ParserRegistry -->|holds| RuleParser
    ParserRegistry -->|holds| SelectorParser
    ParserRegistry -->|holds| DeclarationParser
    ParserRegistry -->|holds| OrderParser
    SheetParser -->|calls| DefineParser
    SheetParser -->|calls| ConfigParser
    SheetParser -->|calls| LayerParser
    SheetParser -->|calls| RuleParser
    SheetParser -->|calls| OrderParser
    RuleParser -->|calls| SelectorParser
    RuleParser -->|calls| OrderParser
    RuleParser -->|calls| DeclarationParser
    DeclarationParser -->|calls| OrderParser
```

- Each `Filter` knows how to match a member and why it doesn't, so `--why-not`
  reuses matching.
- `Layers` holds the tiers and levels after every `define layer`, resolves an
  order inherited down config → target → rule → declaration, and turns it into
  a sortable value and a name (`-BBA+0000`). Placement problems become
  warnings.
- `Baker` collects every declaration as an edit with its order, sorts them by
  value, then by where they were written, and applies them in turn, so each
  sees what earlier ones did. It logs every change with its rule and order
  into the `Trace`. `Run` emits files and answers `--why` from that trace, so
  explanations can't drift from the run.
- Output goes through `Paint`, styled or plain: errors and warnings are
  `Diagnostic`s, and `Explainer` builds `--why` from parts, so both forms come
  from one text. The CLI picks styled per stream.

## Performance

Any run must finish under 100 ms on the reference machine for a mid-size
project, so evaluation is shaped for memoization: a node's result depends only
on its member, the rules reaching it and its owners' results; if none changed,
it reuses its result and skips its subtree. The current evaluator recomputes
everything but keeps those seams (rules per member, owners before children).
