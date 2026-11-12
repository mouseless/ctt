# CLI

```text
bake [<entry>] [run] [--dry] [options]
bake [<entry>] inspect <pass> <selector> [--id] [--misses] [--limit <n>] [options]
bake [<entry>] check [options]
bake help [<topic>]
```

- `run` (the default) bakes the entry and writes what its
  [`@export`](../language/export.md)s name; `--dry` writes nothing.
- `inspect` explains a run ([inspect.md](inspect.md)).
- `help` prints a doc from the binary, its agent version under an agent, and
  any sheet in it fenced as ```` ```bake ````; `bake help` alone says what to
  read.
- `check` checks the sheets and schemas without importing trees or running
  rules: fast, for every change.
- `<entry>`: a sheet, or a folder holding `main.bake`; the current folder by
  default. A command word is always the command: `./run` for a folder `run`.
- `--mode production` turns warnings into errors; `--lib <dir>` (repeats, then
  `BAKE_LIB`) is where requires and imports not starting with `./`, `../` or
  `/` are looked up; `bake --help` lists every option.

Under an agent (`AGENT`, `CLAUDECODE`, `CURSOR_AGENT`, `GEMINI_CLI`,
`CODEX_SANDBOX`, `CLINE_ACTIVE` or `BAKE_AGENT=1`), bake prints one YAML
document on stdout; `--human` or `BAKE_AGENT=0` turns that off, for output a
person reads. `--format json` prints the same data as JSON.

```yaml
files: []
dry: false
diagnostics:
- code: required-missing
  file: main.bake
  line: 10
  column: 5
  severity: error
  message: "ui-route 'Customer.x9e2ad5' is missing 'path', but the schema requires it"
  hint: bake inspect source 'Customer.x9e2ad5::path' --id --misses
answers: []
```

- `files`: written, or with `dry: true` that would be.
- `diagnostics`: every error and warning found, `code` naming its section of
  [errors](../language/errors.md); `hint` is a next step, or null.
- `answers`: `inspect`'s answer ([inspect.md](inspect.md)).

| Exit | Meaning                                                         |
| ---- | --------------------------------------------------------------- |
| 0    | success, with or without warnings in dev                        |
| 1    | a build error, a file bake couldn't write, or a warning in prod |
| 2    | a usage error, printed as text on stderr                        |
