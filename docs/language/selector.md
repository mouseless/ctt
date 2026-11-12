# Selector

> [!WARNING]
>
> Not built yet: `->` across a relation, `~`, `::x` but as a step to a child
> node or a ref, positions, `:is()`, `:not()`, `:has()`, kind filters, `..x`,
> `:rel()`, `:scope`, `:root`, `#(...)`, computed operands, `<`, `<=`, `>`, `>=`
> in a filter, and the [error](errors.md#dot-filter) of `.x` on what isn't a
> mark, a child node or a ref.

A selector picks the nodes a [rule](rule.md) applies to, as CSS picks elements:

```text
type.entity method#delete[id^="Del"]
│    │      │     │      └ attribute filter
│    │      │     └ ID
│    │      └ element: a kind
│    └ mark or child node filter: [entity]
└ element; a space walks down to a node under it
```

A selector is compounds joined by combinators, and a compound is an element and
its filters, `KIND` being a kind's [name](sheet.md#names):

```text
<selectors> =
──┬── <selector> ──┬──▶
  ▲                ▼
  ╰────── , ───────╯

<selector> =
──┬─────┬── <compound> ──┬──────────────────────────────────┬──▶
  ╰─ > ─╯                ╰─┬── <combinator> ── <compound> ──┤
                           ▲                                ▼
                           ╰────────────────────────────────╯

<combinator> =
──┬─ SPACE ─┬──▶
  ├─ > ─────┤
  ├─ -> ────┤
  ╰─ ~ ─────╯

<compound> =
──┬───────────────────┬──┬────────────────┬──┬────────────────────┬──▶
  ├─┬─ KIND ─┬──┬─────┤  ╰─┬── <filter> ──┤  ╰─ <pseudo-element> ─╯
  │ ╰─ * ────╯  ╰─ & ─┤    ▲              ▼
  ╰─ & ───────────────╯    ╰──────────────╯
```

| Nonterminal        | Defined in                          |
| ------------------ | ----------------------------------- |
| `<filter>`         | [Filters](#filters)                 |
| `<pseudo-element>` | [Pseudo-elements](#pseudo-elements) |

```css
type.entity method#delete { dangerous: auto; }   /* two compounds, a space between */
type#order, type#line { entity: auto; }          /* two selectors */
.entity method#delete { dangerous: auto; }       /* no element: any kind */

type.entity {
  > method#delete { dangerous: auto; }           /* type.entity > method#delete */
  module & { route: "/modules"; }                /* module type.entity */
}
```

The element is a kind of the tree the rule walks. `*`, or no element, means any
node but `:root`: `.entity` is `*.entity`.

`&` is the parent rule's node, as [scope](#scope) says. A kind before it narrows
it, where the parent names none; anywhere else, it's an
[error](errors.md#syntax-error):

```css
.entity {
  type& { }     /* type.entity */
  &type { }     /* error: the kind goes first */
}

type {
  method& { }   /* error: type names a kind already */
}
```

A selector inside `select()`, `:has()` or a nested rule is relative to the node
it starts from, and may start with `>`, or with `::x`, that node's own
attribute, e.g. `select(::locates -> type)`.

## Filters

Below, `ID` is a node's [ID](tree.md#id), `EXTENSION` a
[mark](extension.md#marks)'s, [child node](extension.md#child-nodes)'s or
[ref](cross-link.md#references)'s name, or a [role](cross-link.md#roles)'s,
`RELATION` a [relation](cross-link.md#relations)'s, and `ATTRIBUTE` any
attribute's. `NAME` and `ARGUMENT` are a pseudo-class's, as the table further
down lists:

```text
<filter> =
──┬─ # ── ID ─────────────────────────────────┬──▶
  ├─ #( ── <value> ── ) ──────────────────────┤
  ├─ . ── EXTENSION ──┬───────────────────────┤
  │                   ╰─ ( ── <filters> ── ) ─┤
  ├─ .. ── RELATION ──────────────────────────┤
  ├─ [ ── <attribute-filter> ── ] ────────────┤
  ╰─ <pseudo-class> ──────────────────────────╯

<filters> =
──┬── <filter> ──┬──▶
  ▲              ▼
  ╰──────────────╯

<attribute-filter> =
ATTRIBUTE ──┬────────────────────────────┬──▶
            ├─ <operator> ── <operand> ──┤
            ╰─ <filters> ────────────────╯

<operator> =
──┬─ = ──┬──▶
  ├─ ^= ─┤
  ├─ $= ─┤
  ├─ *= ─┤
  ├─ ~= ─┤
  ├─ < ──┤
  ├─ <= ─┤
  ├─ > ──┤
  ╰─ >= ─╯

<operand> =
──┬─ STRING ──────────────┬──▶
  ├─ NUMBER ──────────────┤
  ├─ true ────────────────┤
  ├─ false ───────────────┤
  ╰─ ( ── <value> ── ) ───╯

<pseudo-class> =
: ── NAME ──┬──────────────────────────┬──▶
            ╰─ ( ── ARGUMENT ── ) ─────╯
```

| Nonterminal | Defined in                           |
| ----------- | ------------------------------------ |
| `<value>`   | [Declaration](declaration.md#values) |

A name finds a name in the tree case-insensitively, its dashes dropped, so
`#order-line` finds `OrderLine`; a [name](sheet.md#names) escapes a `.` as `\.`,
and backticks match it exactly. `#(...)` takes a computed value, matched
exactly, and a [generated ID](tree.md#id) is matched by a prefix of 6 lowercase
hex digits at least:

```css
type#order-line                           /* OrderLine */
type#order\.line                          /* Order.Line, a dot in its name */
type#`OrderLine`                          /* OrderLine only, matched exactly */
type#`List<T>`                            /* symbols, as the tree writes them */
ui-route#x23fd9a                          /* a generated ID, by a prefix of it */
method#(var(--initializer-names))         /* With, from a custom property */
```

> [!NOTE]
>
> Inside `#(...)` and a computed operand, `:scope` is still the rule's node, so
> `attr()`, `var()`, `select()` and `part()` read it, not the node being tested,
> and on a target its source, as `attr()` always does. In a rule's own selector,
> the rule's node is the one it applies to, its last compound:
>
> ```css
> type.entity {
>   queried-by: first(select(:root type#(plural(attr(name)))));   /* Orders, for Order */
> }
> ```

An attribute filter compares an attribute to a value, or tests it:

```css
method[id^="Get"]                 /* starts with */
property[id$="Description"]       /* ends with */
type[id*="Order"]                 /* contains */
type[id="Order"]                  /* is, exactly: case and all */
type[aliases~="Sale"]             /* a list holding it */
type[abstract=false]              /* numbers and booleans are bare */
type[rank]                        /* truthy */
[value>=100][value<200]           /* a range, as media queries write it */
type.entity                       /* has the mark, as [entity] */
property[ui-data.visible]         /* its child node's attribute: [ui-data[visible]] */
parameter[method#update]          /* its parent: a parameter of update */
property[property-type[is-enum]]  /* across a ref */
```

Text is always quoted and compared as written, and `^=`, `$=` and `*=` compare
characters, not words. `~=` matches a list holding the value, as CSS's matches a
word in a list of them. `<`, `<=`, `>` and `>=` compare numbers; a missing or
non-number attribute fails.

`(...)` computes the operand from the rule's node, as `#(...)` does a name:

```css
property[label=(attr(name))]   /* a property labelled with its own name */
```

`[x]` is truthiness, as in JavaScript but for lists. Presence, CSS's meaning,
wouldn't do, since the schema's defaults fill required attributes in:

```css
[x]   /* fails: missing, null, false, 0, "", an empty list */
      /* passes: anything else, a child node with no attributes too */
```

`.x` is `[x]` on a mark, a child node or a ref; on primitive data, a primitive,
a list of them or `json`, or on a relation it's an
[error](errors.md#dot-filter), as are filters on a list of marks, whose items
are values: `[tags~="sale"]` tests one. `.x(filters)` is `[x[filters]]`, and
`[a.b]` is `[a[b]]`:

```css
type.entity                        /* a mark that's truthy */
property.ui-data                   /* a child node that's there */
property.owner                     /* a ref pointing at a node */
method.api-action([method="GET"])  /* a child node, or one item of a list, passing */
property.owner(.entity)            /* the node a ref points at, passing */
```

In `[x ...]`, the filters after `x` test the node it holds or points at, in
any order, as a compound's do, so `[a.b#x]` is `[a#x.b]`: `#x` tests `a`'s node,
not `b`'s. An operator compares `x` itself, so it follows `x` alone; a filter
on what `x`'s node holds nests in brackets:

```css
property[ui-data.visible#main]     /* a ui-data, #main, that has .visible */
property[ui-data[path="orders"]]   /* its ui-data's path, not [ui-data.path="orders"] */
```

`..x` has the relation `x`, `[x[...]]` filters its far end, as across a ref,
`.role` on the far end is one, and `::x ->` crosses it
([Cross-link](cross-link.md#relations)).

Functions never filter: a selector reads attributes, and a function only gives a
value. Order is free within a compound; `.a.b` and several brackets mean "and",
`:is(.a, .b)` "or".

### Pseudo-classes

Every short filter has a long form, a pseudo-class, spaces allowed but not
needed: `[id^="Get"]` is `:attr(id ^= "Get")`, `.entity` is `:attr(entity)`,
`..label` is `:rel(label)`, and `:method` is `:kind(method)`. Bake's own
pseudo-classes win a short form, so `:root` is the tree's top node, while
`:kind(root)` reaches a kind named `root`. A pseudo-class's argument depends on
its name:

| Pseudo-class                  | Takes                                | Matches                                         |
| ----------------------------- | ------------------------------------ | ----------------------------------------------- |
| `:attr(...)`                  | an attribute filter, spaces allowed  | as `[...]`                                      |
| `:rel(x)`                     | a relation's name                    | as `..x`                                        |
| `:is(...)`, `:not(...)`       | selectors                            | any of them, or none                            |
| `:has(...)`                   | selectors, relative to the node      | a node with a match under it                    |
| `:kind(x)`, or `:x`           | a kind's name                        | a target node whose source is of that kind      |
| `:first-child`, `:last-child` | nothing                              | a list's first or last position                 |
| `:only-child`                 | nothing                              | a list's only position, first and last at once  |
| `:nth-child(n of S)`          | a number, `of` selectors optional    | a list's nth position, from 1                   |
| `:nth-last-child(n of S)`     | a number, `of` selectors optional    | a list's nth position, from its end             |
| `:root`, `:scope`             | nothing                              | the tree's top node, the rule's own             |

## Combinators

```text
type.entity  method#delete      a space walks children, at any depth
type > property > ui-data       > steps into a child
type::locates -> type.entity    -> crosses a ref or a relation
method.initializer ~ method     ~ reaches later siblings
```

`>` and `->` take one step each; the compound after either filters where it
lands, `*` for any. A child is a node an attribute holds, alone or as a list's
item, so `type > property` reaches the items of `properties`. A space never
crosses refs or relations, so nothing walks in circles.

## Pseudo-elements

```text
<pseudo-element> =
:: ──┬─ ATTRIBUTE ─┬──┬─────────────────────────┬──▶
     ╰─ any ───────╯  ╰─ ( ── <filters> ── ) ───╯
```

| Nonterminal | Defined in          |
| ----------- | ------------------- |
| `<filters>` | [Filters](#filters) |

`::x` is attribute `x` as a part of its node, as a CSS pseudo-element is a part
of an element. Alone, it's only for [`content`](declaration.md#content), an
export's `file`, or a list's positions; otherwise it starts a step:

```css
type::locates -> type                       /* the type a query locates */
page-title::actions(:method.initializer)    /* positions holding an initializer */
type::keys(:first-child) -> property        /* the first key */
```

`::any` is every key a kind's `any` holds, as `*` is every element, for
key-value objects, on a target its source's keys
([Transformation](transformation.md#any-key)); [`part(key)`](function.md#part)
gives each one's name:

```css
locale::any { content: part(content); }   /* en and fr, each as its source has it */
```

`::x(...)` keeps the positions whose node matches, without descending into it.
After `::x`, `>` steps to the node it holds, a single child node or a
position's, and a space reaches that node or any node below it:
`parent::child > *` is the child node, and `parent::child leaf` a leaf at it or
under it. A list's positions are its children, counted as CSS counts them: every
position, or with `of S` only those matching `S`:

```css
type::methods(:nth-child(1 of .potential-action):nth-last-child(1 of .potential-action))   /* the only potential action */
type:has(::values(:nth-child(4)))                                                          /* four values or more */
```

## Scope

`:scope` is the rule's own node, and `&` the parent rule's, in a nested rule: in
`method { parameter { } }`, `:scope` is the parameter, `&` the method. In a rule
that isn't nested, `&` is `:scope`, as in CSS. `:root` is the tree's top node.

A nested rule's selector starts at the parent's node, a `>` stepping to a child
only; any other starts at `:root`, so `> type` is `:root > type`, a top-level
node. `&` may stand in any compound of a selector,
[once](errors.md#double-ampersand), and puts the parent's selector there, as
written, so a space matters: `&#hit` is `type.entity#hit`, and `& #hit` a `#hit`
under it:

```css
type.entity {
  > method { }            /* type.entity > method */
  &.query { }             /* type.entity.query, the same compound */
  &::ui-route { }         /* type.entity::ui-route */
  module & { }            /* module type.entity */
  module & > method { }   /* module type.entity > method */
}
```

## On a target

Every filter of a target rule reads the node's
[attached source](tree.md#target-tree), never the target node:

```css
button:method.initializer          /* its source is an initializer method */
page:has(property#id)              /* its source has an Id property */
page-title::actions(:only-child)   /* the only position map rules filled */
```

A list's positions are the one part of the target a filter counts.

A source node, `select()` included, takes
[no kind filter](errors.md#kind-filter-on-source): its element names its kind.

> [!IMPORTANT]
>
> `~` is for source nodes only. A target node is matched once, when it's built,
> against its path and its source; what grows around it later must not change
> that. On a target node it's a build [error](errors.md#source-only-selector).

---

**Related:**

- [Rule](rule.md)
- [Attribute](attribute.md)
- [Cross-link](cross-link.md)
- [Tree](tree.md)
