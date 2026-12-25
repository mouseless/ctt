# App probe

Does an AI deliver an enterprise app better by writing rules that cttt turns
into pages, or by writing Vue directly? Two camps grow the same small call
center app, one requirement at a time, over one growing API. The
[scoreboard](scoreboard.md) follows both, item by item.

What it costs to learn `cttl` from nothing is the
[grammar probe](../grammar-probe/README.md)'s question. Here both camps start
from a working app.

## What it showed

The purist won all three runs: 100 to 93, 100 to 60 and 100 to 58 by the total's
score.

### The third run, `r3`

It ran without guides or browser tests, from simpler starting projects.

| Over its 12 items                    |       P |       R |
| ------------------------------------ | ------: | ------: |
| Output tokens                        | 129,970 | 208,650 |
| Output tokens, without their tests   | 112,220 | 167,680 |
| Time                                 | 22m 17s | 36m 45s |
| Defects                              |       1 |       3 |
| Lines in the end, app and rules      |   1,300 |   2,324 |

- **The rulist won where its rules already knew the kind:** correcting a
  customer, a search on a second list, correcting a ticket. These three took it
  20,531 tokens against 33,649, with 9 new rules in all.
- **It lost the other nine,** 188,119 against 96,321. Eight brought a behavior
  the app didn't have, and its first use pays for its rules and its component.
- **Few rules were used again.** Of 183 in the end, 58 reached one place and 32
  two. 9 of its 25 components stand on one page.
- **There was little to generate.** The purist's ten pages are 589 lines, and
  the sheets are 1,194. The items brought one new kind of record, the agents.
- **Most of the difference is thinking,** not tests: a rule is worked out for
  its kind, and its effect is seen only in the pages it makes.
- **"No browser tests" didn't stop tests.** Both camps wrote their own scripts
  to try pages without a browser, and threw them away after each item. The
  rulist wrote more than twice as much, as it built a stand-in for the browser.

### The first two, `r1` and `r2`

`r1` had 12 items, and `r2` stopped after 10.

**That's no verdict on ctt.** The probe's own setup held the rulist back: its
guide had it perfect each component on every screen, by keyboard and by mouse,
where the way to use ctt is to write a few rules, look, and override what's off.
The items rarely asked for the work rules are good at, either.

| Over `r1` and `r2`             |        P |        R |
| ------------------------------ | -------: | -------: |
| Lines written in rules and app |    3,875 |    3,071 |
| Lines written in tests         |    5,168 |    5,686 |
| Output tokens                  |  519,889 |  656,019 |
| Time                           | 171m 02s | 258m 08s |
| Defects                        |        7 |       10 |

### Rules pay from the second of a kind on

Running each item's new API through the rules as they stood before it shows what
they'd have made with nothing written: 36% of all the lines that changed in the
pages. It hangs on whether the app had that kind already:

| Item                                               | Right by itself |
| -------------------------------------------------- | --------------: |
| `r2` 10, a ticket's correction, after a customer's |             95% |
| `r1` 3, a second form that adds a record           |             85% |
| `r1` 10, a ticket's priority changed               |             61% |
| `r2` 2, a second form that adds a record           |             59% |
| 9 of the 22 items                                  |              0% |

### The probe asked for the wrong work

- **Two kinds of record all along,** customers and tickets, so few items brought
  a second of anything.
- **No item on looks.** The product owner was told to leave out how a page
  looks. So hardly any asked for another column, a dialog put in place or a
  change to every page, where a rule is a line or two and the pages follow.
- **New behavior instead:** a colleague's change in between, going back, text
  kept. That's Vue code in both camps, and the rulist wraps it in rules on top.

### The rulist generalized too early

- **Marks for one:** it added 34 semantic marks in `r2`, and 15 of them hold for
  one or two parts of the API. An override on that one page would have done.
- **Its guide leaned that way:** it praised rules for a kind first, and only
  then said not to make a kind for one.
- **It read the API's sentences.** Which statuses let a ticket be resolved is in
  no type, so it took them from a refusal's text. That's an override's place
  too, or the API's to say.
- **A rule for all spreads its faults as well.** One way for every form brought
  back what Cancel should have dropped, in all of them.

### It started without components

Each new behavior needed its component first: a dialog, a list of entries, a
picker, a date input. A real project has these before its first page. Then an
item is rules and a few overrides, as `r2`'s item 10 was.

### Tests took the time

Both camps wrote more lines of tests than of app, and in `r2` two thirds of
either's time went into running commands, mostly those. The guides asked for it.
The purist's wanted a script for each item. The rulist's wanted more: each
component tried alone, with nothing, long texts and many of them, on a phone and
a desktop, by keyboard and mouse, and again after each change.

Real work on a page is a look at it.

### What to take from it

1. **No guides.** A probe that tells a camp how to work tests its guide, not
   ctt. Both are gone: a camp uses what it has.
2. **A set of ready components** beside `Bake.vue`, so a project starts where
   `r2` ended.
3. **When the probe is run again**
   ([App Probe with baked](../../../ROADMAP.md#ctt-app-probe-with-baked)): many
   kinds of record, and items on looks, fields and columns.
4. **A ready set of rules** for the usual screens of an enterprise app, mapped
   from each API's own style. ctt makes such a set possible, and baked is where
   it would live. A single project pays for its rules, and several share them.
5. **Nuxt UI's components are used in rules directly,** without a Vue file that
   only wraps one.
6. **What isn't reused gets its own component,** placed on its page as it is: an
   override names it, without rules or a schema for it, and `Bake.vue` gives it
   only its API call.
7. **A rule is written at the second use,** not the first, as half of the rules
   reached one or two places.

## Who takes part

- **The product owner** writes the backlog as the app grows, and accepts what
  the camps deliver or sends it back.
- **The backend agent** grows the API by what each item needs.
- **The rulist** writes sheets that make the pages from the API's OpenAPI
  file, and the Vue components those pages name.
- **The purist** writes the pages and the components in Vue by hand.

Each is one agent from the first item to the last, all of the same model.

## The start

Both camps start from the same app: customers and tickets, each with a list and
a detail page, and a form that opens a ticket. The two copies look and behave
alike, and both use Nuxt, Vue, Tailwind and Nuxt UI.

The backend is a .NET API that keeps its data in memory and fills itself with
the same sample data at each start. Each camp runs its own copy, so one's
tickets never show in the other's app. It writes its OpenAPI file on build.

The rulist's copy also has `Bake.vue`, which reads a page's JSON and renders the
component each `$type` names, loads its data and runs its actions. It holds no
component of its own. The purist doesn't get it, a head start for the rulist
that a result has to mention.

### The rulist's sheets

The rulist starts with sheets that make the same pages: what the API's parts
are, and the components they build. It's free to change them any way it likes,
and nothing tells it how.

### Running it

`setup.sh` installs everything inside this folder, once. Then `make run` at the
repo's root lists `app-probe`, which runs the purist's app or the rulist's: as
last handed over in the latest run, or the starting one before any run. Each has
an API process of its own, with its own data.
The rulist's build makes its pages with the `cttt` on the `PATH`, else with the
one `make run` builds.

`compare.sh` runs both and walks them the same way, form included. It prints any
step where the two differ in what a page says, what can be done on it or what it
asks of the API.

### Playing a run

Claude plays it from its own session, each agent a subagent that the user can
watch there. One agent of each kind works from the first item to the last, told
only what [agents/](agents) says, word for word. An agent starts where Claude
stands, so Claude starts each from this repository's root.

1. `begin.sh <run>` sets up `.work/<run>`, a folder for each agent.
2. The product owner is started and writes the first item. The backend agent is
   started with it, and `deliver.sh .work/<run>` gives both camps the API.
3. The two camps are started with the item, at the same time. Once both report
   back, `hand-over.sh <run> a` and `b` give their apps to the product owner,
   who tries them at the same time. Apps sent back come again the same way.
4. `.record/agents.json` holds where each agent's transcript is, by `a`, `b`,
   `product` and `backend`. `close.sh <run> 01` then closes the item: it commits
   each folder, draws the scoreboard and tells who looked where they shouldn't.
5. Only then is the product owner asked for the next item.

## An item

1. The product owner writes what a user needs and what makes it accepted, and
   how it should look where users care, never how it's built. It's one item,
   from the app as it stands. The kind of work is its own choice, and its
   prompt hints at none.
2. The backend agent hears it first, and adds what it needs to the API.
3. Only once the API is ready do both camps hear it, with the new OpenAPI file.
   Each builds it its own way.
4. Once both are done, the product owner tries them at once in a browser, with
   one script. It accepts each, or sends it back with what's wrong, in a user's
   words. After a third time back, the item is closed as it is, its open defects
   counted.
5. Once both are accepted, it writes the next item.

**No item is written ahead.** That's a hard rule: the product owner isn't asked
for the next one, nor thinks of it, until both camps have reported back and the
item is closed.

So the two apps may look different where no item says, but they meet the same
needs. A camp that's accepted first waits for the other. When a camp says the
API lacks something, the backend agent looks into it, and both camps get what it
adds. That's no defect. What doesn't build goes straight back to who made it.
That's no defect either, but it costs tokens and time.

What each agent is told is in [agents/](agents): the
[product owner](agents/product-owner.md), the
[backend agent](agents/backend.md), and [a camp](agents/camp.md), the same words
for both.

## Who sees what

- A camp sees its own folder and the items so far. It isn't told what may come,
  nor that another camp exists.
- A camp's folder is a git repository of its own, committed at each accepted
  item. So it can diff its work, and this repository's history stays unseen.
- Each camp gets its project and the item. The project's `README.md` tells how
  it's built, as any project's does, and the prompt tells nothing but where the
  project is. It has no browser tests: only the product owner opens the app. In
  both runs a `GUIDE.md` said how to work, and it's gone since.
- In a run the camps' folders are `a` and `b`, by chance, so no path names a
  camp.
- The product owner is never told about ctt. It gets the two apps built, as A
  and B, and isn't told which camp built which.
- The backend agent sees every item and no camp's folder. It never tells a camp
  what may come.

Nothing holds an agent back from looking elsewhere. A subagent starts at this
repository's root and is handed its `AGENTS.md`, so each is told to leave that
aside and stay in its own folder.

After each item, `trace.mjs` searches all the agents asked for and all they got
for the rest of this repository, the probe, and another agent's folder. It
prints any find as `REACHED`. A camp that read what it shouldn't voids the run.

## Scores

Each is kept per item as well as in total, as rules should cost more early and
less later:

- **Tokens:** the output tokens.
- **Time:** the camp's own working time, from each message it gets to its
  answer. Waiting isn't counted.
- **Defects:** each thing the product owner sends back, each time it does.

The score puts the three in one figure. In each, the camp that needed less gets
100, and the other its share of that: twice the tokens is 50. An item's score is
the mean of the three. With defects, one is added to both sides, as none can't
be divided. The total's score comes from the total figures, and the average's is
the mean of the items'. `score.mjs` counts them from the transcripts after
each item, and `scoreboard.mjs` draws the [scoreboard](scoreboard.md).

Fixing a defect counts as the cost of the item it came with. Four more figures
stand beside the score, and don't change it:

- **Tests:** the tokens of the scripts a camp wrote to try its own work and
  threw away, counted from their length. What it thought about them isn't in it.
- **Broke:** the defects in what an earlier item brought, as the new work broke
  it.
- **Left open:** the defects still there when the item was closed.
- **The rulist's rules and overrides:** an override is a rule in `overrides/`,
  or one that names one path, operation or type, or anything by its ID outside
  `semantics.ctts`. Many mean it worked around ctt.

A run compares its own two camps. It's never compared with another run, as each
has its own backlog. Several runs only show whether the same camp keeps winning.
