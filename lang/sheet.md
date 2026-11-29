# Sheet

A sheet is a `.ctts` file. A run starts from one entry sheet, `main.ctts` unless
the command line names another, and reads every sheet it requires; sheets are
its only input. Each statement is an at-rule, at the top level, in any order:

```text
<sheet> =
──┬───────────────────┬──▶
  ╰─┬─┬─ <require> ─┬─┤
    ▲ ├─ <config> ──┤ ▼
    │ ├─ <layer> ───┤ │
    │ ├─ <import> ──┤ │
    │ ├─ <schema> ──┤ │
    │ ├─ <tree> ────┤ │
    │ ├─ <rules> ───┤ │
    │ ├─ <export> ──┤ │
    │ ╰─ <other> ───╯ │
    ╰─────────────────╯

<other> =
AT-KEYWORD ── PRELUDE ──┬─ ; ───────┬──▶
                        ╰─ <block> ─╯
```

| Nonterminal | Defined in            |
| ----------- | --------------------- |
| `<require>` | [Requires](#requires) |
| `<config>`  | [Config](config.md)   |
| `<layer>`   | [Layer](layer.md)     |
| `<import>`  | [Import](import.md)   |
| `<schema>`  | [Schema](schema.md)   |
| `<tree>`    | [Tree](tree.md)       |
| `<rules>`   | [Rule](rule.md)       |
| `<export>`  | [Export](export.md)   |
| `<block>`   | [Rule](rule.md)       |

Any other at-rule, `<other>`, parses and has its block skipped, and is a build
[error](errors.md#unknown-name), with a "did you mean" hint when a known
at-rule's name is close. A typical entry sheet:

```css
/* other sheets: shared rules, a theme */
@require "...";

/* settings and custom attributes */
@config { ... }

/* tiers and levels: which rule runs first */
@layer { ... }

/* the source tree: its shape and data, and what this sheet adds to the shape */
@import source {
  schema: "...";
  tree: "...";
}
@source schema { ... }

/* the target tree: its shape and data, and what this sheet adds to the shape */
@import target {
  schema: "...";
  tree: "...";
}
@target schema { ... }

/* the transformation: source rules, map rules, target rules */
@source { ... }
@map { ... }
@target { ... }

/* what the run writes */
@export target { ... }
```

> [!IMPORTANT]
>
> Every at-rule may stand in any sheet, `@export` included, and a run with no
> `@export` writes nothing.

This page covers requires, paths, comments and names. The other at-rules have
pages of their own: [Config](config.md), [Layer](layer.md), [Import](import.md),
[Schema](schema.md), [Tree](tree.md), [Rule](rule.md), [Target](target.md) and
[Export](export.md).

## Requires

```text
<require> =
@require ── <path> ── ; ──▶
```

| Nonterminal | Defined in      |
| ----------- | --------------- |
| `<path>`    | [Paths](#paths) |

```css
@require "@acme/theme/**";  /* from a search path */
@require "./base";          /* base.ctts, next to this sheet */
@require "./theme/*";       /* every sheet in theme/, in path order */
@require "./theme/**";      /* every sheet below theme/, in path order */
```

A require applies right where it stands, depth first, as Crystal's `require`
does, and reads each sheet once, so cycles end by themselves:

```text
main.ctts
├─ @require "./base"         base.ctts applies here
│  └─ @require "./common"      common.ctts, then the rest of base.ctts
├─ @require "./theme/*"      theme/a.ctts, then theme/b.ctts
└─ @require "./base"         nothing: a sheet is read once, at its first require
```

`.ctts` may be left out. Every sheet is read before any rule runs, so what one
sheet declares is visible from every other, wherever it stands.

### Search paths

A path that isn't relative or absolute, such as `@acme/theme`, is looked up in
each `--lib` folder the [command line](../docs/tool.md) gives, then in each
folder of `CTT_LIB`, split like `PATH`, in that order; the first match wins.
Packages of shared sheets and schemas live there, apart from the project, as
JavaScript packages live in `node_modules` and an `import "lodash"` finds them
there.

```sh
# one path
cttt --lib ./node_modules                  # @acme/theme is ./node_modules/@acme/theme.ctts
CTT_LIB=~/ctt-lib cttt                     # or ~/ctt-lib/@acme/theme.ctts

# multiple paths
cttt --lib ./node_modules --lib ./vendor   # tried in that order
CTT_LIB=~/ctt-lib:/opt/ctt cttt            # several folders, split like PATH
```

## Paths

```text
<path> =
"──┬─ ./ ───┬──┬─┬─ FILE-NAME ─┬─┬──"──▶
   ├─ ../ ──┤  ▲ ├─ .. ────────┤ ▼
   ├─ / ────┤  │ ├─ * ─────────┤ │
   ╰────────╯  │ ╰─ ** ────────╯ │
               ╰─────── / ───────╯
```

`@require` and `@import` find files the same way:

```css
@require "@acme/theme";                            /* from a search path */
@require "./rules/*";                              /* next to this sheet */

@import source schema "@acme/source.schema.json";  /* from a search path */
@import source tree "./modules/**";                /* every file below modules/ */
```

A path starting with `./`, `../` or `/` is relative to the sheet it's written
in, or absolute; any other is looked up in the [search paths](#search-paths). A
path naming no file is a build [error](errors.md#missing-file).

A glob takes every file it matches, sorted by path as text, and matching nothing
takes nothing, but for a schema import, where it's a build
[error](errors.md#missing-file):

```text
./rules/*        every sheet in rules/: @require adds .ctts, ./rules/*.ctts
./data/*.json    * within a name
./modules/**     any depth below modules/, its own files included
```

So `sheets/later/b.ctts` comes before `sheets/z.ctts`.

## Comments

```text
<comment> =
──┬─ /* ── TEXT ── */ ───────┬──▶
  ╰─ // ── TEXT ── line end ─╯
```

Comments are CSS's `/* ... */`, or `//` up to the line's end. The comment on
the line above a rule, blank lines between too, becomes that rule's reason,
which [`inspect`](../docs/inspect.md) shows, and a block's values take the one
above their own line; a long one goes on several lines inside one `/* ... */`:

```css
@source {
  /* a base class is only ever extended */
  class#base { abstract: true; }

  /* drafts stay out of menus,
     whatever their module */
  class#draft { visible: false; }   // after a rule: just a comment

  // orders

  // an order is an entity
  class#order { entity: auto; }     // its reason: "an order is an entity" alone
}
```

## Names

A name is kebab-case: lowercase words of letters and digits, each starting with
a letter, joined by `-`. `--` is kept as a separator: it joins a nested node
type to the one holding it, so an attribute's name never takes it:

```css
order-line           /* words joined by - */
order-v2             /* a digit in a word, never starting one */
data-table--column   /* -- separates: column, nested in data-table */
```

A `\` makes the next character part of a name, as in CSS, and backticks write
one exactly as the tree does, never a keyword, as Kotlin and Swift escape
theirs, a backtick in it doubled, as MySQL writes one:

```css
order\.line   /* a dot inside a name */
\.hidden      /* an escape may start one */
`List<T>`     /* exactly, symbols and case kept */
`a``b`        /* the name a`b */
```

A word is a keyword only where the grammar expects one, so it needs backticks
only there:

```css
number: number?;     /* an attribute named number, of type number */
held: `string`?;     /* the node type string, not the primitive */
```

Outside backticks, an uppercase letter is
[unexpected](errors.md#unexpected-character): `#order` finds `Order`, never
`#Order`. Inside them, case counts:

```css
class#`orderline` !optional { entity: auto; }   /* finds no OrderLine */
```

> [!NOTE]
>
> A rule must hit a node, else the build [fails](errors.md#no-hit); one meant to
> miss, as this one, says so with [`!optional`](rule.md#optional-rules).

A custom attribute's name is a name after `--`, as in CSS, e.g.
`--base-namespace`. How a name meets the tree's keys, `ui-route` as `uiRoute`,
is under [Attribute](attribute.md#example).

---

**Related:**

- [Config](config.md)
- [Layer](layer.md)
- [Import](import.md)
- [Schema](schema.md)
- [Tree](tree.md)
- [Rule](rule.md)
- [Target](target.md)
- [Export](export.md)
