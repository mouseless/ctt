# Export

> [!WARNING]
>
> Not built yet: the target's exports, skipped with a warning, the source
> schema's export, and a tree's export rules (`file`).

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
@export source schema "source.schema.json";
@export source tree {
  :root { file: "source.json"; }
}

@export target {
  schema: "target.schema.json";
  tree {
    page {
      file: concat("pages/", attr(dir), "/", kebab(attr(id)), ".page.json");
    }
  }
}
```

As in `@import`, a single entry can stand alone, its braces and colon dropped,
as the first lines do.

Each `@export` is an export of its own, even of a tree another one exports.
When two write the same file, the one read last, a required sheet where its
`@require` stands, overrides the earlier.

> [!IMPORTANT]
>
> Any sheet can export, and a run with no `@export` writes nothing.

## Paths

```text
<out-path> =
"──┬─ FILE-NAME ─┬──"──▶
   ▲             ▼
   ╰───── / ─────╯
```

Every export path is relative to [`@config`](config.md)'s `out-dir`, `./.ctt`
next to the entry sheet unless set, relative to the sheet that sets it, and
[names a file inside it](errors.md#invalid-export-path): no `.`, `..` or empty
part, no leading or trailing `/`, no glob, unlike an [import's](sheet.md#paths):

```css
@config { out-dir: "./out"; }

@export source tree "source.json";       /* ./out/source.json */
@export target tree "../pages.json";     /* error: invalid-export-path */
```

## Schema

A schema export writes the tree's schema as one JSON Schema file: what it
imports and writes in place, merged, with what the sheets add. It's written as
a [schema file](schema.md#json-schema) is, so importing it back gives the same
schema. A path alone writes it all; a block takes options:

| Attribute | Value             | Unless set  |
| --------- | ----------------- | ----------- |
| `file`    | a path            | not written |
| `dialect` | `native`, `plain` | `native`    |

```css
@export target schema {
  file: "target.schema.json";
  dialect: plain;
}
```

`dialect: plain` writes the `$` types as plain JSON Schema, for tools that don't
know them: a mark as its value's type, a ref or relation as a string, its far
end's ref ID, a node of any type as an object, and any value as `{}`:

```json
"entity": { "type": "boolean" },
"sortBy": { "type": "string" },
"locates": { "type": "string" },
"extras": { "type": "array", "items": { "type": "object" } },
"value": {}
```

## Tree

A tree export with a path writes the whole tree to that file:

```css
@export target tree "pages.json";
```

Its generated IDs come from the nodes' places in the file, not in the run
([Tree](tree.md#generated-id)), so the refs it writes find their nodes when it's
read back.

With rules, each rule writes every node it matches, with everything below it. On
the target, its selectors read each node's
[attached source](tree.md#target-tree), as map and target rules do, and its
values read [custom attributes](function.md#var) as the build set them:

```css
@target {
  page { --page-name: kebab(attr(id)); }
}

@export target tree {
  page { file: concat("pages/", var(--page-name), ".json"); }
}
```

A rule's options:

| Attribute | Value  | Unless set  |
| --------- | ------ | ----------- |
| `file`    | a path | not written |

### File

A node writes its attributes, and an attribute, `::x`, what it holds, its key
left out: a list as an array, a [hash](collection.md#hash) as an object, a
value as itself:

```css
@export source tree {
  :root { file: "source.json"; }                                       /* { "classes": [ ... ] } */
  :root::classes { file: "classes.json"; }                             /* [ ... ] */
}

@export target tree {
  page { file: concat("pages/", attr(id), ".json"); }                  /* a file per page */
  locale::texts { file: concat("locale.", var(--locale), ".json"); }   /* { "Order Line": ... } */
}
```

### Type key

A node in a `node`, `any` or family attribute carries its type, PascalCased, as
nothing else says what it holds; a node whose attribute names its type carries
none:

```json
{ "component": { "$type": "DataTable", "rows": 10 } }
```

A schema export makes each family member require its type key, so a family's
`oneOf` never matches two members:

```json
"Text": {
  "properties": { "$type": { "const": "Text" }, "value": { "type": "string" } },
  "required": ["$type", "value"]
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
