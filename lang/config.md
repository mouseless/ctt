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
  ├─────────── none ────────────┤
  ├──── var ( CUSTOM-NAME ) ────┤
  ╰─────────── JSON ────────────╯
```

| Nonterminal | Defined in                           |
| ----------- | ------------------------------------ |
| `<item>`    | [Declaration](declaration.md#values) |
| `<literal>` | [Attribute](attribute.md#values)     |

Every setting takes a string, checked with the rules as a declaration's value
is: bare text is [`unquoted-text`](errors.md#unquoted-text), and another type a
[`type-mismatch`](errors.md#type-mismatch). A setting takes one value, so a
second one, `out-dir: "out" "again"`, is a [syntax error](errors.md#syntax-error).

A custom attribute takes any literal, a list of them, hash entries, each a text
and its value, or JSON, braces or brackets, for a `json`-typed attribute to read
through [`var()`](functions/var.md). `empty` is an empty list, `none` clears it,
and `var()` takes another custom attribute's value.

```css
@config {
  source-id: "name";
  target-id: "id";
  out-dir: "./out";
  --initializer-names: "With" !default;   /* unless a sheet set it already */
  --hidden-names: empty !default;         /* an empty list */
  --page-titles: "orders" "Orders";       /* a hash entry */
  --sample-data: [1, 2, 3];               /* only for a json attribute, via var() */
  --default-names: var(--initializer-names);   /* another one's value */
  --hidden-names: none;                   /* clears it */
}
```

Bare text is [`unquoted-text`](errors.md#unquoted-text), as anywhere, and
anything else a [syntax error](errors.md#syntax-error): `@config` has no node,
so a call reading one belongs in a rule's custom attribute:

```css
@config {
  --title: orders;            /* unquoted-text */
  --owner: attr(name);        /* syntax-error: no node to read */
}

class { --owner: attr(name); }   /* the class's name */
```

| Setting            | Default            | Explained in                |
| ------------------ | ------------------ | --------------------------- |
| `source-id`,       | `"id"`             | [Tree](tree.md#id)          |
| `target-id`        |                    |                             |
| `out-dir`          | `"./.ctt"`, next   | [Export](export.md#paths)   |
|                    | to the entry sheet |                             |
| `--name`, a custom | none               | [Function](functions/var.md) |
| property           |                    |                             |

A setting's last value in require order wins; one given `!default` is set only
if no sheet has set it yet, as in Sass, so a package marks its defaults and an
app's `@config` overrides them, wherever it stands
([Function](functions/var.md)):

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
