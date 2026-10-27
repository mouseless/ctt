# Architecture

This describes how the implementation is built, at a high level. For exact
signatures and algorithms, read the code. For behavior, see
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

`Bake::SheetFiles.read` expands files, folders and globs into sheets keyed by
path, sorted, so the order a run sees never depends on how its paths were
passed. `Bake.bake` is the single entry point: sheets and a model in, file name
to content out, with `Bake::OPT_IN_FILES` naming what `--emit` can add. It
raises `Bake::SheetError` for anything wrong with a sheet. The `bake` binary
wraps both for the command line and the corpus runner calls them the same way.
Nothing behind `Bake.bake` is built yet.
