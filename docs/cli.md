# CLI

```sh
cttt                                   # cttt main.ctts in this folder
cttt app                               # cttt app/main.ctts
cttt ./theme.ctts                      # cttt another entry sheet
cttt --dry                             # everything but writing files
cttt check                             # check the sheets only: fast, for every change
cttt inspect source Order --id         # what Order got, and why
cttt --mode production                 # fail on warnings, for CI
cttt help rule                         # a doc, from the binary
cttt help --search "unquoted text"     # only the sections holding these words
```

```text
cttt help [<topic>] [--search <words>]
cttt [<entry>] [run] [--dry] [options]
cttt [<entry>] inspect <pass> <selector> [--id] [--misses] [--limit <n>] [options]
cttt [<entry>] check [--skip-functions] [options]
      │
      └ a sheet, or a folder holding main.ctts; the current folder by default
```

`run`, the default, writes what the sheets' [`@export`](language/export.md)s
name. `check` parses and checks the sheets and schemas without importing trees
or running rules, and `inspect` explains a run ([inspect.md](inspect.md)). A
command word is always the command: `./run` for a folder named `run`.

`help` prints a doc, carried in the binary; alone, it lists them. It prints the
markdown as a terminal shows it, in colour as `inspect` does:

| Markdown              | Printed                | In colour                |
| --------------------- | ---------------------- | ------------------------ |
| a heading             | as written             | bold light blue          |
| a link to another doc | the command printing   |                          |
|                       | it, 'cttt help layer'  |                          |
| code                  | indented               | gray                     |
| an inline snippet     | in its backticks       | gray                     |
| a collapsed block     | shown open, indented   |                          |
| an alert              | a mark for its type,   | the mark in its colour,  |
|                       | then its text          | the text gray and italic |
| a paragraph a command | refilled to 80 columns |                          |
| widened               |                        |                          |

| Alert     | Mark | Colour                 |
| --------- | ---- | ---------------------- |
| note      | `i`  | cyan, as inspect's `i` |
| tip       | `+`  | green                  |
| important | `*`  | magenta                |
| warning   | `!`  | yellow                 |
| caution   | `x`  | red                    |

Under an agent, `help` prints only the agents' docs, as plain markdown,
`unbuilt` among them, and refuses a person's topic; `--human` prints it:

```text
$ cttt help selector

help topic 'selector' is for people; agents read 'cttt help language', and 'cttt help unbuilt' for what isn't built yet
```

`--search` prints only the sections, heading to heading, that hold every word,
case aside, across the topics the reader can open, or in the topic given. Each
comes under its topic and heading, with the command printing the whole topic; no
section holding the words is an error, exit 1:

```text
$ cttt help --search "unquoted text"

## errors: `unquoted-text` ('cttt help errors')
Text without quotes, in an attribute selector or as a value, ...
```

Several sections running past 3,000 characters print as their headings alone,
each with its command, so a word more narrows them:

```text
$ cttt help --search "custom property"

13 sections hold 'custom property'; add a word, or open one:
## sheet: Names ('cttt help sheet')
## selector: Subtype selectors ('cttt help selector')
## declaration: Declaration ('cttt help declaration')
...
```

`@require` and `@import` paths not starting with `./`, `../` or `/` are looked
up in each `--lib`, then `BAKE_LIB` (split like `PATH`).

## Options

| Option                           | For       | Does                                    |
| -------------------------------- | --------- | --------------------------------------- |
| `--mode development\|production` | all       | production fails on warnings;           |
|                                  |           | `dev`, `prod` for short                 |
| `--format text\|json\|yaml`      | all       | text, or one document                   |
|                                  |           | ([agents/cli.md](agents/cli.md))        |
| `--color auto\|always\|never`    | all       | colours; auto colours a                 |
|                                  |           | terminal                                |
| `--lib <dir>`                    | all       | adds a search path; repeats             |
| `--agent`                        | all       | YAML, no colours and the                |
|                                  |           | agents' docs; on under an               |
|                                  |           | agent                                   |
| `--human`                        | all       | as for a person, even under             |
|                                  |           | an agent, as `BAKE_AGENT=0`             |
| `--timings`                      | all       | prints each stage's time on             |
|                                  |           | stderr                                  |
| `-h`, `--help`                   | all       | prints every option                     |
| `--search <words>`               | `help`    | prints only the sections                |
|                                  |           | holding every word                      |
| `--dry`                          | `run`     | writes nothing, saying what             |
|                                  |           | it would write                          |
| `--misses`                       | `inspect` | adds what missed to what hit            |
| `--id`                           | `inspect` | reads the selector as a ref             |
|                                  |           | ID                                      |
| `--limit <n>`                    | `inspect` | stops the answer at `n`                 |
|                                  |           | lines, 1000 by default                  |
| `--skip-functions`               | `check`   | leaves function names                   |
|                                  |           | unchecked; not built yet                |
| `--functions "<command>"`        | all       | starts a [plugin](plugins.md#modes) for |
|                                  |           | functions; not built                    |
| `--guest`, `BAKE_GUEST=1`        | all       | takes functions from a parent           |
|                                  |           | process; not built                      |
| `--timeout <ms>`                 | all       | the plugin's limit per                  |
|                                  |           | answer, 500 by default; not             |
|                                  |           | built                                   |

## Output

```text
$ cttt
main.ctts:8:36: warning: no tier 'compliance', so audit goes last [missing-index-entry]   ← stderr: problems first
wrote .ctt/pages.json                                                                     ← stdout: the result
ran 3 sheets into 1 file in 1.1 ms                                                        ← stderr: a summary

$ cttt
main.ctts:13:3: error: page 'Order' is missing 'path', but the schema requires it [required-missing]
hint: cttt inspect target 'page#order::path' --misses  ← a next step
```

Every problem reads `file:line:col: severity: message [code]`, as gcc and clang
print theirs, so an editor's quickfix list reads it; "did you mean" ends the
message when a name is close, and the code names its section in
[errors](language/errors.md). Bake reports every error it finds, and with any
error it writes nothing. The same input always prints the same output.

| Exit | Meaning                                                         |
| ---- | --------------------------------------------------------------- |
| 0    | success, with or without warnings in dev                        |
| 1    | a build error, a file cttt couldn't write, or a warning in prod |
| 2    | a usage error: an unknown option or value, no entry sheet       |

A usage error prints the usage after its message, but under an agent, where the
message stands alone.

## Colour and links

On a terminal, output is coloured and every location is a link, unless `TERM` is
`dumb` or `NO_COLOR` is set; `--color` overrides. `BAKE_HYPERLINK` sets the
link, `file://{host}{path}` by default: `vscode://file{path}:{line}:{column}`
opens the exact spot. Without colour, `->` stands for `→` and `X ... X` marks
struck lines.
