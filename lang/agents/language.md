# Language

What's built, in short; `cttt help unbuilt` has the rest. The full spec wins on
any conflict.

## A sheet

```cttl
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

- `main.ctts` is the entry. At-rules go in any order, in any sheet; every sheet
  is read before a rule runs. An unknown at-rule is `unknown-name`.
- `@require "./x";` reads `x.ctts` where it stands, once, depth first; `*` a
  folder's sheets, `**` all below, by path. A path not starting `./`, `../` or
  `/` is looked up in `--lib`, then `CTT_LIB`. No file is `missing-file`; a glob
  matching nothing takes nothing, but for a schema.
- `@import source tree "./a.json", "./b.json";` merges trees by ID, hashes
  key by key. `@source schema { ... }` adds to the schema, and
  `@source tree { ... }` is JSON in place.
- A tree import's block places each file: `@import source tree "./l.*.json" {
  locales: match(1) { texts: content(); } }` keys a hash of child nodes by the
  first wildcard, so their type declares an ID. Nothing else goes in it
  (`syntax-error`); a wildcard the path lacks is `missing-wildcard`.
- A comment right above a rule is its reason in `inspect`; `//` lines join.
- A space follows a declaration's `:`. A call's `(` follows its name, `attr
  (x)` is a `syntax-error`, and arguments take commas. A declaration ends with
  `;`, the last too, unless it ends with `}`. No dotted path: `ui-route.path:`
  is a `syntax-error`.

## Names

- Kebab-case, each word starting with a letter; `--` only separates a nested
  node type, `data-table--column`, never in an attribute's name. An uppercase
  letter outside backticks is `unexpected-character`, `#Order` too. A name finds
  the tree name it kebab-cases: `#order-line` finds `OrderLine`, `#orderline`
  doesn't. Keys a run writes are camelCase: `uiRoute`.
- A bare word is a name, never text: `path: "orders";`, `[name$="Description"]`;
  without quotes, `unquoted-text`.
- `#order\.line` escapes a character; `` #`List<T>` `` matches exactly.

## Schema and tree

A schema file's `$defs` are node types, kebab-cased (`UIData` is `ui-data`); its
root properties are the root's attributes. An array of `$ref`s holds child
nodes; a `$ref` to `#/$defs/$Ref` with a `$type` is a ref, to `$Mark` a mark.
`default` fills in a required attribute. `cttt inspect source '*'` lists every
node with its type.

In `@source schema`, `?` is optional, `*` a list, `#` a hash; a bare name,
`paginator;`, is an empty node type; a top-level attribute is the root's.

| Type                         | Holds               | A rule gives it                      |
| ---------------------------- | ------------------- | ------------------------------------ |
| `string`, `number`,          | a value; `integer`  | a literal, `auto`, `none`, `empty`   |
| `integer`, `boolean`         | refuses `2.5`       |                                      |
| `"a"`, `1`, `true`           | a value, defaulted  | as above; `auto` gives the default   |
| `mark`, `mark(string)`       | a mark, `.x`        | `auto`, `true`, `false`, a value     |
| a node type                  | a child node        | `auto`, `{ ... }`, `empty`, `none`   |
| `ref(type)`                  | a ref to a node     | `first(select(...))`, `none`         |
| `x*`                         | a list; nodes keyed | items, `append()`, `remove()`        |
|                              | by ID               |                                      |
| `x#`                         | a hash; nodes keyed | entries, `"key" "value"`, each added |
|                              | by ID               | or renewed                           |

- A required attribute needs a value by the run's end, `required-missing`, which
  `cttt check` can't see. `auto` gives the default; with none, a later rule
  must: `ui-route: auto;` alone, `path` required, is `required-missing`.
- `auto` builds a child node with its defaults, a block with what it gives,
  either with a generated ID. `empty` is `""`, `0`, `[]`, `{}` or an empty node;
  a boolean, single ref, enum or union has none, `type-mismatch`.
- `mark*`, `mark#` and `ref(type)#` are `invalid-type`.

### IDs and parents

- A node's ID is `id`, or the attribute `@config { source-id: "name"; }` names;
  read-only, `id-edited`. A ref ID joins ancestors' IDs: `Order/Cancel`.
- A node without one gets `x` and 16 hex digits, by its place; messages shorten
  it, `Order/xd70be5`.
- A node's parent is a shadow attribute named after its type:
  `parameter[method#approve]`. Only `->` walks it:
  `parameter::method -> method`; `parameter::method parameter` matches nothing.
- Loading: an undeclared attribute is dropped, `null` is missing, a dangling ref
  dropped; a wrong type is `type-mismatch`, no schema `missing-schema`, one ID
  twice under a node `duplicate-id`.

## Selectors

| Selector                          | Matches                                         |
| --------------------------------- | ----------------------------------------------- |
| `type`, `*`                       | a node type, any node; no type means `*`        |
| `:root`                           | the tree's top node, which `*` never matches    |
| `#order`                          | an ID, by the name rule                         |
| `.entity`                         | a truthy mark, a child node or ref that's there |
| `.ui-route([path="orders"])`      | a child node or list item passing the inside    |
| `[name="Order"]`                  | equals, exact text                              |
| `[name^="Get"]`, `$=`, `*=`       | starts with, ends with, contains                |
| `[aliases~="Sale"]`               | a list holding it                               |
| `[abstract=false]`, `[rank=3]`    | numbers and booleans bare                       |
| `[rank]`                          | truthy: not missing, false, 0, "" or []         |
| `[owner.entity]`, `[owner[rank]]` | across a ref, a child node or the parent        |
| `parameter[method[type#order]]`   | brackets nest: its method's parent              |
| `a b`                             | `b` at any depth under `a`                      |
| `a > b`, `::x > *`                | one step to a child node                        |
| `a::x -> b`                       | one step across a ref, or to the parent         |
| `::texts > #key`, `> #key`        | a hash's entry by its key                       |
| `a, b`                            | either                                          |
| `& > method`, `&.query`           | the parent rule's node, nested                  |

`.x` on a value is an error, write `[x]`; anything after a value is
`selector-on-value`: `[rank#x]`, `.entity([rank#order])`. A missing attribute
fails every matcher.

## Declarations

| Declaration                            | Effect                                     |
| -------------------------------------- | ------------------------------------------ |
| `entity: auto;`                        | a mark, or a value's default               |
| `ui-route: { path: "o"; }`             | builds or renews the child node            |
| `tags: { label: "a"; }, { ... };`      | adds an item per block                     |
| `tags: "new" { ... };`                 | adds or renews the item keyed `new`        |
| `path: "x";`, `rank: none;`            | gives or removes an attribute              |
| `aliases: "a", "b";`                   | replaces a list                            |
| `aliases: append("a");`, `remove("a")` | adds at the end, takes out                 |
| `texts: "key" "value";`                | a hash entry; a list there `type-mismatch` |
| `copy: attr(name, "none");`            | the attribute, or the fallback             |
| `sort-by: first(select(property#id));` | a ref to a node                            |

- A rule naming no type gives only to node types having the attribute. A nested
  rule selects from its parent's node, a block's from the node it builds.
- A `{ ... }` on an existing child node renews it, dropping the tree's values;
  selecting the node edits it instead.
- Commas make a list, no brackets (`bracket-list`); `auto`, `none`, `empty` and
  a call stand alone. Two strings side by side are a hash entry, never joined:
  `concat()` joins. A `'` is `unexpected-character`.
- An ID in a block is `id-edited`; a key on a type with no ID `generated-id`.
- A wrong type is `type-mismatch`, `rank: "1";` on a number; several values on a
  single attribute `too-many-values`.

## Functions

- `select(selectors)`: source nodes in tree order, from the rule's node, in a
  ref or `remove()`. Ending on `::x` or a
  hash entry, `> #key`, it gives values where a value goes, a node lacking `x`
  giving nothing: `codes: select(> method::code);`; `::x` holding nodes gives
  them, and `> #key` child nodes too. Nodes where data goes, values where a ref
  goes and a list where hash entries go are `type-mismatch`; found nodes given
  to an attribute owning child nodes, `fill-outside-map`.
- `attr(x)`: the attribute as earlier rules left it; `attr(x, fallback)`.
  `keys(attr(x))`: a hash's keys, in order. On a ref, a child node or the
  parent, `attr()` gives the node, a `type-mismatch` where data goes.
- `attr(x of node)` reads another node: `attr(id of attr(parent))`. `of` takes
  one node, a list its one item, none when empty (the fallback), more
  `too-many-nodes`; a value there is `call-failed`. `select(... ::x)` reads a
  list's.
- On the source, `class::note { content: "sold"; }` is
  `class { note: "sold"; }`, a list of places gives each, and a rule on
  entries, `::texts > *` or `> #key`, rewrites each one, its key and value.
  `content()` reads the rule's place: the attribute on `::x`, the entry on an
  entry, the node itself in a node rule.
  `key()` gives an entry's key or a node's ID, `value()` an entry's value or
  the node itself; anything else `call-failed`.
- `--page: attr(id);` in a rule sets a custom property on its nodes, before its
  tier's builds; `@config { --base: "B"; }` on every node. `var(--page)` reads
  the node's own, else its nearest ancestor's, else `@config`'s, else none. A
  name no sheet sets is `unknown-name`; a node in one, or a value not suiting
  its attribute, `type-mismatch`, `@config`'s at the check, a rule's at the run.
- `first(list, default)` and `last(list)` pick one item of a list, nodes or
  values, a hash's values too; on an empty list, `first()`'s default, else none.
- A list where one value goes gives its one item, none when empty, more
  `too-many-values`.
- A wrong argument count or type is `call-failed`.

## Export

`@export source tree "file.json";` writes into `out-dir`, `./.ctt` by default;
without an export, nothing is written. The path names a file: no `.`, `..`,
empty part, leading or trailing `/`, or glob, else `invalid-export-path`. Of two
writing one file, the later wins; `write-failed` if it can't.

## Order

The later declaration wins. They sort by tier, then phase, then level, then
offset, then require order and line. Built in: tier `main`, level `base`.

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

- Marks, child nodes and refs build; every other value configures, after the
  builds of its tier. A rule reading a configured value, `[rank]` or
  `attr(rank)`, goes in a later tier, else `reads-later`.
- `!` goes before a rule's or at-rule's `{`, or a declaration's `;`, covering
  everything inside: a tier, a level, an offset, each optional, in that order,
  else `invalid-order`. Two tiers is `invalid-order`. Offsets: `+10`, `min`,
  `max`, `max-5`, within ±5000. `!global +5` ignores the rest.
- `index: first | last | after(x) | before(x) | 2;` places a layer.
- On equal orders, the later sheet, then the later line wins.
- `!optional` goes after the selectors, before the order: the rule may hit no
  node and fit none.

## Config and errors

`@config { source-id: "name"; out-dir: "out"; }`; an unknown setting is
`unknown-name`.

A run reports every error, at file, line and column, with its code. It stops
after the first stage with one. `--mode production` fails warnings too. `cttt
check` runs no rules. A rule must hit a node, else `no-hit`; a selector of a
list hitting none warns. A rule naming no type that fits no node it hits is
`unknown-attribute`; an empty block warns, `empty-block`. When a rule doesn't do
what you expect, ask `cttt inspect`.
