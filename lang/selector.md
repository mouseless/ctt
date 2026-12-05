# Selector

> [!WARNING]
>
> Not built yet:
>
> - a family as a type selector
> - `->` across a relation
> - `::x` other than as a step to a child node, a ref, the parent or a hash's
>   entries, or ending a rule that gives `content`
> - `:target-is()` and `:target-not()`
> - `..x` and `:rel()`

A selector picks the nodes a [rule](rule.md) applies to, as CSS picks elements:

```text
class.entity method#delete[id^="Del"]
│     │      │     │      └ attribute selector
│     │      │     └ ID selector
│     │      └ type selector: a node type
│     └ extension selector: a mark, a child node, or a node it reaches, [entity]
└ type selector; a space walks down to a node under it
```

> [!NOTE]
>
> Selectors keep CSS's names. But a tree has nodes and extensions where a
> document has elements and classes, so the names built on those change:
>
> | CSS               | Here               | Why                               |
> | ----------------- | ------------------ | --------------------------------- |
> | element type      | node type          | a tree holds nodes, not elements  |
> | subclass selector | subtype selector   | it narrows a node type to some of |
> |                   |                    | its nodes                         |
> | class selector    | extension selector | `.x` tests an extension, or a     |
> |                   |                    | node it reaches                   |
> | pseudo-class      | pseudo-extension   | `:x` is a test by name, or a long |
> |                   |                    | form                              |
> | pseudo-element    | pseudo-node        | `::x` is an attribute acting as a |
> |                   |                    | node                              |
>
> A few meanings change too:
>
> | CSS                   | Here                   | Why                      |
> | --------------------- | ---------------------- | ------------------------ |
> | `#x`, exact           | `#x`, a name           | the tree's name in kebab |
> |                       |                        | case, as names match     |
> | `[x]`, presence       | `[x]`, truthiness      | defaults fill required   |
> |                       |                        | attributes in            |
> | `~=`, a word          | `~=`, a list's item    | attributes hold lists,   |
> |                       |                        | not words                |
> | `~`, later siblings   | `~`, source nodes only | a target node is matched |
> |                       |                        | once, when built         |
> | `:x`, a pseudo-class  | `:x`, a node type too  | short for                |
> |                       |                        | `:source-type(x)`, on a  |
> |                       |                        | target                   |
> | a test on the element | on a target, on its    | `.x`, `#x`, `[x]`,       |
> |                       | source                 | `:is()`, `:not()` and    |
> |                       |                        | `:has()` read it         |
> | `content`, generated  | `content`, the         | it gives what a          |
> |                       | pseudo-node            | pseudo-node holds, a     |
> |                       |                        | node too                 |
> | `!important`          | `!` and an order       | an order places a rule,  |
> |                       |                        | never only raises it     |
> | `@layer`, one list    | `@layer`, tiers and    | two axes, each entry     |
> |                       | levels                 | placed by `index`        |

As in CSS, a selector list holds complex selectors. A complex selector is
compound selectors joined by combinators. A compound selector is a type selector
and its subtype selectors. `TYPE` is a node type's or a
[family](schema.md#family)'s [name](sheet.md#names):

```text
<selector-list> =
──┬── <complex-selector> ──┬──▶
  ▲                        ▼
  ╰────────── , ───────────╯

<complex-selector> =
──┬─────┬── <compound-selector> ──┬───────────────────────────────────────────┬──▶
  ╰─ > ─╯                         ╰─┬── <combinator> ── <compound-selector> ──┤
                                    ▲                                         ▼
                                    ╰─────────────────────────────────────────╯

<combinator> =
──┬─ SPACE ─┬──▶
  ├─ > ─────┤
  ├─ -> ────┤
  ╰─ ~ ─────╯

<compound-selector> =
──┬───────────────────┬──┬──────────────────────────┬──┬─────────────────┬──▶
  ├─┬─ TYPE ─┬──┬─────┤  ╰─┬── <subtype-selector> ──┤  ╰─ <pseudo-node> ─╯
  │ ├─ * ────┤  ╰─ & ─┤    ▲                        ▼
  │ ╰─ cttl ─╯        │    ╰────────────────────────╯
  ╰─ & ───────────────╯
```

| Nonterminal          | Defined in                              |
| -------------------- | --------------------------------------- |
| `<subtype-selector>` | [Subtype selectors](#subtype-selectors) |
| `<pseudo-node>`      | [Pseudo-nodes](#pseudo-nodes)           |

```css
class.entity method#delete { dangerous: auto; }   /* two compounds, a space between */
class#order, class#line { entity: auto; }         /* two selectors */
.entity method#delete { dangerous: auto; }        /* no type selector: any type */

class.entity {
  > method#delete { dangerous: auto; }            /* class.entity > method#delete */
  module & { route: "/modules"; }                 /* module class.entity */
}
```

A type selector names a node type of the tree the rule walks. `cttl` names the
[root node](tree.md)'s type, and a schema's own `cttl` takes backticks. `*`, the
universal selector, means any node, and so does no type selector. So `.entity`
is `*.entity`, while `:root` alone is the root node.

A compound selector is never empty. It holds at least a type selector, `&`, a
subtype selector or a pseudo-node.

A type selector that names a [family](schema.md#family) behaves exactly as
`:is()` of its members, a member family's own included. On a target it behaves
as `:target-is()` of them, since `:is()` reads the source there:

```css
panel { visible: true; }            /* :target-is(data-panel, data-container) */
page > panel.list { title: "x"; }   /* page > :target-is(data-panel, data-container).list */
```

## Nesting

In a nested rule, `&` is the parent rule's node: in `method { parameter { } }`,
`&` is the method. In a rule that isn't nested, `&` is
[`:scope`](selectors/scope.md), as in CSS.

A nested rule's selector starts at the parent's node, and a `>` steps to a child
only. Any other selector starts at `:root`. So `> class` is `:root > class`, a
top-level node.

`&` may stand in any compound selector of a complex selector, but only
[once](errors.md#double-ampersand). It puts the parent's selector there as
written, so a space matters. `&#hit` is `class.entity#hit`, and `& #hit` is a
`#hit` under it:

```css
class.entity {
  > method { }            /* class.entity > method */
  &.query { }             /* class.entity.query, the same compound selector */
  &::ui-route { }         /* class.entity::ui-route */
  module & { }            /* module class.entity */
  module & > method { }   /* module class.entity > method */
}
```

A type selector before `&` narrows it where the parent's last compound names no
type, `*` included. Anywhere else, it's an [error](errors.md#syntax-error):

```css
.entity {
  class& { }    /* class.entity */
  &class { }    /* error: the type goes first */
}

parent > * {
  child& { }    /* parent > child */
}

class {
  method& { }   /* error: class names a type already */
}
```

A selector inside `select()`, `:has()` or a nested rule is relative to the node
it starts from. It may start with `>`, or with `::x` for that node's own
attribute, as in `select(::locates -> class)`.

## Subtype selectors

`#x` is an ID selector, `.x` is an extension selector, `[x]` is an attribute
selector and `:x` is a pseudo-extension. Below, the uppercase words name:

| Word        | Names                                                            |
| ----------- | ---------------------------------------------------------------- |
| `ID`        | a node's [ID](tree.md#id)                                        |
| `EXTENSION` | a [mark](extension.md#marks)'s,                                  |
|             | [child node](extension.md#child-nodes)'s,                        |
|             | [ref](cross-link.md#references)'s, [parent](tree.md#parent)'s or |
|             | [role](cross-link.md#roles)'s name                               |
| `RELATION`  | a [relation](cross-link.md#relations)'s                          |
| `ATTRIBUTE` | any attribute's                                                  |

```text
<subtype-selector> =
──┬─ # ── ID ───────────────────────────────────────────┬──▶
  ├─ #( ── <value> ── ) ────────────────────────────────┤
  ├─ . ── EXTENSION ──┬─────────────────────────────────┤
  │                   ╰─ ( ── <subtype-selectors> ── ) ─┤
  ├─ .. ── RELATION ────────────────────────────────────┤
  ├─ [ ── <attribute-selector> ── ] ────────────────────┤
  ╰─ <pseudo-extension> ────────────────────────────────╯

<subtype-selectors> =
──┬── <subtype-selector> ──┬──▶
  ▲                        ▼
  ╰────────────────────────╯

<attribute-selector> =
ATTRIBUTE ──┬────────────────────────────────┬──▶
            ├─ <attr-matcher> ── <operand> ──┤
            ╰─ <subtype-selectors> ──────────╯

<attr-matcher> =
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
  ├─ none ────────────────┤
  ├─ empty ───────────────┤
  ╰─ <call> ──────────────╯
```

| Nonterminal          | Defined in                              |
| -------------------- | --------------------------------------- |
| `<value>`            | [Declaration](declaration.md#values)    |
| `<call>`             | [Function](function.md)                 |
| `<pseudo-extension>` | [Pseudo-extensions](#pseudo-extensions) |

A name finds the tree name whose [kebab case](functions/kebab.md) it is, as
[Schema](schema.md#json-schema) kebab-cases a key. So `#order-line` finds
`OrderLine` and `order_line`, and `#orderline` doesn't.

Two tree names of one kebab case, `HTTPServer` and `HttpServer`, both match
`#http-server`. Backticks match one exactly.

A [name](sheet.md#names) escapes a `.` as `\.`. `#(...)` takes one computed
value and matches it exactly. A list there is a
[type mismatch](errors.md#type-mismatch), and [`:some()`](selectors/some.md)
matches it an item at a time.

A [generated ID](tree.md#id) is matched by a prefix of at least 6 lowercase hex
digits, or whole in backticks:

```css
class#order-line                          /* OrderLine */
class#order\.line                         /* Order.Line, a dot in its name */
class#`OrderLine`                         /* OrderLine only, matched exactly */
class#http-server                         /* HTTPServer and HttpServer both */
class#`List<T>`                           /* symbols, as the tree writes them */
ui-route#xd70be5                          /* a generated ID, by a prefix of it */
ui-route#`xd70be58c5fea14dc`              /* in backticks, only the whole ID */
method#(var(--initializer-names))         /* With, from a custom attribute */
```

> [!NOTE]
>
> Inside `#(...)` and a computed operand, `attr()` and `var()` read the node
> being tested. On a target they read its source, as `attr()` always does. So a
> selector means the same nested or flat, in `:has()` and `select()` too.
>
> [`current()`](functions/current.md) reads the rule's node instead: the last
> compound selector of the rule's own. [`scope()`](functions/scope.md) reads at
> `:scope`, which is the rule's node in `select()`:
>
> ```css
> class:has(> method#(attr(name of current())))   /* a method named as the class */
>
> class.entity {
>   queried-by: first(select(:root class#(scope(plural(attr(name))))));   /* Orders, for Order */
> }
> ```

An attribute selector compares an attribute to a value, or tests it:

```css
method[id^="Get"]                 /* starts with */
property[id$="Description"]       /* ends with */
class[id*="Order"]                /* contains */
class[id="Order"]                 /* is, exactly: case and all */
class[aliases~="Sale"]            /* a list holding it */
class[abstract=false]             /* numbers and booleans are bare */
class[rank]                       /* truthy */
[value>=100][value<200]           /* a range, as media queries write it */
class.entity                      /* has the mark, as [entity] */
property[ui-data[visible]]        /* its child node's attribute */
parameter[method#update]          /* its parent: a parameter of update */
property[property-type[is-enum]]  /* across a ref */
```

Text is always quoted, and unquoted text is an
[error](errors.md#unquoted-text). It's compared as written. The matchers `^=`,
`$=` and `*=` compare characters, not words. `~=` matches a list that holds the
value, as CSS's matches a word in a list of them.

`<`, `<=`, `>` and `>=` compare numbers. A missing or null attribute fails
every matcher except `=` with `none`. A matcher that can't match the attribute's
type is a [type mismatch](errors.md#type-mismatch) as the rules compile.

In a compound selector that names no type, it's a warning instead. It then skips
each node type where it can't match:

```css
class[rank="3"]       /* error: rank is a number, never a string */
class[title<3]        /* error: < compares numbers */
class[title~="x"]     /* error: ~= tests a list */
class[aliases^="A"]   /* error: ^= compares one text, not a list */
```

A call computes one operand value from the node being tested, as `#(...)` does
an ID. A call that reads the attribute it's compared with is a
[warning](errors.md#self-comparing-operand):

```css
property[label=attr(name)]            /* a property labelled with its own name */
class[label=attr(name)] > property    /* a property of a class labelled so */
```

`none` and `empty` match what an attribute lacks. `[x=none]` matches a missing
or null attribute, which `:not([x])` can't tell from `false`, `0` or `""`.
`[x=empty]` matches its type's empty value, the one `empty` gives in a
[declaration](declaration.md#auto-none-and-empty).

`~=` with them matches a list that holds an empty item, or a null one in a list
of `json`.

Any other use is a [type mismatch](errors.md#type-mismatch), since it never
matches or always does:

```css
property[label=none]    /* no label, or a null one */
class[aliases=empty]    /* no aliases: [] */
class[aliases~=empty]   /* an empty alias among them: "" */
class[title^=empty]     /* error: always matches */
class[rank<none]        /* error: never matches */
```

`[x]` is truthiness, as in JavaScript except for lists and hashes. Presence,
CSS's meaning, wouldn't do, since the schema's defaults fill required
attributes in:

```css
[x]   /* fails: missing, null, false, 0, "", an empty list or hash */
      /* passes: anything else, a child node with no attributes too */
```

`.x`, an extension selector, tests an extension: a mark or a child node. It also
tests anything else that holds a node: a ref, the parent or a role. It's `[x]`
on any of them.

On primitive data it's an [error](errors.md#extension-selector). Primitive data
is a primitive, a list or a hash of them, or `json`. A relation is an error too.
In a compound selector that names no type, it's a warning instead. It then skips
each node type where `x` holds a value or is a relation's side.

`.x(subtype-selectors)` is `[x subtype-selectors]`, and `[a.b]` is `[a[b]]`, as
`.b` allows. That works on a mark, a child node, a ref, the parent or a role:

```css
class.entity                             /* a mark that's truthy */
property.ui-data                         /* a child node that's there */
property.owner                           /* a ref pointing at a node */
method.api-action([http-method="GET"])   /* a child node, or one item of a list, passing */
property.owner(.entity)                  /* the node a ref points at, passing */
```

In `[x ...]`, the subtype selectors after `x` test the node it holds or points
at. They test it in any order, as a compound selector's do. So `[a.b#x]` is
`[a#x.b]`, and `#x` tests `a`'s node, not `b`'s.

They're checked against the node type `x` holds, as a selector that names that
type is. So `parent.child([rnak])` is an [error](errors.md#unknown-attribute)
when `child` has no `rnak`.

A matcher compares `x` itself, so it follows `x` alone. A selector on what
`x`'s node holds nests in brackets:

```css
property[owner.entity#order]       /* an owner, #order, that has .entity */
property[ui-data[path="orders"]]   /* its ui-data's path, not [ui-data.path="orders"] */
parameter[method[class#order]]     /* its method's parent, at any depth */
```

A mark, a primitive, or a list or hash of either holds a value, not a node. So
subtype selectors after it are an [error](errors.md#selector-on-value). In a
compound selector that names no type, they're a warning instead.
`[keywords~="sale"]` tests a list of marks, and `[rank]` tests a number:

```css
class.entity([id="x"])        /* error: entity is a mark */
class[rank.ranked]            /* error: rank is a number */
class.ui-data([rank#order])   /* error: rank is a number, inside parentheses too */
```

For a relation `x`:

- `..x` has the relation
- `[x[...]]` tests its far end, as across a ref
- `.role` on the far end is one
- `::x ->` crosses it

[Cross-link](cross-link.md#relations) has the details.

Functions never select. A selector reads attributes, and a function only gives
a value. Order is free within a compound selector. `.a.b` and several brackets
mean "and", and `:is(.a, .b)` means "or".

## Combinators

```text
class.entity  method#delete      a space walks children, at any depth
class > property > ui-data       > steps into a child
class::locates -> class.entity   -> crosses a ref, a relation or the parent
method.initializer ~ method      ~ reaches later siblings
```

`>` and `->` take one step each. The compound selector after either tests where
it lands, with `*` for any. A child is a node an attribute holds, alone or as a
list's item. So `class > property` reaches the items of `properties`. A space
never crosses refs or relations, so nothing walks in circles.

`~` reaches the later items of the same list, as positions count one list at a
time. So `method#create ~ *` is the methods after create, never a property.

`->` crosses a node's [parent](tree.md#parent) as it does a ref, so a selector
starting at a node reaches what its parent holds:

```css
property::type -> type > ui-route   /* the ui-route of the property's type */
```

`->` crosses the attribute `::x` names right before it: a ref, a relation or
the parent. With no `::x`, it's a [syntax error](errors.md#syntax-error). On
another attribute it has [nothing to cross](errors.md#nothing-to-cross):

```css
parent::pointer -> parent   /* pointer: a ref */
child::parent -> parent     /* the child's parent */
parent#a -> parent          /* syntax-error: no ::x to cross */
parent::box -> box          /* nothing-to-cross: box is a child node */
```

## Pseudo-extensions

```text
<pseudo-extension> =
: ── NAME ──┬───────────────────────────────┬──▶
            ╰─ ( ── <pseudo-argument> ── ) ─╯

<pseudo-argument> =
──┬─ <selector-list> ───────────────────────────┬──▶
  ├─ <attribute-selector> ──────────────────────┤
  ├─ <value> ── , ── <subtype-selectors> ───────┤
  ╰─ NUMBER ──┬───────────────────────────┬─────╯
              ╰─ of ── <selector-list> ───╯
```

| Nonterminal            | Defined in                              |
| ---------------------- | --------------------------------------- |
| `<selector-list>`      | [Selector](#selector)                   |
| `<attribute-selector>` | [Subtype selectors](#subtype-selectors) |
| `<subtype-selectors>`  | [Subtype selectors](#subtype-selectors) |
| `<value>`              | [Declaration](declaration.md#values)    |

`NAME` is a pseudo-extension's name. Each one's page shows the argument it
takes:

| Pseudo-extension                                   | What it matches                              |
| -------------------------------------------------- | -------------------------------------------- |
| [`:attr()`](selectors/attr.md)                     | a node by an attribute, as `[...]` or `.x`   |
| [`:every()`](selectors/every.md)                   | selectors that hold for every item of a list |
| [`:first-child`](selectors/first-child.md)         | the first position                           |
| [`:has()`](selectors/has.md)                       | a node with a match under it                 |
| [`:is()`](selectors/is.md)                         | a node that any of its selectors matches     |
| [`:last-child`](selectors/last-child.md)           | the last position                            |
| [`:not()`](selectors/not.md)                       | a node that none of its selectors matches    |
| [`:nth-child()`](selectors/nth-child.md)           | the nth position                             |
| [`:nth-last-child()`](selectors/nth-last-child.md) | the nth position from the end                |
| [`:only-child`](selectors/only-child.md)           | a position alone in its list                 |
| [`:rel()`](selectors/rel.md)                       | a node that has a relation, as `..x`         |
| [`:root`](selectors/root.md)                       | the tree's top node                          |
| [`:scope`](selectors/scope.md)                     | the node a selector starts from              |
| [`:some()`](selectors/some.md)                     | selectors that hold for some item of a list  |

Every short selector has a long form as a pseudo-extension. Spaces are allowed
there but not needed:

| Short         | Long                   |
| ------------- | ---------------------- |
| `[id^="Get"]` | `:attr(id ^= "Get")`   |
| `.entity`     | `:attr(entity)`        |
| `..label`     | `:rel(label)`          |
| `:method`     | `:source-type(method)` |

## Pseudo-extensions (Target Only)

Every subtype selector of a target rule reads the node's
[attached source](tree.md#target-tree), never the target node:

```css
button:method.initializer          /* its source is an initializer method */
page:has(property#id)              /* its source has an Id property */
page-title::actions(:only-child)   /* the only attachment */
```

A list's positions are the one part of the target a selector counts.

A hash's entry holds no node. So `> #key` after a target hash finds an entry by
its attachment's source, never by the entry's own key. An entry that a target
rule gives directly has no attachment, so no `#key` finds it:

```css
locale::texts > #menu   /* the entry attached to the source's menu entry */
```

A target selector names the target's node type, not its source's. So these
warn per source type, as in a compound that names no type:

- [`.x` on a value](errors.md#extension-selector)
- [selectors after one](errors.md#selector-on-value), such as `[x#y]`
- a matcher that can't match its attribute's [type](errors.md#type-mismatch),
  such as `[number="3"]`

Naming the source type makes each an error, as on the source:
`:source-type(parent)[number="3"]`.

[`:is()`](selectors/is.md), [`:not()`](selectors/not.md) and
[`:has()`](selectors/has.md) read the source too. So `button:is(class.entity *)`
holds when the button's source sits under an entity class.

[`:target-is()`](selectors/target-is.md) and
[`:target-not()`](selectors/target-not.md) match the target node's own ancestors
instead.

No selector tests a target node's descendants or siblings, as they may come
later in the build. There's no `:target-has()`, and `~` and `->` read the
source.

A target holds no ref. And `->` to the parent, as in `inner::outer -> outer`,
would hit an outer for an inner below it. Inside `select()`, `->` crosses the
source, as on a source rule.

> [!IMPORTANT]
>
> `~` and `->` are for source nodes only. A target node is matched once, when
> it's built, against its path and its source. So the target builds in one pass,
> and what grows around it later must not change that. On a target node either
> is a build [error](errors.md#source-only-selector).

The pseudo-extensions only a target node takes:

| Pseudo-extension                             | What it matches                          |
| -------------------------------------------- | ---------------------------------------- |
| [`:source-type()`](selectors/source-type.md) | a target node by its source's type       |
| [`:target-is()`](selectors/target-is.md)     | a target node by its own ancestors       |
| [`:target-not()`](selectors/target-not.md)   | a target node whose ancestors match none |

## Pseudo-nodes

```text
<pseudo-node> =
:: ── ATTRIBUTE ──┬───────────────────────────────────┬──▶
                  ╰─ ( ── <subtype-selectors> ── ) ───╯
```

| Nonterminal           | Defined in                              |
| --------------------- | --------------------------------------- |
| `<subtype-selectors>` | [Subtype selectors](#subtype-selectors) |

`::x`, a pseudo-node, is attribute `x` as a part of its node, as CSS's
pseudo-element is a part of an element. Alone, it's only for
[`content`](declaration.md#content), an export's `file`, or a list's or hash's
positions. Otherwise it starts a step:

```css
class::locates -> class                     /* the class a query locates */
page-title::actions(:method.initializer)    /* positions holding an initializer */
class::keys(:first-child) -> property       /* the first key */
```

`::x(...)` keeps the positions whose node matches, without descending into it.

After `::x`, `>` steps to the node it holds: a single child node or a
position's. A space reaches that node or any node below it. So
`parent::child > *` is the child node, and `parent::child leaf` is a leaf at it
or under it.

On a [hash](collection.md#hash) of values or marks, `>` steps to its entries
instead. Each is a pseudo-node keyed by its key. `#` matches the key as it does
a node's [ID](tree.md#id): bare as names match, or exactly in backticks.

Entries are children of the hash's node too. So `>` from the node reaches them
without naming the hash. `::x` names it only to settle a clash: two hashes that
hold the key, or a child node with that ID:

```css
locale::texts > #greeting       /* the entry keyed greeting */
locale::texts > #`Order Line`   /* a key holding a space, exactly */
locale::texts > #order-line     /* the same key, by its kebab case */
class > #page-title             /* page-title, in any hash the class has */
```

An entry holds a value, not attributes. So a rule's declarations skip it, as
they skip a node that lacks the attribute. A hash of child nodes holds nodes,
addressed as a list of them is: `class::badges > #new`.

A rule that names the hash is checked before the run, as any rule is. One that
doesn't name it is checked there for the child nodes `#y` may be. Its entries
wait for the run, as only the tree says whether `y` is one:

```css
parent::texts > #y { content: "v"; }   /* type-mismatch before the run: an entry takes a key and a value */
parent > #y { content: "a" "b"; }      /* type-mismatch before the run: a child node y takes one string */
parent > #y { content: "v"; }          /* fits a child node y; a type-mismatch only if y is an entry */
```

Positions count within their list, as CSS counts an element among its siblings.
But they count one list at a time, as a node may hold several. On a node, it's
the place the node holds in its owner's list. In `::x(...)`, it's a list's
positions, values included. With `of S`, only those that match `S` count.

An attribute that isn't a list counts as a list of one item. So its node or
value is first, last and only:

```css
class > method:nth-child(2)                                                                 /* the second method */
property > ui-data:only-child                                                               /* a single child node, always */
property > ui-data:nth-child(2)                                                             /* never */
class::methods(:nth-child(1 of .potential-action):nth-last-child(1 of .potential-action))   /* the only potential action */
class:has(::values(:nth-child(4)))                                                          /* four values or more */
```

---

**Related:**

- [Rule](rule.md)
- [Attribute](attribute.md)
- [Cross-link](cross-link.md)
- [Tree](tree.md)
