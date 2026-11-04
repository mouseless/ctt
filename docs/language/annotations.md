# Annotations

Not built yet: property defaults (`visible: true;`).

`define annotation` declares annotations, and `annotations` puts them on
members, edits them or removes them.

## Defining

```css
define annotation {
  updater { target: method; }
  ui-route {
    target: type;
    path: string?;
    visible: true;
  }
  api-action {
    target: method;
    multiple;
    method: string;
  }
}
```

- `target` lists the kinds an annotation can be on, separated by commas.
- `multiple` (or `multiple: true`) lets a member hold several instances.
- A property is `name: type;`, the type `string`, `number`, `boolean`, `array`
  or `object`, with a trailing `?` for nullable (`path: string?;`).
- A literal in place of the type declares a default, its type the literal's:
  `visible: true;` is a boolean, given when the annotation is added and edited
  by any later rule. The added annotation holds it.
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

- `add` replaces a single annotation and appends to a multiple one.
- `add: x { ... }` configures exactly the instance it added; the block runs in
  the configure phase. If a later build removed or replaced that instance, the
  block configures nothing.
- `target` is a kind filter `add` brings along: `#order { add: ui-route; }`
  places it only on a type named `Order`. An `add` whose rule's element names no
  kind the annotation targets is a build error.
- Every other declaration in a member's rule edits one of its fields
  ([Declarations](declarations.md)). So `entity: none;` doesn't remove an
  annotation; it clears a field named `entity`. `remove: entity;` does.

## Editing

A rule ending at an annotation, `::name`, edits it, on members that have it:

```css
annotations {
  type.entity::ui-route { path: c(type).name.plural(); }  /* every instance */
  [name^="Order"]::entity { rank: 1; }                    /* no kind needed */
  method::api-action([method="GET"]) { name: "get"; }     /* only matching instances */
  method::api-action([method="GET"]) { remove; }          /* drop those instances */
}
```

Inside a member's rule, `&::name` does the same:

```css
type#order {
  add: dangerous;
  &::entity { rank: 1; }
}
```

## Values

- A value must match its property's type, and `none` is allowed only where the
  property is nullable.
- An `add` may leave a property to a later rule, but by the end of the run every
  annotation, the model's included, must have a value for each non-nullable
  property. Otherwise the run fails, pointing to that property as the next thing
  to inspect; `bake check` doesn't run the rules, so only a run catches it.

## In the model

A member's annotations are keyed by name under `$annotations`, and their
properties by name, all in camelCase: `route-parts` is `"routeParts"`. Each
holds its properties, `true` when it has none, or a list of those for a multiple
annotation; a property never given a value is absent, and so is `$annotations`
on a member with none:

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
