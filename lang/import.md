# Import

`@import` brings a tree's files, its schema and its data, read as JSON.
[Schema](schema.md) and [Tree](tree.md) show how to write them in place
instead:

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
──┬─ <file-kind> ── <files> ── <file-end> ──────────────────────────┬──▶
  ╰─ { ──┬─────────────────────────────────────────────────┬── } ───╯
         ╰─┬── <file-kind> ── : ── <files> ── <file-end> ──┤
           ▲                                               ▼
           ╰───────────────────────────────────────────────╯

<file-kind> =
──┬─ schema ─┬──▶
  ╰─ tree ───╯

<files> =
──┬── <path> ──┬──▶
  ▲            ▼
  ╰───── , ────╯
```

| Nonterminal  | Defined in                      |
| ------------ | ------------------------------- |
| `<path>`     | [Sheet](sheet.md#paths)         |
| `<file-end>` | [Placing files](#placing-files) |

```css
@import source schema "./source.schema.json";
@import source tree "./source.json", "./modules/*.json";

@import target {
  schema: "./target.schema.json";
  tree: "./pages.json";
}

@import {
  source { schema: "./source.schema.json"; }
  target { schema: "./target.schema.json"; }
}
```

Several files merge: schemas [by key](schema.md), trees
[by ID](tree.md#merging).

A ref to a [generated ID](tree.md#generated-id) names a node of its own file,
since only that file's places give the ID. It's
[dropped](errors.md#dangling-ref) when the file lacks it.

A ref to a [given ID](tree.md#given-id) may name a node of any file. It's
checked once every file has merged, and dropped only if no file holds its node.

When a placed file holds that ID too, its own node is taken if the ref can hold
its type. Otherwise the ref names the node outside.

A single file list can stand alone without its braces and colon. The first two
lines do that, and [`@export`](export.md) has the same form.

## Placing files

A tree import's block places each file it reads, instead of reading it as a
whole tree:

- `content()` is the file's JSON
- `match(n)` is what the pattern's nth wildcard (`*` or `**`) matched in its
  path, counting from 1

```text
<file-end> =
──┬─ ; ───────────┬──▶
  ╰─ <placement> ─╯

<placement> =
{ ──┬───────────────────────────────┬── } ──▶
    ╰─┬── NAME ── : ── <placed> ──┬─╯
      ▲                           ▼
      ╰───────────────────────────╯

<placed> =
──┬───────────┬──┬─ content ── ( ── ) ── ; ─┬──▶
  ╰─ <match> ─╯  ╰─ <placement> ────────────╯

<match> =
match ── ( ── NUMBER ── ) ──▶
```

```css
@import source tree "./locale.*.json" {
  locales: match(1) {
    texts: content();
  }
}
```

```text
locale.en.json   { "Order Line": "Order line" }
locale.fr.json   { "Order Line": "Ligne de commande" }
```

```json
{
  "locales": {
    "en": { "texts": { "Order Line": "Order line" } },
    "fr": { "texts": { "Order Line": "Ligne de commande" } }
  }
}
```

`match(n)` keys an entry of a [hash](collection.md#hash) or of a list of child
nodes. A block fills the entry, or `content()` gives it. A child node's key is
its ID, so its node type must [declare one](errors.md#generated-id).

Without `match(n)`, a block fills a single child node at any depth, as in
`x: { y: { z: content(); } }`. `content()` alone fills the attribute itself.

A `**` match holds its `/`, as in `eu/tr`, as a key that's an
[ID](tree.md#ref-id) may. A wildcard the pattern lacks is an
[error](errors.md#missing-wildcard), such as `match(2)` with the pattern above.

Each level keys by its own wildcard, as the schema nests:

```css
@import source tree "./pages/**/*.page.json" {   /* pages/shop/users.page.json */
  folders: match(1) {
    pages: match(2) content();                    /* page shop/users */
  }
}
```

The block builds nothing. It shapes each file into the tree's JSON, which merges
[by ID](tree.md#merging) with the rest. Files that land on one key merge too.

The block holds only `content()`, `match()` and blocks. Any other value, even a
literal, is a [syntax error](errors.md#syntax-error). So is a block after a
schema import.

A placed file is read as a tree of its own first. Where it lands, a
[given ID](tree.md#given-id) stays as it is. A generated one is worked out again
from the new place. Either way, the node's ref ID now starts at that place, and
the file's refs follow their nodes.

---

**Related:**

- [Sheet](sheet.md)
- [Schema](schema.md)
- [Tree](tree.md)
