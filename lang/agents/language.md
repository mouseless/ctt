# Language

What's built, in short; `cttt help unbuilt` has the rest. The full spec wins on
any conflict.

## A sheet

```cttl
@import source {
  schema: "./source.schema.json";
  tree: "./source.json";
}

@import target schema "./target.schema.json";

@source schema {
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

@target schema {
  page {
    title: string;           /* required */
    table: table?;           /* a child node */
  }
  table { columns: column*; }
  column { title: string; }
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
- `@import source tree "./a.json", "./b.json";` merges trees by ID, hashes key
  by key. `@source schema { ... }` adds to the schema, and `@source tree { ...
  }` is JSON in place. A run holds two trees, each with its own schema: `@import
  target` and `@target schema` do the same for the target. A target tree,
  imported or `@target tree`, is only for data the source lacks, such as routes
  written by hand; the rest of the target is built.
- A tree import's block places each file: `@import source tree "./l.*.json" {
  locales: match(1) { texts: content(); } }` keys a hash of child nodes by the
  first wildcard. Their node type must declare its ID, the key landing there:
  `locale { id: string; texts: string#; }`, or `name: string;` under `source-id:
  "name"`; without one, `generated-id`. Nothing else goes in the block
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
  doesn't; so does an entry's `#key`, `#order` finding the key `Order`, while
  one in backticks matches exactly. Keys a run writes are camelCase: `uiRoute`.
- A bare word is a name, never text: `path: "orders";`, `[name$="Description"]`;
  without quotes, `unquoted-text`.
- `#order\.line` escapes a character; `` #`List<T>` `` matches exactly.

## Schema and tree

A schema file's `$defs` are node types, kebab-cased (`UIData` is `ui-data`); its
root properties are the root's attributes, as a schema block's top level is:
`cttl { ... }` there is a `syntax-error`. An array of `$ref`s holds child
nodes; a `$ref` to `#/$defs/$Ref` with a `$type` is a ref, to `$Mark` a mark.
`default` fills in a required attribute. `cttt inspect source '*'` lists every
node with its type.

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
- A target schema holds no mark, `ref()` or relation: `source-only-attribute`.

### IDs and parents

- A node's ID is `id`, or the attribute `@config { source-id: "name"; }` names,
  `target-id` on the target; read-only, `id-edited`. A ref ID joins ancestors'
  IDs: `Order/Cancel`.
- A node without one gets `x` and 16 hex digits, by its place; messages shorten
  it, `Order/xd70be5`.
- A node's parent is a shadow attribute named after its type, an inline type's
  by its last word: `parameter[method#approve]`,
  `data-table--column--cell[column]`. Only `->` walks it:
  `parameter::method -> method`; `parameter::method parameter` matches nothing.
- Loading: an undeclared attribute is dropped, `null` is missing, a dangling ref
  dropped; a wrong type is `type-mismatch`, no schema `missing-schema`, one ID
  twice under a node `duplicate-id`.

## Selectors

| Selector                          | Matches                                         |
| --------------------------------- | ----------------------------------------------- |
| `type`, `*`                       | a node type, any node; no type means `*`        |
| `:root`, `cttl`                   | the tree's top node                             |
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
| `a > b`, `::x > *`                | one step to a child node; `> *` from a node     |
|                                   | reaches its hashes' entries too                 |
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
| `label: attr(title, attr(name));`      | a fallback that's a call, any call         |
| `type > * { content: "k" "v"; }`       | each entry given a key and a value         |
| `sort-by: first(select(property#id));` | a ref to a node                            |

- A rule naming no type gives only to node types having the attribute:
  `type > * { content: ...; }` gives the entries, not the child nodes. A nested
  rule selects from its parent's node, a block's from the node it builds.
- A `{ ... }` on an existing child node renews it in the build phase, dropping
  all but its ID; configure values come after; a rule selecting the node, even
  one built by a block in the same tier, edits it instead.
- Commas make a list, no brackets (`bracket-list`); `auto`, `none`, `empty` and
  a call stand alone. Two strings side by side are a hash entry, never joined.
  A `'` is `unexpected-character`.
- An ID in a block is `id-edited`; a key on a type with no ID `generated-id`;
  a tree's hash entry holding an ID other than its key `id-mismatch`.
- A wrong type is `type-mismatch`, `rank: "1";` on a number; several values on a
  single attribute `too-many-values`.

## Functions

```cttl
@source schema {
  app: string?;        /* the root's */
  type {
    labels: string#;   /* a hash */
    label: string?;
    names: string*;    /* a list */
    first: ref(method)?;
    last: ref(method)?;
    copy: string?;
  }
  method { owner: string?; }
}

@source {
  cttl { app: "Shop"; }                                  /* the root, as :root */
  type { labels: "short" "S"; }
  type::labels > * { content: key(content()) value(content()); }   /* each entry rewritten */
  type { label: select(::labels > #short); }             /* an entry's value, "S" */
  type { copy: key(first(select(::labels > #short))); }  /* the entry whole: "short" */
  type { labels: select(::labels > *); }                 /* entries where entries go */
  type::label { content: "L"; }                          /* is type { label: "L"; } */
  type { names: select(> method::id); }                  /* values; a node lacking id gives none */
  type { names: remove(select(> method#delete::id)); }   /* taken out */
  type { names: keys(attr(labels)); }                    /* a hash's keys; else call-failed */
  type { first: first(select(::methods)); }              /* ::x holding nodes gives them */
  type { last: last(select(> method)); }                 /* a list's last item */
  type { copy: attr(id of attr(first), "none"); }        /* another node's; the fallback on none */
  method { --owner: attr(id of attr(type)); }            /* a custom attribute, from the parent */
  method { owner: var(--owner); }                        /* own, an ancestor's, @config's, or none */
}
```

- `select()` gives source nodes in tree order, from the rule's node; nodes go in
  a ref or `remove()`, and `> #key` finds a child node by ID too. Nodes where
  data goes, values where a ref goes, a list where entries go: `type-mismatch`;
  found nodes to an attribute owning child nodes: `fill-outside-map`. On entries
  it gives entries: a hash takes them, keys kept,
  `texts: select(::texts > #a);`; a value takes their values.
- `attr()` reads as earlier rules left it; on a ref, a child node or the parent
  it gives the node. `of` takes one node, a list's one item, none when empty,
  more `too-many-nodes`, a value `call-failed`.
- A list of places gives each; `::x` takes only `content`, else
  `unknown-attribute`. On an entry, a new key replaces it, no value drops it.
  `content()` is the place: `::x`'s attribute, an entry, or a node rule's node.
  `key()` and `value()` take an entry or a node, else `call-failed`.
- A custom attribute is set before its tier's builds; `@config`'s on every node,
  e.g. `@config { --app-title: "Shop"; }` read as `var(--app-title)`.
  An unset name is `unknown-name`; a node in one, or a value not suiting its
  attribute, `type-mismatch`, `@config`'s at the check, a rule's at the run.
- A list where one value goes gives its one item, none when empty, more
  `too-many-values`; `first(list, default)` and `last(list, default)` give
  the default, `none` too.
- Arguments take commas, `attr(name "x")` a `syntax-error`; a wrong argument
  count or type is `call-failed`.

## Targets

```cttl
@map {
  :root { pages: select(type.entity); }   /* a page per entity, on its type */
}

@target {
  page { title: attr(id); }               /* reads the page's source */
}
```

- A map rule names target nodes, as a target rule does, and fills an attribute
  with what its `select()` reaches on the source, an attachment per source node,
  value or hash entry, its anchor; rules filling one attribute merge, a node
  reached twice attached once, and a single attribute takes the last one,
  several from one `select()` being `too-many-nodes`. It takes `auto`, which
  asks for an attachment, `empty`, `none` and `remove(select(...))`; any other
  literal is `value-in-map`, as is any map rule on a single primitive or `json`,
  which only a target rule fills.
- `auto` is implied on a list's attachments: a node built on each node
  attachment, keyed by an entry's key, a value of the list's type taken as it
  is, in a hash keyed by itself. A required node is built by itself on its
  parent's source, unless a map rule maps another; an optional one only by a
  target rule's `auto`, its attachment skipped otherwise. A value's attachment
  left empty is `required-missing`.
- On the target, selectors read a node's source, `#x`, `.x` and `[x]` included,
  never the target node, and fail only when no source node type declares the
  name; `select()` searches from the source, from its root on a loaded node,
  which has none. A node written or loaded stands beside built ones, never
  merged by ID, unless a keyed one renews it.
- The target builds depth first, a node's rules before its children's whatever
  their order, its configure steps after them. Of target rules, values and
  `auto` run, `attr()` and `select()` reading only what the target declares; a
  node type given, `content` and `::x` ending a selector don't yet.
- `inspect map` answers for target nodes, each with its anchor; `--id` takes a
  source's ref ID and finds the nodes on it. A node with no source misses as
  `but it has no source`.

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
  `attr(rank)`, goes in a later tier, else `reads-later`, as does a custom
  property reading its tier's marks or child nodes, or one a later same-order
  rule sets.
- `!` goes before a rule's or at-rule's `{`, or a declaration's `;`, covering
  everything inside: a tier, a level, an offset, each optional, in that order,
  else `invalid-order`. Two tiers is `invalid-order`. Offsets: `+10`, `min`,
  `max`, `max-5`, within ±5000. `!global max-5` ignores the rest and takes an
  anchor, `!global +5` a `syntax-error`; an order inside it is global too,
  `!+5` there `invalid-order`.
- `index: first | last | after(x) | before(x) | 2;` places a layer.
- On equal orders, the later sheet, then the later line wins.
- `!optional` goes after the selectors, before the order: the rule may hit no
  node and fit none.

## Config and errors

`@config { source-id: "name"; target-id: "route"; out-dir: "out"; }`; an
unknown setting is `unknown-name`.

A run reports every error, at file, line and column, with its code. It stops
after the first stage with one. `--mode production` fails warnings too. `cttt
check` runs no rules. A rule must hit a node, else `no-hit`; a selector of a
list hitting none warns. A rule naming no type that fits no node it hits is
`unknown-attribute`; an empty block warns, `empty-block`. When a rule doesn't do
what you expect, ask `cttt inspect`.
