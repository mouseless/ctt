# Unbuilt

What isn't built yet, in short; `cttt help language` has what is. Each part
fails with `not-supported`, but a whole `@map`, `@target`, `@target schema`,
`@target tree`, `@import target` or `@export target`, which warns and is
skipped. A skipped block is still parsed, but only up to the first unbuilt part
of each statement, and nothing in it is checked further (names, types, values),
so don't count on the run to catch its mistakes. None of the samples below,
fenced as `cttl unbuilt`, runs today.

## Names

- A keyword in backticks is a name.
- A custom property is a name after `--`: `--base-namespace`.

## Schema and tree

| Attribute type                        | Holds              | A rule gives it                             |
| ------------------------------------- | ------------------ | ------------------------------------------- |
| `number \| "auto"`, `"low" \| "high"` | a union, an enum   | a value of one of them, text quoted         |
| `json`                                | any JSON           | literal JSON, `null`, `empty` as `{}`       |
| `node`                                | a node of any type | `badge`, `badge { ... }`, `auto`, `none`    |
| `any`                                 | any value          | a literal, JSON, or a node with its type    |
| `component`, a family                 | a member's node    | as `node` does, a member only               |
| `rel(type, role)`                     | a relation         | `select(...)`, `first(select(...))`, `none` |
| `ref(node)`                           | a ref to any node  | as a ref does                               |
| `ref(component)`, a family            | a ref to a member  | as a ref does                               |

- target schemas and trees, `@target schema { ... }`, `@target tree { ... }`,
  `@import target ...`, and `target-id`; as in a `@source schema`, an attribute
  at a block's top level is the root's: `@target schema { pages: page*; }`
- in a `@source schema`, inline JSON Schema (a block starting with a string),
  and a node type inside another, named after both: `column` inside `data-table`
  is `data-table--column`
- families, at a schema's top level,
  `panel family { data-panel; data-container; }`: members defined in it or
  named bare, another family's members counting too, blocks merging by key; one
  still empty once every sheet merges is `empty-family`, and a name both a
  family and a node type `family-conflict`; in a file, a top-level `$def`
  holding only a `oneOf` of `$ref`s
- a schema file's `$` types but `$Mark` and `$Ref`
- several imported schemas merging by key (today the last wins), and a single
  child node merging key by key
- relations' errors: a to-one given several nodes is `too-many-nodes`, a node of
  another type `wrong-node-type`, a role clashing with the far end's attribute
  `role-conflict`
- a line and column for an error inside a schema or tree file, or a tree written
  in place: today it points at the file, or at the block's `{`.

```cttl unbuilt
@source schema {
  class {
    label: rel(property, label)?;                        /* one-way to-one */
    parts: rel(class, part) opposite(part-of, whole)*;   /* one-to-many */
  }
  badge {
    size: number | "auto";
    severity: "low" | "high";
    settings: json?;
  }
}
```

## Selectors

| Selector                                   | Matches                                                   |
| ------------------------------------------ | --------------------------------------------------------- |
| `[rank>=1]`, `<`, `<=`, `>`                | compares numbers                                          |
| `[label=(attr(name))]`, `#(var(--x))`      | an operand or ID computed from the rule's node            |
| `:is(class.entity method)`, `:not(...)`    | a path ending at the node: any of them, none              |
| `:has(> parameter)`                        | a node with a match under it, starting at it              |
| `:target-is(form-page *)`, `:target-not()` | on a target: its own ancestors, any of them, none         |
| `:root`, `:scope`                          | the tree's top node, the rule's own                       |
| `panel`, a family                          | as `:is()` of its members, a member family's too          |
| `method.initializer ~ method`              | later siblings; source nodes only                         |
| `class..label`, `:rel(label)`              | has the relation                                          |
| `class::label -> property`                 | across a relation                                         |
| `class::keys(:first-child)`                | a list's or hash's positions passing, `::x` alone a place |
| `method:first-child`                       | first in its owner's list; a non-list, one item           |
| `:last-child`, `:only-child`               | last or only in its list                                  |
| `:nth-child(2 of .a)`, `:nth-last-child()` | nth in its list, from 1, of those matching `.a`           |
| `:method`, `:source-type(method)`          | on a target: a node whose source is a method              |

On a target, every subtype selector reads the node's source, `:is()`, `:not()`
and `:has()` too; `:target-is()` and `:target-not()` match the target's own
ancestors, each one's subtype selectors reading its source; `~` there is
`source-only-selector`; on a source node, `:source-type()` is
`source-type-on-source`, and `:target-is()` and `:target-not()`
`target-only-selector`.

## Declarations

| Declaration                     | Effect                                                       |
| ------------------------------- | ------------------------------------------------------------ |
| `@error "text";`                | fails the run on each node matched, after its pass; no order |
| `class::note { content: "x"; }` | a pseudo-node's place; on the source, `note: "x";`           |
| `title: "x" !default;`          | only while the attribute is empty                            |
| `--page-name: attr(id);`        | a custom property, for `var()`                               |
| `value: { "rows": 10 };`        | JSON, for `json` or a node built from it                     |
| `tags: split("a.b", ".");`      | adds two child nodes, a and b, in that order                 |

## Functions

### Calls

| Function                                                  | Gives                                                              |
| --------------------------------------------------------- | ------------------------------------------------------------------ |
| `select()` anywhere else                                  | nodes, merging as a list; never warns `reads-later`                |
| `select(> method::name)`, `select(::texts > #k)`          | values: each node's `x`, or each entry's value                     |
| `attr(id of attr(class))`                                 | an attribute of the node after `of`                                |
| `content()`                                               | what the rule reads from: a target's source, a source rule's place |
| `key(content())`, `value(content())`                      | a hash entry's key or value; `key(node)` a node's ID               |
| `var(--x)`                                                | a custom property's value                                          |
| `kebab()`, `snake()`, `camel()`, `pascal()`, `constant()` | the text in that case                                              |
| `title()`, `sentence()`, `uppercase()`, `lowercase()`     | the text in that case                                              |
| `plural()`, `singular()`                                  | the last word plural or singular, English rules                    |
| `words()`, `split(text, separator)`                       | the words, or the parts between separators                         |
| `without-words(text, words...)`                           | the text without those of its words                                |
| `replace(text, a, b)`, `replace-all(text, a, b)`          | the first or every `a` made `b`                                    |
| `concat(...)`, `join(list, separator)`                    | texts or lists in a row; one text of a list                        |
| `first()`, `last()`, `nth(list, n)`                       | an item, from 1; none when missing                                 |
| `distinct(list)`, `insert(list, position, item)`          | each value once; the item put at the position                      |
| `without(list, items...)`                                 | the rest of the list, in order                                     |
| `sort(list, key)`, `item()`                               | the list by its key, read per item; `item()` the item it's on      |
| `move(#a, before(#b))`, `move("a", first)`                | a list's or hash's item moved; `#` by ID, a string exactly         |

A case conversion splits a name into words where its case changes, or a `-`, `_`
or space comes: `title("ChangeQuantity")` is `"Change Quantity"`. A text
function applied to a list maps over it, and `words()` and `split()` flatten.
`attr()` reads what the rules that ran before it left, so `aliases:
lowercase(attr(aliases));` rewrites a list in place.

### Custom properties

A custom property is set in `@config` or by a rule on its nodes and inherited
below; a target rule sees what source rules set, the source pass running
first:

```cttl unbuilt
@config { --base-namespace: "Baked.Playground"; }

@target {
  page { namespace: var(--base-namespace); }
}
```

## Targets

Map rules fill a target node's lists with source nodes, each item a child node
attached to its source; target rules then give the target nodes their types and
values, their selectors, `attr()` and `select()` reading the source.

A hash given to a node list makes a node per hash entry, its key the ID and
`content()` its value. Values, or nodes given to a hash, make a position per
value or node, attached to it and empty until a target rule's `content:` fills
it, a `required-missing` error at the end if none does. A rule on `::x` alone
runs once per position:

```cttl unbuilt
@map    { locale { texts: select(:root ::l); } }                         /* a position per value */
@target { locale::texts { content: content() lowercase(content()); } }   /* key, value */
```

A node a target rule builds, as `page { component: query-page; }` does, takes
its parent's source, unless a map rule maps it another; so does a required child
node, built by itself.

The target builds depth first: entering a node, its custom properties, its map
rules, its target builds (child nodes, then each child's whole subtree), then
its configures.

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

A required `node`, or an item of a list of `node`, is built as the node type a
target rule gives, `missing-node-type` without one; an optional `node` only once
a target rule gives it a type or `auto`. A target node written in place or
imported has no source: its type selects it, never `#x`, `.x` or `[x]`, and a
`select()` on it searches from the source's root.

## Export

The target tree's export, schema exports and tree export rules:

```cttl unbuilt
@export target {
  schema {
    file: "pages.schema.json";
    dialect: plain;             /* native, or $ types as plain JSON Schema */
  }
  tree {
    page { file: concat("pages/", kebab(attr(id)), ".json"); }
  }
}
```

## Order and config

- Orders on map and target rules.
- `!default` on a setting, and custom properties in `@config`, taking literals,
  a list of them, `empty` or JSON, `!default` setting one only if no sheet has:
  `--hidden-names: empty !default;`.
