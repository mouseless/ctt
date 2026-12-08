# Language Specification

A rule sheet (`.ctts`) is a CSS-like file that transforms a source tree into a
target tree. It turns what an application has into what a generator needs.
Rules pick nodes as CSS picks elements, and a later rule overrides an earlier
one.

> [!WARNING]
>
> Not everything here is built yet. Each doc starts by naming what isn't.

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

A source tree with one class:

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
<summary>The schema it starts from: <code>domain.schema.json</code></summary>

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
@import source schema "./domain.schema.json";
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

  /* a query page's table reads its page's class */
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

The target tree it builds holds a page with a table:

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
            { "title": "Placed at" }
          ]
        }
      }
    }
  ]
}
```

<details>
<summary>The schema it starts from: <code>pages.schema.json</code></summary>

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
- [Tree](tree.md): JSON data made of nodes. The source goes in and the target
  comes out.
- [Schema](schema.md): a tree's shape: what its nodes and attributes may be
- [Attribute](attribute.md): a node's named value, with a page per data type
- [Extension](extension.md): marks and child nodes that extend the tree
- [Cross-link](cross-link.md): references and relations that link nodes across
  the tree
- [Collection](collection.md): lists that hold several items in one attribute
- [Rule](rule.md): transforms a tree, or maps the source into the target
- [Selector](selector.md): which nodes a rule picks
- [Declaration](declaration.md): what a rule gives them, in a build or a
  configure
- [Function](function.md): calls, with a page per function
- [Target](target.md): map and target rules, and how the target is built
- [Import](import.md): a tree's schema and data, from files
- [Export](export.md): a tree written to files
- [Layer](layer.md): which rule runs first, and which one wins
- [Transformation](transformation.md): how a run builds the source tree and
  then the target
- [Config](config.md): a run's settings and custom attributes
- [Errors](errors.md): what a run reports when a sheet is wrong
- [Examples](examples/README.md): bigger sheets that rewrite real app features

## About the Syntax

Words come from CSS where it has one for the thing. Otherwise they come from
CSS's ecosystem (the DOM and Sass), then from JavaScript, kebab-cased. So
`append()` is the DOM's and Sass's, and `replace-all()` is JavaScript's
`replaceAll`. The language invents a name only where none has one.

CSS comes first wherever it fits. The language departs from it only where CSS's
word names something a tree doesn't have, such as an element or a class. So a
type selector names a node type, not an element type, and `.x` is an extension
selector.

The [Selector](selector.md) and [Function](function.md) pages list each
departure. [Attribute](attribute.md) covers the one word CSS lacks: the
attribute type.
