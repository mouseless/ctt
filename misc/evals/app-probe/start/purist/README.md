# Call Center

The call center's back office: its agents follow tickets and customers here.
It's a Nuxt app in Vue, Tailwind and Nuxt UI, over the API that `openapi.json`
describes.

`openapi.json` comes from the team that builds the API, and isn't edited here.
What the API lacks is asked of them.

## How a page is made

A page loads its own data and lays out shared components:

```text
app/pages/tickets/index.vue     loads /api/tickets, holds the status filter
└─ PagePanel                    the bar with the title, Back and the actions
   └─ TicketTable               the columns, shared with a customer's page
      └─ TicketStatusBadge      a status's color and name, the same everywhere
```

## Where things are

The project is built this way, and new work follows the same structure:

- `app/pages/`: a file per page, its path the page's address.
- `app/layouts/default.vue`: the sidebar and its links.
- `app/components/`: what more than one page shows, or may soon. `PagePanel`
  wraps every page, and `FieldList` with `FieldItem` shows one record's fields.
- `app/composables/`: `useRecord` loads the one record a page shows, or shows
  the error page. `useSend` posts to the API, and puts the errors it answers
  with on the form's fields.
- `app/utils/`: dates and names as people read them, and the forms' checks.
- `app/types/api.ts`: the API's types, written by hand after `openapi.json`.
- `server/routes/api/`: passes every call under `/api` on to the API.

## Commands

```bash
./app.sh check    # the types
./app.sh serve    # builds and serves the app and its API
```

The project has no browser tests. Its users try each change in the app, and say
what's wrong.

`nuxt dev` needs a Unix socket, which a sandbox may forbid, so `app.sh` builds
the app and serves that. The packages are installed already, and there's no
internet.
