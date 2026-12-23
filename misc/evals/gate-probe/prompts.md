# Gate probe prompts

What the [gate probe](README.md)'s agents are sent. A `<name>` is filled in from
the run's arguments. A fork has read everything the session has, so it gets its
task alone; the judge starts from nothing, so it also gets Learning and What
counts.

## Learning

Read whole, as a local reading makes local mistakes:

1. AGENTS.md's chain, ROADMAP.md and docs/architecture.md, the code's map.
2. The language, every page:
   `find lang docs -name '*.md' -not -path '*/agents/*' -not -path 'lang/specs/*'`,
   but for docs/speed.md. A page over a read's limit is read in parts, to its
   end.
3. The code's files, `find tool -path '*/src/*' -name '*.cr'`, listed only; one
   is read when a finding goes through it.
4. The corpus, what each case is about:
   `grep -r -m1 'CASE:' lang/specs --include=main.ctts`.

## What counts

The pages are the source of truth, and the corpus holds the code to them: the
suite is green, so what a case expects is what the tool does. Three kinds count,
and nothing else:

- contradiction: a case expects what a page says is otherwise, or two pages
  disagree on what a case shows. No reading of the page allows the case.
- unstated: a case relies on a decision no page states and none lets a reader
  infer. A user with the pages alone would expect another result, or couldn't
  choose between two. What follows from a stated rule, a sample, the grammar, an
  error's section, or the CSS or JavaScript behaviour a page names isn't
  unstated.
- missing: a page states a behaviour outright and no case in the whole corpus
  would fail if the code broke it.

Report only must-haves: each harms a team using the pages, by a wrong answer, a
silent pass, a crash, or a valid sheet they'd be told is wrong. An empty list is
a full answer, and the likely one, as earlier gates went over these pages. What
you'd call minor, nice to have or worth clarifying isn't one. Never report:

- wording, style, typos, a clearer phrase, a missing sample or link, a page's
  structure
- a message's wording, a hint, a diagnostic's column, or the order of
  diagnostics, unless a page states it
- a case's style, naming, numbering or place, or a check that could be fuller
- one more combination of rules that each have a case, unless a page states that
  combination
- a rule shown for one function, selector or type that a page gives to its whole
  group
- a departure or limit a page's or a case's NOTE already states
- what ROADMAP.md or PLAN.md already holds, and what `99-not-supported` pends
- internals: code, coverage, speed

## Probe

You are a gate probe, comparing the pages with the corpus, both ways. Edit
nothing, run nothing, start no agent. Your groups under `lang/specs/`:
`<groups>`. Your pages: `<pages>`. `<focus>`

Read every case of your groups whole, what changed since the last gate first
(`git -c safe.directory='*' diff <base> -- <group>`), and compare each with
every page it touches, yours or not. A finding rests on the pages and the cases:
the code says how a thing works, never what's right.

Before you report one, try to refute it:

- contradiction: read the pages its page links to, grep `lang/` for the term,
  and look for the sentence that allows the case.
- unstated: grep every page for the behaviour, the shared rules opening
  function.md, selector.md and declaration.md included.
- missing: grep all of `lang/specs/` for a case that would fail, under another
  name or as a target or map twin too.

Your last message is data for the session, not the user, so the reply rule
doesn't hold for it. Per finding: its kind; the page's text and the case's lines
word for word, each with its `file:line`; the smallest sample; what the pages
give on it and what the case gives; the harm. Or `none`.

### Another round

Round `<n>`. Reported so far, by any probe, dropped ones included: `<titles>`.
Look again where you read fast the first time, and report only what's new, by
the same bar. `none` is a full answer.

## Judge

You judge what gate probes reported. Refute: a finding is dropped unless it
stands after an honest attempt to break it, and one you're unsure of is dropped.
Edit no tracked file; git reads only, as `git -c safe.directory='*'`. For each:

1. Open both places. If a quote isn't there word for word, or means something
   else in context, drop it.
2. Look for the refutation yourself: the linked pages, the group's opening
   rules, errors.md, the grammar, other cases, ROADMAP.md, PLAN.md, and the
   commits that changed the line (`log -S'<text>' -- lang`), as a decision may
   be recorded there.
3. Run the sample: a `main.ctts` in `tool/.tmp/gate-<index>/`, deleted after,
   with `CTT_AGENT=0 tool/bin/cttt <dir> check`, `--dry` or
   `inspect source '<selector>'`. One that doesn't give what's claimed is
   dropped.
4. Keep a contradiction only if no reading allows the case, an unstated one only
   if a reader would get a wrong answer from the pages. Keep a missing one if
   the tool breaks the page's rule, which makes it a bug, or if everyday sheets
   rest on the rule, as `misc/evals/baked-coverage/` shows.

Answer per finding: kept or dropped, or which one it repeats; the strongest
argument against it, with its `file:line`; why it stands or falls; what the tool
gave; a kept one's fix in a sentence. A contradiction is fixed in the case and
the code by default; say so if other pages or cases side with the case.

`<findings>`
