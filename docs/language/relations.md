# Relations

Not built yet: the `relations` target and `define relation`; using them says
"not supported yet".

Roles are annotations: `define relation` declares them, and `relations` sets who
plays the other end.

```css
define annotation {
  entity { target: type; }
}

define relation {
  query {
    opposite: locatable;   /* omit opposite for a one-way role */
    target: type;
  }
  locatable {
    opposite: query;
    target: type;
  }
}

relations {
  query:type.entity { add: c(types).filter(c(item).name.eq(c(type).name.plural())); }
}
```

- A rule's element is the other end's role, and its filters the member:
  `query:type.entity` is the query end of entity types.
- Multiplicity is declared once, on the role: `add` replaces the other end on a
  single role and appends on a multiple one.
- A role whose `opposite` doesn't name it back is a build error.
- In the model, a role is an annotation whose `of` holds the other end's full
  id, of any kind. Bake writes both ends: after the rule above, `Orders` carries
  `{ "name": "Query", "of": "Order" }` and `Order` carries `{ "name":
  "Locatable", "of": "Orders" }`.
- Relations aren't references: a reference (`x-ref`) is model data that rules
  only read, reached by its field (`c(type).base`, `[base.entity]`).
