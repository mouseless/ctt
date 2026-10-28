# Grammar probe

How well, and at what cost, an agent learns bake from `docs/specs.md` and
`docs/bake.ebnf` alone. The first half of the AI benchmark: if learning bake is
costly or error-prone, rules lose before pages matter.

## Running it

Give a fresh agent the prompt below; it reads only the two documents.

- **A**, machine-checked: save its sheets in `runs/<date>/rules/`, bake them
  from a `runs/<date>/main.bake` that imports `rules/*` and sets
  `config { model: "../../model.json"; emit: model; }`, and compare each
  member's annotations with `reference/rules/`. Rewrite only unimplemented
  syntax, and note it.
- **B and C**, by hand against the key below.
- Record tokens, tool calls and time.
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
- Then: what was ambiguous or missing, and a confidence per task.

## Answer key for B

| Snippet                                        | Valid | Why                                             |
| ---------------------------------------------- | ----- | ----------------------------------------------- |
| `:type { add:entity }`                         | no    | an assigning `:` needs whitespace after it      |
| `title: x !theme max !default;`                | yes   | `!default` and an order combine in either order |
| `label: l"Save changes";`                      | yes   | `l"…"` is short for `l("…")`                    |
| `:parameter[method#update]`                    | yes   | a property filter on a member-valued property   |
| `:parameter[method[type#order]]`               | no    | brackets don't nest                             |
| `item-2:type`                                  | yes   | later name segments may start with a digit      |
| `variant: "primary" !min-5;`                   | yes   | `!min-5` is one order token, Min minus 5        |
| `.title` against `.title()`                    | both  | reads a value, against calls the conversion     |
| `data-table::columns` / `data-table ::columns` | —     | its own slot, against any `::columns` below it  |

## Runs

| Date       | Model    | Tokens | Tools | Time | A                                                    | B      | C       |
| ---------- | -------- | ------ | ----- | ---- | ---------------------------------------------------- | ------ | ------- |
| 2026-10-28 | Opus 5.5 | 56,694 | 3     | 76 s | 24 of 24 members, after rewriting orders and `:is()` | 9 of 9 | correct |

2026-10-28: sheets in `runs/2026-10-28/rules/`. The documents were about 10,000
tokens and its output about 15,000; the rest is agent overhead. It used orders
and `:is()` unprompted and found nine spec gaps ([PLAN.md](../../PLAN.md)).
