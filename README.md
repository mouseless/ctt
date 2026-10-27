# bake

Baked Rule Sheets (`.bake`): a CSS-like language for code generator conventions.
Selectors pick domain members and the components rendering them; declarations
add, edit or remove annotations, relations, slots and components.

The implementation, in Crystal, applies sheets to a JSON domain model and emits
one `.page.json` per page:

```sh
make build
cli/bin/bake rules/ --model model.json --out out/
make run          # bakes sample/
```

## Documentation

- [docs/specs.md](docs/specs.md): the language
- [docs/bake.ebnf](docs/bake.ebnf): the grammar, W3C EBNF
- [docs/architecture.md](docs/architecture.md): how it's built
