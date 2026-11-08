# CLI

```sh
bake                                   # bake main.bake in this folder
bake app                               # bake app/main.bake
bake ./theme.bake                      # bake another entry sheet
bake --dry                             # everything but writing files
bake check                             # check the sheets only: fast, for every change
bake inspect source Order --id         # what Order got, and why
bake --mode production                 # fail on warnings, for CI
bake help rule                         # a doc, from the binary
```

```text
bake help [<topic>]
bake [<entry>] [run] [--dry] [options]
bake [<entry>] inspect <target> <selector> [<property>] [--id] [--misses] [--limit <n>] [options]
bake [<entry>] check [--skip-functions] [options]
      │
      └ a sheet, or a folder holding main.bake; the current folder by default
```

- `run`, the default, writes what the entry's [`@export`](language/export.md)
  names.
- `check` parses and checks the sheets and schemas without importing trees or
  running rules.
- `inspect` explains a run ([inspect.md](inspect.md)).
- `help` prints a doc, carried in the binary; alone, it lists them. A link to
  another doc becomes the command printing it, code is indented, a collapsed
  block is shown open and indented, an alert starts with a mark for its type
  (`i` a note, `*` important, `!` a warning), and a paragraph a command made too
  long is refilled to 80 columns.
- A command word is always the command: `./run` for a folder named `run`.
- `@require` and `@import` paths not starting with `./`, `../` or `/` are looked
  up in each `--lib`, then `BAKE_LIB` (split like `PATH`).

> [!WARNING]
>
> **Gap: Inspect.** `inspect`'s `<property>` argument, now that rules give
> attributes; the examples here keep today's form until it's settled.

## Options

| Option                           | For       | Does                                                         |
| -------------------------------- | --------- | ------------------------------------------------------------ |
| `--mode development\|production` | all       | production fails on warnings; `dev`, `prod` for short        |
| `--format text\|json\|yaml`      | all       | text, or one document ([agents/cli.md](agents/cli.md))       |
| `--color auto\|always\|never`    | all       | colours; auto colours a terminal                             |
| `--lib <dir>`                    | all       | adds a search path; repeats                                  |
| `--timings`                      | all       | prints each stage's time on stderr                           |
| `-h`, `--help`                   | all       | prints every option                                          |
| `--dry`                          | `run`     | writes nothing, saying what it would write                   |
| `--misses`                       | `inspect` | adds what missed to what hit                                 |
| `--id`                           | `inspect` | reads the selector as a ref ID                               |
| `--limit <n>`                    | `inspect` | stops the answer at `n` lines, 1000 by default               |
| `--skip-functions`               | `check`   | leaves function names unchecked; not built yet               |
| `--functions "<command>"`        | all       | starts a [plugin](plugins.md#modes) for functions; not built |
| `--guest`, `BAKE_GUEST=1`        | all       | takes functions from a parent process; not built             |
| `--timeout <ms>`                 | all       | the plugin's limit per answer, 500 by default; not built     |

## Output

```text
$ bake
main.bake:8:20: warning: no layer 'compliance'; 'audit' goes last   ← stderr: problems first
wrote obj/model.baked.json                                           ← stdout: the result
baked 3 sheets into 1 file in 1.1 ms                                 ← stderr: a summary

$ bake
main.bake:13:3: error: type Order's ui-route has no path, which is required
hint: bake inspect source 'Order::ui-route' path --id --misses  ← a next step
```

- Every problem reads `file:line:col: severity: message`, with "did you mean"
  when a name is close. Bake reports every error it finds
  ([errors](language/errors.md)); with any error, it writes nothing.
- The same input always prints the same output.

| Exit | Meaning                                                         |
| ---- | --------------------------------------------------------------- |
| 0    | success, with or without warnings in dev                        |
| 1    | a build error, a file bake couldn't write, or a warning in prod |
| 2    | a usage error: an unknown option or value, no entry sheet       |

## Colour and links

On a terminal, output is coloured and every location is a link, unless `TERM` is
`dumb` or `NO_COLOR` is set; `--color` overrides. `BAKE_HYPERLINK` sets the
link, `file://{host}{path}` by default: `vscode://file{path}:{line}:{column}`
opens the exact spot. Without colour, `->` stands for `→` and `X ... X` marks
struck lines.
