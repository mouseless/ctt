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

- `schema: "…";` and `model: "…", "…";` each take files, or every file a glob
  matches, in path order. Several merge: schemas as JSON ([Schema](schema.md)),
  models by id ([Model](model.md#merging)).
- The model is a prelude, `@import source { … }`, or an inner block,
  `@import { source { … } target { … } }`. One file list may stand alone, its
  braces and colon dropped: `@import target schema "./pages.schema.json";`
  ([Sheet](sheet.md#forms)).
- What's written in place instead, a schema or a model, goes in
  `@source schema`, `@source model` and their target twins.

## Paths

```css
@import source model "./model.json";      /* next to this sheet */
@import source model "./modules/*.json";  /* every file in modules/ */
@import source model "./modules/**";      /* every file below modules/ */
@import source schema "@acme/model.json"; /* from a search path */
```

- A path starting with `./`, `../` or `/` is relative to the importing sheet, or
  absolute; any other is looked up in the search paths (`--lib`, then
  `BAKE_LIB`; see [cli.md](../cli.md)), in order. `@require` finds sheets the
  same way.
- A path naming no file is a build error; a glob matching nothing imports
  nothing.
