---
order: 7
---

# Import

`@import` brings a tree's files, its schema and its data, read as JSON:

```text
<import> =
@import ──┬─ <tree-name> ── <imports> ─────────────────────┬──▶
          ╰─ { ──┬────────────────────────────────┬── } ───╯
                 ╰─┬── <tree-name> ── <imports> ──┤
                   ▲                              ▼
                   ╰──────────────────────────────╯

<tree-name> =
──┬─ source ─┬──▶
  ╰─ target ─╯

<imports> =
──┬─ <file-kind> ── <files> ── ; ──────────────────────────┬──▶
  ╰─ { ──┬────────────────────────────────────────┬── } ───╯
         ╰─┬── <file-kind> ── : ── <files> ── ; ──┤
           ▲                                      ▼
           ╰──────────────────────────────────────╯

<file-kind> =
──┬─ schema ─┬──▶
  ╰─ tree ───╯

<files> =
──┬── <path> ──┬──▶
  ▲            ▼
  ╰───── , ────╯
```

```css
@import source schema "./model.schema.json";
@import source tree "./model.json", "./modules/*.json";

@import target {
  schema: "./pages.schema.json";
  tree: "./pages.json";
}

@import {
  source { schema: "./model.schema.json"; }
  target { schema: "./pages.schema.json"; }
}
```

A `<path>` is found as a [sheet's](sheet.md#paths) is, a glob taking every file
it matches. Several files merge: schemas as [JSON](schema.md), trees
[by ID](tree.md#merging).

A single file list can stand alone, its braces and colon dropped, as the first
two lines do; no other at-rule has a one-line form. What's written in place
instead, a [schema](schema.md) or a [tree](tree.md), goes in `@source schema`,
`@source tree` and their target twins.

---

**Related:**

- [Sheet](sheet.md)
- [Schema](schema.md)
- [Tree](tree.md)
