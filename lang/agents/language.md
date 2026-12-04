# Language

What's built, in short; `cttt help target` has map and target rules, `cttt help
unbuilt` what isn't built. The full spec wins on any conflict.

## A sheet

```cttl
@import source {
  schema: "./source.schema.json";
  tree: "./source.json";
}

@source schema {
  app: string?;            /* the root's */
  type {
    entity: mark?;         /* ? optional */
    ui-route: ui-route?;   /* a child node */
  }
  method { dangerous: mark?; }
  ui-route {
    path: string;          /* required */
    rank: number?;
  }
  paginator;               /* an empty node type */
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

- `main.ctts` is the entry; at-rules go in any order and sheet, all read before
  a rule runs. `@require "./x";` reads `x.ctts`, `*` a folder's sheets.
- `@source schema { ... }` adds to the schema, `@source tree { ... }` is JSON in
  place; `@target` does the same for the target. A tree import's block places
  each file: `@import source tree "./l.*.json" { locales: match(1) { texts:
  content(); } }` keys a hash of nodes by the first wildcard, their type
  declaring the ID the key lands in, `locale { id: string; texts: string#; }`,
  or `name: string;` under `source-id: "name"`, where `id` is no ID, else
  `generated-id`; a glob matching nothing takes nothing.
- A comment right above a rule is its reason in `inspect`.
- A space follows a declaration's `:`; a call's `(` follows its name, arguments
  take commas.
- A declaration ends with `;`, the last in a block too: `{ path: "o"; }`. Only
  a declaration whose value is a block may drop it after its `}`.

## Names

- Kebab-case; an uppercase letter is `unexpected-character`, `#Order` too. A
  name finds the tree name that kebab-cases to it: `#order-line` finds
  `OrderLine` and `order_line`, `#order` the key `Order`; backticks match
  exactly. A run writes
  keys camelCase.
- A keyword as a name takes backticks, only where the grammar expects the
  keyword: `` held: `string`?; `` is the node type `string`.
- Text is always quoted: `path: "orders";`, `[name$="Description"]`; a bare
  word is `unquoted-text`.

## Schema and tree

| Type                    | Holds               | A rule gives it                    |
| ----------------------- | ------------------- | ---------------------------------- |
| `string`, `number`, ... | a value             | a literal, `auto`, `none`, `empty` |
| `mark`                  | a mark, `.x`        | `auto`, `true`, `false`            |
| a node type             | a child node        | `auto`, `{ ... }`, `empty`, `none` |
| `ref(type)`             | a ref to a node     | `first(select(...))`, `none`       |
| `x*`                    | a list              | items, `append()`, `remove()`      |
| `x#`                    | a hash, keyed       | entries, `"key" "value"`           |

- A required attribute needs a value by the run's end, else `required-missing`;
  `auto` gives the default, a child node's built with its defaults.
- A schema's top level, or a schema file's root properties, are the root's
  attributes; a tree with no schema is `missing-schema`.
- A node's ID is `id`, or what `@config { source-id: "name"; }` names,
  `target-id` on the target; a tree's hash entry holding another ID than its key
  is `id-mismatch`. A ref ID joins ancestors' IDs, `Order/Cancel`; a node
  without an ID gets a generated one, but the root, which has none: `attr(id)`
  on it gives none.
- A node's parent is a shadow attribute named after its type:
  `parameter[method#approve]`; only `->` walks it,
  `parameter::method -> method`; a space or `>` never does, so
  `parameter::method > parameter` matches nothing.
- A target schema holds no mark or ref, `source-only-attribute`.

## Selectors

| Selector                           | Matches                                    |
| ---------------------------------- | ------------------------------------------ |
| `type`, `*`, `:root`               | a node type, any node, the top node        |
| `#order`, `.entity`                | an ID; a truthy mark or a present child    |
| `#(attr(plural))`                  | the ID a call gives, matched exactly       |
| `.ui-route([path="orders"])`       | a child node passing the inside            |
| `[name="Order"]`, `^=`, `$=`, `*=` | equals, starts, ends, contains             |
| `[aliases~="Sale"]`                | a list holding the value                   |
| `[rank]`, `[rank=3]`               | truthy, not `[]`; numbers, booleans bare   |
| `[rank>=2][rank<5]`                | a range of numbers                         |
| `[label=attr(id)]`                 | an operand a call gives                    |
| `[label=none]`, `[aliases=empty]`  | missing or null; the type's empty value    |
| `parameter[method[type#order]]`    | across a child, a ref or the parent; nests |
| `a b`, `a > b`                     | any depth; one step to a child node        |
| `a ~ b`                            | a later item of the same list              |
| `::texts > #key`, `type > *`       | a hash's entry; `> *` reaches entries too  |
| `a::x -> b`                        | across a ref, or to the parent             |
| `a, b`, `& > x`                    | either; the parent rule's node, nested     |
| `:is(a, b)`, `:not(a)`             | any of them; none of them                  |
| `:has(> a)`                        | a node below matching                      |
| `:scope`                           | the top node; in `select()`, the rule's    |
| `:first-child`, `:last-child`      | the first or last of its list              |
| `:only-child`                      | alone in its list                          |
| `:nth-child(2)`                    | the second of its list                     |
| `:nth-last-child(2)`               | the second from its list's end             |
| `:nth-child(1 of [kept])`          | the first of those matching `[kept]`       |
| `::tags(:first-child)`             | the list's first item, a value too         |
| `:some(var(--a), #(item()))`       | some item of the list passes               |
| `:every(var(--a), [x~=item()])`    | every item of the list passes              |

- Anything after a value is `selector-on-value`: `.entity([rank#order])`.
- In `#(...)` and an operand, `attr()` and `var()` read the node being tested.
  `current()` reads the rule's node. `scope()` reads the top node, and in
  `select()` the rule's node. An operand reading the attribute it's compared
  with warns `self-comparing-operand`.
- A top-level `&` is `:scope`. A `:has()` keeps `:scope`: it doesn't move to the
  node `:has()` tests.
- `~` reaches only the same list: `method#create ~ *` is the methods after
  create, never a property. `~` and `->` work on the source and in `select()`.
  In a map or target rule's own selector they're `source-only-selector`.
- A position counts from 1 in the node's own list. An attribute that isn't a
  list is a list of one. `:nth-child(0)` is a `syntax-error`. `of S` on a list
  of values is `selector-on-value`.
- `:has(::tags(:nth-child(3)))` holds when `tags` has three items or more.
- `>` after `::x` or `::x(...)` reaches the items kept:
  `type::methods(:first-child) > method` is each type's first method.
- `:some()` and `:every()` take a list, then subtype selectors for the node
  itself. A type or a path goes inside `:is()`, else it's a `syntax-error`.
  `item()` reads the item, the innermost when they nest. An empty list matches
  no node for `:some()` and every node for `:every()`. `item()` anywhere else is
  `call-failed`.

## Declarations

| Declaration                            | Effect                                     |
| -------------------------------------- | ------------------------------------------ |
| `entity: auto;`                        | a mark, or a value's default               |
| `ui-route: { path: "o"; }`             | builds or renews the child node            |
| `tags: "new" { ... };`                 | adds or renews the item keyed `new`        |
| `aliases: "a", "b";`                   | replaces a list                            |
| `aliases: append("a");`, `remove("a")` | adds at the end, takes out                 |
| `texts: "key" "value";`                | a hash entry; a list there `type-mismatch` |
| `label: attr(title, attr(name));`      | the attribute, or the fallback             |
| `type > * { content: "k" "v"; }`       | each entry given a key and a value         |

- A rule naming no type gives only to types having the attribute; an attribute,
  or a name `attr()` reads, that no type it hits has is `unknown-attribute`. A
  `{ ... }` on an existing child node renews it, dropping all but its ID.
- Commas make a list, no brackets; `auto`, `none`, `empty` and a call stand
  alone; two strings side by side are a hash entry.
- A wrong type is `type-mismatch`; several values on a single attribute
  `too-many-values`.
- `::x { content: ...; }` gives what `x: ...;` gives,
  `type::note { content: "n"; }` being `type { note: "n"; }`. On an entry, a new
  key replaces it where the entry holding that key stands; no value or `none`
  drops it, `empty` empties it, keeping its key, and `auto` keeps it.
  `content()` reads the entry as earlier rules left it, so `content: content();`
  changes nothing.

## Functions

```cttl
@source schema {
  type {
    labels: string#;
    label: string?;
    names: string*;
    first: ref(method)?;
    copy: string?;
  }
  method { owner: string?; }
}

@source {
  type { labels: "short" "S"; }
  type::labels > * { content: key(content()) value(content()); }   /* each entry rewritten */
  type { label: select(::labels > #short); }             /* an entry's value, "S" */
  type { names: select(> method::id); }                  /* values */
  type { names: remove(select(> method#delete::id)); }   /* taken out */
  type { first: first(select(> method)); }               /* a node, for a ref */
  type { copy: attr(id of attr(first), "none"); }        /* another node's; the fallback on none */
  method { --owner: attr(id of attr(type)); }            /* a custom attribute, from the parent */
  method { owner: var(--owner); }                        /* own, an ancestor's, @config's */
}
```

- `select()` gives nodes in tree order from the rule's node; on entries,
  entries: a hash keeps their keys, `texts: select(::texts > #a);`, a value
  takes their values. Found nodes to an attribute owning child nodes are
  `fill-outside-map`.
- `attr(x of n)` reads node `n`'s `x`: a ref, the parent, or a node found,
  `attr(name of first(select(> method)))`.
- `attr()` reads as earlier rules left it, in a rule on a pseudo-node or an
  entry the node holding it; `keys()` takes a hash or nodes; `key()` and
  `value()` an entry or a node; `first(list, default)` and `last(...)`, the
  default `none` too. A list where one value goes gives its one item, none when
  empty, more `too-many-values`. A wrong argument is `call-failed`.
- `@config { --app-title: "Shop"; }` is read as `var(--app-title)`.

## Export

`@export source tree "file.json";`, or `target tree`, writes into `out-dir`,
`./.ctt` by default; the path names a file, else `invalid-export-path`.

## Order

The later declaration wins. They sort by tier, then phase, then level, then
offset, then sheet and line: a required sheet where its `@require` stands, a
glob's by file name. Built in: tier `main`, level `base`.

```cttl
@layer {
  tier { derived { index: after(main); } }
  level { override { index: last; } }
}

@source !derived {
  type > ui-route { path: "x"; }
  type#order !override { entity: none; }
  type#order > ui-route { rank: 1 !+10; }
}
```

- Marks, child nodes and refs build; other values configure, after their tier's
  builds. A custom attribute has no phase: it's set before its tier's builds. A
  rule reading a configured value, `[rank]` or `attr(rank)`, goes in a later
  tier, else `reads-later`.
- `!tier level offset`, each optional, goes before a rule's `{` or a
  declaration's `;`: `!derived`, `!derived override`, `!derived max`; two tiers,
  `!derived main`, are `invalid-order`. Offsets: `+10`, `min`, `max`, `max-5`.
  `!global max-5` takes an anchor, `!global +5` is a `syntax-error`. Inside it,
  an order is global too: a tier, level or offset alone is `invalid-order`, as
  in `method !global min { dangerous: auto !override; }`.
- `index: first | last | after(x) | before(x) | 2;` places a tier or a level.
- `!optional` lets a rule hit no node.

## Config and errors

`@config { source-id: "name"; out-dir: "out"; }`, in any sheet. A run reports
every error with its code, file, line and column, stopping after the first stage
with one; `cttt check` runs no rules. A rule must hit a node, else `no-hit`. When a rule doesn't
do what you expect, ask `cttt inspect`.
