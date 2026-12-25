# Tool

```sh
cttt                                   # runs main.ctts in this folder
cttt app                               # runs app/main.ctts
cttt ./theme.ctts                      # runs another entry sheet
cttt --dry                             # everything but writing files
cttt check                             # check the sheets only: fast, for every change
cttt inspect source Order --id         # what Order got, and why
cttt --mode production                 # fail on warnings, for CI
cttt help rule                         # a doc, from the binary
cttt help function plural              # a function's page
cttt help --search "unquoted text"     # only the sections holding these words
```

```text
cttt help [<topic> [<name>]] [--search <words>]
cttt [<entry>] [run] [--dry] [options]
cttt [<entry>] inspect <rule-kind> <selector> [--id] [--misses [<selector>]] [--limit <n>] [options]
cttt [<entry>] check [options]
      │
      └ a sheet, or a folder holding main.ctts; the current folder by default
```

`run`, the default, writes what the sheets' [`@export`](../lang/export.md)s
name. `check` parses and checks the sheets and schemas, without importing trees
or running rules. `inspect` explains a run ([inspect.md](inspect.md)).

A command word is always the command. Write `./run` for a folder named `run`.

`help` prints a doc, carried in the binary. Alone, it lists them.

Each function's page is a topic of its own: `function`, then its name. So is
each pseudo-extension's: `selector`, then its name. That's how Go's
`go help mod tidy` works. It prints the markdown as a terminal shows it, in
colour as `inspect` does:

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

Under an agent, `help` prints only the agents' docs, as plain markdown. It
refuses a person's topic, which `--human` prints:

```text
$ cttt help selector

help topic 'selector' is for people; agents read 'cttt help language'
```

A topic the agents' index reads by section prints only its section names:

```text
$ cttt help attribute

attribute <name>  string, number, boolean, literal, json, any, enum, union,
                  node, family, rel

Print one section: cttt help attribute string
```

`--search` prints only the sections, heading to heading, that hold every word,
case aside. It searches the topics the reader can open, or the topic given. Each
section comes under its topic and heading, with the command that prints the
whole topic. When no section holds the words, it's an error, exit 1:

```text
$ cttt help --search "unquoted text"

## errors: `unquoted-text` ('cttt help errors')
Text without quotes, in an attribute selector or as a value, ...
```

When several sections run past 3,000 characters, they print as their headings
alone, each with its command. A word more narrows them:

```text
$ cttt help --search "custom attribute"

18 sections hold 'custom attribute'; add a word, or open one:
## language: Key Concepts ('cttt help language')
## sheet: Sheet ('cttt help sheet')
## sheet: Names ('cttt help sheet')
...
```

`@require` and `@import` paths that don't start with `./`, `../` or `/` are
looked up in each `--lib`, then `CTT_LIB` (split like `PATH`).

## Install

`misc/install/install.sh` installs `cttt` from the repository's GitHub releases,
or uninstalls it. `install.ps1`, beside it, does the same on Windows:

```sh
misc/install/install.sh                             # the latest release, into ~/.local/bin
misc/install/install.sh 0.0.0                       # release v0.0.0
misc/install/install.sh uninstall                   # removes it
CTT_INSTALL_DIR=/opt/bin misc/install/install.sh    # into another folder
```

```powershell
misc\install\install.ps1              # the latest release, into %LOCALAPPDATA%\Programs\cttt
misc\install\install.ps1 0.0.0        # release v0.0.0
misc\install\install.ps1 uninstall    # removes it, and its PATH entry
```

Or run them straight from GitHub, without cloning the repository. The arguments
are the same:

```sh
url=https://raw.githubusercontent.com/mouseless/ctt/main/misc/install/install.sh
curl -fsSL $url | sh                  # the latest release
curl -fsSL $url | sh -s -- 0.0.0      # release v0.0.0
curl -fsSL $url | sh -s -- uninstall  # removes it
```

```powershell
$url = 'https://raw.githubusercontent.com/mouseless/ctt/main/misc/install/install.ps1'
irm $url | iex                                     # the latest release
& ([scriptblock]::Create((irm $url))) 0.0.0        # release v0.0.0
& ([scriptblock]::Create((irm $url))) uninstall    # removes it
```

The script checks the archive against the release's `SHA256SUMS` before it
installs anything.

## Options

| Option                           | For       | Does                               |
| -------------------------------- | --------- | ---------------------------------- |
| `--mode development\|production` | all       | production fails on warnings;      |
|                                  |           | `dev`, `prod` for short            |
| `--format text\|json\|yaml`      | all       | text, or one document              |
|                                  |           | ([agents/tool.md](agents/tool.md)) |
| `--color auto\|always\|never`    | all       | colours; auto colours a            |
|                                  |           | terminal                           |
| `--lib <dir>`                    | all       | adds a search path; repeats        |
| `--agent`                        | all       | YAML, no colours and the           |
|                                  |           | agents' docs; on under an          |
|                                  |           | agent                              |
| `--human`                        | all       | as for a person, even under        |
|                                  |           | an agent, as `CTT_AGENT=0`         |
| `--timings`                      | all       | prints each stage's time on        |
|                                  |           | stderr                             |
| `-h`, `--help`                   | all       | prints every option                |
| `--version`                      | all       | prints the version, `cttt 0.0.0`   |
| `--search <words>`               | `help`    | prints only the sections           |
|                                  |           | holding every word                 |
| `--dry`                          | `run`     | writes nothing, saying what        |
|                                  |           | it would write                     |
| `--max-depth <n>`                | `run`,    | fails a target build deeper than   |
|                                  | `inspect` | `n` levels, 1000 by default        |
| `--misses [<selector>]`          | `inspect` | adds what missed to what hit, only |
|                                  |           | on the selector's nodes if given   |
| `--id`                           | `inspect` | reads the first selector as a ref  |
|                                  |           | ID, never `--misses`' one          |
| `--no-group-diagnostics`         | all       | prints an error repeated at one    |
|                                  |           | place on every node, not once      |
| `--limit <n>`                    | `inspect` | stops the answer at `n`            |
|                                  |           | lines, 20 by default, an agent's 5 |

## Output

```text
$ cttt
main.ctts:8:36: warning: no tier 'compliance', so audit goes last [missing-index-entry]   ← stderr: problems first
wrote .ctt/pages.json                                                                     ← stdout: the result
ran 3 sheets into 1 file in 1.1 ms                                                        ← stderr: a summary

$ cttt
main.ctts:13:3: error: page 'Order' is missing 'path', but the schema requires it [required-missing]
13 |   path: string;                                     ← the line it points at
   |   ^
  hint: cttt inspect target 'Order::path' --id --misses  ← a next step
```

Every problem reads `file:line:col: severity: message [code]`, as gcc and clang
print theirs. So an editor's quickfix list reads it. "Did you mean" ends the
message when a name is close. The code names its section in
[errors](../lang/errors.md).

Below it comes the line it points at, with a `^` under its column, as rustc
shows it. The gutter is gray and the `^` bold. A line longer than 120 characters
shows the 120 around the `^`, with `...` where it's cut. `--format json` and
`yaml` leave it out.

A run reports every error it finds, and with any error it writes nothing. The
same input always prints the same output.

One problem at one place, on several nodes, prints once, the first node's, then
`(and 5 more nodes, same error)`. `--format json` and `yaml` give it `more: 5`.
`--no-group-diagnostics` prints each.

A run prints a line per file it writes: `wrote`, or `would write` with `--dry`.
It prints the first 7 only, then `(... 3 more)` for the rest. `--format json`
and `yaml` list every file.

| Exit | Meaning                                                         |
| ---- | --------------------------------------------------------------- |
| 0    | success, with or without warnings in dev                        |
| 1    | a build error, a file cttt couldn't write, or a warning in prod |
| 2    | a usage error: an unknown option or value, no entry sheet       |

A usage error prints the usage after its message. Under an agent, the message
stands alone.

## Colour and links

On a terminal, output is coloured and every location is a link. That's off when
`TERM` is `dumb` or `NO_COLOR` is set, and `--color` overrides both.

`CTT_HYPERLINK` sets the link, `file://{host}{path}` by default.
`vscode://file{path}:{line}:{column}` opens the exact spot. Without colour, `->`
stands for `→`, and `X ... X` marks struck lines. An inspect line shows its
rule's place, and links to the declaration that gave the name.
