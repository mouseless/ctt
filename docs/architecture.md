# Architecture

This describes how the implementation is built, at a high level. For exact
signatures and algorithms, read the code. For behavior, see
[specs.md](specs.md).

## The pipeline

A sheet plus a domain model becomes a baked model.

```mermaid
flowchart LR
    A[Sheet text] --> B["Bake.bake"]
    M[Model JSON] --> B
    B --> C[Baked JSON]
```

`Bake.bake` is the single entry point; the `bake` binary wraps it for the
command line. It raises `Bake::SheetError` for anything wrong with the sheet.
Nothing behind the entry point is built yet.
