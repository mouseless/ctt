# Generic (Crystal)

Reusable as-is across Crystal repos; project rules live in
[.agents/specific.md](specific.md).

## Docs and tracking

Three places hold durable knowledge, each a different kind of fact:

- [AGENTS.md](../AGENTS.md) and `.agents/*.md`: how to work here.
- The architecture doc: how it's built. Shape and decisions only, with a
  diagram wherever structure is easier seen than read; it never restates the
  behaviour spec, so features don't churn it. Rewrite sections in place.
- [PLAN.md](../PLAN.md): the living *what's left*, read on every cold start;
  work comes from here. Actionable work only, never a changelog: tick a task
  when done, add one when found, drop finished ones once they don't help a
  cold start. Tasks and their sub-items are unnumbered; refer to one by its
  name, so adding or dropping a task renumbers nothing.

These are working files; never link them from a README or docs site.

Every `.md` file is hard-wrapped at 80 columns, filled greedily; fenced code,
tables and headings are left alone. Reflow a whole paragraph when editing it.
Tables ignore the width but are column-aligned: every cell padded to its
column's widest, the `---` row matching. Refer to another `.md` file with a
markdown link, never as code.

## Working habits

- **TDD, one case at a time:** the smallest next case, minimal code to pass
  it, the full suite, then a real refactor before moving on. Report and let
  the case's author weigh in first. Urgency never licenses a fix before a
  failing test proves it's needed.
- **A redesign spanning several cases gets a checkpoint before any code:**
  rewrite spec, tests and docs, confirm red against the old code, mark every
  touched case pending so the suite is green, and stop for review. Track the
  milestone in [PLAN.md](../PLAN.md), not in spec comments.
- **No failing specs at commit time.** Unimplemented cases are pending; drop
  the entry once a case goes green. A case left unimplemented because
  something is undecided says what in [PLAN.md](../PLAN.md).
- **"reviewed" alone means: grep the touched files for `TODO` first.** The
  user reviews with inline `# TODO ...` notes; address each, delete it, rerun
  the suite, and say so if there are none. Before acting on a terse
  instruction, check it doesn't silently undo something decided earlier in the
  conversation; if it would, name the tension and ask.
- **After a broad rewrite, rename or migration, audit for leftovers** before
  reporting done: grep the tree for the old pattern and cross-check
  [PLAN.md](../PLAN.md).
- **Try every change on the real binary** once the suite passes: build it and
  run it where a user would, error paths and exit codes included. In-process
  specs never touch the binary, the terminal or the streams.
- **Prove new test machinery fails.** After changing how specs compare
  (a matcher, a runner, a generated fixture), break a case on purpose and see
  it go red, then restore it.
- **Before proposing a task or a design, search the docs and
  [PLAN.md](../PLAN.md) for an earlier decision** and build on it; never
  re-propose what's settled.
- **"What do you think" or "first give me…" means propose and stop;** act
  only after the answer.
- **Writing for another repo or reader** (a backlog item, a note): only what
  that reader needs, as simply as possible, none of this repo's internals.
- **For "what if X isn't there", prefer absence propagating over a new hard
  restriction.** Fail hard only on structure or syntax, not on data that may
  simply be absent.
- **Sandbox ownership:** the repo belongs to the user, so plain `git` may fail
  with "dubious ownership"; use `git -c safe.directory='*' <command>`, never a
  persisted `git config` write (the permanent fix needs the user's `sudo`).
  `gh` is unauthenticated: use the public REST API via `curl` for read-only
  lookups, and for a private repo ask the user to paste what's needed.

## Crystal code style

`crystal tool format` is the layout authority; never hand-format against it,
and `crystal tool format --check` must pass before parking. Other rules are
added here as the user decides them; until then, match the surrounding code
rather than another language's conventions.

- A type with behaviour (methods, or a `record` with a `do … end` block) gets
  its own file, named after it. One-line `record`s and plain enums live in
  their area's file, such as a token record next to its kind enum in
  `token.cr`. `require` loads files, not types.
- Errors are classes, one per distinct error, holding their own message (`raise
  UnknownExportError.new(position, name)`, never a message built at the raise).
  A folder's errors share its `errors.cr`, in alphabetical order, the one
  exception to a file per type. A base class it defines comes first, and it
  requires the ones it extends from elsewhere, since files load alphabetically.
- A folder is a namespace, as in Crystal's standard library:
  `src/app/parsing/rule_parser.cr` holds `App::Parsing::RuleParser`, opened in
  compact form (`module App::Parsing`) so files gain no indentation. A type
  from another folder is named from the shared parent (`Syntax::Rule`). Group
  files by concern, and don't repeat a folder's name in its main type's file
  (`domain/model.cr`, not `model/model.cr`).
- Blank lines, the minimum that keeps code readable (the formatter keeps them
  but never adds any):
  - before a result: a method's last expression, or an unconditional `return`
    ending a branch, when more than one statement comes before it;
  - after a guard (`return … if`, `raise`, `next`, `break`, a `fail`) unless
    a guard of the same kind or an `end` follows, so a `return` and a `raise`
    read as two steps. A guard has no blank line before it: it checks what the
    lines above set up;
  - after a multi-line `end` or `}` unless another closer follows.
- Constants that belong together share a prefix naming their group
  (`MODE_DEV`, `MODE_PROD`; `EXIT_SUCCESS`), and a blank line sets each group
  apart.
- Keywords can't name a local variable or a parameter: `annotation`, `lib`,
  `in`, `out` and `select` among them (checked with the compiler), though a
  method called on a receiver may use one (`Array#select`). Pick another word
  (`entry`, `dir`, `marker`).
- A class or struct with no body goes on one line,
  `class ConfigError < Error; end`. Methods have no one-line form: the
  formatter expands `def x; …; end`, and Crystal has no `def x = …`.

## Crystal gotchas

Checked with the compiler; each one has bitten here.

- `OptionParser#parse` consumes the array it's given: record what you need in
  the handlers, not by reading the arguments afterwards.
- A variable reused across `if`/`elsif` branches keeps every type it had, so
  `want` holding a `Hash` in one branch and an `Array` in the next is a union
  in both; give each branch its own names.
- `x.try { … } || fallback` also runs the fallback when the block returns
  `nil`, as a `JSON::Builder` write does; use `if`/`else`.
- `File.write` creates `0o644` files unless `perm:` says otherwise; pass it
  where the user must be able to overwrite them.

## Parking (ending a session)

1. Run the suite; never park on red, and flag it clearly if it is.
2. Update [PLAN.md](../PLAN.md): tick what's done, add what was found. An
   accepted tradeoff or known limitation with no follow-up goes in the
   behaviour or architecture doc as a plain fact instead.
3. Update the architecture doc with any structural change: current shape only.
4. Record durable conventions and decisions in
   [.agents/specific.md](specific.md), or here if not project-specific. These
   files and [PLAN.md](../PLAN.md) are all a cold start gets; nothing
   load-bearing lives only in chat.
5. Summarize briefly: done, next, what to double-check.

## Git

Read-only `git` and `gh` commands are fine. Never run a `git` command that
writes: the user handles all of git, so don't prepare commands or remind them
of pending work. A `gh` command that writes is public the moment it runs:
draft it and let the user apply it unless they've said otherwise.
