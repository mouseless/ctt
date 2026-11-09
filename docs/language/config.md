# Config

> [!WARNING]
>
> Not built yet: custom properties.

`@config` holds a run's settings and its custom properties, in any sheet, as
declarations. Each setting is explained where it belongs; this page gathers them
all. `CUSTOM-NAME` is a custom property's [name](sheet.md#names), `--` first:

```text
<config> =
@config ── { ──┬──────────────────────┬── } ──▶
               ╰─┬── <setting> ── ; ──┤
                 ▲                    ▼
                 ╰────────────────────╯

<setting> =
──┬─ <setting-name> ── : ── STRING ────────────┬──┬──────────────┬──▶
  ╰─ CUSTOM-NAME ── : ── <custom-values> ──────╯  ╰─ !default ───╯

<setting-name> =
──┬─ source-id ────────┬──▶
  ├─ target-id ────────┤
  ├─ source-locale ────┤
  ├─ target-locale ────┤
  ├─ default-language ─┤
  ╰─ out-dir ──────────╯

<custom-values> =
──┬──┬─ <literal> ─┬──┬──▶
  ▲  ╰─ JSON ──────╯  ▼
  ╰──────── , ────────╯
```

| Nonterminal | Defined in                       |
| ----------- | -------------------------------- |
| `<literal>` | [Attribute](attribute.md#values) |

Every setting takes a string. A custom property takes any literal, a list of
them, or JSON, braces or brackets, for a `json`-typed attribute to read through
[`var()`](function.md#var).

```css
@config {
  source-id: "name";
  target-id: "id";
  source-locale: "locale";
  target-locale: "locale";
  default-language: "en" !default;   /* unless a sheet set it already */
  out-dir: "./out";
  --initializer-names: "With" !default;
  --sample-data: [1, 2, 3];          /* only for a json attribute, via var() */
}
```

| Setting                          | Default                               | Explained in                   |
| -------------------------------- | ------------------------------------- | ------------------------------ |
| `source-id`, `target-id`         | `"id"`                                | [Tree](tree.md#id)             |
| `source-locale`, `target-locale` | `"locale"`                            | [Function](function.md#locale) |
| `default-language`               | `"en"`                                | [Function](function.md#locale) |
| `out-dir`                        | `"./.baked"`, next to the entry sheet | [Export](export.md#paths)      |
| `--name`, a custom property      | none                                  | [Function](function.md#var)    |

A setting's last value in require order wins; one given `!default` is set only
if no sheet has set it yet, as in Sass, so a package marks its defaults and an
app's `@config` overrides them, wherever it stands
([Function](function.md#var)). An unknown setting is a
[build error](errors.md#unknown-name), with a "did you mean" hint.

---

**Related:**

- [Sheet](sheet.md)
- [Function](function.md)
- [Tree](tree.md)
- [Export](export.md)
- [Errors](errors.md)
