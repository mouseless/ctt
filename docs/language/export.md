---
order: 14
---

# Export

> [!WARNING]
>
> Not built yet: the target tree's export.

`@export` says what a run writes, and where.

```css
@export {
  source {
    :root::types { file: "out/model.json"; }
  }
  target {
    page {
      file: concat("out/pages/", attr(dir), "/", kebab(attr(name)), ".page.json");
    }
    locale > language {
      file: concat("out/locale.", attr(id), ".json");
    }
  }
}
```

> [!IMPORTANT]
>
> Only the entry sheet exports: `@export` in a required sheet is a build error
> ([Sheet](sheet.md)), and a run with no `@export` does nothing.

- The tree is a prelude, `@export target { ... }`, or an inner block, as above;
  the body is rules, always in braces.
- Its rules set `file:`, a whole path, built with `concat()`. They read only the
  exported tree, never a target node's attached source.
- A file holds an object made of what the selector picked: a node writes its
  attributes, and an attribute (`::x`) itself under its key, so `:root::types`
  writes `{ "types": [ ... ] }`, the locale left out. A page or a language is
  its own file.
- `file` is inherited, as in CSS, so `:root { file: "out/model.json"; }` writes
  a whole tree to one file, and `file: none` leaves a subtree out.
- A node in an `any` attribute carries its kind, `"$type": "data-table"`, as
  nothing else says what it holds; a node whose attribute names its kind carries
  none. `type-key` renames that key, or turns it off with `none`, inherited as
  `file` is.
- Paths are relative to the entry sheet. A run does only what its exports need.

> [!NOTE]
>
> **Gap: Kind names in output.** `"$type": "data-table"` writes the kind
> kebab-cased, where node names used to be written PascalCase (`DataTable`).

> [!NOTE]
>
> **Gap: Schema export.** Writing a tree's schema out as a JSON Schema file,
> source or target, imported and written schemas merged: how `@export` names
> it, and how the `$` types and inline kinds are written.
