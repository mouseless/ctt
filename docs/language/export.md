# Export

> [!WARNING]
>
> Not built yet: the target tree's export, and schema exports.

`@export` writes a tree's schema and data, mirroring [`@import`](import.md): a
schema to a path or with options, and a tree to a path or by rules giving its
nodes a `file`:

```text
<export> =
@export ──┬─ <tree-name> ── <exports> ────────────────────┬──▶
          ╰─ { ──┬────────────────────────────────┬── } ──╯
                 ╰─┬── <tree-name> ── <exports> ──┤
                   ▲                              ▼
                   ╰──────────────────────────────╯

<exports> =
──┬─ <file-kind> ── <out-path> ── ; ──────┬──▶
  ├─ schema ── <options> ─────────────────┤
  ├─ tree ── <tree-rules> ────────────────┤
  ╰─ { ──┬──────────────────────┬── } ────╯
         ╰─┬── <export-entry> ──┤
           ▲                    ▼
           ╰────────────────────╯

<export-entry> =
──┬─ <file-kind> ── : ── <out-path> ── ; ─┬──▶
  ├─ schema ── <options> ─────────────────┤
  ╰─ tree ── <tree-rules> ────────────────╯

<options> =
{ ──┬─────────────────────┬── } ──▶
    ╰─┬── <declaration> ──┤
      ▲                   ▼
      ╰───────────────────╯

<tree-rules> =
{ ──┬──────────────┬── } ──▶
    ╰─┬── <rule> ──┤
      ▲            ▼
      ╰────────────╯
```

| Nonterminal     | Defined in                    |
| --------------- | ----------------------------- |
| `<tree-name>`   | [Import](import.md)           |
| `<file-kind>`   | [Import](import.md)           |
| `<out-path>`    | [Paths](#paths)               |
| `<rule>`        | [Rule](rule.md)               |
| `<declaration>` | [Declaration](declaration.md) |

```css
@export source schema "model.schema.json";
@export source tree {
  :root::types { file: "model.json"; }
}

@export target {
  schema: "pages.schema.json";
  tree {
    page {
      file: concat("pages/", attr(dir), "/", kebab(attr(id)), ".page.json");
    }
    locale > language {
      file: concat("locale.", attr(id), ".json");   /* gap: no source */
    }
  }
}
```

As in `@import`, a single entry can stand alone, its braces and colon dropped,
as the first lines do.

Each `@export` is an export of its own, even of a tree another one exports.
When two write the same file, the last one, in require order then by line,
overrides the earlier.

> [!IMPORTANT]
>
> Any sheet can export, and a run with no `@export` builds nothing,
> `bake inspect` aside.

> [!NOTE]
>
> **Gap: Sourceless target nodes.** Export rules read a target node's attached
> source, but the target locale's languages, built by
> [`localize()`](function.md#localize), have none, so `attr(id)` can't name
> their files yet.

## Paths

```text
<out-path> =
"──┬─ FILE-NAME ─┬──"──▶
   ▲             ▼
   ╰───── / ─────╯
```

Every export path is relative to [`@config`](config.md)'s `out-dir`, `./.baked`
next to the entry sheet unless set, and [stays inside
it](errors.md#invalid-export-path): no `.`, `..`, leading `/` or glob, unlike an
[import's](sheet.md#paths):

```css
@config { out-dir: "./out"; }

@export source tree "model.json";        /* ./out/model.json */
@export target tree "../pages.json";     /* error: invalid-export-path */
```

## Schema

A schema export writes the tree's schema as one JSON Schema file: what it
imports and writes in place, merged, with what the sheets add. It's written as
a [schema file](schema.md#json-schema) is, so importing it back gives the same
schema. A path alone writes it all; a block takes options:

| Attribute    | Value                                     | Unless set  |
| ------------ | ----------------------------------------- | ----------- |
| `file`       | a path                                    | not written |
| `attributes` | `primitive`, `mark`, `node`, `ref`, `rel` | all five    |
| `dialect`    | `native`, `plain`                         | `native`    |

```css
@export target schema {
  file: "pages.schema.json";
  attributes: exclude(rel);
  dialect: plain;
}
```

`dialect: plain` writes marks and refs as plain JSON Schema, a mark as its
value's type and a ref as a string, for tools that don't know the `$` types:

```json
"entity": { "type": "boolean" },
"sortBy": { "type": "string" }
```

## Tree

A tree export with a path writes the whole tree to that file:

```css
@export target tree "pages.json";
```

With rules, each rule writes every node it matches, with everything below it.
On the target, its filters read each node's
[attached source](tree.md#target-tree), as map and target rules do. A rule's
options:

| Attribute    | Value                                     | Unless set  |
| ------------ | ----------------------------------------- | ----------- |
| `file`       | a path                                    | not written |
| `attributes` | `primitive`, `mark`, `node`, `ref`, `rel` | all five    |
| `type-key`   | a key, `none`                             | `"$type"`   |

### File

A node writes its attributes, and an attribute, `::x`, itself under its key:

```css
@export source tree {
  :root::types { file: "model.json"; }                /* { "types": [ ... ] } */
}

@export target tree {
  page { file: concat("pages/", attr(id), ".json"); }   /* a file per page */
}
```

### Attributes

`attributes` says which kinds of attribute a node writes, and
[`exclude()`](function.md#exclude) takes kinds out:

```css
@export source tree {
  :root {
    file: "model.json";
    attributes: exclude(rel);    /* everything but relations */
  }
}
```

### Type key

A node in an `any` attribute carries its kind, PascalCased, as nothing else says
what it holds; a node whose attribute names its kind carries none:

```json
{ "component": { "$type": "DataTable", "rows": 10 } }
```

`type-key` renames that key, or turns it off with `none`:

```css
@export target tree {
  :root {
    file: "pages.json";
    type-key: "kind";
  }
}
```

---

**Related:**

- [Sheet](sheet.md)
- [Import](import.md)
- [Tree](tree.md)
- [Rule](rule.md)
- [Function](function.md)
- [Transformation](transformation.md)
