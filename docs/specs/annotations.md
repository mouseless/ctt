# Annotations

`define annotation` declares annotations, and `annotations` puts them on
members, edits them or removes them.

```css
define annotation {
  updater { target: method; }
  ui-route {
    target: type;
    path: string?;
  }
}

annotations {
  :method:is-command { add: updater; }                  /* member selected: add */
  ui-route:type.entity { path: plural($type.name); }    /* the annotation on a member: edit */
}
```

- The element names the annotation to edit. Without one, the selector selects
  the member, where `add:` and `remove:` place annotations. An edit changes
  every instance of the annotation on the matching members, and only on members
  that have it.
- `add: ui-route { path: "orders"; }` adds and then configures exactly the
  annotation it added; the block runs in the configure phase. If a later build
  removed or replaced that annotation, the block configures nothing.
- `multiple` (or `multiple: true`) decides what `add` does: it replaces on a
  single annotation and appends on a multiple one. `remove` drops every
  instance.
- `target` lists the kinds an annotation can be on, separated by commas, and is
  a kind filter `add` brings along: `#order { add: ui-route; }` places it only
  on a type named `Order`. A rule whose kind filter names no target kind is a
  build error. A role is an annotation with an `opposite`, and `define relation`
  takes the same properties.
- An annotation declares its properties the way a component declares props
  (`path: string?;`), with the same types and nullability; `target`, `multiple`
  and `opposite` are reserved for the declaration itself. A value must match its
  property's type, and `null` is allowed only where the property is nullable.
- An `add` may leave a property to a later rule, but by the end of the run every
  annotation, the model's included, must have each non-nullable property set.
  Otherwise the build fails, pointing to that property as the next thing to
  inspect.
- A bare name is never a value: quote text (`path: "orders"`). `path: orders;`
  fails with `expected a value, found 'orders'; quote text, as in "orders"`.
- In the model, an annotation is `{ "name": "UiRoute", "path": "orders" }`, in
  the member's `annotations`; a property never set is absent.
