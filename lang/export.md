# Export

> [!WARNING]
>
> Not built yet, on either tree: a schema's export.

`@export` writes a tree's schema and data, mirroring [`@import`](import.md). It
writes a schema to a path or with options. It writes a tree to a path, or by
rules that give its nodes a `file`:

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

As in `@import`, a single entry can stand alone without its braces and colon.
The first lines do that.

Each `@export` is an export of its own, even of a tree another one exports.
When two write the same file, the one read last overrides the earlier. A
required sheet is read where its `@require` stands.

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

Every export path is relative to [`@config`](config.md)'s `out-dir`. Unless
set, that's `./.ctt` next to the entry sheet. A set `out-dir` is relative to the
sheet that sets it.

The path [names a file inside it](errors.md#invalid-export-path), unlike an
[import's](sheet.md#paths). So it takes no `.`, `..` or empty part, no leading
or trailing `/`, and no glob:

```css
@config { out-dir: "./out"; }

@export source tree "source.json";       /* ./out/source.json */
@export target tree "../pages.json";     /* error: invalid-export-path */
```

## Schema

A schema export writes the tree's schema as one JSON Schema file. It merges
what the tree imports and writes in place with what the sheets add. It's written
as a [schema file](schema.md#json-schema) is, so importing it back gives the
same schema. A path alone writes it all, and a block takes options:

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
know them:

- a mark as its value's type
- a ref or relation as a string: its far end's ref ID
- a node of any type as an object
- any value as `{}`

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
([Tree](tree.md#generated-id)). So the refs it writes find their nodes when the
file is read back.

With rules, each rule writes every node it matches, with everything below it.
On the target, its selectors read each node's
[attached source](tree.md#target-tree), as map and target rules do. Its values
read [custom attributes](functions/var.md) as the build set them:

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

An export rule picks what to write and builds nothing. It nests and takes `&`
as any [rule](rule.md) does, but it gives `file` alone. Another declaration is
[`unknown-name`](errors.md#unknown-name). An error rule, `!allow-` or an order
is a [syntax error](errors.md#syntax-error).

Nothing cascades here: each rule writes its own files. A node two rules match
goes to both:

```css
@export target tree {
  page {
    file: concat("pages/", attr(id), ".json");
    &.draft { file: concat("drafts/", attr(id), ".json"); }   /* a draft goes to both */
    title: "Orders";                                          /* unknown-name */
  }
}
```

The paths a rule builds are checked as the run ends, before any file is
written. A matched node whose `file` gives none fails the run, as does a path
that [names no file inside `out-dir`](errors.md#invalid-export-path).

So do two nodes of one export on one path
([`export-file-clash`](errors.md#export-file-clash)):

```css
@export target tree {
  page { file: concat("pages/", attr(dir), "/", attr(id), ".json"); }   /* 'pages//Orders.json' with no dir */
  component { file: "components.json"; }                               /* export-file-clash */
}
```

### File

A node writes its attributes. An attribute (`::x`) writes what it holds,
without its key:

- a list as an array
- a [plus list](collection.md#plus-list) as an array, or its item itself when it
  has exactly one that isn't an array
- a [hash](collection.md#hash) as an object
- a value as itself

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

A node in a `node`, family or union attribute carries its type, PascalCased.
Nothing else says what the attribute holds. A node whose attribute names its
type carries none:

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
