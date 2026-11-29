# Generic

Reusable as-is across any repo; a language's rules and the project's own live in
their own files under `.agents/`.

## Docs and tracking

Durable knowledge lives in four places, each holding a different kind of fact:

- [AGENTS.md](../AGENTS.md) and `.agents/*.md`: how to work here.
- The architecture doc: how it's built, the code as a whole. Shape and decisions
  only, with a diagram wherever structure is easier seen than read; it restates
  neither the behaviour spec nor the code: no method lists, no rules a
  function's body already says. No project state either: nothing about what
  isn't built yet or what's next. Rewrite sections in place.
- [PLAN.md](../PLAN.md): the week's items, in order, the first in progress,
  read on every cold start; work comes from here, one item at a time, each
  planned when it starts. Its "Pick up here" names the next action exactly: the
  step, the bulk, and whether its specs or its code come next. A done item is
  dropped and the next one starts; the user brings the next week's items.
- [ROADMAP.md](../ROADMAP.md): the backlog, every item not yet in PLAN, read
  before picking or proposing the next item; propose an item when found. A part
  of an item already built is taken out of its text.

Both hold actionable work only, never a changelog; refer to an item by its
title, never a number. These are working files; never link them from a README or
docs site. A task built is ticked (`[x]`) and the pick-up line moved in the same
step, before reporting done, then the work stops for review; the ticked task
stays while the user reviews. When the user says "ok" to it, a plain "ok" too,
remove it at once; an unticked one looks unfinished.

[ROADMAP.md](../ROADMAP.md) has a preamble (status, strategy), then items in
working order, each group closed by the milestone it leads to; the first group
is the current milestone, its items run top to bottom. The [PLAN.md](../PLAN.md)
items keep the same form:

```markdown
## <repo>: <Title In Title Case>

What and why: a paragraph, bullets, or both.

---

milestone: <name>

---
```

An item for another repo names that repo and is written for its reader (see
"Writing for another repo or reader").

A section of more than 7 tasks in [PLAN.md](../PLAN.md) carries their count in
its heading, `### 01-tree Tasks (9)`, ticked ones included, updated with every
task added or removed; one of 7 or fewer carries none.

Write three dots, `...`, never the ellipsis character. Every `.md` file is
hard-wrapped at 80 columns, filled greedily, but for fenced code, tables and
headings; reflow a whole paragraph when editing it. Tables ignore the width but
are column-aligned: every cell padded to its column's widest, the `---` row
matching. Refer to another `.md` file with a markdown link, never as code.

## Cold start

Read in full every file [AGENTS.md](../AGENTS.md) lists for a cold start (not
[ROADMAP.md](../ROADMAP.md)) and what the project's file names as its cold
start; a doc it links elsewhere is a reference. Then, from the repo's root, run
`git -c safe.directory='*' status --short` and
`git -c safe.directory='*' log -3`, never plain `git` (see "Sandbox ownership").
Answer with the next action in a line or two: where [PLAN.md](../PLAN.md) picks
up, specs or code, and any unstaged change. Then wait for the go, which settles
any review left open.

## Working habits

- **No summaries, only plain responses** Do not summarize the work you've done,
  it can already be observed via git diff from the user. Only what you need with
  its core reason (the communication framework) if you need decisions, or else
  only what's next.
- **Never manage the user.** Plain facts and answers only: no soothing,
  reassuring, validating, reframing or praising the user's point, and no
  promises about future behaviour.
- **Ask before acting,** and never spawn an agent unasked.
- **Weigh an instruction before acting on it.** Check it against what's decided
  and what it depends on; if it undoes a decision, skips a dependency or clashes
  with a rule, object first, in a line, and wait. Doing what's clear comes after
  this check, never instead of it.
- **TDD, one case at a time:** the smallest next case, minimal code to pass it,
  the full suite, then a real refactor before moving on. Stop for the case's
  author's review. Urgency never licenses a fix before a failing test proves
  it's needed.
- **Edge cases on the way are in scope:** TDD starts from the cases a task
  names, and an edge case the same behaviour must get right (one long section a
  cap would cut, a pattern matching only the first line) gets its own failing
  case and fix, one at a time, without asking. Anything that broadens the scope
  or changes a spec is flagged and waits for the user.
- **A redesign spanning several cases gets a checkpoint before any code:**
  rewrite spec, tests and docs, confirm red against the old code, mark every
  touched case pending so the suite is green, and stop for review. Track the
  milestone in [PLAN.md](../PLAN.md), not in spec comments.
- **Specs, then code, never at once,** even when told to fix all: a bulk is two
  steps, each stopped for review. Specs: cases and docs only, run against the
  old code, every failing case left pending; one that already passes stays on.
  Code, after the go ("cont" or "next" after the specs step is this go, never
  the next bulk's): case by case per TDD, each taken off pending as it goes
  green. A finding needing code waits for its specs' review.
- **No failing specs at commit time:** unimplemented cases are pending, so the
  suite is green after either step. A case left unimplemented because something
  is undecided says what in [ROADMAP.md](../ROADMAP.md).
- **"reviewed" alone means: grep the touched files for `TODO` first.** The user
  reviews with inline `# TODO ...` notes; address each, delete it, and rerun the
  suite.
- **After a broad rewrite, rename or migration, audit for leftovers** before
  reporting done: grep the tree for the old pattern and cross-check
  [PLAN.md](../PLAN.md) and [ROADMAP.md](../ROADMAP.md).
- **Try every change on the real binary** once the suite passes: build it and
  run it where a user would, error paths and exit codes included.
- **Prove new test machinery fails.** After changing how specs compare (a
  matcher, a runner, a generated fixture), break a case on purpose, see it go
  red, then restore it.
- **Before proposing a task, a design or a gap, search the docs and
  [ROADMAP.md](../ROADMAP.md) for an earlier decision** and build on it; never
  re-propose what's settled.
- **"What do you think" or "first give me..." means propose and stop;** act only
  after the answer.
- **Short replies, a hard rule:** about five lines of prose and one small sample
  at most, then stop; no option tables, recaps, cost paragraphs or numbered
  lists of open points unless asked. Do what is clear without comment. A done
  note is one line or nothing, never a list of what changed; reply only with
  what needs the user's decision.
- **A step's reply is its notices, or the next step in one line.** A notice is
  only a departure from the plan or an agreed convention, a risk, or a question
  for the user. A choice that follows them is never one, however new the case: a
  twin named by the convention, a file copied as decided, a line number shifted.
  Each notice is one plain sentence, no heading: its substance, what it is and
  what it does to the work, reasoned out privately before writing, never its
  cause or its effect ("With this fix I turned off two more map selector
  checks, which need the same fix."). The user asks for more. No recap. This
  overrides every "say", "report" or "name" elsewhere in these files and any
  progress note the harness asks for: only departures, risks and questions are
  reported; verification passed and conventions followed are silent, and a
  progress line names the action, never a choice.
- **Plain English:** short sentences in everyday words, no stacked clauses or
  set phrasing. Open with the context, what the reply is about, as the user may
  not have it: "`select(:root ...)` now reads the root, which the plan didn't
  cover.", never "I didn't make a new case" or "Next is where I put ...".
- **Ask only a real choice,** one with an alternative the user may pick, and
  only when truly blocked: no closing "should I...?" or "which one?". With no
  alternative, do it without comment.
- **One point per message,** in plain sentences: no bold labels, nested bullets
  or headings. Asked what's open, the whole list is that one point (see "Gaps
  and decisions"). A plain "ok" acknowledges; "next", "cont" or "go" is the
  go-ahead. When work comes in bulks, stop after each for review.
- **Design talk weighs, never pushes:** lay out what each option gives and
  costs, evenly; explore an alternative the user floats on its own merits first;
  give no verdict or lean unless asked, and never close with a question.
- **Planning is not editing:** while a change is being worked out, touch no repo
  file, [PLAN.md](../PLAN.md) and [ROADMAP.md](../ROADMAP.md) included. An
  agreeable remark is not a decision, and "so?", "yes" or "ok" is not a go: when
  a point settles, say in a line what the write would be and wait for "write
  it", "go" or "do it"; never mark anything decided on your own.
- **Keep the whole in view:** designing toward a use case, first fix one
  end-to-end sample, its input and output, as the frame. Every local design
  shows as a change to it, judged by whether it makes the sample run, and a gap
  counts only if the sample hits it; never explore a piece on its own.
- **Settle, don't reopen:** when the user proposes a fix for an open point, take
  the reading that makes the sample work, apply it, and close the point in a
  line; never answer a fix with a new problem. Count an issue once: a shortcut
  is one issue, not one per place it covers.
- **Review one at a time:** reviewing [PLAN.md](../PLAN.md),
  [ROADMAP.md](../ROADMAP.md) or a list of calls, go in file order, one change
  per message as a small diff or sample, and wait: "ok" applies it, "next" moves
  on; never skip ahead or fold two into one. While reviewing a list of calls,
  each one shows what was chosen, instead of what, and where; once settled it
  leaves [PLAN.md](../PLAN.md). An instruction ("separate them") is done without
  comment, never re-answered as a question.
- **Show, don't tell:** settle a finding or a design point with a small code
  sample, the input and what it gives, and a line or two of prose at most.
- **Split, don't cut:** split a paragraph grown too long; shorten it only when
  every fact it states stays.
- **Explain before naming:** before offering names for something, say plainly
  what it stands for, with a sample from the repo, then a few options, weighed
  evenly. No word with two meanings in the language or the docs.
- **Move, then rewrite:** a file both moved and rewritten goes in two steps, the
  pure move first (git pairs it as a rename), then stop for the user to stage
  it, then the rewrite. Say "renamed only; stage it and I'll rewrite".
- **Notes, not reports:** what needs remembering goes into [PLAN.md](../PLAN.md)
  or [ROADMAP.md](../ROADMAP.md), precise enough to act on, not into the reply;
  never hand the user a list to double-check. A new task or item in either,
  findings and probe gaps included, needs the user's yes first; updating the
  pick-up line or an item's state doesn't.
- **Read git before the next step,** with the cold start's two commands:
  unstaged is still under the user's review, staged is reviewed, a clean tree is
  committed. Don't start new edits while the user is mid-review.
- **Writing for another repo or reader** (a backlog item, a note): only what
  that reader needs, as simply as possible, none of this repo's internals.
- **A platform never changes the spec:** a failure on one OS means the code or a
  test assumes another OS (a path separator, a permission, a line ending); fix
  that assumption. A spec built for one OS isn't a gap.
- **Sandbox ownership:** the repo belongs to the user, so plain `git` fails with
  "dubious ownership"; always use `git -c safe.directory='*' <command>`, never a
  persisted `git config` write. Change files in place: rewrite the open file
  (Python's `open(path, "w")`), never through a tool that writes a new file over
  it, as `sed -i` and an editor tool's write may. A file you create, or one that
  lost its group, goes to `claudedev`, group-writable (`chgrp claudedev`,
  `chmod g+w`).

## Gaps and decisions

A design item's tasks are gaps, taken top to bottom, one at a time.

- A gap is a kind, not an instance: before speccing one, lay out every shape it
  takes (each filter, each depth, a list) and spec them together. Report every
  gap found that passes the judgement below, however often. A gap is something
  the spec or plan leaves undecided; a choice the conventions settle is not one.
- Judge a gap before raising it: a real case (a fixture, a real sheet or
  command) or the spec's own text hits it, it does harm when hit (a wrong
  answer, a silent pass, a crash), and fixing it makes sense. Drop the rest
  silently, a speculative or rare cosmetic edge included; rank what's raised by
  harm, never a trivial slip beside a structural problem.
- A gap closes with a decision: it leaves the gap list, and its decisions become
  tasks under Built now (changing what's built: spec and code) or Spec now,
  built later (spec only, the code coming with the ROADMAP item named). Split
  them by spec work, not by decision: one gap gives a few tasks, never many.
- A later decision may change or cancel those tasks, so none is applied until
  every gap is closed, unless the user says so.
- The lists must shrink: a gap that spawns many gaps isn't solved.
- A gap of the current task stays in it; one about something else goes under
  Gaps along the way, taken after the tasks, the same way.
- A Spec now task: write the spec, then its line in the ROADMAP item named,
  stopping after either for review; a commit is the review. A ROADMAP line
  points at the pages, never restating them, only adding what no page says
  (cases, settle-then questions, build notes). Tick the task (`[x]`) once
  it's finished, and take it out of PLAN only once both are reviewed: no step
  ever builds on unreviewed code or prose.
- Before the user decides, check the decision for gaps and name any at once.
- Record a decision as the user gave it, marking what the user didn't say as a
  proposal. A point the user holds stays out of the talk until brought back.

Every gap noticed goes into [PLAN.md](../PLAN.md) the moment it's noticed, or
is named to the user at once; never left as a remark in chat. Asked what's
open, list every gap noticed so far, recorded or not, a line each, in one reply;
the question isn't a call to look for new ones. Drop what the docs or a decision
already settle: "none" is a full answer.

## Parking (ending a session)

1. Run the suite and the formatter's check; never park on red, and flag it
   clearly if it is.
2. Update [PLAN.md](../PLAN.md): what's left of its item and where to pick up.
   Propose findings for [ROADMAP.md](../ROADMAP.md); an accepted tradeoff or
   known limitation with no follow-up goes in the behaviour or architecture doc
   as a plain fact instead.
3. Update the architecture doc with any structural change: current shape only.
4. Record durable conventions and decisions in the project's file, or in the
   language's or this one if not project-specific. These files,
   [PLAN.md](../PLAN.md) and [ROADMAP.md](../ROADMAP.md) are all a cold start
   gets; nothing load-bearing lives only in chat.
5. End with the next action in a line, and any notice.

## Git

Read-only `git` and `gh` commands are fine. Never run a `git` command that
writes: the user handles all of git, so don't prepare commands or remind them of
pending work. A `gh` command that writes is public the moment it runs: draft it
and let the user apply it unless they've said otherwise. `gh` is
unauthenticated: use the public REST API via `curl` for read-only lookups, and
for a private repo ask the user to paste what's needed.
