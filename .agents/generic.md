# Generic (Crystal)

Reusable across any Crystal repo as-is. Project-specific rules live in
[.agents/specific.md](specific.md); nothing project-specific belongs here.

## Docs and tracking

Three places hold durable knowledge, and each owns a different kind of fact:

- [AGENTS.md](../AGENTS.md) + `.agents/*.md` — how to work here.
- The architecture doc — how it's built. High-level shape and decisions only; a
  diagram wherever structure is easier seen than read. It must not restate the
  behaviour spec, so it doesn't churn on every feature change. Rewrite sections
  in place rather than appending.
- [PLAN.md](../PLAN.md) at the repo root — the living *what's left*. Actionable
  work only, never a changelog: tick a task when it's done, add one when it's
  discovered, and drop finished ones once they no longer help a cold start. Read
  it on every cold start; work comes from here.

These are working files, not published docs; never link them from a README or
docs site.

Every `.md` file is hard-wrapped at 80 columns, filled greedily, with fenced
code, tables and headings untouched. Reflow a whole paragraph when editing it
rather than leaving a ragged line. Tables are exempt from the width but are
column-aligned: every cell padded to its column's widest, the `---` row
matching. Refer to another `.md` file with a real markdown link, never as code.

## Working habits

- **TDD, one case at a time.** Smallest next case, minimal code to pass it, full
  suite to confirm no regressions, then actually refactor before moving on.
  Report and let the case's author weigh in first. Urgency is never licence to
  write the fix before a failing test proves it's needed.
- **A redesign spanning multiple cases gets a checkpoint before any code
  changes.** Do the entire spec/test/doc rewrite first, confirm it's red against
  the old code, then mark every touched case pending so the suite is green — and
  stop there for review. Track the milestone in [PLAN.md](../PLAN.md), not a
  comment in the spec source. Implementation starts only after that's confirmed.
- **No failing specs at commit time.** Unimplemented cases are pending, never
  failing; drop the pending entry once a case goes green. If a case is left
  unimplemented because something is genuinely undecided, say what's undecided
  in [PLAN.md](../PLAN.md).
- **"reviewed" with no further detail means: grep the touched files for `TODO`
  first.** The user reviews by leaving inline `# TODO ...` notes rather than
  typing them out. Address each, delete the comment (it's a review note, not
  documentation), rerun the suite. Say so if there are none. Before implementing
  any terse instruction, check whether it would silently undo something already
  decided earlier in the same conversation — if so, state the tension and ask
  rather than complying or ignoring.
- **After a broad rewrite/rename/migration, audit for leftovers before reporting
  done** — grep the whole tree for the old pattern and cross-check the tracking
  mechanism, rather than waiting to be asked.
- **For "what if X isn't there", prefer consistent absence-propagation over a
  new hard restriction.** Reserve a hard failure for a structural/syntax
  problem, not for data that may simply be absent.
- Sandbox ownership: the repo belongs to the human user, so plain `git` may fail
  with "dubious ownership". Use `git -c safe.directory='*' <command>` rather
  than a persisted `git config` write. The permanent fix needs interactive
  `sudo`, so ask the user to run it. `gh` is unauthenticated — use the public
  GitHub REST API via `curl` for read-only lookups.

## Crystal code style

`crystal tool format` is the layout authority; never hand-format against it, and
`crystal tool format --check` must pass before parking.

Beyond that, style rules are added here as the user decides them. Until a rule
is written down, match the surrounding code rather than importing conventions
from another language.

- A type with behaviour (methods, or a `record` with a `do … end` block) gets
  its own file, named after it. One-line `record`s and plain enums live in the
  file of the area they belong to instead, such as a token record next to its
  kind enum in `token.cr`. Crystal has no one-type-per-file rule; the file name
  matches the main type or the area, and `require` loads files, not types.
- A folder is a namespace, as in Crystal's standard library:
  `src/app/parsing/rule_parser.cr` holds `App::Parsing::RuleParser`, opened
  in compact form (`module App::Parsing`) so files gain no indentation. A type
  from another folder is named from the shared parent (`Syntax::Rule`). Group
  files by concern, and name a folder so its main type doesn't repeat it
  (`domain/model.cr`, not `model/model.cr`).
- A class or struct with no body is written on one line,
  `class ConfigError < Error; end`; the formatter keeps that form. Methods have
  no one-line form: the formatter always expands `def x; …; end`, and Crystal
  has no `def x = …`.

## Parking (ending a session)

1. Run the suite; confirm green. Never park on red — flag it clearly.
2. Update [PLAN.md](../PLAN.md): tick tasks done, add any discovered
   mid-session. Actionable work only — an accepted tradeoff or known limitation
   with no follow-up belongs in the behaviour or architecture doc as a plain
   fact instead.
3. Update the architecture doc with any structural change — current shape only,
   never a changelog.
4. Record any durable convention or decision in
   [.agents/specific.md](specific.md), or [.agents/generic.md](generic.md) if it
   isn't project-specific. These files plus [PLAN.md](../PLAN.md) are what
   survive to a cold start; nothing load-bearing should live only in chat
   history.
5. Give a short summary: what's done, what's next, what to double-check.

## Git

Read-only `git` and `gh` commands are fine to run directly. Never run a `git`
command that writes — the user handles all of git themselves, so don't prepare
commands for them or remind them about pending git work. A `gh` command that
writes is visible to others the moment it runs: draft it and let the user apply
it unless they've explicitly asked otherwise.
