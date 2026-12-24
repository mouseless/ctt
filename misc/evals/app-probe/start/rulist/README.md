# Call Center

The call center's back office: its agents follow tickets and customers here.
It's a Nuxt app in Vue, Tailwind and Nuxt UI, over the API that `openapi.json`
describes.

No page is written by hand. Sheets of rules in `sheets/` make them from
`openapi.json`, with a tool named `cttt`. A sheet reads like CSS, but it styles
the API's parts instead of a document's elements.

## How a page is made

```text
openapi.json                 the API's paths and models
└─ sheets/openapi.ctts       reads it, and follows its $refs
   └─ sheets/semantics.ctts  1. semantic marks: what each part is
      └─ sheets/looks.ctts   2. UI marks: how each part shows
         └─ sheets/pages.ctts  3. target rules: what each UI mark builds
            └─ sheets/.ctt/pages/  a JSON file per page, its components
               └─ app/components/Bake.vue  renders them
```

A page's file is named as Nuxt names one, `pages/tickets/[id].json` for a
ticket's page. The sidebar's links are in `menu.json` beside them. Both are made
again on each build, so never edit one, but commit them with the rules.

The three layers work as Tailwind's classes do for CSS: small marks, put
together. So a ticket's status becomes a badge in three steps:

```css
property[of[enum]] { choice: true; }       /* semantics: one of an enum's names */
property.choice { badge: true; }           /* looks: so it's a badge */
field.badge { content: badge-value; }      /* pages: a badge is this component */
```

Any other enum the API brings is a badge too, with no rule of its own.

## Where a change goes

Ask first what the change says of every page, action or property of a kind, and
write it as a rule for that kind:

- **A new kind of part:** a semantic mark in `semantics.ctts`, picked by what
  the API says of it, never by a list of names.
- **How a kind shows:** its UI marks in `looks.ctts`. Reuse one before adding
  one. Labels, colors and places among others are here too.
- **A new way to show something:** a UI mark, one rule in `pages.ctts` that
  builds it, its props in `components.ctts`, and the component in
  `app/components/`.
- **What only one page, action or property has:** a UI mark in `one-offs.ctts`.
  A second one alike is a kind, so it moves to a semantic mark.

A rule in `pages.ctts` picks by a UI mark, never by a semantic one or a name.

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
./app.sh check                   # makes the pages, then checks the types
./app.sh serve                   # builds and serves the app and its API
./app.sh try tries/<name>.mjs    # serves both, runs a script on them, stops
```

A script is a Playwright one: it imports `chromium` from `playwright` and opens
`process.env.BASE_URL`. Take its screenshots into `tries/` too.

A page in `tries/pages/`, written by hand, shows a component by itself. It has a
`route` and a `content`, as the pages' JSON does, and only its address leads to
it.

The pages alone are made by `npm run pages`.

The pages are in git, so a diff shows all that a rule changed, on every page it
reached. Read it after each change, for what you didn't mean to touch too:

```bash
npm run pages && git diff sheets/.ctt
```

`cttt help` lists what to read of the sheets' language and of the tool. When a
rule doesn't do what you expect, ask which rules hit a part, in order:

```bash
cttt sheets inspect source 'property#status'    # the marks it has
cttt sheets inspect target 'field.badge'        # what was built on it
```

`nuxt dev` needs a Unix socket, which a sandbox may forbid, so `app.sh` builds
the app and serves that. Each command may have a network of its own, so a server
started by one can't be reached from another: `try` does all in one. The
packages are installed already, and there's no internet.
