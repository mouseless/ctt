# Language Specification

A rule sheet (`.ctts`) is a CSS-like file that transforms a source tree into a
target tree: what an application has into what a generator needs. Rules pick
nodes as CSS picks elements, and a later rule overrides an earlier one.

> [!WARNING]
>
> Not everything here is built yet. Each doc starts by naming what isn't, and a
> sheet using an unbuilt part fails with "not supported yet". The exception is a
> whole `@map` or `@target`, a target schema or tree, `@import target` and
> `@export target`: the run warns, skips it, and still runs the rest of the
> sheet.

How a run gets from a source tree to a target tree:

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

A source tree, one class:

```json
{
  "classes": [
    {
      "id": "Order",
      "properties": [
        { "id": "Id" },
        { "id": "Total" },
        { "id": "PlacedAt" }
      ]
    }
  ]
}
```

<details>
<summary>Its schema, <code>source.schema.json</code>, before the sheet adds to it</summary>

```json
{
  "properties": {
    "classes": { "type": "array", "items": { "$ref": "#/$defs/Class" } }
  },
  "$defs": {
    "Class": {
      "properties": {
        "id": { "type": "string" },
        "properties": { "type": "array", "items": { "$ref": "#/$defs/Property" } }
      }
    },
    "Property": {
      "properties": {
        "id": { "type": "string" }
      }
    }
  }
}
```

</details>

The sheet that runs on it:

```css
@import source schema "./source.schema.json";
@import target schema "./pages.schema.json";
@import source tree "./source.json";

@source schema {
  property { hidden: mark?; } /* extends with a hidden mark on properties */
}

@target schema {
  query-page {
    title: string;
    table: table;
  }
  table { columns: column*; }
  column { title: string; }
}

@source {
  /* ids stay hidden */
  property#id { hidden: auto; }
}

@map {
  /* a page per class */
  :root { pages: select(class); }

  /* each query page's table, its source the page's class */
  query-page table { columns: select(property:not(.hidden)); }
}

@target {
  /* every page is a query page */
  page { component: query-page; }

  /* a query page is titled after its class's plural */
  query-page { title: plural(attr(id)); }

  /* a column is titled after its property */
  column { title: title(attr(id)); }
}

@export target tree "pages.json";
```

The target tree it builds, a page with a table:

```json
{
  "pages": [
    {
      "component": {
        "$type": "QueryPage",
        "title": "Orders",
        "table": {
          "columns": [
            { "title": "Total" },
            { "title": "Placed At" }
          ]
        }
      }
    }
  ]
}
```

<details>
<summary>Its schema, <code>pages.schema.json</code>, before the sheet adds to it</summary>

```json
{
  "properties": {
    "pages": { "type": "array", "items": { "$ref": "#/$defs/Page" } }
  },
  "$defs": {
    "Page": {
      "properties": {
        "component": { "$ref": "#/$defs/$Node" }
      }
    }
  }
}
```

</details>

## Key Concepts

- [Sheet](sheet.md): a `.ctts` file, like the one above
- [Tree](tree.md): JSON data made of nodes, the source in and the target out
- [Schema](schema.md): a tree's shape, what its nodes and attributes may be
- [Attribute](attribute.md): a node's named value
- [Extension](extension.md): marks and child nodes, extending the tree
- [Cross-link](cross-link.md): references and relations, linking nodes across
  the tree
- [Collection](collection.md): lists, several items in one attribute
- [Rule](rule.md): transforms a tree, or maps the source into the target
- [Selector](selector.md): which nodes a rule picks
- [Declaration](declaration.md): what a rule gives them, built or configured
- [Function](function.md): calls, a section per function
- [Target](target.md): map and target rules, and how the target is built
- [Import](import.md): a tree's schema and data, from files
- [Export](export.md): a tree written to files
- [Layer](layer.md): which rule runs first, and which one wins
- [Transformation](transformation.md): how a run builds the source tree, then
  the target
- [Config](config.md): a run's settings and custom properties
- [Errors](errors.md): what a run reports when a sheet is wrong
- [Grammar](cttl.ebnf.md): the syntax, in W3C EBNF drawn as railroads
- [Examples](examples/README.md): bigger sheets, real baked features rewritten

## About the Syntax

Words come from CSS where it has one for the thing, otherwise from CSS's
ecosystem, the DOM and Sass, then from JavaScript, kebab-cased: `append()` is
the DOM's and Sass's, and `replace-all()` JavaScript's `replaceAll`. The
language invents a name only where none has one.

CSS comes first wherever it fits, and the language departs from it where CSS's
word names something a tree doesn't have, such as an element or a class: a type
selector names a node type, not an element type, and `.x` is an extension
selector. [Selector](selector.md) lists each departure, and
[Attribute](attribute.md) the one word CSS lacks, the attribute type.
