# bake

Baked Rule Sheets (`.bake`): a CSS-like transformation language for code
generator conventions. A run works in two phases. It enriches an input model,
putting annotations and relations on its members, and it composes an output tree
from them, placing nodes in slots. Selectors pick members and nodes, as CSS
picks elements; declarations add, edit or remove what each phase places.

The implementation, in Crystal, applies sheets to a JSON model and exports JSON:
the enriched model, or one `.page.json` per page. A run starts from one entry
sheet, `main.bake` by default, which imports the others and defines the model,
its metamodel and what to export:

`main.bake`:

```css
define metamodel { src: "./model.schema.json"; }
define model { src: "./model.json"; }

export {
  model: ".baked/model.baked.json";
}

import "./rules/*";
```

`rules/domain.bake`:

```css
define annotation {
  entity { target: type; }
  dangerous { target: method; }
}

annotations {
  /* everything persisted is an entity */
  type#customer, type#order { add: entity; }

  /* deleting an entity can't be undone */
  type.entity method#delete { add: dangerous; }
}
```

```text
$ bake
wrote .baked/model.baked.json
$ bake inspect annotations 'method#delete::dangerous'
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
