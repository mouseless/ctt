# bake

Baked Rule Sheets (`.bake`): a CSS-like language for code generator conventions.
Selectors pick domain members and the components rendering them; declarations
add, edit or remove annotations, relations, slots and components.

The implementation, in Crystal, applies sheets to a JSON model and exports JSON:
the model with its annotations, or one `.page.json` per page. A run starts from
one entry sheet, `main.bake` by default, which imports the others and defines
the model, its metamodel and what to export:

```sh
make build
cli/bin/bake                   # bakes main.bake in the current folder
cli/bin/bake app/main.bake     # or the entry sheet given
make run                       # a menu of sample/ runs: bake, why, why-not, why-not-every-miss, why-property, why-not-property, error, warning
make run SHOW=why COLOR=never  # or one directly
```

## Documentation

- [docs/specs.md](docs/specs.md): the language
- [docs/bake.ebnf](docs/bake.ebnf): the grammar, W3C EBNF
- [docs/cli.md](docs/cli.md): running `bake`: `run`, `check` and `inspect`
- [docs/architecture.md](docs/architecture.md): how it's built

## License

Copyright (C) 2026 Mouseless - GC Brains. [AGPL-3.0-only](LICENSE).

Running bake in a build puts no obligations on your project, and what it
generates is yours. The license applies when you change bake: share your
changes, including when users reach your changed bake over a network.
