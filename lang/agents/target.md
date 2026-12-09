# Target

Map and target rules, built from the source; `cttt help language` has the rest,
`cttt help target <name>` one section.

```cttl
@import source {
  schema: "./source.schema.json";
  tree: "./source.json";
}

@import target schema "./target.schema.json";

@source schema { type { entity: mark?; } }
@target schema {
  pages: page*;                  /* the root's */
  page { title: string?; }
}

@source { type#order { entity: auto; } }

@map {
  :root { pages: select(type.entity); }   /* a page per entity, on its type */
}

@target {
  page { title: attr(id); }               /* reads the page's source */
}
```

## `map`

- A map rule fills a list, a hash or a single child node with what its
  `select()` finds on the source, an attachment per node, value or entry.
- Rules filling one attribute add theirs, a source reached twice attached once;
  a single attribute keeps the last rule's.
- It takes `auto`, on a single attribute asking for an attachment; `empty`,
  dropping every attachment; `none`, removing the attribute;
  `remove(select(...))`, taking out the attachments matching, a value by its
  value; `sort(key)` and `move(item, position)`, reordering them.
- `to-sorted()`, `nth()`, `distinct()` or `without()` around a `select()`
  attaches what it gives; a text or list conversion is `conversion-in-map`.
- Any other literal, a custom attribute set or read, or a map rule on a single
  value is `value-in-map`.
- `!default` attaches only where nothing is attached yet.

## `auto`

- `auto` is implied on a list's or a hash's attachments. On a node it builds a
  node; on an entry, a node keyed by the entry's key, a type declaring no ID
  being `generated-id`; on a value, a node leaving the value unplaced.
- A value attachment takes a value of its type as it is, keyed by itself in a
  hash, an entry by its key, attachments of one key merging; any other stays
  empty, `required-missing` at the end unless a target rule fills it.
- A list or a hash a map rule found nothing for is `[]` or `{}`; one no map rule
  names takes a target rule's items directly.

## `build`

- A required child node is built on its parent's source; an optional one only by
  a target rule's `auto`; one a map rule left with no attachment builds nothing.
- No node is built without a source: a declaration building on none of its nodes
  is `nothing-built`.
- A union holding a node type is built only when a target rule gives one of
  its types, `title: label { ... }`; a value is configured. `auto` is never
  implied, and written it asks for a type and builds nothing. A target tree's
  object in it carries `"$type"`.
- A list of one, `titles: string | label*`, holds what map rules attach; a
  target rule fills each with a type, `content: label;`, or a value,
  `content: content();`, one left unfilled dropped unless a written `auto`
  asks for it.
- A loaded node has no source: `attr()` reads nothing on it, and a target rule's
  `select()` on it starts only at `:root`, any other start `call-failed`.

## `selector`

- Target selectors read the source, `#x`, `.x` and `[x]`; `select()` and
  `attr()` read it too, and a node type named in a call is a source one.
  `:scope` and `scope()` in `select()` read the node's source.
- The check knows what `attr(x)` gives when every source type declaring `x`
  agrees, and `content()` by what map rules attach; else it's judged running.
  Where only some of the types fit, it warns `mixed-type`.
- A target selector's matcher reads each source type: a bare name warns on a
  type whose attribute is no enum or lacks the name.
- `page:type`, short for `:source-type(type)`, matches a page whose source is a
  type, in a filter too: `::actions(:method)`. `::x(.y)` keeps the items
  passing.
- On a target node, a position counts its attachments as map rules attached
  them.
- A path reads from the outside in: `page::title` is a page's own,
  `page ::title` any below a page, and a path not starting at `:root` matches
  anywhere.

## `content`

- A target rule fills each attachment: `page::names { content: content(); }`,
  `content()` its source's value or node, so on an entry it gives the source's
  value, never the entry as an earlier target rule left it.
- A block or a type name builds a node on each:
  `page::actions(:method.dangerous) { content: button { ... }; }`.
- The node built stands on the attachment, so `attr()` inside its block reads
  that source: `content: button { label: attr(name); }` gives each button its
  method's name.
- Several values, found nodes, a `remove()`, `sort()` or `move()` given to what
  map rules attached are `fill-outside-map`.
- A `json` list attaches an item per value, a hash an entry per key; a target
  rule replaces one with `json()`:
  `outer::plugins(:first-child) { content: json("first"); }`.
- A node type given to a `node` or a family doesn't run yet.

## `order`

- Orders, tiers, levels and `!global` included, custom attributes, `@config`'s
  too, and `@export target tree` work on the target as on the source; a later
  tier's block renews a target node, dropping what an earlier tier gave it.
- A custom attribute read before a later same-order target rule sets it is
  `reads-later`.

## `inspect`

`inspect map` asks about target nodes as a target rule names them, `::x` the
attribute map rules fill; `inspect target` answers with what target rules gave.
`--id` takes a source's ref ID, `'Order/Cancel' --id`, and finds the target
nodes on it. Each answers as `cttt help inspect` has it, plus:

- `attachment`: what the node stands on, absent on a loaded node: `node`, a
  source ref ID; `entry`, its `node`, `attribute` and `key`; `value`, its
  `node`, `attribute` and `value`.
- `history`: on `map` a line per attachment, on `target` a line per target rule,
  misses as on the source; a loaded node misses `but it has no source`.
