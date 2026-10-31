# CLI

How `bake` is run and what it prints, for people and agents first: text in, text
out, nothing running. What the language does is in [specs.md](specs.md).

## Commands

```text
bake [<entry>] [run] [--dry] [options]
bake [<entry>] inspect <target> [<name>] [--why] [--why-not] [options]
bake [<entry>] check [--skip-functions] [options]
```

Not built yet: `check` and every option marked *new*; `check`, the function
options and `BAKE_GUEST` are accepted and say they're not supported yet.

- The entry sheet, if given, comes before the command. A folder means the
  `main.bake` in it, and none means the current folder: `bake`, `bake .`,
  `bake run` and `bake ./main.bake run` are the same, and so for every
  command. A command's name always reads as the command; `./run` names a
  folder called `run`.
- `bake` means `bake run`: it bakes the entry sheet. The sheets say everything
  else: the model and metamodel, what to export and where. Files go where the
  entry sheet's `export` says, relative to it; without `export`, nothing is
  written. `--dry` runs in full and writes nothing.
- `bake check` parses and checks the sheets, loading the metamodel but not
  the model, fast enough for an agent or an editor to run on every change.
  Function names are checked against the standard library, plus the plugin's
  with `--functions`; `--skip-functions` leaves them unchecked.
- `bake inspect` answers questions about a run and writes no files
  ([inspect](#inspect)).
- Search paths, for imports and `src:` paths that don't start with `./`, `../`
  or `/`: every `--lib`, in order, then `BAKE_LIB`, split like `PATH`.

| Option                        | Command   | Meaning                                                           |
| ----------------------------- | --------- | ----------------------------------------------------------------- |
| `<entry>`                     | every     | the entry sheet, or a folder with `main.bake`; `.` by default     |
| `--mode dev\|prod`            | every     | dev (default) reports warnings and goes on; prod fails on them    |
| `--color auto\|always\|never` | every     | styled output; auto styles a terminal                             |
| `--lib <dir>`                 | every     | a search path; repeats                                            |
| `--timings`                   | every     | each stage's time on stderr: parse, prepare, run, write           |
| `--format text\|json`         | every     | text (default) or one JSON document                               |
| `--agent`                     | every     | *new*: the options for running under an agent (`--format json`…)  |
| `--functions "<command>"`     | every     | *new*: the plugin to start for functions ([host mode][functions]) |
| `--guest`                     | every     | *new*: a parent registers the functions ([guest mode][functions]) |
| `--timeout <ms>`              | every     | *new*: the plugin's limit per answer; 500 by default              |
| `-h`, `--help`                | every     | the usage                                                         |
| `--dry`                       | `run`     | write nothing, saying what it would write                         |
| `--why`, `--why-not`          | `inspect` | the questions it answers ([inspect](#inspect))                    |
| `--skip-functions`            | `check`   | *new*: leave function names unchecked                             |

An option only one command takes is unknown to the others.

`BAKE_AGENT=1` and `BAKE_GUEST=1` do what `--agent` and `--guest` do.

[functions]: specs.md#functions

## Streams and exit codes

- Stdout is data only, deterministic: `wrote …` per file (`would write …`
  with `--dry`), or the answers. In guest mode it carries the protocol, and
  that data goes to the parent.
- `--format json` prints one JSON document on stdout when the command ends
  ([JSON](#json)); exit codes don't change.
- Stderr carries diagnostics, then a summary: `baked 3 sheets into 1 file in
  1.1 ms`, or `; nothing exported (export adds model, pages, locale)`.
- Diagnostics share one format, `file:line:col: severity: message`, with a "did
  you mean" hint where a name is close. Some add a second line with a command
  to run next, as git does:
  `hint: bake inspect ':type#order' ui-route.path --why-not`.
  Warnings come first; `--mode prod` prints them as errors and stops before
  writing.

| Exit | When                                                                 |
| ---- | -------------------------------------------------------------------- |
| 0    | the run succeeded, warnings or not in dev                            |
| 1    | a build error, a file that couldn't be written, or a warning in prod |
| 2    | a usage error: an unknown option or value, a missing entry sheet     |

## inspect

`bake inspect <target> [<name>]` answers about the members the target names:

- The target is a full id (`Order.Cancel`, starting with a letter), a selector
  (`':method#cancel'`), `'*'` for every member (quoted for the shell), or a
  rule's location (`rules/base.bake:8:3`): `--why` shows the members it hit
  and what each declaration won or lost to, `--why-not` the members it missed
  and why.
- `--why` shows each value's history, `--why-not` why the members didn't get
  something; both together give both answers, `--why`'s first, separated by
  a blank line. Neither is a usage error.
- One target and one name serve both flags. `<name>` narrows both to one
  annotation or property, `--why` to its history; without it, `--why` shows
  every value and `--why-not` every miss. A full trace is
  `bake inspect '*' --why --why-not > inspect.log`.

`--why` shows each value's history like devtools' styles pane: the winner first,
then what it overrode, struck, most recent first. `--why-not` asks why the
members didn't get `<name>` (an annotation; roles and components later) and
lists the rules that add it and miss, each with what it expected and what the
member has. For an annotation's property, `<name>` is `ui-route.path`: the rules
that set it and miss, including one whose selector matches a member without the
annotation, since there is nothing to configure there. Without a name, it lists
every rule's misses, grouped by the annotation each one places.

```text
$ bake inspect ':method#cancel' --why
why -> method Order.Cancel
  dangerous
    M±O+0000 --- :type#order :method#cancel -> "can be reopened" -> rules/overrides.bake:3:3
  ~~M±B+0000 +++ :type.entity :method#cancel -> rules/domain.bake:14:3~~

$ bake inspect ':method#approve' dangerous --why-not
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

## JSON

`--format json` prints one document on stdout, the same data as text without
its layout; stderr is left to `--timings` and usage errors. For
`bake inspect ':method#delete' dangerous --why --why-not --format json`:

```json
{
  "files": ["obj/model.baked.json"],
  "dry": false,
  "diagnostics": [
    {"file": "main.bake", "line": 8, "column": 20, "severity": "warning",
     "message": "no layer 'compliance'; 'audit' goes last", "hint": null}
  ],
  "answers": [
    {"question": "why", "selector": ":method#delete", "name": "dangerous", "members": [
      {"member": "Customer.Delete", "kind": "method", "values": [
        {"name": "dangerous", "history": [
          {"standing": true, "change": "added", "value": null, "paths": [0],
           "rule": {"file": "main.bake", "line": 11, "column": 3, "order": "M±B+0000",
                    "selectors": [":type.entity :method#delete"],
                    "reason": "deleting an entity can't be undone"}}]}]},
      {"member": "Order.Delete", "kind": "method", "values": [
        {"name": "dangerous", "history": []}]}]},
    {"question": "why-not", "selector": ":method#delete", "name": "dangerous", "members": [
      {"member": "Order.Delete", "kind": "method", "names": [
        {"name": "dangerous", "rules": 1, "misses": [
          {"paths": [0], "expected": "expected an owner to match :type.entity but none does",
           "rule": {"file": "main.bake", "line": 11, "column": 3, "order": "M±B+0000",
                    "selectors": [":type.entity :method#delete"], "reason": "deleting an entity can't be undone"}}]}]}]}
  ]
}
```

- `files` lists what was written, or with `dry` what would be.
- A history is newest first; `standing` is false where text strikes a line.
  `change` is `added`, `removed`, `set` (a property, its `value` as JSON) or
  `from-model`, which has no `rule`.
- `paths` index the rule's `selectors`: the ones that matched, or that a miss
  is about.
- `rules` counts the rules that add or set the name, so no misses with `rules`
  at 0 reads `(no rule adds …)` in text, and above 0 `(every rule … hits)`.
  Without a name, `names` lists only the names with misses.
- A member with no history has empty `values`, or with a name one value whose
  `history` is empty; a selector matching nothing has empty `members`.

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
