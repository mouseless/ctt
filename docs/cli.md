# CLI

How to run `bake` and read what it prints. What the language does is in
[language/](language/README.md).

```sh
bake                                        # bake main.bake in this folder
bake app                                    # bake app/main.bake
bake --dry                                  # do everything but write files
bake inspect Order.Cancel --id --why        # why Order.Cancel has its values
bake inspect ':type' entity --why-not       # why some types aren't entities
bake inspect '*' --why --why-not > all.log  # everything, for every member
```

## Commands

```text
bake [<entry>] [run] [--dry] [options]
bake [<entry>] inspect <target> [<name>] [--id] [--why] [--why-not] [options]
bake [<entry>] check [--skip-functions] [options]
```

- **`run`** (the default) bakes the entry sheet and writes what its
  [`export`](language/sheets.md#export) names. `--dry` runs the same but writes
  nothing.
- **`inspect`** explains a run and writes nothing ([inspect](#inspect)).
- **`check`** parses and checks the sheets, metamodel included, without loading
  the model or running the rules: fast enough to run on every change. Like a
  run, it reports warnings, fails on them with `--mode production`, and writes
  nothing; stderr ends with `checked 6 sheets in 1.3 ms`.

**The entry** comes first, before the command. It's a sheet, or a folder
holding `main.bake`; without one, bake uses the current folder. So `bake`,
`bake .`, `bake run` and `bake ./main.bake run` all do the same. A word that
names a command is always the command: write `./run` for a folder called
`run`.

**Search paths** are where bake looks for an import or `src:` path that doesn't
start with `./`, `../` or `/`: each `--lib` in order, then `BAKE_LIB` (split
like `PATH`).

## Options

| Option                           | For       | What it does                                                                                 |
| -------------------------------- | --------- | -------------------------------------------------------------------------------------------- |
| `--mode development\|production` | all       | development (default) reports warnings; production fails on them; `dev` and `prod` for short |
| `--format text\|json\|yaml`      | all       | text (default), or one [JSON](#json) or YAML document                                        |
| `--color auto\|always\|never`    | all       | colours; auto colours a terminal                                                             |
| `--lib <dir>`                    | all       | adds a search path; repeats                                                                  |
| `--timings`                      | all       | prints each stage's time on stderr                                                           |
| `--agent`                        | all       | `--format yaml --color never`, unless given otherwise ([agents](#agents))                    |
| `-h`, `--help`                   | all       | prints the usage                                                                             |
| `--dry`                          | `run`     | writes nothing, saying what it would write                                                   |
| `--why`, `--why-not`             | `inspect` | the questions to answer                                                                      |
| `--id`                           | `inspect` | reads the target as a full id, not a selector                                                |
| `--skip-functions`               | `check`   | leaves function names unchecked; not built yet                                               |

An option meant for one command is unknown to the others.

### Agents

`--agent` turns on by itself under an agent: with `BAKE_AGENT=1`, with `AGENT`
set (the variable an agent sets with its name, as the agents.md proposal has
it), or with an agent's own variable: `CLAUDECODE`, `CURSOR_AGENT`,
`GEMINI_CLI`, `CODEX_SANDBOX` or `CLINE_ACTIVE`. `BAKE_AGENT=0` turns it off.

Not built yet; each is accepted and says so:

| Option                    | What it will do                                                 |
| ------------------------- | --------------------------------------------------------------- |
| `--functions "<command>"` | starts a plugin for functions ([host mode][functions])          |
| `--guest`, `BAKE_GUEST=1` | takes functions from a parent process ([guest mode][functions]) |
| `--timeout <ms>`          | the plugin's time limit per answer; 500 by default              |

[functions]: plugins.md#modes

## Output and exit codes

**Stdout** holds only the result: `wrote <file>` per file (`would write` with
`--dry`), or inspect's answers. The same input always prints the same output.
In guest mode stdout is the plugin protocol, so the result goes to the parent.

**Stderr** holds problems first, then a summary:

```text
main.bake:2:3: error: unknown setting 'ordr'; did you mean 'order'?
baked 3 sheets into 1 file in 1.1 ms
```

- Every problem reads `file:line:col: severity: message`, with "did you mean"
  when a name is close, one per line. Bake lists every error it finds
  ([which, and how](language/errors.md)).
- Some add a next step, as git does:
  `hint: bake inspect 'Order' ui-route.path --id --why-not`, or
  `hint: add a search path with --lib or BAKE_LIB`.
- Warnings come first. With `--mode production` they're errors, and nothing is
  written.
- A run with nothing to export says `nothing exported (export adds model,
  pages, locale)`.

| Exit | Meaning                                                         |
| ---- | --------------------------------------------------------------- |
| 0    | success, with or without warnings in dev                        |
| 1    | a build error, a file bake couldn't write, or a warning in prod |
| 2    | a usage error: an unknown option or value, no entry sheet       |

## inspect

`bake inspect <target> [<name>]` explains what happened to some members.

**The target** says which members:

- a selector, as in a sheet: `':method#cancel'`;
- with `--id`, a [full id](language/model.md), as headings print it:
  `Order`, `Order.Cancel`, `Customer.Delete.id` (every member with that id,
  overloads included);
- `'*'` for every member (quote it, or the shell expands it);
- a rule's location, `rules/base.bake:8:3`: with `--why`, each member it touched
  and the history of each value it touched, so its lines show winning or struck
  under what beat them. With `--why-not`, why it hit nothing; not built yet.

**The questions:**

- `--why` shows each value's history: what set it, and what it overrode.
- `--why-not` shows why a member didn't get something: each rule that would
  have added it, and what that rule expected, judged as the member was when
  the rule ran, not as it ends up.
- Give both to get both answers, `--why`'s first.

When nothing matches, or the target doesn't parse, but it is a member's full
id, bake suggests `--id`: `hint: bake inspect 'Order.Cancel' --id --why`.

**The name** narrows the answer to one annotation (`dangerous`) or one
property (`ui-route.path`), for both questions. Without it, `--why` shows every
value and `--why-not` every miss.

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

How to read it:

- Each member gets a heading (`why -> method Order.Cancel`), then each value
  or name, then its lines.
- A line starts with the rule's order (`M±O+0000`, as in baked's inspect) and
  ends with the rule's location. An arrow sets off the parts in between: the
  rule's reason (its comment) or what it expected.
- An order reads most significant part first, as [orders](language/order.md)
  sort: the tier's first letter, the phase (`±` build, `~` configure), the
  level's first letter, and the offset as four signed digits. `M±B+0000` is a
  main build at base level, at zero; `T~O-4990` a theme configure at override
  level, at `min`. A global order shows `???`.
- In `--why`, the winner comes first. Older lines it overrode are struck
  through (`~~…~~` in plain text). `+++` means added, `---` removed.
- A property shows its value instead of `+++`: `M~B+0000 "orders" …`. A
  value from the model has no order and reads `"order" from the model`.
- A multiple annotation keeps every add since its last removal; only older
  lines are struck.
- `--why-not` for a property also lists a rule whose selector matches but
  finds no annotation to set it on.
- When every rule adding an annotation hit, but a later rule removed it,
  `--why-not` shows that removal (`---`) instead of a note.
- An expectation reads `expected … but …`, with values in sheet syntax
  (`:method`, `#approve`, `.entity`), so you can copy them into a selector.
- When a rule has a comma list of selectors, each selector is its own path,
  and each miss gets its own line. Styled output grays the paths a line isn't
  about; plain output leaves them out.
- With nothing to show, a note says why: `(nothing matches)` under the target,
  `(no rules hit)`, `(every rule hits)`, `(every rule adding dangerous hits)`,
  `(no rule adds dangerous)`, and for a property
  `(every rule setting ui-route.path hits)` or `(no rule sets ui-route.path)`.

## JSON

`--format json` prints one JSON document on stdout instead of text: the same
data, without the layout. `--format yaml` (or `yml`) prints the same data as
YAML, shorter to read. Stderr then only carries `--timings` and usage
errors.

```json
{
  "files": ["obj/model.baked.json"],
  "dry": false,
  "diagnostics": [
    {
      "file": "main.bake",
      "line": 8,
      "column": 20,
      "severity": "warning",
      "message": "no layer 'compliance'; 'audit' goes last",
      "hint": null
    }
  ],
  "answers": []
}
```

- `files` lists the files written, or with `dry` the ones that would be.
- `diagnostics` holds the problems text prints on stderr; `hint` is the next
  step, or null.
- `answers` holds one answer per question `inspect` was asked.

**A `--why` answer**, from `bake inspect Customer.Delete dangerous --id --why`:

```json
{
  "question": "why",
  "target": "Customer.Delete",
  "id": true,
  "name": "dangerous",
  "members": [
    {
      "member": "Customer.Delete",
      "kind": "method",
      "values": [
        {
          "name": "dangerous",
          "history": [
            {
              "standing": true,
              "change": "added",
              "value": null,
              "paths": [0],
              "rule": {
                "file": "main.bake",
                "line": 11,
                "column": 3,
                "order": "M±B+0000",
                "selectors": [":type.entity :method#delete"],
                "reason": "deleting an entity can't be undone"
              }
            }
          ]
        }
      ]
    }
  ],
  "hint": null
}
```

- `id` says the target was read as a full id; `hint` is the suggested next
  step when nothing matched, else null.
- A `history` is newest first. `standing` is false where text strikes a line.
- `change` is `added`, `removed`, `set` (a property, with its `value`) or
  `from-model` (no `rule`).
- `paths` point into the rule's `selectors`: the ones that matched.
- A member with no history has empty `values`; asked about a name, it has one
  value with an empty `history`.

**A `--why-not` answer**, from
`bake inspect Order.Delete dangerous --id --why-not`:

```json
{
  "question": "why-not",
  "target": "Order.Delete",
  "id": true,
  "name": "dangerous",
  "members": [
    {
      "member": "Order.Delete",
      "kind": "method",
      "names": [
        {
          "name": "dangerous",
          "rules": 1,
          "misses": [
            {
              "paths": [0],
              "expected": "expected an owner to match :type.entity but none does",
              "rule": {
                "file": "main.bake",
                "line": 11,
                "column": 3,
                "order": "M±B+0000",
                "selectors": [":type.entity :method#delete"],
                "reason": "deleting an entity can't be undone"
              }
            }
          ]
        }
      ]
    }
  ],
  "hint": null
}
```

- `rules` counts the rules that add or set the name. No misses with `rules`
  at 0 means no rule adds it; above 0, every rule hits.
- `removal` is the rule that took the annotation off after every adding rule
  hit, with its `change` and `rule`; otherwise null.
- `paths` point at the selectors the miss is about.
- Without a name, `names` lists only the names with misses.
- A target naming nothing gives empty `members`.

## Colour and links

Output is coloured on a terminal, unless `TERM` is `dumb` or `NO_COLOR` is set;
`--color always|never` overrides. Plain output keeps the meaning without
colour: `->` for `→`, `~~…~~` around overridden lines, quotes around reasons.

Coloured output makes every location a terminal link, `file://{host}{path}` by
default. `BAKE_HYPERLINK` sets another format with `{host}`, `{path}`, `{line}`
and `{column}`: `vscode://file{path}:{line}:{column}` opens the exact spot.
