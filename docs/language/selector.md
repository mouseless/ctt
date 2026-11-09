# Selector

> [!WARNING]
>
> Not built yet: `>`, `->`, `~`, `::x` and positions, `:is()`, `:not()`,
> `:has()`, kind filters, `..x`, `:rel()`, `:scope`, `:root`, `#(...)`, computed
> operands, `&` and `<`, `<=`, `>`, `>=`.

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

The element is a kind of the tree the rule walks. `*`, or no element, means any:
`.entity` is `*.entity`. `&` is the parent rule's node, as [scope](#scope) says,
and a kind before it narrows it, e.g. `type&`.
A selector inside `select()`, `:has()` or a nested rule is relative to the node
it starts from, and may start with `>`.

## Filters

Below, `ID` is a node's [ID](tree.md#id), `EXTENSION` a
[mark](extension.md#marks)'s or [child node](extension.md#child-nodes)'s name,
or a [role](cross-link.md#roles)'s, `RELATION` a
[relation](cross-link.md#relations)'s, and `ATTRIBUTE` any attribute's.
`NAME` and `ARGUMENT` are a pseudo-class's, as the table further down lists:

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
──┬── ATTRIBUTE ──┬──┬────────────────────────────┬──▶
  ▲               ▼  ├─ <operator> ── <operand> ──┤
  ╰─────── . ─────╯  ╰─ <filters> ────────────────╯

<operator> =
──┬─ = ──┬──▶
  ├─ ^= ─┤
  ├─ $= ─┤
  ├─ *= ─┤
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
`#order-line` finds `OrderLine`; a [name](sheet.md#names) escapes a `.` as
`\.`, and backticks match it exactly. `#(...)` takes a computed value, matched
exactly:

```css
type#order-line                           /* OrderLine */
type#order\.line                          /* Order.Line, a dot in its name */
type#`OrderLine`                          /* OrderLine only, matched exactly */
type#`List<T>`                            /* symbols, as the tree writes them */
method#(var(--initializer-names))         /* With, from a custom property */
```

> [!TIP]
>
> Inside `#(...)` and a computed operand, `:scope` is the node being tested, so
> `attr()` and `var()` read it, in a rule's selector and in `select()` alike:
> `method#(var(--initializer-names))` reads each method's own
> `--initializer-names`, as it inherits it.

An attribute filter compares an attribute to a value, or tests it:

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

Text is always quoted and compared as written, and `^=`, `$=` and `*=` compare
characters, not words. `(...)` computes the operand from the node being tested,
as `#(...)` does a name, e.g. `property[label=(attr(name))]`, a property
labelled with its own name. `<`, `<=`, `>` and `>=` compare numbers; a missing
or non-number attribute fails. `[x]` is truthiness, as in JavaScript: missing,
`null`, `false`, `0` and `""` fail, while `[]` and `{}` pass. Presence, CSS's
meaning, wouldn't do, since the schema's defaults fill every attribute in.

`.x` is `[x]`: a mark that's `true`, or a child node that's there. `[a.b]` is
short for `[a[b]]`, and `.x(filters)` for `[x[filters]]`: a child node, or one
item of a list, passing every filter, as in `method.api-action([method="GET"])`.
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
| `:nth-child(n of S)`          | a number, then `of` and selectors    | a list's nth position, from 1                   |
| `:root`, `:scope`             | nothing                              | the tree's top node, the rule's own             |

## Combinators

```text
type.entity  method#delete      a space walks children, at any depth
type > property > ui-data       > steps into a child
type::locates -> type.entity    -> crosses a ref or a relation
method.initializer ~ method     ~ reaches later siblings
```

`>` and `->` take one step each; the compound after either filters where it
lands, `*` for any. A space never crosses refs or relations, so nothing walks in
circles.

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
of an element. Alone, it's only for [`content`](declaration.md#content) or a
list's positions; otherwise it starts a step:

```css
type::locates -> type                       /* the type a query locates */
page-title::actions(:method.initializer)    /* positions holding an initializer */
type::keys(:first-child) -> property        /* the first key */
```

`::any` is every attribute a node has, as `*` is every element, for key-value
objects; [`part(key)`](function.md#part) gives each one's name:

```css
locale::any { file: concat("locale.", part(key), ".json"); }   /* en, fr */
```

`::x(...)` keeps the positions whose node matches, without descending into it.
A list's positions are its children: `:first-child`, `:last-child`,
`:only-child` and `:nth-child(n of S)` count within what the parentheses kept,
e.g.:

```css
type:has(::methods(.potential-action:only-child))   /* exactly one potential action */
type:has(::values(:nth-child(4)))                   /* four values or more */
```

## Scope

`:scope` is the rule's own node, and `&` the parent rule's, in a nested rule: in
`method { parameter { } }`, `:scope` is the parameter, `&` the method. In a rule
that isn't nested, `&` is `:scope`, as in CSS. `:root` is the tree's top node.

A nested rule's selector starts at the parent's node, a `>` stepping to a child
only. `&` may stand in any compound of a selector,
[once](errors.md#double-ampersand), and puts the parent's selector there:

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

A target rule's filters read the node's [attached source](tree.md#target-tree),
`#x`, `.x`, `[x]` and `:has()` alike, and a kind filter its source's kind, e.g.
`button:method.initializer` or `page:has(property#id)`. A target node's own
attributes and children are never filterable. A source node, `select()`
included, takes [no kind filter](errors.md#kind-filter-on-source): its element
names its kind.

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
