# Gate probe runs

The [gate probe](README.md)'s runs, newest first. A run's arguments are in
`runs/<date>.json`; its row goes on top of the README's
[Run stats](README.md#run-stats).

## Runs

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
