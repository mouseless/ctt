# Unbuilt

What isn't built yet; `cttt help language` has what is. Each part fails with
`not-supported`, but a whole `@map`, `@target`, `@target schema`,
`@target tree`, `@import target` or `@export target` warns and is skipped,
unchecked past its first unbuilt part. Don't plan a sheet that must run today
around any of it. No sample below, fenced as `cttl unbuilt`, runs today.

## Names and schema

- A keyword in backticks as a name; custom properties, `--base-namespace`.
- Attribute types: unions `number | "auto"`, enums `"low" | "high"`, `json`,
  `node`, `any`, families (`panel family { data-panel; }`) and
  `ref(component)`, relations `rel(type, role)`, `ref(node)`; a schema file's
  `$` types but `$Mark` and `$Ref`.
- Target schemas and trees: `@target schema { pages: page*; }`,
  `@target tree`, `@import target`, `target-id`.
- In `@source schema`: inline JSON Schema, a node type inside another
  (`data-table--column`).
- Imported schemas merging by key; a single child node merging key by key.
- A line and column for an error inside a schema or tree file.

## Selectors

- `[rank>=1]`, `<`, `<=`, `>`; computed operands, `[label=(attr(name))]`.
- `:is()`, `:not()`, `:has()`, `:root`, `:scope`, `~`.
- `:first-child`, `:last-child`, `:only-child`, `:nth-child()`.
- Relations, `class..label`, `:rel(label)`; positions, `class::keys()`.
- On targets: `:target-is()`, `:target-not()`, `:method`, `:source-type()`.

## Declarations and functions

- `@error "text";`, `!default`, `content:` on a pseudo-node, JSON values.
- `var(--x)` of a name no sheet sets: `unknown-name`; set, but not on the node
  or an ancestor: none.
- A `var()` value not suiting its attribute: `type-mismatch`, `@config`'s at
  the check, a rule's at the run. A custom property holds values only: nodes,
  `attr(class)` or `select(> method)`, are `type-mismatch`.
- `content()`, `key()`, `value()`, `var(--x)`; `attr()` on a relation gives
  the far node, as on a ref.
- Text: `kebab()`, `snake()`, `camel()`, `pascal()`, `constant()`, `title()`,
  `sentence()`, `uppercase()`, `lowercase()`, `plural()`, `singular()`,
  `words()`, `split()`, `without-words()`, `replace()`, `replace-all()`,
  `concat()`, `join()`.
- Lists: `nth()`, `distinct()`, `insert()`, `without()`, `sort()`, `item()`,
  `move()`.

## Targets

Map rules fill a target's lists with source nodes; target rules give the
target nodes their types and values, reading the source. Orders on them, their
exports, and `!default` and custom properties in `@config` are unbuilt too.

```cttl unbuilt
@import target schema "./pages.schema.json";

@map {
  :root { pages: select(class); }
  query-page table { columns: select(property:not(.hidden)); }
}

@target {
  page { component: query-page; }
  query-page { title: plural(attr(id)); }
  column { title: title(attr(id)); }
}

@export target tree "pages.json";
```
