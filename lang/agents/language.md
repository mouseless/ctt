# Language

What's built, in short; selectors, functions, and map and target rules are in
`cttt help selector <name>`, `cttt help function <name>` and
`cttt help target <name>`, one section each. The full spec wins on any
conflict.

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
  a rule runs. `@require "./x";` reads `x.ctts`, `*` a folder's sheets. A path
  is relative to the sheet writing it: `c/main.ctts` imports `../source.json`.
- `@source schema { ... }` adds to the schema, an imported one too, in any
  sheet; `@source tree { ... }` is JSON in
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
  exactly. A run writes keys camelCase.
- A keyword as a name takes backticks, only where the grammar expects the
  keyword: `` held: `string`?; `` is the node type `string`.
- Text is always quoted: `path: "orders";`, `[name$="Description"]`; a bare
  word is `unquoted-text`, but an enum's name: `severity: high;`. A custom
  attribute has no list to name, so `--kind: report;` is `unquoted-text` too.

## Schema and tree

- `string`, `number`, ...: a value; a rule gives a literal, `auto`, `none`,
  `empty`.
- `json`: free-form JSON, a value no selector walks into; a rule gives
  `json(...)`, an `attr()` or `var()` holding JSON, `none`, or `empty`, `{}`. A
  bare literal or a call giving another type is `type-mismatch`;
  `json(attr(name))` makes it JSON. `json()` where another type goes is
  `type-mismatch` too: `copy: json("x");` on a `string`.
- Bare braces are no JSON: a `{` after `:` opens a node's block, so
  `settings: { "rows": 10 };` is a `syntax-error`.
- A tree's `null` on `json` is held, as `json(null)` gives; `none` removes.
- `json*`, `json#` and `mark(json)` take one `json()` per item.
  `json([1, 2])` is one item, an array; two items are `json(1), json(2)`.
- `mark`: a mark, `.x`; `auto`, `true`, `false`.
- a node type: a child node; `auto`, `{ ... }`, `auto { ... }`, `empty`, `none`.
- `ref(type)`: a ref to a node; `first(select(...))`, `none`.
- `rel(type, role)`: a ref whose far end gets `role` while reached, a mark, or
  a child node when a node type is named after it; `opposite(back, role)` adds
  the far end's way back, always to-one, and this end's role:
  `parts: rel(class, part) opposite(part-of, whole)*;`. Writing either end
  binds the other and unbinds the old one; a role a rule gave stays when the
  relation goes. A to-one given several nodes is `too-many-nodes`.
  `rel(node, role)` and one to a family aren't built.
- `enum(low, high)`: an enum; a rule gives a name bare, `severity: high;`,
  found by its kebab case, so `get` finds `GET`; backticks match exactly, and
  write a keyword, ``size: enum(`auto`, fill);``. A bare name is kebab-case
  itself: `Report` outside backticks is `unexpected-character`. A name outside
  the list, a quoted `"high"` or `empty` is `type-mismatch`; a name two of the
  list's kebab-case to is `ambiguous-name`. A schema file's `enum` of strings is
  one.
- `number | enum(unset)`: a union, taking a value of any of its types; `?`,
  `*` and `#` follow the whole union. A literal in it, `number | "unset"`, is
  `invalid-type`: a fixed value is an enum's name, `enum(unset)`.
- `title: string | label`, `tag: mark(string) | label`: a union holding node
  types, and marks on the source. A rule gives a node with its type,
  `title: label { text: "x"; }`, and a tree's object carries `"$type"`. A value
  union is configured, an extension union built, and a mixed one split in two.
- A read given where only some of its types or names fit, `width: attr(size);`
  on a `number`, warns `mixed-type`, and the run judges each node.
- `x*`: a list; items, `append()`, `remove()`.
- `x#`: a hash, keyed; entries, `"key" "value"`. An entry written adds its
  key, or renews it; the hash's other entries stay.

- A required attribute needs a value by the run's end, else `required-missing`;
  `auto` gives the default, a child node's built with its defaults. One with no
  default stays missing, for a later rule to give.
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
  `parameter::method > parameter` matches nothing. A type declaring an
  attribute under its parent's name holds that one instead.
- A target schema holds no mark, ref or relation, `source-only-attribute`.

## Declarations

- `entity: auto;`: a mark, or a value's default.
- `ui-route: { path: "o"; }`: builds or renews the child node.
- `ui-data: auto { prop: "o"; }`: builds it with its defaults, or edits it.
- `tags: "new" { ... };`: adds or renews the item keyed `new`.
- `aliases: "a", "b";`: replaces a list.
- `aliases: append("a");`, `remove("a")`: adds at the end, takes out.
- `texts: "a" "A", "b" "B";`: hash entries, commas between; a list there
  `type-mismatch`.
- `label: attr(title, attr(name));`: the attribute, or the fallback.
- `type > * { content: "k" "v"; }`: each entry given a key and a value.
- `title: "Untitled" !default;`: given only where it has no value.
- `settings: json({ "rows": 10 });`: JSON, strict inside: no call, comment or
  trailing comma, else `invalid-json`.

- A rule naming no type gives only to types having the attribute; an attribute,
  or a name `attr()` reads, that no type it hits has is `unknown-attribute`. A
  `{ ... }` on an existing child node renews it, dropping all but its ID.
  `{ ... }` and a bare type build it empty, its required defaults missing;
  `auto { ... }` builds it with them and keeps an existing one, editing it.
  Inside it, `attr()` reads that child node, its parent by
  `attr(x of attr(type))`:
  `entity: auto { route: kebab(attr(name of attr(type))); }`.
- Commas make a list, no brackets; a call among the items gives its value, a
  list spreading, as `aliases: "a", upper(attr(name));`. `auto`, `none`,
  `empty`, `append()`, `move()`, `remove()` and `sort()` stand alone; two
  strings side by side are a hash entry. `append()` and `remove()` take what a
  list takes; `remove()` takes out every match.
- A wrong type is `type-mismatch`; several values on a single attribute
  `too-many-values`, several nodes `too-many-nodes`; a one-item list gives its
  item.
- `content` is a keyword, never an attribute: it names the item a block's on.
  `::x { content: ...; }` gives what `x: ...;` gives,
  `type::note { content: "n"; }` being `type { note: "n"; }`. On an entry, a new
  key replaces it where the entry holding that key stands; no value or `none`
  drops it, `empty` empties it, keeping its key, and `auto` keeps it.
  `content()` reads the entry as earlier rules left it, so `content: content();`
  changes nothing.
- `!default` gives only where the attribute has none; a tree's `""`, `0`, `[]`
  or `false` stays. It reads in run order. A keyed write goes per key, a keyless
  node by the list; `append()` then makes the list, `remove()` does nothing. In
  `@config` a plain value wins wherever it stands, and of two defaults the first
  in require order. A rule's custom attribute takes it where `var()` gives none.
- `!default` goes before the order, `title: "x" !default !derived;`, and on a
  node after its `}`, `ui-route: { path: "x"; } !default;`; after the order, or
  alone naming no node, it's a `syntax-error`.

## Export

`@export source tree "file.json";`, or `target tree`, writes into `out-dir`,
`./.ctt` by default; the path names a file, else `invalid-export-path`.

## Order

The later declaration wins. They sort by tier, then phase, then level, then
offset, then sheet and line: a required sheet where its `@require` stands, a
glob's by file name. Built in: tier `main`, level `base`; any other is declared
in `@layer` first, as below.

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
  tier, else `reads-later`: `type.entity([rank]) > method !derived { ... }`. A
  rule that reads first on purpose takes `!allow-reads-later`, not an offset
  that only silences it.
- `!tier level offset`, each optional, goes before a rule's `{` or a
  declaration's `;`: `!derived`, `!derived override`, `!derived max`; two tiers,
  `!derived main`, are `invalid-order`. Offsets: `+10`, `min`, `max`, `max-5`.
  `!global max-5` takes an anchor, `!global +5` is a `syntax-error`. Inside it,
  an order is global too: a tier, level or offset alone is `invalid-order`, as
  in `method !global min { dangerous: auto !override; }`.
- `index: first | last | after(x) | before(x) | 2;` places a tier or a level.
- `!optional` lets a rule hit no node. `!allow-<code>` silences one code for a
  rule, before the order. The codes a rule allows: any warning a rule raises
  (`empty-block`, `extension-selector`, `missing-item`, `mixed-type`,
  `no-hit`, `nothing-to-cross`, `reads-later`, `selector-on-value`,
  `self-comparing-operand`, a typeless matcher's `type-mismatch`), or the
  errors `no-hit`, `unknown-attribute` and `nothing-built`, which `!optional`
  stands for. On an at-rule it covers its rules, on a rule its nested ones; on
  a declaration it's a `syntax-error`.

## Config and errors

`@config { source-id: "name"; out-dir: "out"; }`, in any sheet; a `--x: ...;`
there is a custom attribute every node reads with `var()`. A run reports every
error with its code, file, line and column, stopping after the first stage with
one; `cttt check` runs no rules. A rule must hit a node, else `no-hit`. When a
rule doesn't do what you expect, ask `cttt inspect`.
