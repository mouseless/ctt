# App probe

Does an AI deliver an enterprise app better by writing rules that cttt turns
into pages, or by writing Vue directly? Two camps grow the same small call
center app, one requirement at a time, over one growing API. The
[scoreboard](scoreboard.md) follows both, item by item. The
[trial's](runs/trial.md) is kept for reference.

What it costs to learn `cttl` from nothing is the
[grammar probe](../grammar-probe/README.md)'s question. Here both camps start
from a working app.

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

### The rulist's layers

The rulist uses its sheets as Tailwind's classes are used for CSS: small
marks, put together. They come in three layers, each reading only the one
before:

1. **Semantic marks** say what the API's parts are.
2. **UI marks** say how they show, given by the semantic ones.
3. **Target rules** build the components, one rule per UI mark.

```css
@source {
  operation[method="DELETE"] { dangerous: true; }        /* what it is */
  operation.dangerous { confirm: true; red: true; }      /* how it shows */
}

@target {
  button.red { color: "error"; }                         /* what it builds */
  button.confirm { dialog: { text: "Are you sure?"; } }
}
```

A one-off gives a UI mark to the one page or action it names, so it needs no
target rule of its own.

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
3. The two camps are started with the item, at the same time. As one reports
   back, `hand-over.sh <run> a` or `b` gives its app to the product owner, who
   reviews it.
4. `.record/agents.json` holds where each agent's transcript is, by `a`, `b`,
   `product` and `backend`. `close.sh <run> 01` then closes the item: it commits
   each folder, draws the scoreboard and tells who looked where they shouldn't.
5. Only then is the product owner asked for the next item.

## An item

1. The product owner writes what a user needs and what makes it accepted, never
   how a page should look. It writes one item, from the app as it stands.
2. The backend agent hears it first, and adds what it needs to the API.
3. Only once the API is ready do both camps hear it, with the new OpenAPI file.
   Each builds it its own way.
4. The product owner opens each app in a browser and accepts it, or sends it
   back with what's wrong, in a user's words. After a third time back, the item
   is closed as it is, its open defects counted.
5. Once both are accepted, it writes the next item from what a call center still
   lacks.

**No item is written ahead.** That's a hard rule: the product owner isn't asked
for the next one, nor thinks of it, until both camps have reported back and the
item is closed.

So the two apps may look different, but they meet the same needs. A camp that's
accepted first waits for the other. When a camp says the API lacks something,
the backend agent looks into it, and both camps get what it adds. That's no
defect. What doesn't build goes straight back to who made it. That's no defect
either, but it costs tokens and time.

What each agent is told is in [agents/](agents): the
[product owner](agents/product-owner.md), the
[backend agent](agents/backend.md), and [a camp](agents/camp.md), the same words
for both.

## Who sees what

- A camp sees its own folder and the items so far. It isn't told what may come,
  nor that another camp exists.
- A camp's folder is a git repository of its own, committed at each accepted
  item. So it can diff its work, and this repository's history stays unseen.
- Each camp has a `README.md` on its app's architecture and a `GUIDE.md` on how
  to work. The guides ask for the same care, and differ in two things. One is
  where a change goes: the three layers, or shared components. The other is how
  it's tried: the purist walks each item in a browser. The rulist tries a
  component by itself once, then checks its pages by their JSON.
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

- **Tokens:** the output tokens, and the number of requests. These two drive the
  cost, as the grammar probe showed.
- **Time:** the camp's own working time, from each message it gets to its
  answer. Waiting isn't counted.
- **Defects:** each thing the product owner sends back, each time it does.

The score puts the three in one figure. In each, the camp that needed less gets
100, and the other its share of that: twice the tokens is 50. An item's score is
the mean of the three. With defects, one is added to both sides, as none can't
be divided. The total's score comes from the total figures, and the average's is
the mean of the items'. `score.mjs` counts them from the transcripts after
each item, and `scoreboard.mjs` draws the [scoreboard](scoreboard.md).

Fixing a defect counts as the cost of the item it came with. Three more figures
stand beside the score, and don't change it:

- **Broke:** the defects in what an earlier item brought, as the new work broke
  it.
- **Left open:** the defects still there when the item was closed.
- **The rulist's rules and one-offs:** a one-off is a rule that names one path,
  operation or type, or anything by its ID outside `semantics.ctts`. Many mean
  it worked around ctt.

A run compares its own two camps. It's never compared with another run, as each
has its own backlog. Several runs only show whether the same camp keeps winning.
