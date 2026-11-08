# Import

`@import` brings a tree's files: its schema and its data. Both go to a JSON
parser, never the sheet parser.

```css
@import source {
  schema: "./model.schema.json";
  tree: "./model.json", "./modules/*.json";
}

@import target schema "./pages.schema.json";
```

- `schema: "...";` and `tree: "...", "...";` each take files, found as
  [Sheet](sheet.md#paths) says, a glob taking every file it matches. Several
  merge: schemas as JSON ([Schema](schema.md)), trees by id
  ([Tree](tree.md#merging)).
- The tree is a prelude, `@import source { ... }`, or an inner block,
  `@import { source { ... } target { ... } }`. One file list may stand alone,
  its braces and colon dropped: `@import target schema "./pages.schema.json";`.
  No other at-rule has a one-line form.
- What's written in place instead, a schema or a tree, goes in
  `@source schema`, `@source tree` and their target twins.
