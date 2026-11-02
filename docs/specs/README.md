# Baked Rule Sheets (.bake) — Language Specification

## Overview

A rule sheet (`.bake`) is a CSS-like file that says how a code generator should
treat a model: which members get which annotations, which pages show what. It
replaces C# conventions entirely and runs at build time.

```css
annotations {
  /* deleting an entity can't be undone */
  :type.entity :method#delete { add: dangerous; }
}
```

A selector picks members, as CSS picks elements; its declarations add, edit or
remove annotations, relations, slots and components. The model is JSON data, and
a metamodel (a JSON Schema) describes its shape.

- Bake reads JSON and writes JSON; JSON is what passes between bake and builds.
  Turning a .NET assembly or Vue components into JSON or sheets is the job of
  dumps, outside the language.
- Functions come from the standard library, or from one plugin the command line
  names ([Functions](functions.md)); sheets never define them. There is no
  imperative escape hatch: what rules and functions can't express stays in the
  generator.
- Every name in a sheet is kebab-case, and finds a model name case-insensitively
  with its dashes dropped: `#customer` finds `Customer`, `#order-line` finds
  `OrderLine`, `#id` finds `id`. Names bake writes into the model are
  PascalCase, without an `Attribute` suffix: `add: entity` adds `Entity`, and
  `data-table` is `DataTable`.
- A comment right before a rule becomes that rule's reason in diagnostics.
- The syntax is [bake.ebnf](../bake.ebnf), in W3C EBNF; what each construct
  means is these files'. [examples.md](../examples.md) has a sheet using
  every target, and real baked features rewritten as sheets.

## Not built yet

This document specifies the whole language; bake builds part of it so far.
Everything below says "not supported yet" when a sheet uses it, and this list is
kept current.

| Area         | Not built yet                                                                                              |
| ------------ | ---------------------------------------------------------------------------------------------------------- |
| Targets      | `relations`, `slots`, `components`, with `define relation` and `define component`                          |
| Selectors    | `>`, `::slot` and positions, `:is()`, `:not()`, `:has()`, `:relation()`, functions as filters, `#(…)`      |
| Nesting      | a rule inside a rule, `&`                                                                                  |
| Values       | `$` expressions (with `@`, `~` and `:is()`), function calls, `l()` and `l"…"`, `+`, text conversions, JSON |
| Declarations | `!default`                                                                                                 |
| Exports      | `pages`, `locale`                                                                                          |
| Functions    | all of [Functions](functions.md): plugins, host and guest mode                                               |

Built: imports, `config`, `define annotation`, `define layer`, `define model`
and `define metamodel`, the `annotations` target (adding, removing and editing
annotations and their properties), selectors made of elements, kinds,
`.annotation`, `:annotation(…)`, `#name`, field filters and references, spaces
between compounds and comma lists, orders, and the `model` export.

## Topics

Read what your task needs; each file stands alone.

| File                               | Covers                                             | Read it for                           |
| ---------------------------------- | -------------------------------------------------- | ------------------------------------- |
| [sheets.md](sheets.md)             | sheet structure, imports, config, export           | any sheet                             |
| [model.md](model.md)               | the model and metamodel, ids, fields, references   | defining or reading the model         |
| [selectors.md](selectors.md)       | compounds, filters, member paths                   | any rule                              |
| [declarations.md](declarations.md) | add, remove, edits, nested blocks                  | any rule                              |
| [annotations.md](annotations.md)   | defining and placing annotations                   | the `annotations` target              |
| [relations.md](relations.md)       | roles and the `relations` target                   | not built                             |
| [slots.md](slots.md)               | slots, their positions, the `slots` target         | not built                             |
| [components.md](components.md)     | component paths and declarations, data, actions    | not built                             |
| [expressions.md](expressions.md)   | literal values; `$` expressions (not built)        | values in declarations                |
| [functions.md](functions.md)       | functions                                          | not built                             |
| [order.md](order.md)               | layers, phases, orders                             | rules that depend on each other       |
| [errors.md](errors.md)             | build errors and warnings                          | reading what bake reports             |
