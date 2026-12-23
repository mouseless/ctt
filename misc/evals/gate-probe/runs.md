# Gate probe runs

The [gate probe](README.md)'s runs, newest first. A run's arguments are in
`runs/<date>.json`; its row goes on top of the README's
[Run stats](README.md#run-stats).

## Runs

2026-12-23-2, on the whole corpus but `96-bugs` and `97-regression`, beside a
bug probe. Five lenses, three rounds, five, five and six kept, so it stopped at
its cap, not on an empty round. An agent led it instead of a new session, and
its forks were the probes. All 16 were settled with the user and went to
`PLAN.md`: ten are bugs, and one is a missing case. Dropped:

- `:source-type(root)` with a node type named `root`, a bare `source-var()` in a
  computed operand, and a bare `node` as a value: the tool does what the page
  says, and no everyday sheet rests on them.
- `select()` with several `::x` endings gives another order in a map rule than
  in a source or target rule: no page promises an order for values.

2026-12-23, on ctt: Declared Errors through ctt: Schema Exports. Four lenses,
two rounds: nine findings, five kept, then four, two kept. The seven went to
`PLAN.md`. Both missing ones are bugs, so it has no cases. Dropped:

- `--id` with a selector after `--misses`, an order on a declared error, a
  global order ignoring the phase, and `--lib` before `CTT_LIB`: no case fails
  if they break, but the tool does what the page says, and no everyday sheet
  rests on them.
- a rule's short inline name found past the nearest type: the same, and the
  coverage check guards the page's own sample.
- an export rule that hits no node passes: rule.md's must-hit is for the rules
  of `@source`, `@map` and `@target`.

2026-12-21, before this folder: on ctt: Build Relations through ctt: Schema
Blocks. Its fixes went in at e5d401e1.
