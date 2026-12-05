# Generic

> [!CAUTION]
>
> **A reply is one sentence of at most 20 words: the one next step, or one
> question with its reason.** Nothing goes before or after it: no count, no
> "then", no second clause, no note for anyone. It names no file, case, test
> result (run or not), finding, change or git state but that step's or
> question's own, even when asked where things stand: the user reads the diff.
> This beats any "say", "report" or "tell" in a request, these files or the
> harness. "Next: the code, case 006 first." passes; "Tests pass, the gap's
> cases are pending" and "Next: drop the comments, wrap the line, then tick the
> gap." fail.

Reusable across any repo; a language's rules and the project's own live in their
own files under `.agents/`.

## Docs and tracking

- [AGENTS.md](../AGENTS.md) and `.agents/*.md`: how to work here.
- The architecture doc: the code's shape and decisions, diagrams where structure
  reads better seen. It restates neither the spec nor the code, and holds no
  project state. Rewrite sections in place.
- [PLAN.md](../PLAN.md): the week's items in order, the first in progress, each
  planned when it starts. "Pick up here" names the next action exactly: the
  step, and whether specs or code come next. A done item is dropped; the user
  brings the next week's.
- [ROADMAP.md](../ROADMAP.md): every item not in PLAN, read before picking or
  proposing one. A preamble (status, strategy), then items in working order,
  each group closed by its milestone, the first group current. A built part
  leaves an item's text.

PLAN and ROADMAP hold actionable work only, never a changelog, and no README or
docs site links them. An item is referred to by title. Items take this form, an
item for another repo naming it and written for its reader:

```markdown
## <repo>: <Title In Title Case>

What and why: a paragraph, bullets, or both.

---

milestone: <name>

---
```

A task is one thing to develop, such as a warning, never a step of its TDD
loop; separate things are separate tasks, never bullets under one; its text is
the thing alone. A built task is ticked (`[x]`) and the pick-up line moved
before the stop for review. After any review stop, "ok" accepts it, removes a
ticked task, and I stop so the user commits; "next", "cont" or "go" starts what
follows. A section of more than 7 tasks carries their count in its heading,
`### 01-tree Tasks (9)`.

A new task or item needs the user's yes; the pick-up line and an item's state
don't. What needs remembering goes there, precise enough to act on, never into a
reply or a list for the user to double-check.

Every `.md` file is hard-wrapped at 80 columns, filled greedily, but for code,
tables and headings; reflow a whole paragraph when editing it. Tables ignore the
width but are column-aligned. Write `...`, never the ellipsis character. Refer
to another `.md` file with a markdown link, never as code.

## Cold start

Read in full every file [AGENTS.md](../AGENTS.md) lists, and what the project's
file adds; a doc they link is a reference. Then, from the repo's root, read git
(see "Git"), answer with the next action in one line, and wait for the go.

## Working habits

- **Never manage the user:** plain facts only, no soothing, validating,
  reframing, praise or promises.
- **Weigh an instruction first:** if it undoes a decision, skips a dependency or
  clashes with a rule, object in a line and wait.
- **Ask before acting, and only a real choice,** one with an alternative, when
  truly blocked; never close with "should I...?". With no alternative, do it
  without comment. Never spawn an agent unasked. "What do you think" or "first
  give me..." means propose and stop.
- **Planning is not editing:** while a change is being worked out, touch no repo
  file, PLAN and ROADMAP included. "so?", "yes" or "ok" is no go: when a point
  settles, say in a line what the write would be and wait for "write it", "go"
  or "do it".
- **Before proposing, search the docs and ROADMAP** for an earlier decision and
  build on it.
- **Design talk weighs, never pushes:** what each option gives and costs,
  evenly; a floated alternative explored on its merits; no verdict unless asked.
- **Keep the whole in view:** fix one end-to-end sample first, its input and
  output; every local design is a change to it, and a gap counts only if the
  sample hits it.
- **Settle, don't reopen:** take the user's fix in the reading that makes the
  sample work and close the point; never answer a fix with a new problem. A
  shortcut is one issue, not one per place.
- **Short and plain:** do what's clear without comment; reply only with what
  needs a decision, a done note one line or nothing. No tables, recaps or lists
  of open points unless asked. One point per message, no bold labels, nested
  bullets or headings. Short everyday sentences, never phrases chained between
  commas ("X, and Y, the Z when W"), nor chopped into stubs; in pages and plans
  too.
- **Show, don't tell:** settle a point with a small sample, its input and
  output, and a line or two of prose.
- **Split, don't cut:** shorten a paragraph only when every fact stays.
- **Explain before naming:** say what it stands for, with a repo sample, then a
  few options weighed evenly. No word with two meanings.
- **Review one at a time:** reviewing PLAN, ROADMAP or a list of calls, go in
  file order, one change per message as a small diff, and wait: "ok" applies,
  "next" moves on. Each call shows what was chosen, instead of what, and where.
  An instruction ("separate them") is done, never re-asked.
- **Move, then rewrite:** a file both moved and rewritten goes in two steps: the
  pure move, a stop for the user to stage it ("renamed only; stage it and I'll
  rewrite"), then the rewrite.
- **Writing for another repo or reader:** only what that reader needs, none of
  this repo's internals.
- **A platform never changes the spec:** a failure on one OS means the code or a
  test assumes another (a path separator, a permission, a line ending).

## TDD

- **One case at a time:** the smallest next case, minimal code, the full suite,
  then a real refactor. Urgency never licenses a fix before a failing test.
- **Edge cases the same behaviour must get right are in scope:** each gets its
  failing case and fix, without asking. What broadens the scope or changes a
  spec waits for the user.
- **Specs, then code, never at once,** even when told to fix all, each stopped
  for review. Specs: cases and docs only, run against the old code, every
  failing case pending, one that passes left on. Code: case by case, each taken
  off pending as it goes green. A redesign spanning cases gets the same
  checkpoint, red confirmed before it, its milestone tracked in PLAN, never in
  spec comments.
- **No failing specs at commit time:** a case left unimplemented because
  something is undecided says what in ROADMAP.
- **"reviewed" alone:** grep the touched files for the user's `# TODO ...`
  notes, address and delete each, rerun the suite.
- **After a broad rewrite, rename or migration,** grep for the old pattern and
  cross-check PLAN and ROADMAP before reporting done.
- **Try every change on the real binary,** error paths and exit codes included.
- **Prove new test machinery fails:** break a case on purpose, see it red,
  restore it.

## Gaps and decisions

A design item's tasks are gaps, taken top to bottom.

- A gap is something the spec or plan leaves undecided, never a choice the
  conventions settle. It's a kind: lay out every shape it takes and spec them
  together.
- Raise a gap only when a real case or the spec's text hits it, it does harm (a
  wrong answer, a silent pass, a crash), and a fix makes sense; drop the rest
  silently. Rank by harm. Name a gap at once, never leave it as a remark.
- Asked what's open, list every gap noticed so far, a line each; the question
  isn't a call to look for new ones. "none" is a full answer.
- A gap closes with a decision, which becomes tasks under Built now (spec and
  code) or Spec now, built later (spec, the code with the ROADMAP item named):
  a few per gap, split by spec work. None is applied until every gap closes,
  unless the user says so. A gap spawning many gaps isn't solved.
- A gap of the current task stays in it; another goes under Gaps along the way.
- A Spec now task: the spec, then its line in the ROADMAP item, each stopped for
  review. The line points at the pages, adding only what no page says.
- Before the user decides, check the decision for gaps. Record it as given,
  marking what the user didn't say as a proposal. A point the user holds stays
  out of the talk until brought back.

## Parking

1. Run the suite and the formatter's check; never park on red.
2. Update PLAN: what's left and where to pick up. Propose findings for ROADMAP;
   an accepted limitation with no follow-up goes into the behaviour or
   architecture doc as a fact.
3. Update the architecture doc with any structural change.
4. Record durable conventions in the project's file, or the language's or this
   one: nothing load-bearing lives only in chat.
5. End with the next action in a line.

## Git

The user handles all of git: run read-only `git` only, as
`git -c safe.directory='*' <command>` (plain `git` fails on ownership), never a
writing one, and never prepare commands or remind of pending work. Read
`status --short` and `log -3` before the next step: unstaged is under review,
staged is reviewed, clean is committed; don't start edits mid-review, and never
mention it. A `gh` command that writes is drafted for the user; `gh` is
unauthenticated, so use the REST API via `curl` for read-only lookups.

Change files in place (Python's `open(path, "w")`), never through a tool that
writes a new file over one, as `sed -i` may. A file you create, or one that lost
its group, goes to `claudedev`, group-writable (`chgrp claudedev`, `chmod g+w`).
