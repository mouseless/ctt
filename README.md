# bake

Baked Rule Sheets (`.bake`): a CSS-like language for code generator conventions.
Selectors pick members of a domain model and the components that render them;
declarations add, edit or remove annotations, relations, slots and components.

This repo holds the language specification and a reference implementation in
Crystal, which applies a sheet to a domain model given as JSON:

```sh
make build
bin/bake sheet.bake model.json
```

## Documentation

- [docs/specs.md](docs/specs.md) — the language specification.
- [docs/bake.ebnf](docs/bake.ebnf) — the grammar, in W3C EBNF.
- [docs/architecture.md](docs/architecture.md) — how the implementation is
  built.
