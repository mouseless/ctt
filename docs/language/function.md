# Function

> [!WARNING]
>
> Not built yet: every call.

A [value](declaration.md#values) can call a function. Functions are the
standard library's, and sheets never define them; `bake check` checks their
names without the tree, and wrong arguments fail at the call:

```text
<call> =
NAME ── ( ──┬──────────────────┬── ) ──▶
            ╰─┬── <value> ──┬──╯
              ▲             ▼
              ╰───── , ─────╯
```

| Nonterminal | Defined in                           |
| ----------- | ------------------------------------ |
| `<value>`   | [Declaration](declaration.md#values) |

Calls are prefix and nest:

```text
title(attr(id of first(select(property#name))))
│     │       │  │     └ source nodes, by selector
│     │       │  └ one of them, none when nothing matches
│     │       └ the node to read, :scope when left out
│     └ an attribute of a node
└ a function of the result
```

`select()` and `attr()` take more than values, and each function's railroad
below gives its arguments. A text function or `attr()` given a list applies to
each item, e.g. `kebab(words("GetUsers"))` gives `"get", "users"`.

> [!NOTE]
>
> **Gap: Lists through text functions.** Whether `words()` or `split()` given a
> list flattens the result.

## `select()`

```text
<select> =
select ── ( ── <selectors> ── ) ──▶
```

| Nonterminal   | Defined in              |
| ------------- | ----------------------- |
| `<selectors>` | [Selector](selector.md) |

`select()` gives source nodes in tree order, as `querySelectorAll` does,
relative to `:scope`; `:root` and `&` start elsewhere. On a target node it
starts from its [source](tree.md#target-tree). A list of nodes merges as any
[list](attribute.md#lists) does, a node given twice kept once:

```css
@source {
  type { keys: select(property#id); }           /* add */
  type { keys: select(property#tenant-id); }    /* add */
  type#order { keys: select(property#id); }     /* kept once */
}
```

## `exclude()`

```text
<exclude> =
exclude ── ( ── <value> ── ) ──▶
```

`exclude()` takes items out of the list rules fill, nodes or values alike:

```css
@source {
  type#audit-log { keys: exclude(select(property#tenant-id)); }
  type { aliases: exclude("Sale"); }
}
```

## `attr()`

```text
<attr> =
attr ── ( ── NAME ──┬──────────────────┬──┬─────────────────┬── ) ──▶
                    ╰─ of ── <value> ──╯  ╰─ , ── <value> ──╯
```

`attr()` reads a node's attribute, the fallback when it has none. `of` names the
node, `:scope` when left out, and nesting walks. On a target node it reads its
[source](tree.md#target-tree):

```css
attr(id)                  /* the node's ID */
attr(id of attr(type))    /* its parent type's ID */
attr(label, attr(id))     /* its label, or its ID without one */
attr(id of select(property))   /* each property's ID */
```

## `var()`

```text
<var> =
var ── ( ── CUSTOM-NAME ── ) ──▶
```

`var(--name)` reads a custom property, as in CSS: a name starting with `--`,
holding a value or a list. A rule sets one on its nodes, e.g.
`--page-name: attr(id);`, and `@config`'s `custom` on every node.

Its descendants inherit it, as in CSS, unless they set their own; refs and
relations pass nothing on. It's never exported; on a target, where a node's own
attributes are never read, it passes values down.

```css
@config {
  custom {
    --base-namespace: "Baked.Playground";
    --initializer-names: "With" !default;  /* unless a sheet set it already */
  }
}
```

`!default` sets it only if no sheet has yet, as in Sass, so a package marks its
defaults and an app's `@config` overrides them, wherever it stands.

## Case conversions

```text
<case> =
──┬─ kebab ─────┬── ( ── <value> ── ) ──▶
  ├─ snake ─────┤
  ├─ camel ─────┤
  ├─ pascal ────┤
  ├─ constant ──┤
  ├─ title ─────┤
  ├─ sentence ──┤
  ├─ uppercase ─┤
  ╰─ lowercase ─╯
```

Each gives the text in its case. A name's words are where its case changes, or
a `-`, `_` or space comes:

```css
kebab("GetUsers")       /* "get-users" */
title("OrderLine")      /* "Order Line" */
constant("orderLine")   /* "ORDER_LINE" */
```

## `plural()`

```text
<plural> =
plural ── ( ── <value> ── ) ──▶
```

`plural()` gives the text with its last word plural, by English rules,
irregular and uncountable words included:

```css
plural("OrderLine")   /* "OrderLines" */
```

## `singular()`

```text
<singular> =
singular ── ( ── <value> ── ) ──▶
```

`singular()` gives the text with its last word singular, as `plural()` does the
opposite:

```css
singular("People")   /* "Person" */
```

## `words()`

```text
<words> =
words ── ( ── <value> ── ) ──▶
```

`words()` gives the text's words, split as the case conversions split them:

```css
words("GetUsers")   /* "Get", "Users" */
```

## `split()`

```text
<split> =
split ── ( ── <value> ── , ── <value> ── ) ──▶
```

`split(text, separator)` gives the parts between each separator:

```css
split("A.B", ".")   /* "A", "B" */
```

## `replace()`

```text
<replace> =
replace ── ( ── <value> ── , ── <value> ── , ── <value> ── ) ──▶
```

`replace(text, a, b)` makes the first `a` in the text `b`:

```css
replace("A.B.C", ".", "/")   /* "A/B.C" */
```

## `replace-all()`

```text
<replace-all> =
replace-all ── ( ── <value> ── , ── <value> ── , ── <value> ── ) ──▶
```

`replace-all(text, a, b)` makes every `a` in the text `b`, as JavaScript's
`replaceAll` does:

```css
replace-all("A.B.C", ".", "/")   /* "A/B/C" */
```

## `concat()`

```text
<concat> =
concat ── ( ──┬── <value> ──┬── ) ──▶
              ▲             ▼
              ╰───── , ─────╯
```

`concat()` puts texts or lists in a row, as JavaScript's `String.concat` and
`Array.concat` do. Texts never join side by side without it:

```css
concat("row.", attr(id))         /* "row.Name" */
concat(split("A.B", "."), "C")   /* "A", "B", "C" */
```

## `join()`

```text
<join> =
join ── ( ── <value> ──┬─────────────────┬── ) ──▶
                       ╰─ , ── <value> ──╯
```

`join(list, separator)` makes one text of a list, the separator between its
items, or none when left out:

```css
join(split("A.B", "."), "/")   /* "A/B" */
join(words("GetUsers"))        /* "GetUsers" */
```

## `first()`

```text
<first> =
first ── ( ── <value> ── ) ──▶
```

`first()` gives a list's first item, none when it's empty. Where one value is
expected, a list must hold one item, or the build fails; `first()` takes one of
many:

```css
first(split("A.B", "."))   /* "A" */
```

## `last()`

```text
<last> =
last ── ( ── <value> ── ) ──▶
```

`last()` gives a list's last item, none when it's empty:

```css
last(split("A.B", "."))   /* "B" */
```

## `nth()`

```text
<nth> =
nth ── ( ── <value> ── , ── <value> ── ) ──▶
```

`nth(list, n)` gives a list's nth item, counting from 1, none past its end:

```css
nth(split("A.B.C", "."), 2)   /* "B" */
```

## `without()`

```text
<without> =
without ── ( ── <value> ──┬── , ── <value> ──┬── ) ──▶
                          ▲                  ▼
                          ╰──────────────────╯
```

`without(list, items...)` gives the rest of a list, in order:

```css
without(split("A.B", "."), "A")   /* "B" */
```

## `localize()`

```text
<localize> =
localize ── ( ── <value> ── ) ──▶
```

`localize(key)` gives the key and adds it, with each language's value, to the
target's locale. For instance, a source tree with two keys:

```json
{
  "types": [ ... ],
  "locale": {
    "en": { "Order": "Order", "Customer": "Customer" },
    "fr": { "Order": "Commande", "Customer": "Client" }
  }
}
```

And a rule localizing each page's title:

```css
@target {
  page { title: localize(attr(id)); }     /* attr(id): its source's ID */
}
```

The target tree after the run holds `Order` only:

```json
{
  "pages": [{ "title": "Order" }],
  "locale": {
    "en": { "Order": "Order" },
    "fr": { "Order": "Commande" }
  }
}
```

`Customer` is left out: no rule localized it, and a declaration that lost adds
nothing either.

> [!WARNING]
>
> A key missing from the source is its own value in every language, and the run
> warns about it; a source with no locale at all gets one warning.

### Locale

```text
<locale> =
locale ── { ──┬────────────────────────────────────┬── } ──▶
              ╰─┬─┬─ source ──┬── : ── NAME ── ; ──┤
                ▲ ├─ target ──┤                    ▼
                │ ╰─ default ─╯                    │
                ╰──────────────────────────────────╯
```

The locale is part of each tree: a root named by `@config`'s `locale` setting,
its languages right below it, each a key-value object. It's imported with the
source tree, and written out with the target one.

```css
@config {
  locale {
    source: locale;     /* the source tree's root holding it, locale by default */
    target: locale;     /* the target tree's, locale by default */
    default: en;        /* the language the target always has, en by default */
  }
}

@source schema {
  locale: locale?;
  locale { *: language; }
  language { *: string; }
}
```

A language is a key-value entry, whose key reads as its tree's [ID](tree.md#id)
attribute: `locale > language` matches each one, and `attr(id)` gives `en` with
the default config, as an [export](export.md) naming a file per language does.

---

**Related:**

- [Declaration](declaration.md)
- [Selector](selector.md)
- [Rule](rule.md)
