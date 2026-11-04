# CLI

How to run `bake` and read what it prints. What the language does is in
[language/](language/README.md).

```sh
bake                                              # bake main.bake in this folder
bake app                                          # bake app/main.bake
bake --dry                                        # do everything but write files
bake inspect annotations Order.Cancel --id        # what Order.Cancel got, and why
bake inspect annotations 'type::entity' --misses  # why some types aren't entities
bake inspect annotations '*' --misses > all.log   # everything, for every member
```

## Commands

```text
bake [<entry>] [run] [--dry] [options]
bake [<entry>] inspect <target> <selector> [<property>] [--id] [--misses] [--limit <n>] [options]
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
| `--misses`                       | `inspect` | adds what missed to what hit                                                                 |
| `--id`                           | `inspect` | reads the selector as a full id                                                              |
| `--limit <n>`                    | `inspect` | stops the answer at `n` lines, 1000 by default                                               |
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
- Some add a next step, as git does: `hint: bake inspect annotations
  'Order::ui-route' path --id --misses`, or `hint: add a search path with --lib
  or BAKE_LIB`.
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

`bake inspect <target> <selector> [<property>]` explains what happened: what hit
some members, and with `--misses`, what didn't.

**The target** is the target block the selector belongs to, as in a sheet:
`annotations`, `relations`, `slots` or `nodes`. It says which tree the selector
walks and what a pseudo-element means: `type#order::query` is the annotation
with `annotations`, the link with `relations`. Only `annotations` is built yet;
the others say "not supported yet".

**The selector** says which members:

- a selector, as in a sheet: `'method#cancel'`. A pseudo-element names what to
  explain: `'method#cancel::dangerous'` is the `dangerous` annotation, and in
  `inspect` it names it even on a member that lacks it;
- with `--id`, a [full id](language/model.md), as headings print it, with an
  optional pseudo-element: `Order`, `Order.Cancel::dangerous`,
  `Customer.Delete.id` (every member with that id, overloads included); `--id`
  works with `annotations` and `relations`;
- `'*'` for every member (quote it, or the shell expands it);
- a rule's location, `rules/base.bake:8:3`, which needs no target: each member
  it touched and the history of each value it touched, so its lines show winning
  or struck under what beat them. With `--misses`, why it hit nothing; not built
  yet.

When nothing matches, or the selector doesn't parse, but it is a member's full
id, bake suggests `--id`: `hint: bake inspect annotations 'Order.Cancel' --id`.

**The property** narrows the answer to one property of the pseudo-element's
annotation: `bake inspect annotations 'type#order::ui-route' path`. Without a
pseudo-element, the answer covers every annotation; without a property, every
value of the pseudo-element.

**The answer** lists what hit: each value's history, what edited it and what it
overrode. `--misses` adds each rule that would have added or edited it but
didn't, and what that rule expected, judged as the member was when the rule ran,
not as it ends up.

```text
$ bake inspect annotations 'method#cancel'
method Order.Cancel
- dangerous
    M±O+0000 --- type#order method#cancel -> "can be reopened" -> rules/overrides.bake:3:3
  X M±B+0000 +++ type.entity method#cancel -> rules/domain.bake:14:3 X

$ bake inspect annotations 'method#approve::dangerous' --misses
method Order.Approve
- dangerous
    M±B+0000 ... type.entity method#delete -> expected name to be #delete but it is #approve -> rules/domain.bake:14:3

$ bake inspect annotations 'type#order::ui-route' path
type Order
+ ui-route.path
    M~O+0000 ~~~ "orders" type#order::ui-route -> rules/overrides.bake:3:3
  X M~B+0000 ~~~ "order" type.entity::ui-route -> rules/domain.bake:8:3 X
```

### Reading an answer

Take the first answer above, top to bottom.

**1. The heading.** `method Order.Cancel` is the member: its kind, then its full
id. It starts at column 0, light blue on a terminal. Give the full id back with
`--id` to ask about only this member.

**2. The name.** `- dangerous` is what the lines below are about, an annotation
or a property, at column 2. The sign before it says how the run ended: `+` the
member has it, `-` it doesn't. Here a rule removed `dangerous`, so it's `-`.

**3. The lines.** Each line under the name, at column 4, is one rule that
touched it, newest first. Read a line left to right:

```text
M±O+0000 --- type#order method#cancel -> "can be reopened" -> rules/overrides.bake:3:3
```

| Part                       | Says                                            |
| -------------------------- | ----------------------------------------------- |
| `M±O+0000`                 | when the rule ran: its order, below             |
| `---`                      | what the rule did: its marker, below            |
| `type#order method#cancel` | the rule's selector                             |
| `"can be reopened"`        | the rule's comment, its reason, when it has one |
| `rules/overrides.bake:3:3` | where the rule is                               |

| Marker | The rule   | Colour |
| ------ | ---------- | ------ |
| `+++`  | added it   | green  |
| `---`  | removed it | red    |
| `~~~`  | edited it  | yellow |
| `...`  | missed it  | gray   |

A `~~~` line puts the value it gave right after the marker: `~~~ "orders"`. On a
terminal the order is bold gray.

**4. Struck lines.** The first line is the one that won. Each older line it
overrode is struck through, and in plain text it reads `X … X` instead, two
columns to the left. In the first answer, the remove won over the add.

**5. Misses.** With `--misses`, rules that would have added or edited the name
but didn't join the lines, each where it ran, marked `...`. In place of a
reason, a miss says what the rule expected: `expected name to be #delete but it
is
#approve`. That's judged as the member was when the rule ran, not as it ends
up, and the values are in sheet syntax (`method`, `#approve`, `.entity`), so you
can copy them into a selector.

**6. Notes.** A note in parentheses says why where no line can:

| Note                                 | Means                                                   |
| ------------------------------------ | ------------------------------------------------------- |
| `(nothing matches)`                  | the selector matched no member                          |
| `(no rules hit; --misses shows why)` | a member or name with no lines                          |
| `(no rules hit or missed)`           | with `--misses`: a member no rule tries                 |
| `(no rule adds dangerous)`           | with `--misses`: the member lacks it, and no rule tries |

For a property, the last reads `(no rule edits ui-route.path)`. A name whose
rules all hit gets no note: its lines already say why it has it, or what took it
away.

### Reading an order

An order says when a rule ran, and so why one line beat another: the later one
wins. It packs a rule's [order](language/order.md) into eight characters, read
left to right, most significant first, as orders sort:

```text
M ± B +0000
│ │ │ └─ the position: an offset from zero, four signed digits
│ │ └─── the level's first letter: B for base, O for override
│ └───── the phase: ± build (add, remove), ~ configure (edit a value)
└─────── the tier's first letter: M for main, T for theme
```

Each part is read only when the parts before it tie. A later tier beats an
earlier one whatever the rest says; within a tier, configures run after builds;
within a phase, a later level beats an earlier one; then the higher position
wins.

| Order      | The rule's order        | Reads as                             |
| ---------- | ----------------------- | ------------------------------------ |
| `M±B+0000` | none, an `add:`         | main, build, base, at zero           |
| `M~B+0000` | none, a value (`path:`) | main, configure, base, at zero       |
| `M±O+0000` | `!override`             | main, build, override, at zero       |
| `M~B+0010` | `!+10`                  | main, configure, base, 10 after zero |
| `T~O-4990` | `!theme override min`   | theme, configure, override, at `min` |
| `M~B+4989` | `!max`                  | main, configure, base, at `max`      |
| `???+0005` | `!global +5`            | global: only the offset counts       |

`min` reads `-4990` and `max` `+4989`: 10 inside the slot's ends, `-5000` and
`+4999`. Only a layer's first letter shows, so two that start with the same
letter read alike; the location tells them apart.

In the first answer, `M±O+0000` beat `M±B+0000`: same tier and phase, and the
override level comes after base. On equal orders, the later sheet in import
order wins, then the later line.

### Details

- **Fields.** A rule that edits a member's own field (`type#order { note:
  "shipped"; }`) shows it as a name under the member, with `~~~` lines like a
  property's: `+ note`.
- **Values from the model.** What the model already had reads like a rule's
  line, with `##INIT##`, the initial value, in the order's place:
  `##INIT## +++` for an annotation, `##INIT## ~~~ "order"` for a property's or
  a field's value. Nothing follows the value: no selector, reason or location.
- **Hits that change nothing.** A removal that finds nothing to remove still
  shows, ending with `(nothing changed)`: it ran before what it meant to remove
  was added, or its parentheses picked no instance. Often that's the bug: a
  removal ordered too early.
- **Order of names.** Names come in the order they first changed. With
  `--misses`, names that only missed follow, in the order rules place them.
- **Multiple annotations.** A multiple annotation's own line keeps every add
  since its last removal; only older lines are struck. Its properties read per
  instance, with the instance's index, counted from 0 as in JavaScript, in the
  order the instances stand: `tag[0].label`, `tag[1].label`. A single annotation
  has none.
- **Comma lists.** When a rule has a comma list of selectors, each selector is
  its own path, and each miss gets its own line. Styled output grays the paths a
  line isn't about; plain output leaves them out.
- **Property misses.** With `--misses`, a property also lists a rule whose
  selector matches but finds no annotation to edit.
- **Long answers.** An answer stops at 1000 lines, hits and misses counted
  together, and ends with `(stopped at 1000 lines; narrow the selector or
  raise --limit)`. A name cut short gets no note. `--limit <n>` moves the
  stop.

### Nodes and slots

`inspect slots` and `inspect nodes` aren't built yet. A node has no name of its
own, since one member renders in many places, so its heading is its path from
the page root, in selector syntax and without members, then the member it
renders. A slot's positions read as members:

```text
$ bake inspect nodes 'page#orders data-table:method'
page#orders::content > data-panel::content > data-table, method Orders.List
+ rows
    T~B+0000 ~~~ 20 data-table -> rules/theme.bake:4:3
  X M~B+0000 ~~~ 10 data-table:method -> rules/ui.bake:20:3 X

$ bake inspect slots 'page#orders data-table:method::columns'
page#orders::content > data-panel::content > data-table::columns, method Orders.List
+ property Order.Name
    M±B+0000 +++ data-table:method::columns -> rules/slots.bake:3:3
- property Order.Notes
    M±B+0000 --- page#orders data-table:method::columns(#notes) -> rules/slots.bake:9:3
  X M±B+0000 +++ data-table:method::columns -> rules/slots.bake:3:3 X
```

The path is copyable: given back as the selector, it answers for that one node.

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
- `answers` holds `inspect`'s answer, a list of one.

**An answer**, from `bake inspect annotations 'Customer.Delete::dangerous' --id
--misses`:

```json
{
  "target": "annotations",
  "selector": "Customer.Delete::dangerous",
  "id": true,
  "property": null,
  "misses": true,
  "members": [
    {
      "member": "Customer.Delete",
      "kind": "method",
      "names": [
        {
          "name": "dangerous",
          "has": true,
          "rules": 2,
          "history": [
            {
              "standing": true,
              "action": "add",
              "result": "applied",
              "value": null,
              "paths": [0],
              "rule": {
                "file": "main.bake",
                "line": 11,
                "column": 3,
                "order": "M±B+0000",
                "selectors": ["type.entity method#delete"],
                "reason": "deleting an entity can't be undone"
              }
            },
            {
              "standing": false,
              "action": "add",
              "result": "missed",
              "expected": "expected name to be #delete but it is #remove",
              "paths": [0],
              "rule": {
                "file": "main.bake",
                "line": 14,
                "column": 3,
                "order": "M±B+0000",
                "selectors": ["type.entity method#remove"],
                "reason": null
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

- `id` says the selector was read as a full id, and `misses` whether misses were
  asked for; `hint` is the suggested next step when nothing matched, else null.
- `has` is the text's `+` or `-`: whether the member has the name when the run
  ends.
- A `history` is one list, newest first: the hits and, with `misses`, the
  misses, each where its rule ran. `standing` is false where text strikes a
  line, and on every miss.
- With `misses`, each name also counts its `rules`: how many add or edit it,
  what the notes say.
- `action` is what the line meant to do: `add` or `remove` an annotation, `edit`
  a property or a field (with its `value`), or `init` for what the model already
  had (no `rule`).
- `result` is what came of it: `applied`, `unchanged` (it hit, but changed
  nothing: a removal with nothing to remove) or `missed` (with its `expected`).
- `paths` point into the rule's `selectors`: the ones that matched, or the ones
  a miss is about.
- A member with no history has empty `names`; asked about a pseudo-element, it
  has one name with an empty `history`.
- A selector naming nothing gives empty `members`.
- `truncated: true` appears only when the answer stopped at `--limit`'s lines,
  leaving the rest out.

## Colour and links

Output is coloured on a terminal, unless `TERM` is `dumb` or `NO_COLOR` is set;
`--color always|never` overrides. Plain output keeps the meaning without colour:
`->` for `→`, `X … X` around overridden lines, quotes around reasons.

Coloured output makes every location a terminal link, `file://{host}{path}` by
default. `BAKE_HYPERLINK` sets another format with `{host}`, `{path}`, `{line}`
and `{column}`: `vscode://file{path}:{line}:{column}` opens the exact spot.
