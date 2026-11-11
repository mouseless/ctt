# bake

Baked Rule Sheets (`.bake`): a CSS-like transformation language for code
generator conventions. A run imports a source tree, shaped by its schema, and
rules extend it, putting marks, child nodes and cross-links on its nodes. Map
and target rules then build a target tree from it. Selectors pick nodes, as CSS
picks elements, and declarations give their attributes values.

The implementation, in Crystal, applies sheets to JSON trees and exports JSON.
A run starts from one entry sheet, `main.bake` by default, which requires the
others, imports the source tree and says what to export:

`main.bake`:

```css
@require "./rules/*";

@import source {
  schema: "./source.schema.json";
  tree: "./source.json";
}

@export source {
  :root { file: ".baked/model.baked.json"; }
}
```

`rules/domain.bake`:

```css
@source schema {
  type { entity: mark; }
  method { dangerous: mark; }
}

@source {
  /* everything persisted is an entity */
  type#customer, type#order { entity: auto; }

  /* deleting an entity can't be undone */
  type.entity method#delete { dangerous: auto; }
}
```

```text
$ bake
wrote .baked/model.baked.json
$ bake inspect source 'method#delete::dangerous'
method Customer.Delete
+ dangerous
    M±B+0000 +++ type.entity method#delete -> rules/domain.bake:11:3
                 i deleting an entity can't be undone
method Order.Delete
+ dangerous
    M±B+0000 +++ type.entity method#delete -> rules/domain.bake:11:3
                 i deleting an entity can't be undone
```

`bake --help` lists every option, and `bake help` the docs, carried in the
binary.

## Documentation

- [docs/language/](docs/language/README.md): the language, by topic
- [docs/bake.ebnf](docs/bake.ebnf): the grammar, W3C EBNF
- [docs/examples.md](docs/examples.md): real baked features as sheets
- [docs/cli.md](docs/cli.md): running `bake`: `run`, `check` and `inspect`
- [docs/inspect.md](docs/inspect.md): reading what `bake inspect` answers
- [docs/plugins.md](docs/plugins.md): how a plugin serves functions
- [docs/architecture.md](docs/architecture.md): how it's built

## Development

```sh
make build                         # builds cli/bin/bake
make test                          # the specs, the /specs corpus included
cli/bin/bake                       # bakes main.bake in the current folder
cli/bin/bake app run               # or app/main.bake
make run                           # a menu of sample/ runs
```

## License

Copyright (C) 2026 Mouseless - GC Brains. [AGPL-3.0-only](LICENSE).

Running bake in a build puts no obligations on your project, and what it
generates is yours. The license applies when you change bake: share your
changes, including when users reach your changed bake over a network.

The sheet syntax is modelled on CSS, as the W3C's CSS specifications define
it; bake includes none of their text or code.
