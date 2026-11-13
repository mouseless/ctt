# Language

The whole language in short, built or not. The full spec is
[docs/language/](../language/README.md), a page per concept; it wins on any
conflict. A part marked "(not built)" fails with `not-supported`, but a whole
`@map`, `@target`, `@target schema`, `@target tree`, `@import target` or
`@export target`, which warns and is skipped. Samples of built parts are fenced
`bake`, the others `bake unbuilt`.

## A sheet

```bake
@import source {
  schema: "./source.schema.json";
  tree: "./source.json";
}

@source schema {
  type {
    entity: mark?;
    ui-route: ui-route?;
  }
  method { dangerous: mark?; }
  ui-route {
    path: string;
    rank: number?;
  }
}

@source {
  /* everything persisted is an entity */
  type#order, type#customer { entity: auto; }

  type.entity method#delete { dangerous: auto; }
  type.entity { ui-route: { path: "records"; } }
  type#order > ui-route { path: "orders"; }
}

@export source tree "source.json";

@require "./rules/*";
```

- The entry sheet is `main.bake`. At-rules come in any order, in any sheet;
  every sheet is read before any rule runs. An unknown at-rule is an error,
  `unknown-name`.
- `@require "./x";` reads `x.bake` where it stands, depth first; `*` is a
  folder's sheets, `**` every sheet below, in path order. A sheet is read once.
  A path not starting with `./`, `../` or `/` is looked up in `--lib`, then
  `BAKE_LIB`. A path naming no file is an error, `missing-file`; a glob matching
  nothing takes nothing, but for a schema import.
- `@import source { schema: "..."; tree: "..."; }` reads the tree and its JSON
  Schema, several files comma-separated; a single entry stands alone, `@import
  source tree "./a.json", "./b.json";`. `@source schema { ... }` adds to the
  schema, `@source tree { ... }` writes tree JSON in place. Trees merge by ID.
- `@export source tree "file.json";` writes the tree into `out-dir` (`./.baked`
  unless `@config` sets it); without one, nothing is written.
- A comment right above a rule, `/* ... */` or `//` lines, is its reason in
  diagnostics and `inspect`; consecutive `//` lines join. One on a rule's line
  is just a comment.
- Every declaration ends with `;`, the last one too; a `}` needs none after it.
  A space follows `:`, as `class:first-child` is a selector.

## Names

- Every name in a sheet is kebab-case and finds a tree name case-insensitively,
  dashes dropped: `#order-line` finds `OrderLine`.
- Keys a run writes are camelCase: `ui-route` is `uiRoute`.
- A bare word is a name the run checks (a node type, an attribute, `auto`),
  never a value: text is quoted, `path: "orders";`, never `path: orders;`.
- `\` escapes a character in a name: `#order\.line` finds `Order.Line`;
  backticks match exactly: `` #`List<T>` ``. A keyword in backticks is a name,
  `` `any` `` (not built).
- A custom property is a name after `--`: `--base-namespace` (not built).

## Schema and tree

A schema file's `$def`s are node types, kebab-cased (`Type` is `type`, `UIData`
is `ui-data`); its root properties are the tree's top attributes. An array of
`$ref`s to a node type holds child nodes; a `$ref` to `#/$defs/$Ref` with a
`$type` is a reference, one to `#/$defs/$Mark` a mark; `default` fills in a
required attribute.

In a `@source schema` block, a node type lists its attributes, `?` optional, `*`
a list:

| Attribute type                           | Holds                            | A rule gives it                             |
| ---------------------------------------- | -------------------------------- | ------------------------------------------- |
| `string`, `number`, `integer`, `boolean` | a value                          | a literal, `auto`, `none`, `empty`          |
| `"a"`, `1`, `true`                       | a value, its literal the default | as above; `auto` gives the default          |
| `mark`, `mark(string)`, `mark("/")`      | a mark, selected as `.x`         | `auto`, `true`, `false`, a value, `none`    |
| a node type                              | a child node                     | `auto`, `{ ... }`, `empty`, `none`          |
| `ref(type)`                              | a reference to a node            | `first(select(...))`, `none`                |
| any of these `*`                         | a list; each rule adds to it     | items, `exclude(...)`, `empty`, `none`      |
| `number \| "auto"`, `"low" \| "high"`    | a union, an enum (not built)     | a value of one of them, text quoted         |
| `json`                                   | any JSON (not built)             | literal JSON, `empty` as `{}`               |
| `any`                                    | a node of any type (not built)   | `badge`, `badge { ... }`, `auto`, `none`    |
| `rel(type, role)`                        | a relation (not built)           | `select(...)`, `first(select(...))`, `none` |

A required attribute needs a value by the end of the run, `required-missing`;
only a run checks it, as `bake check` doesn't run rules. `auto` gives a missing
attribute its default, and on one with none asks a later rule for a value; a
later `none` cancels that. `auto` builds a child node with its defaults; a block
builds it with only what the block gives. `empty` gives `""`, `0`, `[]`, `{}` or
an empty node; a boolean, a single ref, an enum and a union have none, a
`type-mismatch`. A list of marks takes a type, never a literal: `mark*` and
`mark(false)*` are `invalid-type`.

A node's ID is its `id` (`@config { source-id: "name"; }` names another), a
string, read-only (`id-edited`). Its ref ID joins its ancestors' IDs with `.`,
escaping a `.` in an ID as `\.`: `Order.Cancel`. A node without one gets a
generated ID, `x` and 16 hex digits hashed from its place, never reused within a
list until it's emptied; a message shortens it, e.g. `Order.xd70be5`. Every node
holds its parent in a shadow attribute named after the parent's type, which
selectors and `attr()` read but no rule gives.

A tree loads through its schema: an undeclared attribute is dropped, a `null` is
missing, a value of the wrong type is a `type-mismatch`, a tree with no schema
`missing-schema`. A ref naming no node is dropped, one naming two is
`ambiguous-ref`.

Not built:

- target schemas and trees, `@target schema { ... }`, `@target tree { ... }`,
  `@import target ...`, and `target-id`
- in a `@source schema`, inline JSON Schema (a block starting with a string),
  and a node type inside another, named after both: `column` inside `data-table`
  is `data-table--column`
- `any` as an attribute's name, any key of a key-value object, `any: string;`
- several imported schemas merging by key (today the last wins), and a single
  child node merging key by key
- relations' errors: a to-one given several nodes is `too-many-nodes`, a node of
  another type `wrong-node-type`, a role clashing with the far end's attribute
  `role-conflict`.

```bake unbuilt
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

| Selector                          | Matches                                             |
| --------------------------------- | --------------------------------------------------- |
| `type`, `*`                       | a node type, any node; no type means `*`            |
| `#order`                          | an ID, by the name rule; a generated one by prefix  |
| `.entity`                         | a truthy mark, a child node or ref that's there     |
| `.ui-route([path="orders"])`      | a child node, or a list item, passing the inside    |
| `[name="Order"]`                  | equals, exact text, case and all                    |
| `[name^="Get"]`, `$=`, `*=`       | starts with, ends with, contains (characters)       |
| `[aliases~="Sale"]`               | a list holding it                                   |
| `[abstract=false]`, `[rank=3]`    | numbers and booleans bare                           |
| `[rank]`                          | truthy: not missing, null, false, 0, "" or []       |
| `:attr(name ^= "Get")`            | the long form of `[...]`, spaces allowed            |
| `[owner.entity]`, `[owner[rank]]` | across a ref, a child node or the parent            |
| `parameter[method#update]`        | its parent: a shadow attribute named after its type |
| `parameter[method[type#order]]`   | brackets nest at any depth: its method's parent     |
| `type.entity method#delete`       | a space: a node at any depth under another          |
| `type > ui-route`, `::x > *`      | `>`: one step to a child node                       |
| `type::sort-by -> property`       | `->`: one step across a ref                         |
| `a, b`                            | either; each selector its own path in `inspect`     |
| `& > method`, `&.query`           | `&`: the parent rule's node, in a nested rule       |

`.x` on a primitive is an error: write `[x]`. Subtype selectors after a value
(`[rank#x]`) are an error. Text is always quoted; unquoted text is an error. A
missing attribute fails every matcher. A rule naming no type warns where `.x`
meets a value, skipping that node type.

Not built:

| Selector                                   | Matches                                          |
| ------------------------------------------ | ------------------------------------------------ |
| `[rank>=1]`, `<`, `<=`, `>`                | compares numbers                                 |
| `[label=(attr(name))]`, `#(var(--x))`      | an operand or ID computed from the rule's node   |
| `:is(.a, .b)`, `:not(...)`                 | any of them, none of them                        |
| `:has(> parameter)`                        | a node with a match under it                     |
| `:root`, `:scope`                          | the tree's top node, the rule's own              |
| `method.initializer ~ method`              | later siblings; source nodes only                |
| `class..label`, `:rel(label)`              | has the relation                                 |
| `class::label -> property`                 | across a relation                                |
| `class::keys(:first-child)`                | a list's positions passing, `::x` alone a place  |
| `:last-child`, `:only-child`               | a list's last or only position                   |
| `:nth-child(2 of .a)`, `:nth-last-child()` | the nth position, from 1, of those matching `.a` |
| `::any`                                    | every key of a key-value object                  |
| `:method`, `:source-type(method)`          | on a target: a node whose source is a method     |

On a target, every subtype selector reads the node's source; `~` there is
`source-only-selector`, and `:source-type()` on a source node
`source-type-on-source`.

## Declarations

| Declaration                            | Effect                                                                   |
| -------------------------------------- | ------------------------------------------------------------------------ |
| `entity: auto;`                        | a mark, or a value's default                                             |
| `ui-route: { path: "o"; }`             | builds or renews the child node                                          |
| `tags: { label: "a"; }, { ... };`      | adds an item per block                                                   |
| `path: "x";`, `rank: none;`            | gives or removes an attribute                                            |
| `aliases: "a", "b";`                   | adds to a list; a value given twice is kept once                         |
| `aliases: exclude("a");`               | takes items out; `select(...)` for nodes                                 |
| `aliases: empty;`                      | the type's empty value: `""`, `0`, `[]`, `{}`                            |
| `sort-by: first(select(property#id));` | a ref to a node                                                          |
| `@error "text";`                       | fails the run on each node matched, after its pass; no order (not built) |
| `content: button;`                     | gives the place a node sits in (not built)                               |
| `title: "x" !default;`                 | only while the attribute is empty (not built)                            |
| `--page-name: attr(id);`               | a custom property, for `var()` (not built)                               |
| `value: { "rows": 10 };`               | JSON, for `json` or a node built from it (not built)                     |

A rule naming no type gives an attribute only to node types that have it. A
nested rule selects relative to its parent; in a node's `{ ... }` block, it
selects from the node the block builds. A `{ ... }` on a node that has the child
node already renews it, dropping what the tree held, keeping what rules gave;
selecting the node edits it instead. A list item's ID given twice is
`duplicate-id`. Commas make a list, no brackets (`bracket-list`); `auto`,
`none`, `empty` and a call stand alone. Strings take double quotes, never joined
side by side: `concat()` joins them. A dotted path, `ui-route.path:`, is a
syntax error: write it in the child node's block.

Several values on a single attribute fail the run, `too-many-values`.

## Functions

Built: `select(selectors)`, the source nodes in tree order relative to the
rule's node, in a ref or in `exclude()`; `first()` of it, none on no match;
`exclude(...)`, taking strings, numbers, names, `select()` and `var()` out of a
list. Wrong arguments fail at the call, `call-failed`.

Not built:

| Function                                                                                                         | Gives                                               |
| ---------------------------------------------------------------------------------------------------------------- | --------------------------------------------------- |
| `select()` anywhere else                                                                                         | nodes, merging as a list; never warns `reads-later` |
| `attr(name)`, `attr(id of attr(class))`, `attr(x, fallback)`                                                     | an attribute, of `:scope` or the node after `of`    |
| `part(key)`, `part(content)`                                                                                     | the attribute a rule stands on: its key, its value  |
| `var(--x)`                                                                                                       | a custom property, inherited by descendants         |
| `add(--x, value)`                                                                                                | the value, also added once to the property's list   |
| `kebab()`, `snake()`, `camel()`, `pascal()`, `constant()`, `title()`, `sentence()`, `uppercase()`, `lowercase()` | the text in that case                               |
| `plural()`, `singular()`                                                                                         | the last word plural or singular, English rules     |
| `words()`, `split(text, separator)`                                                                              | the words, or the parts between separators          |
| `replace(text, a, b)`, `replace-all(text, a, b)`                                                                 | the first or every `a` made `b`                     |
| `concat(...)`, `join(list, separator)`                                                                           | texts or lists in a row; one text of a list         |
| `first()`, `last()`, `nth(list, n)`                                                                              | an item, from 1; none when missing                  |
| `without(list, items...)`                                                                                        | the rest of the list, in order                      |
| `from-keys(keys, object)`                                                                                        | an object, each key's value, or the key itself      |

A text function applied to a list maps over it, and `words()` and `split()`
flatten. A custom property is set in `@config` or by a rule on its nodes and
inherited below; a target rule sees what source rules added, the source pass
running first. A rule reading every `add()` comes after them, `!global max`:

```bake unbuilt
@config { --locale-keys: empty !default; }

@target {
  page { title: add(--locale-keys, attr(id)); }
  locale::any { content: from-keys(var(--locale-keys), part(content)) !global max; }
}
```

## Targets

All not built. Map rules fill a target node's lists with source nodes, each item
a child node attached to its source; target rules then give the target nodes
their types and values, their selectors, `attr()` and `select()` reading the
source. The target builds depth first: entering a node, its custom properties,
its map rules, its target builds (child nodes, then each child's whole subtree),
then its configures.

```bake unbuilt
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

A required `any`, or an item of a list of `any`, is built as the node type a
target rule gives, `missing-node-type` without one; an optional `any` only once
a target rule gives it a type or `auto`. A target node written in place or
imported has no source: its type selects it, never `#x`, `.x` or `[x]`, and a
`select()` on it searches from the source's root.

## Export

Built: `@export source tree "file.json";`. A path is relative to `out-dir` and
stays inside it, no `.`, `..`, leading `/` or glob (`invalid-export-path`). Each
`@export` is its own; two writing one file, the one read last wins. A file the
run can't write is `write-failed`.

Not built: the target tree's export, schema exports and tree export rules:

```bake unbuilt
@export target {
  schema {
    file: "pages.schema.json";
    attributes: exclude(rel);   /* primitive, json, mark, node, ref, rel */
    dialect: plain;             /* native, or $ types as plain JSON Schema */
  }
  tree {
    page { file: concat("pages/", kebab(attr(id)), ".json"); }
    :root { type-key: "type"; }   /* "$type" unless given; none drops it */
  }
}
```

## Order

Every declaration sorts by tier, then phase, then level, then offset, then
require order and line; the later one wins. Built in: tier `main`, level `base`.
A build of its own sheets needs no layers.

```bake
@layer {
  tier { theme { index: after(main); } }
  level { override { index: last; } }
}

@source !theme {
  type > ui-route { path: "x"; }
  type#order !override { entity: none; }
  type#order > ui-route { rank: 1 !+10; }
}
```

- Phase is never written: marks, child nodes, refs and relations build, every
  other value configures. Builds run before configures within a tier, so a build
  reading a configured value goes in a later tier.
- `!` goes before `{` on an at-rule, a rule or a node, or before a declaration's
  `;`; deeper orders take what they leave out. Parts, each optional: a tier, a
  level, an offset: `min`, `max`, `absolutemin`, `absolutemax`, `+10`, or both
  (`max-5`), within ±5000 (`order-out-of-bounds`). `!global +5` ignores tier,
  phase and level.
- `index: first | last | after(x) | before(x);` places a layer; one naming no
  entry warns, `missing-index-entry`. `min`, `max`, `absolutemin`,
  `absolutemax`, `global` and `default` are reserved; a name on both axes is
  `layer-on-both-axes`.
- On equal orders, the one read later wins: a required sheet where its
  `@require` stands, a glob's by file name.
- A rule reading what another writes later at the same order warns,
  `reads-later`: give one of them an order. A rule never sees its own writes.
- Orders on map and target rules (not built).

## Config

`@config { ... }` holds settings, each a string, the last in require order
winning: `source-id`, `out-dir`, and `target-id` (not built). An unknown one is
`unknown-name`. Not built: `!default` on a setting, and custom properties,
taking literals, a list of them, `empty` or JSON, `!default` setting one only if
no sheet has: `--locale-keys: empty !default;`.

## Errors

A run reports every error it finds, each at its file, line and column, with its
code and often "did you mean". The run stops after the first stage with an
error: the sheets, the schema, the tree, the rule checks, the run. Warnings fail
too with `--mode production`. Run `bake check` for a fast check without running
rules; when a rule doesn't do what you expect, ask `bake inspect`
([inspect.md](inspect.md)).
