# Baked Rule Sheets (.bake) — Language Specification

A rule sheet (`.bake`) is a CSS-like file that transforms a source tree into a
target tree: what an application has into what a generator needs. Rules pick
nodes as CSS picks elements, and a later rule overrides an earlier one.

A source tree, one type:

```json
{
  "types": [
    {
      "name": "Order",
      "properties": [{ "name": "Id" }, { "name": "Total" }, { "name": "PlacedAt" }],
      "methods": [{ "name": "Cancel" }, { "name": "Ship" }]
    }
  ]
}
```

The target tree built from it, a page with a table:

```json
{
  "pages": [
    {
      "path": "orders",
      "title": "Orders",
      "table": {
        "columns": [{ "title": "Total" }, { "title": "Placed At" }],
        "actions": [{ "label": "Cancel" }, { "label": "Ship" }]
      }
    }
  ]
}
```

How a run gets from one to the other:

```text
              ┌─ sheet ───────────────────────────┐
              │ ┌─ source ──────────────────────┐ │
source file ──┼─┼▶ import ─▶ tree ─▶ rules ──┐  │ │
              │ └────────────────────────────┼──┘ │
              │                             map   │
              │ ┌─ target ───────────────────┼──┐ │
target file ◀─┼─┼─ export ◀─ tree ◀─ rules ◀─┘  │ │
              │ └───────────────────────────────┘ │
              └───────────────────────────────────┘
```

The concepts, each with its own page:

| Concept                   | What it is                                                  |
| ------------------------- | ----------------------------------------------------------- |
| [sheet](sheet.md)         | a `.bake` file, like the one below                          |
| [tree](tree.md)           | JSON data made of nodes: the source tree in, the target out |
| [schema](schema.md)       | a tree's shape: what its nodes and their attributes may be  |
| [import](import.md)       | a tree's schema and data, from files                        |
| [node](node.md)           | an item in a tree: a type, a page                           |
| [attribute](attribute.md) | a node's named value                                        |
| [rule](rule.md)           | transforms a tree, or maps the source into the target       |
| [layer](layer.md)         | which rule runs first, and which one wins                   |
| [export](export.md)       | a tree written to files                                     |
| [config](config.md)       | a run's settings and custom properties                      |
| [errors](errors.md)       | what bake reports when a sheet is wrong                     |

The sheet behind the run:

```css
/* the source tree and its shape, from the dump */
@import source {
  schema: "./model.schema.json";
  tree: "./model.json";
}

/* the target tree's shape: pages, tables, columns, actions */
@import target schema "./pages.schema.json";

/* adds to the source schema */
@source schema {
  /* a property can be hidden, a mark this sheet adds */
  property { hidden: mark; }
}

/* source rules: transform the source tree */
@source {
  /* ids stay hidden */
  property#id { hidden: auto; }
}

/* map rules: source nodes into target attributes */
@map {
  /* a page per type */
  :root { pages: select(type); }

  /* each page's table, its source the page's type */
  page table {
    /* a column per property that isn't hidden */
    columns: select(property:not(.hidden));

    /* an action per method */
    actions: select(method);
  }
}

/* target rules: transform the target tree */
@target {
  /* a page is named after its type's plural, and has a table */
  page {
    path: kebab(plural(attr(name)));
    title: title(plural(attr(name)));
    table: auto;
  }

  /* columns and actions are titled after their property or method */
  column { title: title(attr(name)); }
  action { label: title(attr(name)); }
}

/* writes the target tree out */
@export target {
  /* the whole target tree, to one file */
  :root { file: "out/pages.json"; }
}
```

A target node remembers the source node a map rule made it from, so in a target
rule `attr(name)` on a page reads its type's name, `Order`.

> [!NOTE]
>
> Bake only reads and writes JSON. A source tree usually comes from a dump, a
> tool that turns code or components into JSON. Dumps are outside the language;
> a sheet only sees their JSON.

Words come from CSS where it has one for the thing, otherwise from JavaScript,
kebab-cased: `replace-all()` is JavaScript's `replaceAll`. Bake names only what
neither has.

The syntax is [bake.ebnf](../bake.ebnf), in W3C EBNF; what each construct means
is in its concept's file, linked from the table above.
[examples.md](../examples.md) has bigger sheets, real baked features rewritten
in the language.

> [!WARNING]
>
> Not everything here is built yet. Each concept's file starts by naming what
> isn't, and a sheet using an unbuilt part fails with "not supported yet". The
> exception is a whole `@map` or `@target`: bake warns, skips it, and still runs
> the rest of the sheet.
