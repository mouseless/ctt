# Annotations

Not built yet: property defaults (`visible: true;`).

`define annotation` declares annotations; the `annotations` target puts them on
members, edits them and removes them.

## Defining

```css
define annotation {
  updater { target: method; }
  ui-route {
    target: type;            /* the kinds it can be on, comma-separated */
    path: string?;           /* a property: string, number, boolean, array or object; ? for nullable */
    visible: true;           /* a literal: a default, typed as the literal */
  }
  api-action {
    target: method;
    multiple;                /* or multiple: true; several instances per member */
    method: string;
  }
}
```

- A default is given when the annotation is added, and any later rule may edit
  it; the added annotation holds it.
- `target` and `multiple` are reserved for the declaration itself. An annotation
  can also be a relation's end ([Relations](relations.md)).

## Adding and removing

A rule ending at a member places annotations:

```css
annotations {
  method:is-command { add: updater; }                /* add */
  type.entity { add: ui-route { path: "orders"; } }  /* add, then configure it */
  method#get { remove: api-action; }                 /* remove every instance */
}
```

```text
single, ui-route     add { path: "a" }   then add { path: "b" }   →  { path: "b" }                 replaced
multiple, tag        add { label: "a" }  then add { label: "b" }  →  [{ label: "a" }, { label: "b" }]  appended
```

- `add: x { ... }` configures exactly the instance it added, in the configure
  phase. If a later build removed or replaced that instance, the block
  configures nothing.
- `target` is a kind filter `add` brings along: `#order { add: ui-route; }`
  places it only on a type named `Order`. An `add` whose rule's element names no
  kind the annotation targets is a build error.
- Every other declaration in a member's rule edits one of its fields
  ([Declarations](declarations.md)): `entity: none;` sets a field named `entity`
  to null, while `remove: entity;` removes the annotation.

## Editing

A rule ending at an annotation, `::name`, edits it, on members that have it:

```css
annotations {
  type.entity::ui-route { path: c(type).name.plural(); }  /* every instance */
  [name^="Order"]::entity { rank: 1; }                    /* no kind needed */
  method::api-action([method="GET"]) { name: "get"; }     /* only matching instances */
  method::api-action([method="GET"]) { remove; }          /* drop those instances */

  type#order {
    add: dangerous;
    &::entity { rank: 1; }                                /* the same, nested */
  }
}
```

## Values

- A value must match its property's type, and `none` is allowed only where the
  property is nullable.
- An `add` may leave a property to a later rule, but by the end of the run every
  annotation, the model's included, needs a value for each non-nullable
  property. Otherwise the run fails, pointing to that property as the next thing
  to inspect; `bake check` doesn't run the rules, so only a run catches it.

## In the model

```json
{
  "name": "Order",
  "$annotations": {
    "entity": true,
    "uiRoute": { "path": "orders" },
    "tag": [{ "label": "sales" }, { "label": "billing" }]
  }
}
```

Annotations are keyed by name under `$annotations`, and their properties by
name, all in camelCase (`route-parts` is `routeParts`): `true` without
properties, a list for a multiple one. A property never given a value is absent,
and so is `$annotations` on a member with none.
