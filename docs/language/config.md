# Config

> [!WARNING]
>
> Not built yet: custom properties, `target-id`, and `!default` on a setting.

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
──┬─ NAME ── : ── STRING ──────────────────────┬──┬──────────────┬──▶
  ╰─ CUSTOM-NAME ── : ── <custom-values> ──────╯  ╰─ !default ───╯

<custom-values> =
──┬─┬── <literal> ──┬─┬──▶
  │ ▲               ▼ │
  │ ╰────── , ──────╯ │
  ├────── empty ──────┤
  ╰────── JSON ───────╯
```

| Nonterminal | Defined in                       |
| ----------- | -------------------------------- |
| `<literal>` | [Attribute](attribute.md#values) |

Every setting takes a string. A custom property takes any literal, a list of
them, or JSON, braces or brackets, for a `json`-typed attribute to read through
[`var()`](function.md#var); `empty` is an empty list, for
[`add()`](function.md#add) to fill.

```css
@config {
  source-id: "name";
  target-id: "id";
  out-dir: "./out";
  --initializer-names: "With" !default;   /* unless a sheet set it already */
  --locale-keys: empty !default;
  --sample-data: [1, 2, 3];               /* only for a json attribute, via var() */
}
```

| Setting            | Default            | Explained in                |
| ------------------ | ------------------ | --------------------------- |
| `source-id`,       | `"id"`             | [Tree](tree.md#id)          |
| `target-id`        |                    |                             |
| `out-dir`          | `"./.baked"`, next | [Export](export.md#paths)   |
|                    | to the entry sheet |                             |
| `--name`, a custom | none               | [Function](function.md#var) |
| property           |                    |                             |

A setting's last value in require order wins; one given `!default` is set only
if no sheet has set it yet, as in Sass, so a package marks its defaults and an
app's `@config` overrides them, wherever it stands
([Function](function.md#var)):

```css
@config { out-dir: "./build" !default; }   /* a package's default */
@config { out-dir: "./out"; }              /* the app's: it wins, wherever it stands */
```

An unknown setting is a [build error](errors.md#unknown-name), with a "did you
mean" hint when a setting's name is close.

---

**Related:**

- [Sheet](sheet.md)
- [Function](function.md)
- [Tree](tree.md)
- [Export](export.md)
- [Errors](errors.md)
