# App probe

Does an AI deliver an enterprise app better by writing rules that cttt turns
into pages, or by writing Vue directly? Two camps grow the same small call
center app, one requirement at a time, over one growing API.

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
repo's root lists `app-probe`, which runs the purist's app or the rulist's. Both
run the one API in `start/backend/`, each as its own process with its own data.
The rulist's build makes its pages with the `cttt` on the `PATH`, else with the
one `make run` builds.

## An item

1. The product owner writes what a user needs and what makes it accepted, never
   how a page should look.
2. The backend agent hears it first, and adds what it needs to the API.
3. Only once the API is ready do both camps hear it, with the new OpenAPI file.
   Each builds it its own way.
4. The product owner opens each app in a browser and accepts it, or sends it
   back with what's wrong, in a user's words.
5. Once both are accepted, it writes the next item from what a call center still
   lacks.

So the two apps may look different, but they meet the same needs. A camp that's
accepted first waits for the other.

## Who sees what

- A camp sees its own folder and the items so far. It isn't told what may come,
  nor that another camp exists.
- A camp's folder is a git repository of its own, committed at each accepted
  item. So it can diff its work, and this repository's history stays unseen.
- The product owner is never told about ctt. It opens the two apps by their
  addresses, and isn't told which camp built which.
- The backend agent sees every item and no camp's folder. It never tells a camp
  what may come.

A camp that reads a file outside its folder voids the run, so each transcript is
searched for it.

## Scores

Each is kept per item as well as in total, as rules should cost more early and
less later:

- **Tokens:** the output tokens, and the number of requests. These two drive the
  cost, as the grammar probe showed.
- **Time:** the camp's own working time. Waiting isn't counted.
- **Defects:** each thing the product owner sends back. One in an item accepted
  earlier is counted apart, as the new work broke it.

Fixing a defect counts as the cost of the item it came with. For the rulist, its
rules are also counted against its overrides, those that name one page, type
or action: many overrides mean it worked around ctt.

A run compares its own two camps. It's never compared with another run, as each
has its own backlog. Several runs only show whether the same camp keeps winning.
