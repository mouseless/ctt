# Unbuilt

What isn't built yet; `cttt help language` has what is. Each part fails with
`not-supported`, unchecked past its first unbuilt part. Don't plan a sheet that
must run today around any of it. No sample below, fenced as `cttl unbuilt`, runs
today. A task needing an unbuilt part still writes it, commented out under a
`// waits for: ...` line, as `cttt help examples` does; what's built stays live.

## Names and schema

- Attribute types: unions `number | "auto"`, enums `enum(low, high)`, `json`,
  `node`, `any`, families (`panel family { data-panel; }`) and
  `ref(component)`, relations `rel(type, role)`, `ref(node)`; a schema file's
  `$` types but `$Mark` and `$Ref`.
- In a schema block: inline JSON Schema, a node type inside another
  (`data-table--column`).
- Imported schemas merging by key; a single child node merging key by key.
- A line and column for an error inside a schema or tree file.

## Selectors

- `[rank>=1]`, `<`, `<=`, `>`; computed operands, `[label=(attr(name))]`, and a
  computed name, `method#(var(--names))`.
- `:is()`, `:not()`, `:has()`, `:scope`, `~`.
- `:first-child`, `:last-child`, `:only-child`, `:nth-child()`.
- Relations, `class..label`, `:rel(label)`; positions, `class::keys()`.
- On targets: `:target-is()` and `:target-not()`.

## Declarations and functions

- `@error "text";`, `!default`, JSON values; on the target, `content:` giving
  a type to an attribute typed `node` or a family, `content: query-page;` on
  `component: node;`, where a concrete type, `button*`, runs.
- `attr()` on a relation gives the far node, as on a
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

Target rules giving a node type to a `node` or a family. Map rules, the rest
of target rules and the target's export by path run, as `cttt help target`
has them.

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

## Exports

A schema's export, `@export source schema "x.json";`, and a tree's export
rules, `@export target tree { page { file: "x.json"; } }`, on either tree.
