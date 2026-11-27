# Unbuilt

What isn't built yet; `cttt help language` has what is. Each part fails with
`not-supported`, but `@export target` warns and is skipped, unchecked past its
first unbuilt part, and map and target rules are read but don't run. Don't plan
a sheet that must run today around any of it. No sample below, fenced as `cttl
unbuilt`, runs today. A task needing an unbuilt part still writes it, commented
out under a `// waits for: ...` line, as `cttt help examples` does; what's built
stays live.

## Names and schema

- A keyword in backticks as a name.
- Attribute types: unions `number | "auto"`, enums `"low" | "high"`, `json`,
  `node`, `any`, families (`panel family { data-panel; }`) and
  `ref(component)`, relations `rel(type, role)`, `ref(node)`; a schema file's
  `$` types but `$Mark` and `$Ref`.
- In a schema block: inline JSON Schema, a node type inside another
  (`data-table--column`).
- Imported schemas merging by key; a single child node merging key by key.
- A line and column for an error inside a schema or tree file.

## Selectors

- `[rank>=1]`, `<`, `<=`, `>`; computed operands, `[label=(attr(name))]`.
- `:is()`, `:not()`, `:has()`, `:scope`, `~`.
- `:first-child`, `:last-child`, `:only-child`, `:nth-child()`.
- Relations, `class..label`, `:rel(label)`; positions, `class::keys()`.
- On targets: `:target-is()`, `:target-not()`, `:source-type()`, and `:method`,
  testing the source: `button:method.dangerous`.

## Declarations and functions

- `@error "text";`, `!default`, `content:` on the target, JSON values.
- `content()` on the target; `attr()` on a relation gives the far node, as on a
  ref; a custom attribute's JSON value, `--data: [1, 2];`, and `!default` on
  one.
- Text: `kebab()`, `snake()`, `camel()`, `pascal()`, `constant()`, `title()`,
  `sentence()`, `uppercase()`, `lowercase()`, `plural()`, `singular()`,
  `words()`, `split()`, `without-words()`, `replace()`, `replace-all()`,
  `concat()`, `join()`.
- Lists: `nth()`, `distinct()`, `insert()`, `without()`, `sort()`, `item()`,
  `move()`.
- A key call giving several texts, an entry each:
  `tags: split("new.sale", ".");`.

## Targets

Map rules give a target's attributes attachments, one per source node, value or
entry; target rules build what each holds, reading the source, `auto` implied on
a list's attachments and a required node. Orders on them, their exports are
unbuilt too, and custom attributes passing down the target.

```cttl unbuilt
@import target schema "./target.schema.json";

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
