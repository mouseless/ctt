# Import

`@import` brings a model's files: its schema and its data. Both go to a JSON
parser, never the sheet parser.

```css
@import source {
  schema: "./model.schema.json";
  model: "./model.json", "./modules/*.json";
}

@import target schema "./pages.schema.json";
```

- `schema: "...";` and `model: "...", "...";` each take files, found as
  [Sheet](sheet.md#paths) says, a glob taking every file it matches. Several
  merge: schemas as JSON ([Schema](schema.md)), models by id
  ([Model](model.md#merging)).
- The model is a prelude, `@import source { ... }`, or an inner block,
  `@import { source { ... } target { ... } }`. One file list may stand alone,
  its braces and colon dropped: `@import target schema "./pages.schema.json";`.
  No other at-rule has a one-line form.
- What's written in place instead, a schema or a model, goes in
  `@source schema`, `@source model` and their target twins.
