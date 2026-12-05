# Config

> [!WARNING]
>
> Not built yet: a custom attribute's JSON value.

Any sheet may hold an `@config` with a run's settings and custom attributes.
This page gathers the settings that other pages explain. `CUSTOM-NAME` is a
custom attribute's [name](sheet.md#names), which starts with `--`:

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

Every setting takes a string. It's checked with the rules, as a declaration's
value is:

- bare text is [`unquoted-text`](errors.md#unquoted-text)
- another type is a [`type-mismatch`](errors.md#type-mismatch)

A setting takes one value. A second one is a
[syntax error](errors.md#syntax-error), as in `out-dir: "out" "again"`.

A custom attribute takes one of these:

- a literal, or a list of them
- hash entries: each is a text and its value
- JSON in braces or brackets, for a `json`-typed attribute to read through
  [`var()`](functions/var.md)

`empty` gives an empty list. `none` clears it. `var()` takes another custom
attribute's value.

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

Bare text is [`unquoted-text`](errors.md#unquoted-text) here too. Anything
else is a [syntax error](errors.md#syntax-error). `@config` has no node, so a
call that reads one belongs in a rule's custom attribute:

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

A setting's last value in require order wins. One given `!default` is set only
if no sheet has set it yet, as in Sass. So a package marks its defaults, and an
app's `@config` overrides them wherever it stands. A rule's
[`!default`](declaration.md#default) reads in run order instead:

```css
@config { out-dir: "./build" !default; }   /* a package's default */
@config { out-dir: "./out"; }              /* the app's wins wherever it stands */
```

An unknown setting is a [build error](errors.md#unknown-name). When its name is
close to a setting's, the error gives a "did you mean" hint.

---

**Related:**

- [Sheet](sheet.md)
- [Function](function.md)
- [Tree](tree.md)
- [Export](export.md)
- [Errors](errors.md)
