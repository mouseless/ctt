# Generic

Reusable as-is across any repo; a language's rules and the project's own live in
their own files under `.agents/`.

## Docs and tracking

Four places hold durable knowledge, each a different kind of fact:

- [AGENTS.md](../AGENTS.md) and `.agents/*.md`: how to work here.
- The architecture doc: how it's built, the code as a whole at once, which
  diving into the code can't show. Shape and decisions only, with a diagram
  wherever structure is easier seen than read; it restates neither the behaviour
  spec, so features don't churn it, nor the code: no method lists, no rules a
  function's body already says. Rewrite sections in place.
- [PLAN.md](../PLAN.md): the item in progress and where to pick it up, read on
  every cold start; work comes from here. Its "Pick up here" names the next
  action exactly: the step, the bulk, and whether its specs or its code come
  next. When the item is done, it's dropped and the next item moves in from the
  roadmap.
- [ROADMAP.md](../ROADMAP.md): the backlog, every item not yet in progress. Read
  it before picking the next item or proposing one; add an item when found.

Both hold actionable work only, never a changelog. Refer to an item by its
title, so adding or dropping one renumbers nothing.

These are working files; never link them from a README or docs site.

[ROADMAP.md](../ROADMAP.md) has a preamble (status, strategy), then items in
working order, each group closed by the milestone it leads to; the
[PLAN.md](../PLAN.md) item keeps the same form:

```markdown
## <repo>: <Title In Title Case>

What and why: a paragraph, bullets, or both.

---

milestone: <name>

---
```

- An item for another repo names that repo; it is written for that repo's reader
  (see "Writing for another repo or reader" below).
- The first group is the current milestone; items within a group run top to
  bottom, so the next item is the roadmap's first.

Write three dots, `...`, never the `…` character. Every `.md` file is
hard-wrapped at 80 columns, filled greedily; fenced code, tables and headings
are left alone. Reflow a whole paragraph when editing it. Tables ignore the
width but are column-aligned: every cell padded to its column's widest, the
`---` row matching. Refer to another `.md` file with a markdown link, never as
code.

## Cold start

Read every file [AGENTS.md](../AGENTS.md) lists for a cold start, in full (not
[ROADMAP.md](../ROADMAP.md)), and what the project's file names as its cold
start, a doc it links elsewhere being a reference, then, from the repo's root,
git: `git -c safe.directory='*' status --short` and
`git -c safe.directory='*' log -3`, never plain `git` (see "Sandbox ownership").
Answer with the next action, a line or two: where [PLAN.md](../PLAN.md) picks up
and whether it's specs or code, naming any unstaged change, as it's still under
review. Then wait for the go, which settles any review left open.

## Working habits

- **TDD, one case at a time:** the smallest next case, minimal code to pass it,
  the full suite, then a real refactor before moving on. Report and let the
  case's author weigh in first. Urgency never licenses a fix before a failing
  test proves it's needed.
- **Edge cases on the way are in scope; anything broader is flagged.** TDD
  starts from the set of cases a task names. An edge case met on the way, one
  the same behaviour must get right (one long section a cap would cut, a pattern
  matching only the first line), gets its own failing case and fix, one at a
  time, without asking: that isn't widening the scope. Anything realized that
  broadens the scope or changes a spec is flagged and waits for the user.
- **A redesign spanning several cases gets a checkpoint before any code:**
  rewrite spec, tests and docs, confirm red against the old code, mark every
  touched case pending so the suite is green, and stop for review. Track the
  milestone in [PLAN.md](../PLAN.md), not in spec comments.
- **Specs, then code, never at once.** Even when told to fix all, a bulk of work
  is two steps, each stopped for review. Specs: cases and docs only, run against
  the old code, every case left pending, even one that already passes. Code,
  after the go ("cont" or "next" after the specs step is this go, never the next
  bulk's): case by case, as TDD says, each case taken off pending as it goes
  green. A finding needing code waits for its specs' review.
- **No failing specs at commit time.** Unimplemented cases are pending, so the
  suite is green after either step. A case left unimplemented because something
  is undecided says what in [ROADMAP.md](../ROADMAP.md).
- **"reviewed" alone means: grep the touched files for `TODO` first.** The user
  reviews with inline `# TODO ...` notes; address each, delete it, rerun the
  suite, and say so if there are none. Before acting on a terse instruction,
  check it doesn't silently undo something decided earlier in the conversation;
  if it would, name the tension and ask.
- **After a broad rewrite, rename or migration, audit for leftovers** before
  reporting done: grep the tree for the old pattern and cross-check
  [PLAN.md](../PLAN.md) and [ROADMAP.md](../ROADMAP.md).
- **Try every change on the real binary** once the suite passes: build it and
  run it where a user would, error paths and exit codes included. In-process
  specs never touch the binary, the terminal or the streams.
- **Prove new test machinery fails.** After changing how specs compare (a
  matcher, a runner, a generated fixture), break a case on purpose and see it go
  red, then restore it.
- **Before proposing a task or a design, search the docs and
  [ROADMAP.md](../ROADMAP.md) for an earlier decision** and build on it; never
  re-propose what's settled.
- **"What do you think" or "first give me..." means propose and stop;** act only
  after the answer.
- **Short replies, no follow-up questions.** Answer in a few lines, one example
  at most, then stop. Don't end with "should I...?" or "which one?" unless truly
  blocked; no option tables, recaps or cost paragraphs unless asked. Do what is
  clear and say so in a line. A done note is one line, or nothing: never list
  what changed, as the user reads the diff, not the summary; reply only with
  what needs the user's decision. In a design talk, ask one plain question at a
  time, about the sample, not the mechanism.
- **One point per message, plainly.** Each message carries one point or
  question, so the user can answer it before the next; plain sentences, no bold
  labels, nested bullets or headings. A plain "ok" acknowledges; "next",
  "cont" or "go" is the go-ahead. When work comes in bulks, stop after each for
  review.
- **Show, don't tell.** Settle a finding or a design point with a small code
  sample, the sheet and what it gives, and a line or two of prose at most.
- **Split, don't cut.** A paragraph grown too long is split; it's shortened
  only when every fact it states stays.
- **Explain before naming.** Before offering names for something, say plainly
  what it stands for, with a sample from the repo, then a few options and a
  recommendation. No word with two meanings in the language or the docs.
- **Move, then rewrite.** A file both moved and rewritten goes in two steps:
  the pure move first (git pairs it as a rename), then stop for the user to
  stage it, then the rewrite. Say "renamed only; stage it and I'll rewrite".
- **Notes, not reports.** What needs remembering goes into
  [PLAN.md](../PLAN.md) or [ROADMAP.md](../ROADMAP.md), precise enough to act
  on, not into the reply; never hand the user a list to double-check. A new
  task in either needs the user's yes first; updating the pick-up line or an
  item's state doesn't.
- **A gap is a kind, not an instance.** Before speccing a gap, lay out every
  shape it takes (each filter, each depth, a list) and spec them together, so
  closing one doesn't leave its siblings to be found later. Report every gap
  found, however often; never hold one back.
- **Ask only a real choice.** A question has an alternative the user may pick;
  a confirmation with none isn't one: do it and say so.
- **Read git before the next step.** A read-only `git status --short` and
  `git log -3` show where the review stands: unstaged is still under the user's
  review, staged is reviewed, a clean tree is committed. Don't start new edits
  while the user is mid-review.
- **Writing for another repo or reader** (a backlog item, a note): only what
  that reader needs, as simply as possible, none of this repo's internals.
- **A platform never changes the spec.** A failure on one OS means the code or
  a test assumes another OS (a path separator, a permission, a line ending);
  find that assumption and fix it there. A spec built for one OS isn't a gap.
- **For "what if X isn't there", prefer absence propagating over a new hard
  restriction.** Fail hard only on structure or syntax, not on data that may
  simply be absent.
- **Sandbox ownership:** the repo belongs to the user, so plain `git` fails with
  "dubious ownership"; always use `git -c safe.directory='*' <command>`, never a
  persisted `git config` write (the permanent fix needs the user's `sudo`).
  Change files in place, so they stay the user's: rewrite the open file
  (Python's `open(path, "w")`), never through a tool that writes a new file over
  it, as `sed -i` and an editor tool's write may. A file you create, or one that
  lost its group, goes to `claudedev`, group-writable (`chgrp claudedev`,
  `chmod g+w`). `gh` is unauthenticated: use the public REST API via `curl` for
  read-only lookups, and for a private repo ask the user to paste what's needed.

## Parking (ending a session)

1. Run the suite and the formatter's check; never park on red, and flag it
   clearly if it is.
2. Update [PLAN.md](../PLAN.md): what's left of its item and where to pick up; a
   finished item is dropped and the roadmap's first moves in. Add what was found
   to [ROADMAP.md](../ROADMAP.md). An accepted tradeoff or known limitation with
   no follow-up goes in the behaviour or architecture doc as a plain fact
   instead.
3. Update the architecture doc with any structural change: current shape only.
4. Record durable conventions and decisions in the project's file, or in the
   language's or here if not project-specific. These files,
   [PLAN.md](../PLAN.md) and [ROADMAP.md](../ROADMAP.md) are all a cold start
   gets; nothing load-bearing lives only in chat.
5. Summarize briefly: done and next, with no list for the user to double-check.

## Git

Read-only `git` and `gh` commands are fine. Never run a `git` command that
writes: the user handles all of git, so don't prepare commands or remind them of
pending work. A `gh` command that writes is public the moment it runs: draft it
and let the user apply it unless they've said otherwise.
