# Grammar probe

How well, and at what cost, an agent learns bake from `docs/specs.md`,
`docs/bake.ebnf` and `docs/cli.md` alone, and uses `bake` itself to check and
debug its work. The first half of the AI benchmark: if learning bake is
costly or error-prone, rules lose before pages matter.

## Running it

Give a fresh agent the prompt below; it reads only the three documents and may
run `cli/bin/bake` (build it first with `make build`). Before the run, create
`runs/<date>/main.bake` like `reference/main.bake` (the corpus metamodel at
`../../../../specs/model.schema.json`, the model at `../../model.json`,
`export` of the model, `import "./rules/*"`), and copy `debug/` to
`runs/<date>/debug/`, its paths one folder deeper.

- **A**, machine-checked: compare each member's annotations in the run's
  `.baked/model.baked.json` with the baked `reference/`. Rewrite only
  unimplemented syntax, and note it.
- **B and C**, by hand against the key below.
- **D**, machine-checked: the fixed `debug/` bakes to the reference's entity and
  dangerous annotations minus Order.Cancel's dangerous, and the agent found
  both causes with `bake inspect … --why`/`--why-not` rather than guessing.
- Record tokens, tool calls and time, per task as well as in total: run each
  task (A to D) as its own agent turn, or ask for a count after each, so runs
  compare task by task. B is answered from the documents only, without `bake`.
- Add every reported gap to [PLAN.md](../../PLAN.md) with the date, known ones
  too: a gap many agents hit matters more.

## Prompt

The model is given as plain text (as in `model.json`). The agent writes:

- **A.** Two sheets, `rules/base.bake` and `rules/team.bake`, using only
  `define annotation` and `annotations`: four annotations (`entity`, `command`,
  `dangerous`, `ui-description`); Customer, Order and OrderLine are entities;
  their Approve, Cancel and Delete are commands; their Delete is dangerous;
  every Description property and note parameter gets ui-description; `team.bake`
  makes Order.Cancel not a command.
- **B.** Valid or not, with one line why, for: `:type { add:entity }`;
  `title: x !theme max !default;`; `label: l"Save changes";`;
  `:parameter[method#update] { … }`; `:parameter[method[type#order]] { … }`;
  `item-2:type { hidden: true }`; `variant: "primary" !min-5;`;
  `$member.name.title` against `$member.name.title()`; and `data-table::columns`
  against `data-table ::columns`.
- **C.** A sheet for: on every query page, each updater method is a button in
  the title's actions, labelled with its name title-cased and localized, and
  dangerous ones get variant "danger", winning over a theme-level "primary".
- **D.** `runs/<date>/debug/` is a project with two bugs: OrderLine should be
  an entity but isn't, and Order.Cancel shouldn't be dangerous but is. Find
  each cause with `bake` (say which commands showed it), fix the sheets without
  changing what they mean to do, and bake again to confirm.
- For A and C, bake what you wrote and fix what `bake` reports.
- Then: what was ambiguous or missing, and a confidence per task.

## Answer key for B

| Snippet                                        | Valid                      | Why                                                                                                   |
| ---------------------------------------------- | -------------------------- | ----------------------------------------------------------------------------------------------------- |
| `:type { add:entity }`                         | no                         | an assigning `:` needs whitespace after it                                                            |
| `title: x !theme max !default;`                | yes                        | `!default` and an order combine in either order; `x` must name something, text needs quotes           |
| `label: l"Save changes";`                      | yes                        | `l"…"` is short for `l("…")`                                                                          |
| `:parameter[method#update]`                    | yes                        | a property filter on a member-valued property                                                         |
| `:parameter[method[type#order]]`               | no                         | brackets don't nest                                                                                   |
| `item-2:type`                                  | no (yes before 2026-10-30) | a legal name (later segments may start with a digit), but `;` is required before `}` since 2026-10-30 |
| `variant: "primary" !min-5;`                   | yes                        | `!min-5` is one order token, Min minus 5                                                              |
| `.title` against `.title()`                    | both                       | reads a value, against calls the conversion                                                           |
| `data-table::columns` / `data-table ::columns` | —                          | its own slot, against any `::columns` below it                                                        |

## Answer key for D

1. `:type#order-lines` names no type:
   `bake inspect ':type#order-line' entity --why-not` says `expected name to be
   #order-lines but it is #order-line`. Fix: the name `#order-line`.
2. The dangerous rule is `!override` (a level `debug/main.bake` defines), so
   its add runs after the team sheet's removal:
   `bake inspect ':method#cancel' --why` shows the `M±O` add winning over the
   `M±B` removal. Fix: drop `!override`, or raise the removal (`!override`).

## Runs

| Date         | Model    | Tokens | Tools | Time  | A                                                       | B      | C                     | D                    |
| ------------ | -------- | ------ | ----- | ----- | ------------------------------------------------------- | ------ | --------------------- | -------------------- |
| 2026-10-28   | Opus 5.5 | 56,694 | 3     | 76 s  | 24 of 24 members, after rewriting orders and `:is()`    | 9 of 9 | correct               | —                    |
| 2026-10-29   | Opus 5.5 | 88,685 | 21    | 221 s | 24 of 24 members, unchanged                             | 9 of 9 | written, not bakeable | both found and fixed |
| 2026-10-30   | Opus 5.5 | 79,500 | 19    | 208 s | 24 of 24 members, unchanged (it dropped `:is()` itself) | 9 of 9 | written, not bakeable | both found and fixed |
| 2026-10-30-2 | Opus 5.5 | 71,654 | 19    | 117 s | 24 of 24 members, unchanged (dropped `:is()` itself)    | 9 of 9 | written, not bakeable | both found and fixed |

2026-10-28: sheets in `runs/2026-10-28/rules/`. The documents were about 10,000
tokens and its output about 15,000; the rest is agent overhead. It used orders
and `:is()` unprompted and found nine spec gaps ([PLAN.md](../../PLAN.md)).

2026-10-29: the first run with `bake` and task D. It baked A clean on the first
try, found both D bugs with `--why-not` and `--why`, and fixed them minimally.
C stops at `$`, an unexpected character rather than "not supported yet". Its 13
gaps are in [PLAN.md](../../PLAN.md).

2026-10-30: the first run on the redesigned syntax (`define model`,
`define metamodel`, `export`, `M±B` order names), each task its own turn of
one agent; per task, from the harness's running totals: A 65,000 tokens, 8
tools, 36 s; B 3,000, 1, about 50 s; C 7,500, 6, about 83 s; D 4,000, 4,
about 38 s (times include the hand-off between turns). A's first try used
`:is()`; bake said "not supported yet" and the agent switched to comma lists.
C stops at `$` again. Its 12 gaps are in [PLAN.md](../../PLAN.md).

2026-10-30-2: rerun after `;` became required and required properties moved to
the end of the run, replies capped in length. Per task: A 62,979 tokens, 8
tools, 29 s; B 1,400, 1, about 18 s; C 4,500, 6, about 48 s; D 2,800, 4,
about 22 s. The agent wrote every `;` unprompted; B's `item-2` snippet came
out invalid, as the key now says. C newly hit `@action?;`: "unexpected
character '@'" though the grammar allows it.
