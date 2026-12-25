# Call Center API

The API of the call center's back office. It's a .NET API that keeps its data in
memory and starts with the same sample data each time. The build writes
`openapi.json`, which is all that the app's builders see of it.

## Where things are

- `Tickets.cs`, `Customers.cs`: a file per kind of record, with its types and
  its operations.
- `Store.cs`: the data, and the sample data it starts with.
- `Program.cs`: what the whole API shares, and a line per kind of record.

## How the API is written

Every kind of record is written the same way, and a new one follows it:

| What                      | Is written as                                      |
| ------------------------- | -------------------------------------------------- |
| a list                    | `GET /tickets`, `ListTickets`                      |
| one record                | `GET /tickets/{id}`, `GetTicket`                   |
| a record's own list       | `GET /customers/{id}/tickets`,                     |
|                           | `ListCustomerTickets`                              |
| a new record              | `POST /tickets`, named by what's done:             |
|                           | `OpenTicket`                                       |
| a list's filter           | a query parameter, an enum when its values are     |
|                           | known                                              |
| what a request sends      | a type named as its operation: `OpenTicket`        |
| what people call a record | `Name`, or a ticket's `Subject`                    |
| another record, answered  | a link with its ID and name:                       |
|                           | `CustomerLink Customer`                            |
| another record, sent      | its ID: `CustomerId`                               |
| one of a few names        | an enum: `TicketStatus`                            |
| a day, a moment           | `DateOnly CustomerSince`,                          |
|                           | `DateTimeOffset OpenedAt`                          |
| a text's rules            | `Required`, `StringLength` on the request          |

A list answers a plain array, with no pages. A missing record answers 404. A
refused request answers 400, with the errors by field.

## Commands

```bash
./api.sh build                 # builds the API and writes openapi.json
./api.sh try tries/<name>.sh   # serves it, runs a script on it, stops
```
