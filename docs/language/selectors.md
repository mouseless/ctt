# Selectors

Not built yet: `>`, slots and positions, `:is()`, `:not()`, `:has()`, relation
filters (`..x`, `:relation()`), functions as filters, `#(…)`, grouping with `&`,
and the range operators `<`, `<=`, `>` and `>=`.

A selector picks what a rule works on, as in CSS:

```text
type.entity   method#delete[name^="Del"]::dangerous
│    │        │     │      │            └ pseudo-element: what the rule ends at
│    │        │     │      └ field filter
│    │        │     └ id
│    │        └ element: a kind
│    └ annotation filter
└ element; a space walks down to a member under it
```

## Elements

The element is the node type of the tree the target walks: a member's kind in
`annotations` and `relations`, a node in `slots` and `nodes`, where the kind of
the member a node renders is a filter (`:method`). `*`, or no element, means
any: `.entity` is `*.entity`.

```css
annotations {
  type { ... }               /* every type */
  * { ... }                  /* every member */
}

nodes {
  data-table { ... }         /* every data table */
  button:method { ... }      /* a button rendering a method */
  ::actions(:method.updater) /* positions holding an updater method */
}
```

## Ids

`#name` goes by the name rule ([README](README.md)): case-insensitive, dashes
dropped. A computed id, `#(…)`, is model text and matches exactly; given a
list, it matches any item.

```css
type#order                        /* Order */
type#order-line                   /* OrderLine */
type#(c(member).name.plural())    /* computed */
method#(var(--command-names))     /* any of a list */
type#("List<T>")                  /* symbols, as the model writes them */
```

## Fields

```css
method[name^="Get"]               /* starts with */
property[name$="Description"]     /* ends with */
type[name*="Order"]               /* contains */
type[name="Order"]                /* is, exactly: case and all */
type[abstract=false]              /* numbers and booleans are bare */
type[rank]                        /* truthy */
[value>=100][value<200]           /* a range, as media queries write it */
method:attr(name ^= "Get")        /* long form, spaces allowed */
```

- Text is always quoted and compared as written. `^=`, `$=` and `*=` compare
  characters, not words: `[name^="Order"]` matches `OrderLine` and `Orderly`,
  not `order`. For one name, `[name="Order"]` is exact text, case and all, while
  `#order` goes by the name rule.
- `[field]` is truthiness, as in JavaScript: missing, `null`, `false`, `0` and
  `""` fail; `[]` and `{}` pass. So a boolean reads as itself, `[abstract]`,
  `[is-enum]`; presence, CSS's meaning, wouldn't do, since the metamodel's
  defaults fill every field in and every member would match. To count `0` as
  set, list it: `.entity([rank]), .entity([rank=0])`.
- `<`, `<=`, `>`, `>=` compare numbers; a missing or non-number field fails.

**References.** A field holding a member, a reference or an owner, is filtered
like a member, brackets nesting. An owner is the field named after its kind: a
parameter's `method`, a method's or property's `type`.

```css
parameter[method#update]                       /* a parameter of update */
method[type.entity]                            /* a method of an entity */
property[property-type[is-enum]]               /* a property of enum type */
property:is([property-type[is-enum]], [property-type[underlying-type[is-enum]]])
```

## Annotations and relations

```css
type.entity                                    /* has the annotation */
method.api-action([method="GET"])              /* has a GET instance */
method.api-action([method="GET"][name^="get"]) /* one instance passing both */
:annotation(api-action[method="GET"])          /* long form */

type..query                                    /* has a query (relations.md) */
type..query(.paginated)                        /* its query is paginated */
type..query(..default-method)                  /* its query has a default method */
type..query..default-method                    /* has a query and a default method */
:relation(query.paginated)                     /* long form */
```

- Parentheses after an annotation filter one instance; only property filters
  go inside, and a property the annotation doesn't declare is an error.
- `..x` follows a relation to the member at its other end, named by that end's
  annotation. Its parentheses hold a compound for the linked member, so a next
  hop goes inside them.

## Logic and functions

```css
type:has(> method[is-public])     /* has a public child method */
method:is(.updater, .creator)     /* either */
method:not(.external)             /* not */
method:in-module("sales")         /* a function: in-module(c(member), "sales") */
```

`:has()` follows the metamodel's children; a function passes when its result is
truthy.

## Pseudo-elements: `::`

`::name` selects something the match holds; the target says what:

```css
annotations { method::api-action { ... } }      /* the annotation */
relations   { type::query { ... } }             /* the links */
nodes       { data-table::columns { ... } }     /* the slot */

method::api-action([method="GET"])              /* only GET instances */
type#order::query(#orders)                      /* only the link to Orders */
::actions(:method.updater:last)                 /* the last updater position */
```

A slot's positions also take `:first`, `:last` and `:nth(n)`, from 1 as CSS's
`:nth-child()`, counted within what the rest of the parentheses matched.

## Paths and grouping

```text
annotations:  type.entity  method#delete      a space walks the metamodel's children
                   │            │
                 Order  ───▶  Delete

nodes:        page.query ::title ::actions > button:method.updater
                         └ slots ┘         └ > a direct child
```

Enrich targets walk the metamodel's children; compose targets walk the nodes,
filtering the member each one renders.

Rules sharing a member filter can group under it; the outer compound lands where
`&` is:

```css
:method.updater {
  page.query ::title ::actions > button& { ... }   /* > button:method.updater */
  data-table action-column > button& { ... }
}
```

A node inherits the id, fields, annotations and relations of the member it
renders, as an HTML element has its id and classes, so
`button:method[name^="Get"].api-action` tests the button's method. A node's own
props are never filterable. `c(member)` is the member of the last compound, or
the member a selected position holds.

## How filters combine

- Order is free within a compound: brackets always test the subject, wherever
  they stand. `.a.b` and several brackets mean "and", `:is(.a, .b)` "or".
- Parentheses after a name filter what it reaches: an annotation instance, a
  linked member, a pseudo-element's instances or positions, a reference in
  `:attr()`.
- Relations are reached only through `..` and `:relation()`, one hop at a time,
  so nothing walks in circles. Inside brackets, `.` is still an annotation
  filter: selectors have no dot navigation.
- Filters only see members: kinds, annotations, ids, fields, relations and
  plugin functions.
