# Config

> [!WARNING]
>
> Not built yet: `!default` on a setting or a custom attribute, and a custom
> attribute's JSON value.

`@config` holds a run's settings and its custom attributes, in any sheet, as
declarations. Each setting is explained where it belongs; this page gathers them
all. `CUSTOM-NAME` is a custom attribute's [name](sheet.md#names), `--` first:

```text
<config> =
@config ── { ──┬──────────────────────┬── } ──▶
               ╰─┬── <setting> ── ; ──┤
                 ▲                    ▼
                 ╰────────────────────╯

<setting> =
──┬─ NAME ── : ── <item> ──────────────────────┬──┬──────────────┬──▶
  ╰─ CUSTOM-NAME ── : ── <custom-values> ──────╯  ╰─ !default ───╯

<custom-values> =
──┬─┬── <literal> ────────────┬─┬──▶
  │ ▲                         ▼ │
  │ ╰─────────── , ───────────╯ │
  ├─┬── STRING ── <literal> ──┬─┤
  │ ▲                         ▼ │
  │ ╰─────────── , ───────────╯ │
  ├─────────── empty ───────────┤
  ╰─────────── JSON ────────────╯
```

| Nonterminal | Defined in                           |
| ----------- | ------------------------------------ |
| `<item>`    | [Declaration](declaration.md#values) |
| `<literal>` | [Attribute](attribute.md#values)     |

Every setting takes a string, checked with the rules as a declaration's value
is: bare text is [`unquoted-text`](errors.md#unquoted-text), and another type a
[`type-mismatch`](errors.md#type-mismatch).

A custom attribute takes any literal, a list of them, hash entries, each a text
and its value, or JSON, braces or brackets, for a `json`-typed attribute to read
through [`var()`](function.md#var); `empty` is an empty list.

```css
@config {
  source-id: "name";
  target-id: "id";
  out-dir: "./out";
  --initializer-names: "With" !default;   /* unless a sheet set it already */
  --hidden-names: empty !default;         /* an empty list */
  --page-titles: "orders" "Orders";       /* a hash entry */
  --sample-data: [1, 2, 3];               /* only for a json attribute, via var() */
}
```

| Setting            | Default            | Explained in                |
| ------------------ | ------------------ | --------------------------- |
| `source-id`,       | `"id"`             | [Tree](tree.md#id)          |
| `target-id`        |                    |                             |
| `out-dir`          | `"./.ctt"`, next   | [Export](export.md#paths)   |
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
