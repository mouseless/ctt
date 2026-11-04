# Selectors

Not built yet: `>`, slots and positions, `:is()`, `:not()`, `:has()`, relation
filters (`..x`, `:relation()`), functions as filters, `#(…)`, grouping with `&`,
and the range operators `<`, `<=`, `>` and `>=`.

A selector picks what a rule works on, as in CSS. Each compound is an element
and its filters, `method.api-action[name^="Get"]`, and spaces and `>` join
compounds into paths.

## Elements

The element is the node type of the tree the target walks: a member's kind in
`annotations` and `relations`, a node in `slots` and `nodes`.

```css
annotations {
  type { ... }               /* every type */
  method { ... }             /* every method */
  * { ... }                  /* every member */
}

nodes {
  data-table { ... }         /* every data table */
}
```

`*` means any, and leaving the element out means `*`, as in CSS: `.entity` is
`*.entity`.

## Kinds of rendered members

In `slots` and `nodes`, the element is a node, so the kind of the member it
renders is a filter:

```css
button:method                     /* a button rendering a method */
::actions(:method.updater)        /* positions holding an updater method */
```

## Ids

`#name` finds a member by its id, with the name rule ([README](README.md)):
case-insensitive, dashes dropped.

```css
type#order                        /* Order */
type#order-line                   /* OrderLine */
type#(c(member).name.plural())    /* computed */
method#(var(--command-names))     /* any of a list */
type#("List<T>")                  /* a name with symbols, as the model writes it */
```

A computed id is model text, so it matches exactly: `#("Order")` finds `Order`,
and `#("List<T>")` names a generic without escapes. Given a list, it matches a
member whose id is any of its items.

## Fields

Brackets test a field of the member. Text is always quoted and matched as
written, case and all; numbers and `true`/`false` are bare. `^=`, `$=` and `*=`
compare characters, not words: `[name^="Order"]` matches `OrderLine` and
`Orderly` alike, and not `order`. For one name exactly, write `[name="Order"]`
or `#order`.

```css
method[name^="Get"]               /* starts with */
property[name$="Description"]     /* ends with */
type[name*="Order"]               /* contains */
type[name="Order"]                /* is, exactly */
type[abstract=false]
type[rank]                        /* truthy */
```

- `[field]` is truthiness, as in JavaScript: missing, `null`, `false`, `0` and
  `""` are falsy; `[]` and `{}` are truthy.
- `<`, `<=`, `>` and `>=` compare numbers, as CSS's media queries write ranges:
  `[value>=100][value<200]`. A missing or non-number field fails them.
- `[name="Order"]` is exact text, while `#order` goes by the name rule.

`:attr()` is the long form of brackets, with spaces allowed:

```css
method:attr(name ^= "Get")        /* = method[name^="Get"] */
type:attr(rank)                   /* = type[rank] */
```

### References

A field whose value is a member, a reference or an owner, is filtered like a
member. An owner is the field named after its kind: a parameter's `method`, a
method's or property's `type`.

```css
parameter[method#update]          /* a parameter of a method named update */
method[type.entity]               /* a method of an entity */
```

Brackets nest, so a referenced member's fields are filtered the same way:

```css
property[property-type[is-enum]]              /* a property whose type is an enum */
property:is([property-type[is-enum]], [property-type[underlying-type[is-enum]]])
                                              /* the same, nullable or not */
```

## Annotations

```css
type.entity                                     /* has the annotation */
method.api-action([method="GET"])               /* has one whose method is GET */
method.api-action([method="GET"][name^="get"])  /* one instance passing both */
```

- The parentheses filter one instance: on a `multiple` annotation, the same
  instance must pass every filter inside.
- Only property filters go inside, and a property the annotation doesn't declare
  is an error.
- The long form is `:annotation()`: `:annotation(api-action[method="GET"])`.

## Relations

`..` follows a relation to the member at its other end, named by that end's
annotation ([Relations](relations.md)).

```css
type..query                                     /* has a query */
type..query(.paginated)                         /* its query is paginated */
type..query([name$="s"])                        /* its query's name ends with s */
type..query(..default-method)                   /* its query has a default method */
type..query..default-method                     /* has a query and a default method */
```

- The parentheses hold a compound filtering the linked member, so a next hop
  goes inside them.
- The long form is `:relation()`: `:relation(query.paginated)`.

## Descendants, logic and functions

```css
type:has(> method[is-public])     /* has a public method */
method:is(.updater, .creator)     /* either */
method:not(.external)             /* not */
method:is-command                 /* a plugin function, passed the member */
```

- `:has()` follows the metamodel's children only.
- A function as a filter passes when its result is truthy, with the member
  passed first: `:in-module("sales")` calls `in-module(c(member), "sales")`.

## Annotations, links and slots with `::`

`::name` is a pseudo-element, as in CSS: it selects something the matched thing
holds, and the target says what:

```css
annotations { method::api-action { ... } }      /* the method's api-action */
relations   { type::query { ... } }             /* the type's query links */
nodes       { data-table::columns { ... } }     /* the table's columns slot */
```

The parentheses pick instances, links or positions:

```css
method::api-action([method="GET"])              /* only the GET instances */
type#order::query(#orders)                      /* only the link to Orders */
::actions(:method.updater:last)                 /* the last updater position */
```

A slot's positions also take `:first`, `:last` and `:nth(n)`, counted from 1 as
CSS's `:nth-child()` does, and they count within what the rest of the
parentheses matched.

## Nodes and their members

A node inherits the id, fields, annotations and relations of the member it
renders, as an HTML element has its id, attributes and classes. So every filter
below tests the button's method:

```css
button:method[name^="Get"].api-action([method="GET"])
```

A node's own props are never filterable.

## How filters combine

- Order is free within a compound: brackets always test the subject, wherever
  they stand. `.a.b` and several brackets mean "and"; `:is(.a, .b)` means "or".
- Parentheses after a name filter what that name reaches: an annotation
  instance, a linked member, a pseudo-element's instances or positions, a
  referenced member in `:attr()`.
- Relations are reached only through `..` and `:relation()`, one written hop at
  a time, so nothing walks in circles.
- Inside brackets, `.` is still an annotation filter; selectors have no dot
  navigation.
- Filters only ever see members: kinds, annotations, ids, fields, relations and
  plugin functions.

## Member paths and grouping

Enrich targets walk the metamodel's children with spaces; compose targets walk
the nodes, filtering the member each one renders.

```css
annotations {
  type.entity method#delete { add: dangerous; }   /* delete methods of entities */
}

nodes {
  page.query ::title ::actions > button:method.updater { ... }
}
```

Rules sharing a member filter can group under it, with a trailing `&`, as in CSS
nesting; the outer compound lands where the `&` is, at the end:

```css
:method.updater {
  page.query ::title ::actions > button& { ... }   /* = ... > button:method.updater */
  data-table action-column > button& { ... }
}
```

`c(member)` is the member of the selector's last compound, or the member a
selected position holds.
