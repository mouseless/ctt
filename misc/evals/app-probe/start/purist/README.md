# Call Center

The call center's back office: its agents follow tickets and customers here.
It's a Nuxt app in Vue, Tailwind and Nuxt UI, over the API that `openapi.json`
describes.

## How a page is made

A page loads its own data and lays out shared components:

```text
app/pages/tickets/index.vue     loads /api/tickets, holds the status filter
└─ PagePanel                    the bar with the title, Back and the actions
   └─ TicketTable               the columns, shared with a customer's page
      └─ TicketStatusBadge      a status's color and name, the same everywhere
```

## Where things are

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

## Where a change goes

- **A new API field or type:** `app/types/api.ts`, then the components that show
  it.
- **How a value looks:** its component in `app/components/`, or `app/utils/`, so
  every page follows.
- **What a list shows:** its table component, or the page when only that page
  has it.
- **A new page:** a file in `app/pages/` inside a `PagePanel`, and a link in the
  layout if people start from it.
- **A form:** a page with a `UForm`, its checks from `app/utils/validation.ts`,
  sent with `useSend`.

A second copy of anything is a sign to move it to a shared component, composable
or utility.

## Commands

```bash
./app.sh check                   # the types
./app.sh serve                   # builds and serves the app and its API
./app.sh try tries/<name>.mjs    # serves both, runs a script on them, stops
```

A script is a Playwright one: it imports `chromium` from `playwright` and opens
`process.env.BASE_URL`. Take its screenshots into `tries/` too.

`nuxt dev` needs a Unix socket, which a sandbox may forbid, so `app.sh` builds
the app and serves that. Each command may have a network of its own, so a server
started by one can't be reached from another: `try` does all in one. The
packages are installed already, and there's no internet.
