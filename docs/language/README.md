# Baked Rule Sheets (.bake) — Language Specification

## Overview

A rule sheet (`.bake`) is a CSS-like file that says how a code generator should
treat a model: which members get which annotations, which pages show what. It
runs at build time.

```mermaid
flowchart LR
    MM["metamodel<br>a JSON Schema"] --> E
    M["model<br>JSON"] --> E
    subgraph E["enrich: the input model, a fixed tree of members"]
        A["annotations<br>typed data on members"] --> R["relations<br>links between annotations"]
    end
    E --> XM["model export"]
    E --> C
    subgraph C["compose: the output tree"]
        S["slots<br>which members fill a node's places"] --> N["nodes<br>what renders each one"]
    end
    DN["define node"] --> C
    C --> XP["pages and locale exports"]
```

`define metamodel` gives the input's shape, as `define node` gives the output's.
Nothing flows back: a node's values are never filterable. The arrows are no
built-in run order; orders decide ([Order](order.md)).

```css
annotations {
  /* deleting an entity can't be undone */
  type.entity method#delete { add: dangerous; }
}
```

A selector picks members or nodes, as CSS picks elements; its declarations add,
edit or remove annotations, relations, slot positions and nodes.

- Bake reads JSON and writes JSON; JSON is what passes between bake and builds.
  Turning code or components into JSON or sheets is the job of dumps, outside
  the language.
- Functions come from the standard library, or from one plugin the command line
  names ([Functions](functions.md)); sheets never define them. There is no
  imperative escape hatch: what rules and functions can't express stays in the
  generator.
- Every name in a sheet is kebab-case, and finds a model name case-insensitively
  with its dashes dropped: `#customer` finds `Customer`, `#order-line` finds
  `OrderLine`, `#id` finds `id`. Every key bake writes into the model is
  camelCase: `add: ui-route` adds `uiRoute`, and its `route-parts` property is
  `routeParts`. Node names it writes are PascalCase: `data-table` is
  `DataTable`.
- Words come from CSS where it has one for the thing, otherwise from
  JavaScript, kebab-cased (`lastIndexOf` would be `last-index-of`). Bake names
  only what neither has.
- Comments are CSS's `/* ... */`, or `//` up to the line's end. A comment right
  before a rule becomes that rule's reason in diagnostics; consecutive `//`
  lines make one.
- The syntax is [bake.ebnf](../bake.ebnf), in W3C EBNF; what each construct
  means is these files'. [examples.md](../examples.md) has a sheet using
  every target, and real baked features rewritten as sheets.

## Topics

Read what your task needs; each file stands alone. The language is specified
whole, but bake builds part of it so far: a file with unbuilt parts starts by
naming them, and a sheet using one gets "not supported yet". A whole block bake
doesn't build yet, a `relations`, `slots` or `nodes` target or a `define
relation` or `define node`, is a warning instead: it's skipped, so the sheets
around it still bake. Its syntax is still checked.

| Group   | File                               | Covers                                                | Read it for                     |
| ------- | ---------------------------------- | ----------------------------------------------------- | ------------------------------- |
| Basics  | [sheets.md](sheets.md)             | sheet structure, imports, config, export              | any sheet                       |
|         | [model.md](model.md)               | the model and metamodel, ids, fields, references      | defining or reading the model   |
| Rules   | [selectors.md](selectors.md)       | compounds, filters, member paths                      | any rule                        |
|         | [declarations.md](declarations.md) | add, remove, edits, nested blocks                     | any rule                        |
|         | [order.md](order.md)               | layers, phases, orders                                | rules that depend on each other |
| Targets | [annotations.md](annotations.md)   | defining and placing annotations                      | the `annotations` target        |
|         | [relations.md](relations.md)       | relations between annotations, the `relations` target | not built                       |
|         | [slots.md](slots.md)               | slots, their positions, the `slots` target            | not built                       |
|         | [nodes.md](nodes.md)               | node paths and declarations, data, actions            | not built                       |
| Values  | [expressions.md](expressions.md)   | literal values; context, calls, `var()` (not built)   | values in declarations          |
|         | [functions.md](functions.md)       | functions                                             | not built                       |
| Results | [errors.md](errors.md)             | build errors and warnings                             | reading what bake reports       |
