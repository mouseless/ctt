# Tool

```text
cttt [<entry>] [run] [--dry] [options]
cttt [<entry>] inspect <rule-kind> <selector> [--id] [--misses [<selector>]] [--limit <n>] [options]
cttt [<entry>] check [options]
cttt help [<topic>] [--search <words>]
```

- `run` (the default) runs the entry and writes what its `@export`s name;
  `--dry` writes nothing.
- `inspect` explains a run ([inspect.md](inspect.md)).
- `help` prints a doc; `cttt help` alone says what to read.
- `help --search <words>` prints only the sections holding every word: read
  those before a whole topic. Many matches print as headings alone: add a
  word.
- `check` checks the sheets and schemas without importing trees or running
  rules: fast, for every change.
- `<entry>`: a sheet, or a folder holding `main.ctts`; the current folder by
  default. A command word is always the command: `./run` for a folder `run`.
- `--mode production` turns warnings into errors; `--lib <dir>` adds a search
  path; `--max-depth <n>` fails a target build deeper than `n` levels, 1000 by
  default; `cttt --help` lists every option.

Under an agent, cttt prints one YAML document on stdout; `--format json` prints
it as JSON.

```yaml
diagnostics:
- code: required-missing
  file: main.ctts
  line: 10
  column: 5
  severity: error
  message: "ui-route 'Customer/x9e2ad5' is missing 'path', but the schema requires it"
  hint: cttt inspect source 'Customer/x9e2ad5::path' --id --misses
```

In an answer, a key holding its default, `null`, empty, `false`, is left out;
an export writes the tree whole, an empty list as `[]`.

- `files`: written, or with `dry: true` that would be.
- `diagnostics`: every error and warning found, by its `code`; `hint` is a next
  step.
- `answers`: `inspect`'s answer ([inspect.md](inspect.md)).

| Exit | Meaning                                                         |
| ---- | --------------------------------------------------------------- |
| 0    | success, with or without warnings in dev                        |
| 1    | a build error, a file cttt couldn't write, or a warning in prod |
| 2    | a usage error: its message alone, as text on stderr             |
