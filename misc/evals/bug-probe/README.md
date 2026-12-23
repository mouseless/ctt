# Bug probe

Agents hunt for bugs in the code changed since a commit, the way a team would
hit them in everyday use. A judge keeps the bugs the `lang/` pages settle, and a
fixer turns each one into a case under `lang/specs/96-bugs/`, then fixes the
code. What the pages leave open goes to `PLAN.md` as a language question.

## Run stats

|        Run |     Base | Rounds | Found | Kept | Fixed | Lang |
| ---------: | -------: | -----: | ----: | ---: | ----: | ---: |
| 2026-12-23 | 98d4b5d9 |      3 |    36 |   21 |    20 |    5 |
| 2026-12-22 | 672cdfa3 |      2 |     0 |    0 |     0 |    0 |

## Running it

Build first with `make build`, as the probes run `tool/bin/cttt`. Write the
run's arguments to `runs/<date>.json`, like the last run's, then start the
workflow with them, the file's object passed as `args`:

```
Workflow({scriptPath: "misc/evals/bug-probe/workflow.js", args: {...}})
```

`base` is the commit the probes diff against: the last run's fix commit. `date`
names the run and gives its cases their suffix. `first` is the first free case
number under `lang/specs/96-bugs/`. `item` is the `PLAN.md` item that gets the
language questions.

Each lens is one probe a round. `code` lists the paths it diffs, `pages` the
pages it reads, and `focus` says what the changes meant to do. `max_rounds` caps
the rounds, 6 by default.

## Rounds

Every agent first learns the whole project: every page, the code by its map, and
what each case is about. A lens is only where it works.

Every round, each lens probes and reports only the bugs it reproduced. One
judge drops what isn't everyday use, what the pages allow, and what an earlier
round reported. In rounds 1 and 2, one fixer takes each kept bug. From round 3,
the run's cases are merged once, and one fixer takes the whole round.

The run stops after two rounds that keep nothing, or at the cap. It returns the
rounds, the findings, the language questions and every fix's status. Record
those in the table above and in [runs.md](runs.md), newest first.
