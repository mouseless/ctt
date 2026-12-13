# Unbuilt

Each fails `not-supported`, unchecked past the first; write it commented out
under `// waits for: ...`.

## Names and schema

- Schema file `$` types but `$Mark`, `$Ref`, `$Rel`, `$Node`, `$Any`.
- Inline JSON Schema; nested node types, `data-table--column`.
- Merging imported schemas by key, a child node key by key.
- An error's line and column inside a schema or tree file.

## Selectors

`:target-is()`, `:target-not()`.

## Declarations and functions

`@error "text";`.

## Exports

`@export source schema "x.json";`; `@export target tree { ... }`.
