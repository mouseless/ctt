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
npm run check    # the types
npm run build    # builds the app
npm start        # serves the build; PORT and NUXT_API_BASE say where
```

`nuxt dev` needs a Unix socket, which a sandbox may forbid. Build and start
instead. The packages are installed already, and there's no internet.
