# Import

> [!WARNING]
>
> Not built yet: target trees and schemas ([Schema](schema.md)), and several
> imported schemas merging, the last one winning instead.

`@import` brings a tree's files, its schema and its data, read as JSON. Writing
them in place instead is on [Schema](schema.md) and [Tree](tree.md):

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

| Nonterminal | Defined in              |
| ----------- | ----------------------- |
| `<path>`    | [Sheet](sheet.md#paths) |

```css
@import source schema "./source.schema.json";
@import source tree "./source.json", "./modules/*.json";

@import target {
  schema: "./pages.schema.json";
  tree: "./pages.json";
}

@import {
  source { schema: "./source.schema.json"; }
  target { schema: "./pages.schema.json"; }
}
```

Several files merge: schemas as [JSON](schema.md), trees
[by ID](tree.md#merging).

A single file list can stand alone, its braces and colon dropped, as the first
two lines do; [`@export`](export.md) has the same form.

---

**Related:**

- [Sheet](sheet.md)
- [Schema](schema.md)
- [Tree](tree.md)
