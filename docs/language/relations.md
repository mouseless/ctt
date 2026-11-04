# Relations

Not built yet: the `relations` target, `define relation`, and reading relations
(`..x`, `:relation()`, `.r()`). The two blocks are skipped with a warning;
reading relations says "not supported yet".

A relation links members through their annotations; it has no name of its own.
`define relation` declares which annotations link, and `relations` links
members.

## Defining

Relations are grouped by the kind they start from:

```css
define annotation {
  entity { target: type; }
  locatable { target: type; }
  query { target: type; }
  label { target: property; }
  parent { target: type; }
  child { target: type; }
}

define relation {
  type {
    locatable: query;          /* a locatable type and its query type */
    label;                     /* one-way: a type and its label property */
    parent: child multiple;    /* a parent has many children */
  }
}
```

- A setting links two annotations, its left one on a member of the block's kind.
- A bare entry is one-way: it starts from a member of the block's kind that
  carries no annotation, and ends at one carrying the entry's.
- `multiple` follows the end that holds many.
- An annotation links to one other only. An entry listing two (`locatable:
  query, locator;`), a key repeated, or an annotation in two relations is a
  build error; a second link takes another annotation.

## Reading

Each end is named by the annotation on the other end:

```mermaid
flowchart LR
    O["Order<br>carries locatable"] -- "..query, .r(query)" --> Q["Orders<br>carries query"]
    Q -- "..locatable, .r(locatable)" --> O
```

```css
type..query(.paginated)    /* on Order: its query, Orders, is paginated */
type..locatable(.entity)   /* on Orders: its locatable, Order, is an entity */
type.query                 /* the annotation itself: Orders is a query */
```

```css
c(type).r(query)           /* on Order: Orders */
c(type).r(locatable)       /* on Orders: Order */
c(type).r(child)           /* on a parent: a list */
c(type).r(parent)          /* on a child: one member */
```

A one-way relation is read from its kind's end only: `c(type).r(label)` is
`Order.Name`, and `property.label` finds the property, but nothing leads from it
back to its type. A relation read both ways links two annotations (`labelled:
label;`).

A node inherits its member's relations, as it does its other filters:
`data-table:type..query(.paginated)`.

## Linking

A rule can be written from either end. Its links are named by the annotation the
added member gets:

```css
relations {
  /* on Order, add Orders as its query */
  type.entity::query { add: c(types).filter(c(item).name.eq(c(type).name.plural())); }

  /* the same link, from Orders */
  type[name$="s"]::locatable { add: c(types).filter(c(item).name.plural().eq(c(type).name)); }

  /* by name, overriding a convention */
  type#orders::locatable !max { add: c(types).get("Order"); }
}
```

- `add` places both annotations where they're missing and links the two; an
  annotation rule can still place one alone.
- `add` replaces on a single end and appends on a multiple one.
- The target says what `::query` is: the links in `relations`, the annotation in
  `annotations`.

A single end can also be filled on the member, as a single slot is filled from
its owner:

```css
relations {
  type.entity { query: c(types).get("Orders"); }   /* link, replacing */
  type#order { query: none; }                      /* unlink */
  type#tree { child: c(types).get("Leaf"), c(types).get("Branch"); }  /* the whole list */
}
```

In `relations`, a member's declarations name only relation ends; its fields are
edited in `annotations`.

## Unlinking

```css
relations {
  type#order { remove: c(types).get("Orders"); }         /* every link to Orders */
  type#order::query { remove: c(types).get("Orders"); }  /* only the query link */
  type#order::query(#orders) { remove; }                 /* the same, picked */
}
```

`remove: <expression>` works as in `slots`: on a member, it drops every link
between the member and each member the expression gives, whatever the relation;
on `::query`, only that relation's. `remove;` drops what the parentheses pick.

## In the model

Links go in the member's `$relations`, keyed by the other end's annotation in
camelCase, each holding that end's full id, or a list of them on a multiple end.
After the rules above:

```json
{
  "types": [
    {
      "name": "Order",
      "$annotations": { "entity": true, "locatable": true },
      "$relations": { "query": "Orders", "label": "Order.Name" },
      "properties": [{ "name": "Name", "$annotations": { "label": true } }]
    },
    {
      "name": "Orders",
      "$annotations": { "query": true },
      "$relations": { "locatable": "Order" }
    }
  ]
}
```

- A key reads as a selector does: `query` on `Order` is `..query` on `Order`.
- A one-way link sits only on the end it starts from; the other end gets its
  annotation alone.
- Every kind holds links, without the metamodel declaring them; `$relations` is
  absent until a member has one ([Model](model.md)).

Relations aren't references: a reference (`x-ref`) is model data that rules only
read, reached by its field (`c(type).base`, `[base.entity]`).
