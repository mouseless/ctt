# Grammar probe

How well, and at what cost, an agent learns bake from `docs/language/`, read
from its index, `docs/bake.ebnf` and `docs/cli.md` alone, and uses `bake` itself
to check and debug its work. The first half of the AI benchmark: if learning
bake is costly or error-prone, rules lose before pages matter.

## Running it

Give a fresh agent the prompt below; it reads only the documents above and may
run `cli/bin/bake` (build it first with `make build`). Before the run, create
`runs/<date>/main.bake` like `reference/main.bake` (the corpus metamodel at
`../../../../specs/model.schema.json`, the model at `../../model.json`, `export`
of the model, `import "./rules/*"`), and copy `debug/` to `runs/<date>/debug/`,
its paths one folder deeper.

- **E**, machine-checked: compare each member's annotations, properties
  included, in the run's `.baked/model.baked.json` with the baked
  `reference-e/`. Its question is right when the agent ran `bake inspect
  annotations '…::entity' rank --misses` and read the miss off it.
- **B2 and C**, by hand against the keys below.
- **D**, machine-checked: the fixed `debug/` bakes to the baked `reference/`'s
  entity and dangerous annotations minus Order.Cancel's dangerous, and the agent
  found both causes with `bake inspect annotations …`, with or without
  `--misses`, rather than guessing.
- Record what learning and fixing cost: tokens, tool calls and time per task.
  Run each task (E, B2, C, D) as its own turn of one agent. Before the first,
  measure the base: the same kind of agent, given the same rules, asked only to
  reply "ok". E's cost is its tokens minus the base; B2, C and D, as later
  turns, count only themselves. B2 is answered from the documents only, without
  `bake`.
- Search the agent's transcript for reads outside those documents and its run
  folder (`reference/`, `reference-e/`, this README, other runs, `cli/src`,
  `specs/`); any hit voids the run.
- Add every reported gap to [PLAN.md](../../PLAN.md) with the date, known ones
  too: a gap many agents hit matters more.

## Prompt

The model is given as plain text (as in `model.json`). The agent writes:

- **E.** One sheet, `rules/base.bake`, leaving the model, the metamodel and the
  export as `main.bake` has them, its rules written to hold as the model grows
  (by name pattern or by what a member has, not by listing members where a
  pattern says it):
  - `entity` on types, with a required text `route` and an optional number
    `rank`: Customer, Order and OrderLine, routed `customers`, `orders` and
    `order-lines`; every entity whose name starts with Order ranks 1
  - `dangerous` on methods: the Delete of every entity that has a rank
  - `ui-description` on properties and parameters: every property whose name
    ends in Description, and every parameter of Approve and Cancel
  - then, with `bake`: why has Customer's entity no rank? Give the command and
    the line that answers it
- **B2.** Valid or not, with one line why, given `entity { target: type; rank:
  number?; }` and `ui-route { target: type; path: string; }`:
  `type.entity([rank]) { … }`; `type.entity([base#order]) { … }`;
  `property[name$="Description"]` against `property[name$=description]`; `add:
  ui-route { path: orders; }`; `add: ui-route { path: "orders" }`;
  `parameter[method#approve] { … }`; `parameter[method[type#order]] { … }`;
  `type#order { add: ui-route; }` with no other rule on ui-route;
  `type#order::entity { rank: "1"; }`; and `type#order::entity { rank: 2 !main
  max; }`.
- **C.** A sheet for: on every query page, each updater method is a button in
  the title's actions, labelled with its name title-cased and localized, and
  dangerous ones get variant "danger", winning over a theme-level "primary".
- **D.** `runs/<date>/debug/` is a project with two bugs: OrderLine should be an
  entity but isn't, and Order.Cancel shouldn't be dangerous but is. Find each
  cause with `bake` (say which commands showed it), fix the sheets without
  changing what they mean to do, and bake again to confirm.
- For E and C, bake what you wrote and fix what `bake` reports.
- Then: what was ambiguous or missing, and a confidence per task.

## Answer key for E

`reference-e/rules/base.bake` is one way: `[name^="Order"]` for the rank,
`.entity([rank])` for dangerous, `[name$="Description"]` and `[method#approve]`
for ui-description. The trap: `rank` is set in main's configure phase, after
main's builds, so the dangerous `add` goes in a later tier (`derived { after:
main; }`, `!derived`). A `!global` order also works, but is a workaround: count
it right, and note it. Only Order.Delete is dangerous: Customer has no rank and
OrderLine no Delete. The question: `bake inspect annotations
'type#customer::entity' rank --misses` (or `Customer::entity --id`) prints
`expected [name^="Order"] but name is "Customer"` at the rank rule.

## Answer key for B2

| Snippet                                         | Valid | Why                                                                   |
| ----------------------------------------------- | ----- | --------------------------------------------------------------------- |
| `type.entity([rank])`                           | yes   | an annotation filter with a filter on its own property                |
| `type.entity([base#order])`                     | no    | an annotation's properties hold values, not members                   |
| `[name$="Description"]` / `[name$=description]` | first | text in a filter is always quoted                                     |
| `add: ui-route { path: orders; }`               | no    | text needs quotes                                                     |
| `add: ui-route { path: "orders" }`              | no    | `;` is required before `}`                                            |
| `parameter[method#approve]`                     | yes   | an owner, reached by its kind's name                                  |
| `parameter[method[type#order]]`                 | yes   | the method's owner, in nested brackets                                |
| `type#order { add: ui-route; }` alone           | no    | it parses, but `path` isn't nullable and must be set by the run's end |
| `rank: "1";`                                    | no    | `rank` takes a number                                                 |
| `rank: 2 !main max;`                            | yes   | an edit with an order                                                 |

## Answer key for D

1. `type#order-lines` names no type: `bake inspect annotations
   'type#order-line::entity' --misses` says `expected name to be #order-lines
   but it is #order-line`. Fix: the name `#order-line`.
2. The dangerous rule is `!override` (a level `debug/main.bake` defines), so its
   add runs after the team sheet's removal: `bake inspect annotations
   'method#cancel::dangerous'` shows only the `M±O` add, since the `M±B` removal
   ran first, with nothing to remove. Fix: drop `!override`, or raise the
   removal (`!override`).

## Runs

| Run          | Net    | Tools | Time  | A/E     | B/B2     | C            | D     |
| ------------ | ------ | ----- | ----- | ------- | -------- | ------------ | ----- |
| 2026-10-28   | 32,300 | 3     | 73 s  | A 24/24 | B 9/9    | correct      | —     |
| 2026-10-29   | 64,300 | 21    | 218 s | A 24/24 | B 9/9    | not bakeable | fixed |
| 2026-10-30   | 55,200 | 19    | 205 s | A 24/24 | B 9/9    | not bakeable | fixed |
| 2026-10-30-2 | 47,300 | 19    | 114 s | A 24/24 | B 9/9    | not bakeable | fixed |
| 2026-11-02   | 50,400 | 21    | 217 s | E 24/24 | B2 10/10 | not bakeable | fixed |
| 2026-11-02-2 | 49,700 | 35    | 350 s | E 24/24 | B2 10/10 | not bakeable | fixed |
| 2026-11-02-3 | 40,800 | 47    | 385 s | E 24/24 | B2 10/10 | not bakeable | fixed |
| 2026-11-02-4 | 41,400 | 44    | 380 s | E 24/24 | B2 10/10 | not bakeable | fixed |
| 2026-11-04   | 53,800 | 22    | 226 s | E 24/24 | B2 9/10  | not bakeable | fixed |
| 2026-11-04-2 | 50,700 | 22    | 198 s | E 24/24 | B2 10/10 | skipped      | fixed |

Opus 5.5 throughout; D "fixed" means both bugs found and fixed. Net tokens and
time are the totals minus a base of 24,350 tokens and 3 s, measured on
2026-11-02 (an agent given the rules and asked only to reply "ok"), and from
2026-11-04 on of 21,772 tokens and 3 s, measured again; rough for older runs,
whose harness may have differed. Total tokens: 56,694, 88,685, 79,500, 71,654,
74,730 and 74,074.

From the first run after 2026-11-02, E replaces A and B2 replaces B: A's syntax
was a small part of what bake builds now, and D covers its `remove`; every run
scored B 9 of 9, so B2 asks about today's syntax. C and D carry on as the thread
runs compare across.

2026-10-28: sheets in `runs/2026-10-28/rules/`. The documents were about 10,000
tokens and its output about 15,000; the rest is agent overhead. It used orders
and `:is()` unprompted and found nine spec gaps ([PLAN.md](../../PLAN.md)).

2026-10-29: the first run with `bake` and task D. It baked A clean on the first
try, found both D bugs with `--why-not` and `--why`, and fixed them minimally. C
stops at `$`, an unexpected character rather than "not supported yet". Its 13
gaps are in [PLAN.md](../../PLAN.md).

2026-10-30: the first run on the redesigned syntax (`define model`, `define
metamodel`, `export`, `M±B` order names), each task its own turn of one agent;
per task, from the harness's running totals: A 65,000 tokens, 8 tools, 36 s; B
3,000, 1, about 50 s; C 7,500, 6, about 83 s; D 4,000, 4, about 38 s (times
include the hand-off between turns). A's first try used `:is()`; bake said "not
supported yet" and the agent switched to comma lists. C stops at `$` again. Its
12 gaps are in [PLAN.md](../../PLAN.md).

2026-10-30-2: rerun after `;` became required and required properties moved to
the end of the run, replies capped in length. Per task: A 62,979 tokens, 8
tools, 29 s; B 1,400, 1, about 18 s; C 4,500, 6, about 48 s; D 2,800, 4, about
22 s. The agent wrote every `;` unprompted; B's `item-2` snippet came out
invalid, as the key now says. C newly hit `@action?;`: "unexpected character
'@'" though the grammar allows it. A dropped `:is()` itself.

2026-11-02: the first run with E and B2, each task its own turn of one agent.
Per task: E 65,658 tokens, 10 tools, 67 s; B2 2,100, 1, 18 s; C 2,900, 3, 50 s;
D 4,000, 7, 85 s. E's first bake missed Order.Delete: `rank` is set in the
configure phase, after main's builds, with no warning; the agent found the phase
rule in the docs and ordered the add `!global +10`, since E then ruled out
`define layer` (E no longer limits which blocks a sheet uses, so a later tier is
the expected answer). The run also caught the reference making the same mistake,
fixed since. C now stops on "not supported yet" for each unbuilt construct
instead of `$`. D's removal was raised to `!override` rather than the add
lowered; both fix it. Its 11 gaps, 9 new, are in [PLAN.md](../../PLAN.md).

2026-11-02-2: rerun after `--why-not` began judging rules as they ran, a warning
for builds reading configured values, and E no longer limiting which blocks a
sheet uses. Per task: E 64,276 tokens, 6 tools, 46 s; B2 2,000, 7, 69 s; C
3,400, 9, 101 s; D 4,500, 13, 137 s. E used a later tier for dangerous on the
first try, with no warning to fix. C now hears about `slots` and `components`
too. D moved `!override` from the add to the removal. A check of the transcript
found no reads outside the three docs and the run folder. Its 7 gaps, 4 new, are
in [PLAN.md](../../PLAN.md).

2026-11-02-3: the first run on the spec split into `docs/language/`, read from
its index. Per task: E 26,983 net tokens, 8 tools, 45 s; B2 1,900, 9, 70 s; C
8,200, 13, 117 s; D 3,700, 17, 153 s. Net cost fell 18%: E read only the topics
it needed, while C read the slots and components files it now has to. More,
smaller reads cost tool calls and time. E baked clean on the first try with a
later tier. Its gaps are in [PLAN.md](../../PLAN.md); one, annotation property
types listed only in `components.md`, was fixed the same day.

2026-11-02-4: rerun after a pass over every probe gap (about a dozen spec
sentences, three output fixes). Per task: E 28,241 net tokens, 8 tools, 50 s; B2
1,700, 9, 74 s; C 7,600, 12, 113 s; D 3,800, 15, 143 s. Much like run 3: E baked
clean on the first try with a later tier, and B2 scored 10 of 10 again. D raised
the removal with `!override +10`. It found that struck lines in plain output
still printed a whole comma list; fixed the same day. Its other gaps are in
[PLAN.md](../../PLAN.md).

2026-11-04: the first run on the enrich and compose redesign and `inspect`'s one
question (`bake inspect annotations …`, `--misses`). Per task: E 33,797 net
tokens, 10 tools, 54 s; B2 4,100, 3, 58 s; C 11,800, 5, 76 s; D 4,000, 4, 40 s.
Fewer, larger reads: E read the topics it needed in four calls, so tools and
time fell by about half. E baked clean on the first try with a later tier, and
answered its question with the key's line. B2 missed item 5, the `;` before `}`,
by trusting `bake.ebnf`, which makes it optional: a grammar bug, not the
agent's. C wrote a theme tier, an override level, a slots rule and node rules,
in an entry sheet of its own, and stops on "not supported yet". D found both
causes with `inspect --misses` and moved `!override` to the removal; the
too-early removal no longer showed, as a remove that drops nothing isn't logged,
so the agent inferred it from the add's order. A check of the transcript found
no reads outside the three docs and the run folder. Its 6 gaps were fixed the
same day, one a false alarm (`//` is in the grammar).

2026-11-04-2: rerun after the first run's gaps were fixed: the grammar's `;`,
the docs on `^=` and kind names, unbuilt blocks skipped with a warning, and a
removal with nothing to remove shown as `(nothing changed)`. Base 21,774 tokens,
3 s. Per task: E 33,745 net tokens, 11 tools, 59 s; B2 2,400, 1, 35 s; C 11,000,
6, 71 s; D 3,500, 4, 33 s. B2 scored 10 of 10, citing the sharpened sentence on
`;`. C put its sheet under `rules/` beside E's; bake skipped its `define node`,
`slots` and `nodes` with a warning each, and E's rules still baked ("skipped":
syntax checked, nothing run). D read the too-early removal off inspect, `--- …
(nothing changed)` under the `M±O` add, and raised it with `!override +10`. A
check of the transcript found no reads outside the three docs and the run
folder. Its gaps are in [PLAN.md](../../PLAN.md).
