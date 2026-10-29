# CLI

How `bake` is run and what it prints, for people and agents first: text in, text
out, nothing running. What the language does is in [specs.md](specs.md).

## A run

```text
bake [<entry.bake>] [--mode dev|prod] [--color auto|always|never]
     [--lib <dir>]... [--timings]
     [--why <selector>] [--why-not <selector> <name>] [--show-every-miss]
```

- The entry sheet is `main.bake` in the current folder unless one is given; it
  imports the rest, and the sheets say everything else: the model and
  metamodel, plugins, what to export and where.
- Files go where the entry sheet's `export` says, relative to it; without
  `export`, nothing is written.
- `--why` and `--why-not` answer questions about the run and write no files.
- Search paths, for imports and `src:` paths that don't start with `./`, `../`
  or `/`: every `--lib`, in order, then `BAKE_LIB`, split like `PATH`.

| Option                        | Meaning                                                            |
| ----------------------------- | ------------------------------------------------------------------ |
| `<entry.bake>`                | the entry sheet; `main.bake` by default                            |
| `--mode dev\|prod`            | dev (default) reports warnings and goes on; prod fails on them     |
| `--color auto\|always\|never` | styled output; auto styles a terminal                              |
| `--lib <dir>`                 | a search path; repeats                                             |
| `--timings`                   | each stage's time on stderr: parse, prepare, run, write            |
| `--why <selector>`            | each value's history on the members the selector matches           |
| `--why-not <selector> <name>` | why those members didn't get `<name>`                              |
| `--show-every-miss`           | lets `--why-not` go without a name and list every rule that misses |
| `-h`, `--help`                | the usage                                                          |

`--why` and `--why-not` repeat; their answers are separated by a blank line.
`--why ':member'` answers for every member: a whole run's trace.

## Streams and exit codes

- Stdout is data only, deterministic: `wrote …` per file, or the answers.
- Stderr carries diagnostics, then a summary: `baked 3 sheets into 1 file in
  1.1 ms`, or `; nothing exported (export adds model, pages, locale)`.
- Diagnostics share one format, `file:line:col: severity: message`, with a "did
  you mean" hint where a name is close. Some add a second line with a command
  to run next, as git does: `hint: bake --why-not ':type#order' ui-route.path`.
  Warnings come first; `--mode prod` prints them as errors and stops before
  writing.

| Exit | When                                                                 |
| ---- | -------------------------------------------------------------------- |
| 0    | the run succeeded, warnings or not in dev                            |
| 1    | a build error, a file that couldn't be written, or a warning in prod |
| 2    | a usage error: an unknown option or value, a missing entry sheet     |

## why and why-not

`--why` shows each value's history like devtools' styles pane: the winner first,
then what it overrode, struck, most recent first. `--why-not` asks why the
members didn't get `<name>` (an annotation; roles and components later) and
lists the rules that add it and miss, each with what it expected and what the
member has. For an annotation's property, `<name>` is `ui-route.path`: the rules
that set it and miss, including one whose selector matches a member without the
annotation, since there is nothing to configure there. With `--show-every-miss`
and no name, it lists every rule's misses, grouped by the annotation each one
places.

```text
$ bake --why ':method#cancel'
why -> method Order.Cancel
  dangerous
    M±O+0000 --- :type#order :method#cancel -> "can be reopened" -> rules/overrides.bake:3:3
  ~~M±B+0000 +++ :type.entity :method#cancel -> rules/domain.bake:14:3~~

$ bake --why-not ':method#approve' dangerous
why not -> method Order.Approve
  dangerous
    M±B+0000 :type.entity :method#delete -> expected name to be #delete but it is #approve -> rules/domain.bake:14:3
```

- A heading says which question it answers, then the member; the value or the
  asked name sits below it, and the lines below that.
- Columns line up: the order name leads every line in a fixed-width column, as
  in baked's inspect (model values leave it blank: `from the model`), `+++` and
  `---` mark what was added and removed, and the file:line:col ends the line.
- An arrow sets off each part after the path: the reason or the expectation,
  then the location.
- Each selector of a comma list is its own path. `--why-not` gives each miss
  its own line; styled output grays the paths a line isn't about, in `--why`
  the ones that didn't match.
- An expectation reads `expected <kind|name|annotations|an owner> … but …`,
  with values in sheet syntax (`:method`, `#approve`, `.entity`,
  `[path="orders"]`), so they can be copied into a selector.
- An annotation's property is its own value, `ui-route.path`, and its lines
  show the value where `+++` would be: `M~B+0000 "orders" :type#order -> …`.
  A value from the model reads `"order" from the model`.
- A multiple annotation keeps every add: each line since its last removal
  stands, and only older ones are struck.
- Members with nothing to show say `(no rules hit)`, `(every rule hits)`,
  `(every rule adding <name> hits)`, `(no rule adds <name>)`, and for a
  property `(every rule setting <name> hits)` or `(no rule sets <name>)`.

## Styling

A stream is styled when it is a terminal, `TERM` isn't `dumb` and `NO_COLOR` is
unset; `--color always|never` overrides. Plain output carries the same text
without styling, with symbols where style would carry meaning; it is ASCII
except for the build phase's `±` in order names.

| Part                                | Styled             | Plain   |
| ----------------------------------- | ------------------ | ------- |
| `why` / `why not`, leading a member | green / red, bold  | as is   |
| member (`type Customer`)            | yellow, bold       | as is   |
| value or asked name (`entity`)      | magenta            | as is   |
| order name                          | gray               | as is   |
| file:line:col                       | gray, a link       | as is   |
| `+++` / `---` (added / removed)     | green / red        | as is   |
| reason                              | cyan italic        | quoted  |
| an overridden line                  | gray, struck       | `~~…~~` |
| `(no rules hit)` and the like       | gray               | as is   |
| an arrow before a part              | `→`                | `->`    |
| `--why-not`'s expectation           | cyan italic        | as is   |
| its values (`:type`, `#order`)      | cyan italic, bold  | as is   |
| a diagnostic's `file:line:col:`     | bold, a link       | as is   |
| `error:` / `warning:`               | red / yellow, bold | as is   |
| `wrote` / a written file            | green / a link     | as is   |
| `baked` / its timing and hint       | green, bold / gray | as is   |

Plain output opens a struck line's `~~` inside its indent, so it lines up with
its neighbours.

**Links.** Styled output makes every location a terminal hyperlink (OSC 8),
`file://{host}{path}` by default. `BAKE_HYPERLINK` sets another format with
`{host}`, `{path}`, `{line}` and `{column}`, as ripgrep's `--hyperlink-format`
does: `vscode://file{path}:{line}:{column}` opens the exact spot.
