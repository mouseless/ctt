# Sheet

Not built yet: custom properties in `@config`.

A sheet is a `.bake` file. A run starts from one entry sheet, `main.bake` unless
the command line names another; sheets are its only input. Every statement is an
at-rule, as in CSS, at the top level only, in any order:

| At-rule                            | Holds                          | See                 |
| ---------------------------------- | ------------------------------ | ------------------- |
| `@require`                         | other sheets                   | below               |
| `@config`                          | settings and custom properties | below               |
| `@layer`                           | tiers and levels               | [Layer](layer.md)   |
| `@import`                          | a model's files                | [Import](import.md) |
| `@source schema`, `@target schema` | a schema, in place             | [Schema](schema.md) |
| `@source model`, `@target model`   | a model's data, in place       | [Model](model.md)   |
| `@source`, `@map`, `@target`       | rules                          | [Rule](rule.md)     |
| `@export`                          | files to write                 | [Export](export.md) |

## Forms

- `@import` and `@export` take the model as a prelude, `@import source { … }`,
  or as inner blocks, `@import { source { … } target { … } }`.
- `@source` and `@target` take `schema` and `model` only in the prelude: their
  body is rules.
- Only `@import` has a one-line form, its braces and colon dropped:
  `@import source schema "…";` is `@import source { schema: "…"; }`. Every other
  at-rule holds its body in braces.

## Requires

```css
@require "./base";          /* base.bake, next to this sheet */
@require "./theme/*";       /* every sheet in theme/, in path order */
@require "./theme/**";      /* every sheet below theme/, in path order */
@require "@acme/theme/**";  /* from a search path */
```

A require applies right where it stands, depth first, as Crystal's `require`
does:

```text
main.bake
├─ @require "./base"         base.bake applies here
│  └─ @require "./common"      common.bake, then the rest of base.bake
├─ @require "./theme/*"      theme/a.bake, then theme/b.bake
└─ @require "./base"         nothing: a sheet is read once, at its first require
```

- Paths are found as `@import`'s are ([Import](import.md#paths)); `.bake` may be
  written, but needn't be.
- Read once means require cycles end by themselves.
- Every sheet is read before any rule runs, so a schema is visible from every
  sheet, wherever it stands.

> [!NOTE]
>
> **Gap: Where at-rules stand.** Whether a required sheet may hold `@import`,
> `@source schema`, `@source model` and `@export`.

## Config

```css
@config {
  order { source: theme base; }                /* a setting */
  --base-namespace: "Baked.Playground";        /* a custom property */
  --initializer-names: "With" !default;
}
```

| Setting  | Default                                      | See                      |
| -------- | -------------------------------------------- | ------------------------ |
| `order`  | `main base` for `source`, `map` and `target` | [Layer](layer.md)        |
| `locale` | none                                         | [Model](model.md#locale) |

- A setting's last value in require order wins. An unknown setting is a build
  error, with a "did you mean" hint.
- A custom property, as in CSS, is any name starting with `--`, set to a literal
  or a comma-separated list of them, read with `var()` ([Rule](rule.md#values)).
  The last one set in require order wins.
- `!default` sets it only if no sheet has yet, as in Sass: a package's sheet
  marks its defaults so, and an app's `@config` overrides them wherever it
  stands.

## Names and comments

- Every name in a sheet is kebab-case, and finds a model name case-insensitively
  with its dashes dropped: `#customer` finds `Customer`, `#order-line` finds
  `OrderLine`. Every key bake writes is camelCase: `ui-route` writes `uiRoute`.
- Words come from CSS where it has one for the thing, otherwise from JavaScript,
  kebab-cased (`replaceAll` is `replace-all`). Bake names only what neither has.
- Comments are CSS's `/* ... */`, or `//` up to the line's end. A comment right
  before a rule becomes that rule's reason in diagnostics; consecutive `//`
  lines make one.
- In a sheet, `\` makes the next character part of a name, as in CSS:
  `#order\.line` finds `Order.Line`.
