# Call Center

The call center's back office: its agents follow tickets and customers here.
It's a Nuxt app in Vue, Tailwind and Nuxt UI, over the API that `openapi.json`
describes.

No page is written by hand. Sheets of rules in `sheets/` make them from
`openapi.json`, with a tool named `cttt`. A sheet reads like CSS, but it styles
the API's parts instead of a document's elements.

`openapi.json` comes from the team that builds the API, and isn't edited here.
What the API lacks is asked of them.

## How a page is made

```text
openapi.json                 the API's paths and models
└─ sheets/openapi.ctts       reads it by openapi.schema.json, follows its $refs
   └─ sheets/semantics.ctts  what each part is
      └─ sheets/pages.ctts   the components it builds
         └─ sheets/.ctt/pages/  a JSON file per page, its components
            └─ app/components/Bake.vue  renders them
```

A page's file is named as Nuxt names one, `pages/tickets/[id].json` for a
ticket's page. The sidebar's links are in `menu.json` beside them. Both are made
again on each build, so they aren't edited, but they're committed.

The project is built this way, and new work follows the same structure:

- `sheets/schema/openapi.schema.json`: the JSON Schema of the OpenAPI file.
- `sheets/schema/components.schema.json`: the components' props, made from the
  Vue files on each build.
- `sheets/layers.ctts`: the order the rules run in: `!infra` for the basics,
  then the rest, then `!override`.
- `sheets/semantics.ctts`: what the API's parts are, such as a list, a detail or
  a date, and what they're called.
- `sheets/pages.ctts`: the components they become on a page.
- `sheets/overrides/`: what only one page has, in a sheet named as the page is:
  `overrides/tickets/[id].ctts` for `pages/tickets/[id].json`.
- `sheets/bake.ctts`: what else `Bake.vue` reads.
- `sheets/families.ctts`: which of them can stand in the same place.
- `app/components/`: the components, on top of Nuxt UI's.

So a ticket's status becomes a badge, and so does any other enum:

```css
/* semantics */
property[of[enum]] {
  choice: true;
}

/* pages */
field.choice {
  content: badge-value;
}
```

And one page gets its own icon in `overrides/tickets.ctts`:

```css
@source !override {
  path#`/tickets`::get > operation {
    icon: "i-lucide-ticket";
  }
}
```

## The pages' JSON

`Bake.vue` renders the component a `$type` names, `app/components/<$type>.vue`,
and gives it the other keys as props. These are read in their own way:

- `data`: a `Remote` to load. The component gets what it loaded as `data`, and
  `loading`. Everything inside waits for it. It loads again when its query
  changes, or when an event in its `reloadOn` is published.
- `action`: one action or a list, run in order. The component gets a function,
  `action(payload, form)`, that says whether all went well.
- `model`: the name the component's `v-model` has in the page's state.

A component renders what it holds with `<Bake :spec="..." />`, giving `:data`
when it stands on a row.

| `$type`    | Is                                                                |
| ---------- | ----------------------------------------------------------------- |
| `Remote`   | a `GET` of `path`, its `{id}`s from `params`, else the address    |
| `Request`  | an action: sends `method` to `path`, with `body` or the payload   |
| `Redirect` | an action: opens `path`                                           |
| `Publish`  | an action: publishes `event`                                      |
| `Data`     | a value: `prop` of the row or of the nearest loaded data          |
| `State`    | a value: `prop` of the page's state                               |
| `Route`    | a value: `prop` of the address's parameters and query             |
| `Payload`  | a value: `prop` of what the action was run with                   |
| `Response` | a value: `prop` of what the last request answered                 |
| `Path`     | a value: a `path` with its `{id}`s filled, for a link             |

## Commands

```bash
./app.sh check    # makes the pages, then checks the types
./app.sh serve    # builds and serves the app and its API
```

The pages alone are made by `npm run pages`. The project has no browser tests.
Its users try each change in the app, and say what's wrong.

`cttt help` lists what to read of the sheets' language and of the tool. This
tells which rules hit a part, in order:

```bash
cttt sheets inspect source 'property#status'    # the marks it has
cttt sheets inspect target 'field.badge'        # what was built on it
```

`nuxt dev` needs a Unix socket, which a sandbox may forbid, so `app.sh` builds
the app and serves that. The packages are installed already, and there's no
internet.
