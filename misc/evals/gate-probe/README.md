# Gate probe

Agents compare the language's pages with its corpus, both ways. The pages are
the source of truth. The [bug probe](../bug-probe/README.md) compares the pages
with the code, so the two together keep the pages, the corpus and the code
saying the same.

Only a must-have is reported: what gives a team trusting the pages a wrong
answer, a silent pass or a crash.

| Kind          | What it is                              | Goes to              |
| ------------- | --------------------------------------- | -------------------- |
| contradiction | a case expects what a page says is      | `PLAN.md`            |
|               | otherwise                               |                      |
| unstated      | a case relies on a decision no page     | `PLAN.md`            |
|               | states or lets a reader infer           |                      |
| missing       | a page states a behaviour, and no case  | a new case; a bug    |
|               | fails when the code breaks it           | to `PLAN.md`         |

What can be inferred from the pages isn't unstated: the corpus may hold more
than they do.

## Run stats

|          Run |     Base | Rounds | Found | Kept | Contradiction | Unstated | Missing |
| -----------: | -------: | -----: | ----: | ---: | ------------: | -------: | ------: |
| 2026-12-23-2 | e5d401e1 |      3 |    20 |   16 |             5 |        0 |      11 |
|   2026-12-23 | e5d401e1 |      2 |    13 |    7 |             4 |        1 |       2 |

## Running it

No workflow runs this one: a workflow's agents each start from nothing and learn
the project again. Here the session learns it once, and the probes are its
forks, which already know what it read.

```text
a new session learns the project ─┬─▶ a fork per lens ─▶ findings ─╮
                                  ├─▶ ...              ─▶ findings ─┼─▶ judge
                                  ╰─▶ ...              ─▶ findings ─╯
```

Run it in a new session, as a fork carries all its session holds. Build first
with `make build`, as the judge runs `tool/bin/cttt`, and write the run's
arguments to `runs/<date>.json`, like the last run's. The prompts are in
[prompts.md](prompts.md).

`base` is the commit the last gate's fixes went in at. `date` names the run and
gives its cases their suffix. `first` is the first free case number under
`lang/specs/95-missing-cases/`. `item` is the `PLAN.md` item that gets the
findings. Each lens is one probe: `groups` lists the `lang/specs/` groups it
reads, `pages` the pages beside them, and `focus` says what was built there.

## Steps

1. The session does [Learning](prompts.md#learning) and reads
   [What counts](prompts.md#what-counts).
2. It starts every lens in one message, each a fork (`subagent_type: "fork"`)
   named after its lens's key, sent [Probe](prompts.md#probe).
3. Once all are back with a finding, one new agent, never a fork, gets
   [Learning](prompts.md#learning), [What counts](prompts.md#what-counts) and
   [Judge](prompts.md#judge) with the findings. It learns the project again on
   purpose: it hasn't seen how the probes came to them.
4. If a round kept something, the same probes are asked for
   [another round](prompts.md#another-round), by `SendMessage` to their names,
   and the same judge judges it. The run stops after a round that keeps nothing,
   or after two.
5. The session writes the missing cases, then the rest into `PLAN.md`.

A missing case goes under `lang/specs/95-missing-cases/`, in `<first>-<YYMMDD>`,
an error case of a stage in the next number. It expects what its page says,
never what the tool gives, and is seen to fail once. If the tool gives something
else, it's a bug, and no case is written.

A contradiction, an unstated decision and a bug go to `PLAN.md` for discussion,
a subtask each under the item's probes task, with a proposed fix. The run
changes no page, no existing case and no code: `git status` shows nothing but
`95-missing-cases/`, `PLAN.md` and this folder. `make test` is green after.

The run goes in the table above and in [runs.md](runs.md), newest first, with
what was dropped and why.
