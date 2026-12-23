# Language

What's built; `cttt help attribute|selector|function|target|layer <name>` has
the rest.

## A sheet

```cttl
@import source {
  schema: "./source.schema.json";
  tree: "./source.json";
}

@source schema {
  app: string?;            /* root's */
  type {
    entity: mark?;         /* ? optional */
    ui-route: ui-route?;   /* child node */
  }
  method { dangerous: mark?; }
  ui-route {
    path: string;          /* required */
    rank: number?;
  }
  paginator;               /* empty type */
}

@source {
  /* a reason, in inspect */
  type#order, type#customer { entity: auto; }

  type.entity method#delete { dangerous: auto; }
  type.entity { ui-route: { path: "records"; } }
  type#order > ui-route { path: "orders"; }
}

@export source tree "source.json";

@require "./rules/*";
```

- Entry `main.ctts`; at-rules in any order and sheet, all read before a rule
  runs. `@require "./x";` reads `x.ctts`, `*` a folder. A path is relative to
  its sheet.
- `@source schema { ... }` adds to the schema, an imported one too;
  `@source tree { ... }` is JSON in place; `@target` alike.
- A tree import's block places each file: `@import source tree "./l.*.json"
  { locales: match(1) { texts: content(); } }` keys a hash of nodes by the
  first wildcard, their type declaring the ID, `locale { id: string; texts:
  string#; }`, or `name: string;` under `source-id: "name"`; a glob matching
  nothing takes nothing.
- A space follows a declaration's `:`; a call's `(` follows its name.
- Every declaration ends with `;`, the last too, `{ path: "o"; }`, else
  `syntax-error`; a block value may drop it after its `}`.

## Names

- Kebab-case; an uppercase letter is `unexpected-character`. `#order-line`
  finds `OrderLine`, `order_line`; backticks match exactly. A run writes keys
  camelCase.
- A keyword as a name takes backticks: `` held: `string`?; ``.
- Text is quoted; a bare word is `unquoted-text`, but an enum's name,
  `severity: high;`. `--kind: report;` is `unquoted-text`.

## Schema and tree

- A value: a literal, `auto`, `none`, `empty`. `mark`: `auto`, `true`,
  `false`. A node type: `{ ... }`, `auto`, `auto { ... }`, `empty`, `none`.
  `node`: any type, `holder: child { ... }`. `ref(type)`:
  `first(select(...))`, `none`. `rel(type, role)`: schema only.
  `x*` a list; `x+` a list the export writes as its item itself when it holds
  exactly one; `x#` a hash, `"key" "value"`.
- `panel family { data-panel; text { value: string?; } }`: a family, its
  members node types named or defined in place, a member family's counting
  too; it has no attributes. `content: panel?;`, `string | panel`,
  `ref(panel)`, `rel(panel, role)` hold any member: `content: data-panel;`
  (tree: `"$type"`).
- `data-table { columns: column*; column { title: string; } }`: an inline
  type, full name `data-table--column`, a file's nested `$def`. A schema, a
  rule's selector or a value names it short after a type holding it,
  `data-table > column`, `data-table { column { } }`, `data-table:has(column)`,
  `data-table { first: column; }`, `:class-type > :member`; else in full,
  nearest holder first, each selector of a list after its own. Alone,
  `column` is the top-level one, else `unknown-name`.
- A type is open: each block naming it, in any sheet, adds attributes; one
  declared again takes the latest whole.
- Schema files and blocks merge by key in require order, the later winning; a
  `$ref` into another file, `items` as a list or `additionalProperties` off an
  object: `invalid-type`. A `$` type but the five: `unknown-name`.
- Trees merge: a list's item by type and ID, a single child node key by key,
  another type replacing it; a list of values replaced whole.
- A required attribute unset at the run's end: `required-missing`; `auto`
  gives its default, and one with none stays unset for a later rule.
- A schema's top level is the root's attributes; a tree with no schema,
  `@target tree` too: `missing-schema`.
- The ID is `id`, or `@config { source-id: "x"; }`, `target-id` on the
  target, `id` then a plain attribute; one no type of the tree declares:
  `unknown-attribute`. A hash entry whose ID isn't its key: `id-mismatch`. A
  ref ID joins ancestors', `Order/Cancel`; a node with no ID gets a generated
  one, shown by its first 6 hex digits, `Customer/x284f2c`; the root has
  none, `attr(id)` on it none.
- The parent is a shadow attribute named after its type,
  `parameter[method#approve]`; only `->` walks it, `parameter::method ->
  method`; a space or `>` never does, so `parameter::method > parameter`
  matches nothing. A type declaring an attribute under its parent's name
  holds that one instead.
- A mark, ref or relation in a target schema: `source-only-attribute`.

## Declarations

- `entity: auto;`: a mark, or the default.
- `ui-route: { ... };` builds the child empty, or renews it keeping only its
  ID; `auto` or `auto { ... }` builds it with defaults, or edits it, a required
  attribute with no default left to a rule, else `required-missing`. On a
  union or a family, `auto request { ... }` does so for the type it names.
- `tags: "new" { ... };` adds or renews the item keyed `new`; its type
  declares an ID, else `generated-id`. `tags: attr(names) tag;` builds a node
  per text the call gives, keyed by it; on a single child, `tag: attr(name)
  tag;`, the one.
- `aliases: "a", "b";` replaces a value list; on a node list it adds.
  `append("a")`, `insert(first, "a")`, `remove("a")`; `insert()` takes its
  position first, else `syntax-error`.
- `texts: "a" "A", "b" "B";`: hash entries, added to the hash, a key held
  renewed; a list there: `type-mismatch`.
- `label: attr(title, attr(name));`: the attribute, or the fallback.
- `title: "x" !default;`: only where unset.
- `json({ "rows": 10 })`: strict JSON, else `invalid-json`.
- A rule naming no type gives only to types having the attribute; one no hit
  type has, or `attr(x)` where no type has `x`: `unknown-attribute`, an error.
- A wrong type: `type-mismatch`. A list read into a single attribute gives its
  one item; several values: `too-many-values`, several nodes: `too-many-nodes`.
- In a child's block, `attr()` reads the child; `attr(x of attr(type))` its
  parent.
- Commas make a list, no brackets; a call among the items gives its value, a
  list spreading, `aliases: "a", upper(attr(name));`; two texts side by side
  are a hash entry. `auto`, `none`, `empty`, `append()`, `insert()`, `move()`,
  `remove()`, `sort()` stand alone; `remove()` takes out every match, on a hash
  by `#k` or `select(::texts > #k)`.
- `content` is the item a block's on: `type::note { content: "n"; }` is
  `type { note: "n"; }`; `none` drops it, `empty` empties it, `auto` keeps it.
  On an entry, a new key replaces it where it stands; `content()` reads it as
  earlier rules left it.

## Export

`@export source tree "x.json";` or `target tree` writes into `out-dir`,
`./.ctt` by default; a path naming no file: `invalid-export-path`.
`@export source schema "x.json";` or `target schema` writes the schema.
`@export source tree { class { file: concat(attr(id), ".json"); } }`, or
`target tree`, writes each node a rule matches, with all below it, to its
own file; rules nest and take `&`, give `file` alone, and don't cascade: a node
two rules match goes to both. A built path is checked as the run ends: none or
invalid is `invalid-export-path`, two nodes on one path `export-file-clash`.

## Order

The later declaration wins. `!derived`, `!+10` go before `{` or `;`, one after
a selector list covering each selector, `type#a, type#b !+10 { ... }`. A build
reading a value its tier configures needs a later tier, other reads of a rule's
write a later order, else a warning, `reads-later`, never given by `:has()` and
`select()`; the tree's own values need neither. A rule reading first on purpose
takes `!allow-reads-later`, not an offset. `!optional` lets a rule hit no node.

## Config and errors

`@config { source-id: "x"; out-dir: "out"; }`; a `--x: ...;` there is a custom
attribute read by `var()`. A run stops after the first stage with an error;
`cttt check` runs no rules. A rule hitting no node: `no-hit`.
`type { error "x" }`, alone in its block and with no `;`, fails the build on
each node it hits once its pass has run: `declared-error`; hitting none
passes. Only `@source` and `@target` rules hold it, never a node's `{ ... }`,
else `syntax-error`.
