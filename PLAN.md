# Plan

The item in progress, from the language maturization milestone of
[ROADMAP.md](ROADMAP.md).

**Pick up here:** Start: the coverage check's [UI
questions](misc/evals/baked-coverage/README.md#ui-questions), taking baked's
direction as given; read them and propose how to settle the first.

## ctt: Target Gaps

Settle the UI questions in the coverage check's
[README](misc/evals/baked-coverage/README.md#ui-questions), as for the source.
baked is heading the same way (its PBIs "Simplify Component Schemas" and
"Provide PT", 2026-11-02): no schema and component distinction, inline data as
the literal itself, slots as real Vue slots with single components among them,
built automatically, required ones with or without a default, and pass-through
(PT) from a component to the parts under it (`TabbedPage` to `Tab`). Take that
as given, then settle the open spec questions in its
[README](misc/evals/baked-coverage/README.md#open-spec-questions).

To discuss: the coverage check's U16, node type families. A proposal from
2026-11-15, named unions:

- a node type's block holding only `one-of: a | b | ...;` names a union once,
  `action { one-of: remote-action | post-action; }`; members are node types,
  data types or other unions, a field takes it as a type, and a type selector
  naming it matches each member (`panel > ...`); `one-of` beside other
  attributes is an error, a union, not inheritance (decided 2026-11-08)
- its nodes carry the type key, each member's schema requiring its own, and
  `json` never holds an object with the type key, so the JSON Schema export
  writes `oneOf`; `anyOf` only under `type-key: none`
- weighed against it: a closed list in a base schema can't grow with an app's
  own components; members declaring `is: component;` instead keep a family
  open, exported as `$Any`, cttt checking membership

Open: any attribute may hold data, as baked heads to. A literal is kept, a data
node fetched (`title: "Orders";`, `title: remote-data { ... }`), so
`inline-data` goes and `data` is the fetchable node types; settle how a target
schema says once that every attribute may also hold a `data` node, the JSON
Schema export writing each property as a `oneOf` of its type and `Data`.

Open: a less verbose way to give UI components their data nodes (inline,
computed, ...): new functions only if generic, as `first()`, `select()` and
`attr()` are; CSS's `@function` on hold, the last resort.

- Sheets have nothing like C#'s extension methods, which built those data
  nodes in one call; rules can't stand in for them. Discussed, not settled:
  what stays verbose is the `computed-data` shape, `useNuxtRoute`'s too, which
  is baked's page shape; baked heads to any attribute holding a literal
  (`data: "Are you sure?"`).
- Inline data's value takes many shapes (a string, JSON, a composable's
  options node). `any` as any value written plain, beside a node of any type
  written with its type, was discussed and left vague, its name too.

---

milestone: language maturization

---
