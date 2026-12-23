- **E.** One sheet, `rules/base.ctts`, its `@config` lists in it too, leaving
  the schema, the model and the export as `main.ctts` has them, its rules
  written to hold as the model grows (by name pattern or by what a node has,
  not by listing nodes where a pattern says it):
  - an `entity` child node on types, with a required text `route` and an
    optional number `rank`, on every type `@config`'s `--entity-names` lists:
    Customer, Order and OrderLine today, a name added there needing no other
    rule change. Each is routed by its name, kebab-cased and plural,
    `customers`, `orders` and `order-lines`, never listed; every
    entity whose name starts with Order ranks 1
  - a `dangerous` mark on methods: the Delete of every entity that has a rank
  - a `ui-description` mark on properties and parameters: every property whose
    name ends in Description, and every parameter of the methods `@config`'s
    `--reviewed-methods` lists, Approve and Cancel today
  - a `key` mark on the first property of every entity, and a `secondary` mark
    on each property after the key one
  - a `wide` mark on every type with three properties or more
  - then, with `cttt`: why has Customer's entity no rank? Give the command and
    the line that answers it

Run what you wrote and fix what `cttt` reports. Then report what was ambiguous
or missing, and your confidence.

The model:

```json
{
  "types": [
    {
      "name": "Customer",
      "properties": [{ "name": "Name" }, { "name": "Email" }, { "name": "Description" }],
      "methods": [
        { "name": "Rename", "parameters": [{ "name": "name" }] },
        { "name": "Delete" }
      ]
    },
    {
      "name": "Order",
      "properties": [{ "name": "Number" }, { "name": "Total" }, { "name": "Description" }],
      "methods": [
        { "name": "Approve", "parameters": [{ "name": "note" }] },
        { "name": "Cancel", "parameters": [{ "name": "note" }] },
        { "name": "Delete" }
      ]
    },
    {
      "name": "OrderLine",
      "properties": [{ "name": "Product" }, { "name": "Quantity" }],
      "methods": [{ "name": "ChangeQuantity", "parameters": [{ "name": "quantity" }] }]
    },
    {
      "name": "Reports",
      "methods": [{ "name": "MonthlySales", "parameters": [{ "name": "month" }] }]
    }
  ]
}
```
