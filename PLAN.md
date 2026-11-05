# Plan

The item in progress, from the language maturization milestone of
[ROADMAP.md](ROADMAP.md).

**Pick up here:** the baked coverage gaps, from G10 on
([evals/baked-coverage/](evals/baked-coverage/README.md#gaps)).

## bake: Annotation and Relation Gaps

Settle in [docs/language/](docs/language/README.md) what the coverage check
found for them, so every domain and REST rule of
[evals/baked-coverage/](evals/baked-coverage/README.md) can be written to run.
Built-in functions must be enough, but for REST-specific ones (a route,
route-part edits), which are baked's plugin functions (decided 2026-11-03);
plugin functions come after the heavy probe.

- the gaps (G2 to G16; G7, G8, G9 and G12 settled in
  [docs/language/](docs/language/README.md)) and questions (Q5, Q6; Q3 and Q4
  settled) in its [README](evals/baked-coverage/README.md#gaps), ordered there
  by how many waiting rules each holds back
- enum types for annotation properties (`variant: primary | danger | text;`): a
  bare keyword from the list is then a value, checked against it, so a typo
  still fails
- the open spec questions:
  - Suffix options can't read a custom property, as name options do
    (`#(var(--command-names))`): a field filter's value isn't an expression, so
    `[name$="Scoped"]` stays a literal an app overrides by its own rule.
  - Naming in navigation: kebab-case like everything else, so a future `-`
    operator would need spaces around it, and lookup would match
    case-insensitively without dashes (`url` finds `URL`). To confirm.
