---
order: 5
---

# Rule

> [!WARNING]
>
> Not built yet: map and target rules, skipped with a warning; in selectors `>`,
> `->`, `~`, `::x` and positions, `:is()`, `:not()`, `:has()`, `:source()`,
> `..x`, `:rel()`, `:scope`, `:root`, `#(...)`, `&` and `<`, `<=`, `>`, `>=`; in
> declarations `!default`, nested rules, `content` and JSON values; every value
> but literals; functions.

A rule transforms a tree, or maps the source into the target: a selector picks
nodes, as CSS picks elements, and its declarations give their attributes values.
There are no `if`s: kinds and other filters live in the selector.

| At-rule   | Its rules                                | Walk       |
| --------- | ---------------------------------------- | ---------- |
| `@source` | transform the source tree                | the source |
| `@map`    | fill target attributes with source nodes | the target |
| `@target` | transform the target tree                | the target |

- Map and target rules see what the source rules did when they run after them,
  in a later tier ([Layer](layer.md)).
- An order after the at-rule covers every rule inside: `@target !theme { ... }`
  ([Layer](layer.md#orders)).
- A run does only what its exports need: syntax is checked whole, and with no
  `@export` nothing runs.

## Selectors

```text
type.entity method#delete[id^="Del"]
│    │      │     │      └ attribute filter
│    │      │     └ id
│    │      └ element: a kind
│    └ mark or child node filter: [entity]
└ element; a space walks down to a node under it
```

**Elements.** The element is a kind of the tree the rule walks. `*`, or no
element, means any: `.entity` is `*.entity`. `button:source(method)` is a button
whose source is a method.

**Names.** Every name in a sheet is kebab-case, and finds a name in the tree
case-insensitively with its dashes dropped; `\` makes the next character part of
a name, as in CSS:

```css
type#order-line                   /* OrderLine */
type#order\.line                  /* Order.Line, a dot in its name */
type#(plural(attr(id)))           /* computed: tree text, matched exactly */
method#(var(--initializer-names)) /* any of a list */
type#("List<T>")                  /* symbols, as the tree writes them */
```

**Attributes.**

```css
method[id^="Get"]                 /* starts with */
property[id$="Description"]       /* ends with */
type[id*="Order"]                 /* contains */
type[id="Order"]                  /* is, exactly: case and all */
type[abstract=false]              /* numbers and booleans are bare */
type[rank]                        /* truthy */
[value>=100][value<200]           /* a range, as media queries write it */
type.entity                       /* has the mark, as [entity] */
property[ui-data.visible]         /* its child node's attribute: [ui-data[visible]] */
parameter[method#update]          /* its parent: a parameter of update */
property[property-type[is-enum]]  /* across a ref */
```

- Text is always quoted and compared as written. `^=`, `$=` and `*=` compare
  characters, not words.
- `[x]` is truthiness, as in JavaScript: missing, `null`, `false`, `0` and `""`
  fail; `[]` and `{}` pass. Presence, CSS's meaning, wouldn't do: the schema's
  defaults fill every attribute in.
- `<`, `<=`, `>`, `>=` compare numbers; a missing or non-number attribute fails.
- `.x` is `[x]`: a mark that's `true`, or a child node that's there. `[a.b]` is
  short for `[a[b]]`, and `.x(filters)` for `[x[filters]]`: a child node, or one
  item of a list, passing every filter, as in
  `method.api-action([method="GET"])`.
- Every short filter has a long form, a pseudo-class, spaces allowed but not
  needed: `[id^="Get"]` is `:attr(id ^= "Get")`, `.entity` is
  `:attr(entity)`, `..label` is `:rel(label)`.

**Relations.** `..x` has the relation, as `:rel(x)`; `.role` on the far end is
one; `::x ->` crosses it ([Attribute](attribute.md#relations)).

**Logic.** `type:has(property#id)`, `type:has(> method[is-public])`,
`method:is(.updater, .creator)`, `method:not(.external)`. A selector inside
`:has()` is relative to the node it tests, as one inside `select()` is.
Functions never filter: a selector reads attributes, and a function only gives a
value.

**Combinators.**

```text
type.entity  method#delete            a space walks children, at any depth
type > property > ui-data              > steps into a child
type::locates -> type.entity           -> crosses a ref or a relation
method.initializer ~ method            ~ reaches later siblings
```

`>` and `->` take one step each; the compound after either filters where it
lands, `*` for any. A space never crosses refs or relations, so nothing walks in
circles.

**Attributes themselves.** `::x` is attribute `x` itself. Alone, it's only for
`content` or a list's positions; otherwise it starts a step:

```css
type::locates -> type                               /* the type a query locates */
page-title::actions(:source(method.initializer))    /* positions holding an initializer */
type::keys(:first-child) -> property                /* the first key */
```

- `::x(...)` keeps the positions whose node matches, without drilling.
- A list's positions are its children: `:first-child`, `:last-child` and
  `:nth-child(n of S)` count within what the parentheses kept, from 1.
- `:source(...)` filters a target node or position by its source.

**Scope.** `:scope` is the rule's own node, and `&` the parent rule's, in a
nested rule: in `method parameter`, `:scope` is the parameter, `&` the type. In
a rule that isn't nested, `&` is `:scope`, as in CSS. `:root` is the tree's top
node.

**Combining.** Order is free within a compound; `.a.b` and several brackets mean
"and", `:is(.a, .b)` "or". On a target node, `#x`, `.x` and `[x]` read its
source, and its own attributes are never filterable.

> [!IMPORTANT]
>
> `:has()` and `~` are for source nodes only. A target node is matched once,
> when it's built, against its path and its source; what grows around it later
> must not change that. On a target node they're a build error;
> `:source(:has(...))` tests its source instead.
>
> Settled on 2026-11-08 for performance alone: a target node never re-matched
> keeps the target drill a single pass. Revisit if a sheet truly needs to test
> the target's own structure.

## Declarations

A declaration is `attribute: value;`; what the value does depends on the
attribute's type ([Attribute](attribute.md)).

```css
type { ui-route: { path: "orders"; } }       /* ; after every declaration, the last one too */
type { ui-route: { path: "orders" } }        /* error: missing ; */
type { ui-route: { path: "orders"; }; }      /* a ; after } is allowed and ignored */
```

Rules take no JSON: they give attributes values and build nodes, as CSS sets
properties. Inline JSON is only for a tree or a schema ([Tree](tree.md),
[Schema](schema.md)), and for an attribute typed `json`, whose value is literal
JSON: braces whose first token is a string, or brackets.

```css
inline-data { value: { "rows": 10, "frozen": true }; }   /* value: json */
inline-data { value: [1, 2, 3]; }
data-table { value: { "rows": 10 }; }                     /* error: value isn't json */
```

**Content.** `content` gives what any place holds, so no kind has a `content`
attribute: `::x { content: v; }` is its node's `x: v`, and on a position it
fills that position.

**Nested rules.** A nested rule only selects: `type.entity { ui-route { ... } }`
is `type.entity ui-route`, every match under the parent. Its selector is
relative to its parent, as in CSS nesting:

| Nested                                      | Equals                                                         |
| ------------------------------------------- | -------------------------------------------------------------- |
| `parent { child { } }`                      | `parent child` (any depth)                                     |
| `parent { > child { } }`                    | `parent > child`                                               |
| `parent { &.x { } }`, `parent { &::x { } }` | `parent.x`, `parent::x` (same compound)                        |
| `outer { path & { } }`                      | `path outer` (outer compound at the end, for grouping by node) |

## Map rules

A map rule names a target node and the attribute of it to fill, as a target rule
does; its value is source nodes:

```css
@map {
  :root { pages: select(type.query); }

  page.query page-title {
    actions: select(::locates -> * method.initializer, method[is-public]);
  }

  /* no notes column: a later rule takes it out */
  page.query data-table { columns: exclude(select(::locates -> * property#notes)); }
}
```

- `select()`'s selectors are relative to the target node's source; one starting
  with `:root` searches from the source's root.
- Rules filling one attribute merge, in order, a source reached twice getting
  one position. `exclude()` takes source nodes out; `none` empties it.
- `page-title { actions: ... }` fills every position;
  `::actions(:source(...)) { content: ... }` fills some.
- A single child node with no map takes its parent's source.

Map and target rules take turns as the target is drilled, an export asking for
it node by node ([Layer](layer.md#drilling)).

## Target rules

```css
@target {
  page { path: kebab(attr(id)); }
  page.query {
    title: { text: localize(title(attr(id))); }
    component: data-table { rows: 10; }
  }
  page.query::title page-title::actions(:source(method.initializer)) {
    content: button { label: localize(title(attr(id))); }
  }
  data-table::columns(.label) data-table--column { frozen: true; }
}
```

- A child node takes `auto`, `{ ... }`, `kind` or `kind { ... }` where it allows
  any, and `none`.
- A path reads from the outside in. `page::title` is page's own attribute;
  `page ::title`, with a space, is any `::title` below a page. A path not
  starting at `:root` matches anywhere.
- A rule reaching a node hits what's there however it got there, built in place
  or by another rule, whenever it's built. Data and action kinds
  (`context-data`, `remote-action`, ...) come from the dump, like any other; the
  language names none.

## Values

A value is a literal or a call. Calls are prefix and nest:

```text
title(attr(id of first(select(property#name))))
│     │       │  │     └ source nodes, by selector
│     │       │  └ one of them, none when nothing matches
│     │       └ the node to read, :scope when left out
│     └ an attribute of a node
└ a function of the result
```

- **Literals**: strings in double quotes only, numbers, `true`, `false`, `auto`
  and `none`. `none` clears a mark, a child node or a relation, sets an optional
  value to null, and empties a list.
- **Lists**: values separated by commas, as CSS writes `font-family`:
  `page-sizes: 5, 10, 25;`. A list takes no brackets; `[` starting a value is a
  build error, unless the attribute is typed `json`.
- **`select(selectors)`** gives source nodes in tree order, as
  `querySelectorAll` does, relative to `:scope`; `:root` and `&` start
  elsewhere. On a target node it starts from the source. `first()` picks one,
  none when nothing matches; `exclude()` takes nodes out of a list.
- **`attr(name of node, fallback)`** reads any node's attribute; `of` defaults
  to `:scope`, and nesting walks: `attr(id of attr(namespace))`. On a target
  node it reads the source.
- **`var(--name)`** reads a custom property, as in CSS: any name starting with
  `--`, holding a value or a comma-separated list. It's inherited along the path
  the selector walked, refs included, a deeper value overriding it, with no
  phase. `@config`'s `custom` sets one for every node, the last one in require
  order winning, and a rule sets one on its nodes, `--page-name: attr(id);`,
  for the rules below them. A custom property is never exported: it lives only
  for `var()`. On a target, where a node's own attributes are never read, it's
  how a value passes down, or the value goes onto the source in a source rule.

  ```css
  @config {
    custom {
      --base-namespace: "Baked.Playground";
      --initializer-names: "With" !default;  /* unless a sheet set it already */
    }
  }
  ```

  `!default` sets it only if no sheet has yet, as in Sass, so a package marks
  its defaults and an app's `@config` overrides them, wherever it stands.
- **`localize(key)`** gives the key and adds it, with each language's value, to
  the target's [locale](#locale).
- **Texts** never join side by side: `concat("row.", attr(prop))` or `join()`
  does.
- **Names** are bare words the compiler checks: kinds and functions. `true`,
  `false`, `auto` and `none` are reserved. An enum's member is a string:
  `variant: "primary";`.

## Functions

Functions are the standard library's; sheets never define them. Names are
checked without the tree, by `bake check`, and wrong arguments fail at the call.

| On text                | Gives                                                       | Example                                     |
| ---------------------- | ----------------------------------------------------------- | ------------------------------------------- |
| `kebab(t)`, ...        | the text in that case                                       | `kebab("GetUsers")`: `"get-users"`          |
| `plural(t)`            | its last word plural                                        | `plural("OrderLine")`: `"OrderLines"`       |
| `singular(t)`          | its last word singular                                      | `singular("People")`: `"Person"`            |
| `words(t)`             | its words                                                   | `words("GetUsers")`: `"Get", "Users"`       |
| `split(t, sep)`        | the parts between `sep`                                     | `split("A.B", ".")`: `"A", "B"`             |
| `replace(t, a, b)`     | the first `a` made `b`                                      | `replace("A.B.C", ".", "/")`: `"A/B.C"`     |
| `replace-all(t, a, b)` | every `a` made `b`                                          | `replace-all("A.B.C", ".", "/")`: `"A/B/C"` |
| `localize(key)`        | a localization key, added to the target's [locale](#locale) | `localize("Orders")`                        |

| On lists           | Gives                   | Example, `parts` holding `"A", "B"`                |
| ------------------ | ----------------------- | -------------------------------------------------- |
| `join(l, sep)`     | one text, `sep` between | `join(parts, "/")`: `"A/B"`                        |
| `concat(x...)`     | texts or lists in a row | `concat("a", "b")`: `"ab"`; `concat(parts, parts)` |
| `first(l)`         | the first item          | `first(parts)`: `"A"`                              |
| `last(l)`          | the last item           | `last(parts)`: `"B"`                               |
| `nth(l, n)`        | the nth item, from 1    | `nth(parts, 2)`: `"B"`                             |
| `without(l, x...)` | the rest, in order      | `without(parts, "A")`: `"B"`                       |

- The case conversions are `kebab`, `snake`, `camel`, `pascal`, `constant`,
  `title`, `sentence`, `uppercase` and `lowercase`. A name's words are where its
  case changes, or a `-`, `_` or space comes; the English rules include
  irregular and uncountable words.
- `concat` joins texts as JavaScript's `String.concat` does, and lists as
  `Array.concat` does; `join(parts)` puts the items side by side.
- `first`, `last` and `nth` of an empty list, or past its end, give none.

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
source tree, and written out with the target one. A source tree with two keys:

```json
{
  "types": [ ... ],
  "locale": {
    "en": { "Order": "Order", "Customer": "Customer" },
    "fr": { "Order": "Commande", "Customer": "Client" }
  }
}
```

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

`localize(key)` gives the key and adds it,
with each language's value, to the target's locale:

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

A language is a key-value entry, whose key reads as its tree's [ID](tree.md#id)
attribute: `locale > language` matches each one, and `attr(id)` gives `en` with
the default config, as an [export](export.md) naming a file per language does.

> [!NOTE]
>
> **Gap: Functions and expressions.** Whether `map(expr)`, `filter(expr)` and
> the comparisons (`eq`, `gt`, `not`, `and`, `or`, ...) stay, and how an item is
> named without `c(item)`.
