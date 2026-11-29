# Import

> [!WARNING]
>
> Not built yet: several imported schemas merging, the last one winning instead.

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

A ref to a [generated ID](tree.md#generated-id) names a node of its own file, as
only that file's places give the ID, and is [dropped](errors.md#dangling-ref)
when the file lacks it. A ref to a [given ID](tree.md#given-id) may name a node
of any file: it's checked once every file has merged, and dropped only if none
holds its node.

A single file list can stand alone, its braces and colon dropped, as the first
two lines do; [`@export`](export.md) has the same form.

## Placing files

A tree import's block places each file it reads, instead of reading it as a
whole tree: `content()` is the file's JSON, and `match(n)` what the pattern's
nth wildcard, `*` or `**`, matched in its path, counting from 1:

```text
<file-end> =
──┬─ ; ───────────┬──▶
  ╰─ <placement> ─╯

<placement> =
{ ──┬───────────────────────────────┬── } ──▶
    ╰─┬── NAME ── : ── <placed> ──┬─┤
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

`match(n)` keys an entry, of a [hash](collection.md#hash) or a list of child
nodes, which a block fills or `content()` gives; a child node's key is its ID,
so its node type [declares one](errors.md#generated-id). Without it, a block fills a
single child node, at any depth, `x: { y: { z: content(); } }`, and `content()`
the attribute itself. A `**` match holds its `/`, `eu/tr`, a key as an
[ID](tree.md#ref-id) may. A wildcard the pattern lacks, `match(2)` with the
pattern above, is an [error](errors.md#missing-wildcard).

Each level keys by its own wildcard, as the schema nests:

```css
@import source tree "./pages/**/*.page.json" {   /* pages/shop/users.page.json */
  folders: match(1) {
    pages: match(2) content();                    /* page shop/users */
  }
}
```

The block builds nothing: it shapes each file into the tree's JSON, which merges
[by ID](tree.md#merging) with the rest, files landing on one key too. It holds
only `content()`, `match()` and blocks; any other value, a literal too, is a
[syntax error](errors.md#syntax-error), as a block after a schema import is.

A placed file is read as a tree of its own first. Where it lands, a [given
ID](tree.md#given-id) stays as it is, and a generated one is worked out again
from the new place. Either way, the node's ref ID starts at that place now, and
the file's refs follow their nodes.

---

**Related:**

- [Sheet](sheet.md)
- [Schema](schema.md)
- [Tree](tree.md)
