# Target

```cttl
@import source { schema: "./source.schema.json"; tree: "./source.json"; }
@import target schema "./target.schema.json";
@source schema { type { entity: mark?; } }
@target schema { pages: page*; page { title: string?; } }
@source { type#order { entity: auto; } }
@map { :root { pages: select(type.entity); } }
@target { page { title: attr(id); } }
```

## `map`

- Fills a list, hash or child node, an attachment per `select()` find; on a
  child's type, `:scope` is the parent's source.
- Rules add up, a source attached once; a single attribute keeps the last.
- Takes `auto`, `empty`, `none`, `remove()`, `sort()`, `move()`, and
  `to-sorted()`, `nth()`, `distinct()`, `without()` around `select()`.
  Conversions: `conversion-in-map`; other literals, custom attributes, single
  values: `value-in-map`.
- `!default`: only where none is attached.

## `auto`

- Implied on lists and hashes; builds a node per node, entry (keyed; no ID
  declared: `generated-id`) or value.
- A value of the attribute's type: as is (a hash keys it by itself); else empty,
  `required-missing` unless a target rule fills it.
- Nothing found: `[]`/`{}`; no map rule: a target rule's items.

## `build`

- Required child: on the parent's source; optional: only by a target rule's
  `auto`.
- No source, no node: `nothing-built`.
- A union with a node type builds only when typed, `title: label { ... }` (tree:
  `"$type"`); `auto` builds nothing.
- A `node` or a family too, its member on the parent's source; one asked by
  `auto`, or required, left untyped: `missing-node-type`.
- `string | label*`: a target rule types or values each attachment; unfilled
  dropped unless `auto`.
- Loaded node, no source: `attr()` reads nothing, `select()` only from `:root`,
  else `call-failed`.

## `selector`

- Target selectors, `select()`, `attr()`, `scope()` read the source; call types
  are source types.
- `attr(x)` is typed if all source types declaring `x` agree, else at run;
  partly fitting warns `mixed-type`. Bare-name matchers warn on non-enums,
  missing names.
- `page:type` (`:source-type(type)`) matches by source type, also in
  `::actions(:method)`; `::x(.y)` filters. `:*piece` (`:source-family(piece)`)
  by a source family; `*panel` tests the target node's own type.
- `button:is(page *)`, `&:not(form-page *)`, `input > :is(select,
  select-button)`: the target node's own built ancestors and type; in a path a
  type reads the target, the rest its source. `:source-is()`, `:source-not()`,
  `:source-has()` read the source whole; on a source, in `select()` or inside
  one of them: `target-only-selector`. `:has()` on a target, `->`, `~` in a
  path: `source-only-selector`.
- Positions: map-rule order. `page::title`: own; `page ::title`: any below; not
  from `:root`: anywhere.

## `content`

- `content()`: the attachment's source value or node.
- A block or type builds a node on each attachment, `attr()` reading it:
  `button { label: attr(name); }`.
- Several values, found nodes, `remove()`, `insert()`, `sort()`, `move()` on map
  attachments, `names: "a", "b";`: `fill-outside-map`.
- A `json` list attaches per value, a hash per key; `json()` replaces one.
- `node` and family lists: typed per attachment, `:root::pages(:method) {
  content: form-page; }`; untyped left out.

## `order`

- Orders, tiers, levels, `!global`, custom attributes, `@config`,
  `@export target tree`: as on the source; a later tier's block renews a node.
- `var()` before a later same-order rule sets it: `reads-later`.

## `inspect`

`inspect map`: target nodes as target rules name them, `::x` map-filled;
`inspect target`: what target rules gave; `--id`: a source ref ID. As
`cttt help inspect`, plus:

- `attachment`: `node` (ref ID), `entry` or `value` (`node`, `attribute`,
  `key`/`value`); none on a loaded node.
- `history`: a line per attachment (`map`) or target rule (`target`); a loaded
  node misses `but it has no source`.

