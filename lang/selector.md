# Selector

> [!WARNING]
>
> Not built yet: a family as a type selector, `->` across a relation, `::x` but
> as a step to a child node, a ref, the parent or a hash's entries, or ending a
> rule that gives `content`, `:target-is()`, `:target-not()`, `..x` and
> `:rel()`.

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
> Selectors keep CSS's names, but a tree has nodes and extensions where a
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

As in CSS, a selector list holds complex selectors, a complex selector is
compound selectors joined by combinators, and a compound selector is a type
selector and its subtype selectors, `TYPE` being a node type's or a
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

A type selector names a node type of the tree the rule walks, `cttl` the [root
node](tree.md)'s, while a schema's own `cttl` takes backticks. `*`, the
universal selector, or none means any node: `.entity` is `*.entity`, while
`:root` alone is the root node.

A compound selector is never empty: it holds a type selector, `&`, a subtype
selector or a pseudo-node at least.

A type selector naming a [family](schema.md#family) behaves exactly as `:is()`
of its members, a member family's own included, and on a target as
`:target-is()` of them, `:is()` reading the source there:

```css
panel { visible: true; }            /* :target-is(data-panel, data-container) */
page > panel.list { title: "x"; }   /* page > :target-is(data-panel, data-container).list */
```

`&` is the parent rule's node, as [scope](#scope) says. A type selector before
it narrows it, where the parent's last compound names no type, `*` included;
anywhere else, it's an [error](errors.md#syntax-error):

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
it starts from, and may start with `>`, or with `::x`, that node's own
attribute, e.g. `select(::locates -> class)`.

## Subtype selectors

`#x` is an ID selector, `.x` an extension selector, `[x]` an attribute selector
and `:x` a pseudo-extension. Below, the uppercase words name:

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
[Schema](schema.md#json-schema) kebab-cases a key, so `#order-line` finds
`OrderLine` and `order_line`, and `#orderline` doesn't. Two tree names of one
kebab case, `HTTPServer` and `HttpServer`, both match `#http-server`, while
backticks match one exactly.

A [name](sheet.md#names) escapes a `.` as `\.`. `#(...)` takes one computed
value, matched exactly, a list being a [type mismatch](errors.md#type-mismatch)
that [`:some()`](#some) matches an item at a time, and a [generated
ID](tree.md#id) is matched by a prefix of 6 lowercase hex digits at least, but
whole in backticks:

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
> being tested, and on a target its source, as `attr()` always does, so a
> selector means the same nested or flat, in `:has()` and `select()` too.
> [`current()`](functions/current.md) reads the rule's node instead, the last
> compound selector of the rule's own, and [`scope()`](functions/scope.md) reads
> at `:scope`, the rule's node in `select()`:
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

Text is always quoted, unquoted text being an [error](errors.md#unquoted-text),
and compared as written, and the matchers `^=`, `$=` and `*=` compare
characters, not words. `~=` matches a list holding the value, as CSS's matches a
word in a list of them.

`<`, `<=`, `>` and `>=` compare numbers. A missing or null attribute fails
every matcher, but `=` with `none`, and one that can't match the attribute's
type is a [type mismatch](errors.md#type-mismatch) as the rules compile; in a
compound selector naming no type, a warning, skipping each node type where it
can't:

```css
class[rank="3"]       /* error: rank is a number, never a string */
class[title<3]        /* error: < compares numbers */
class[title~="x"]     /* error: ~= tests a list */
class[aliases^="A"]   /* error: ^= compares one text, not a list */
```

A call computes the operand from the node being tested, one value, as `#(...)`
does an ID, and one reading the attribute it's compared with is a
[warning](errors.md#self-comparing-operand):

```css
property[label=attr(name)]            /* a property labelled with its own name */
class[label=attr(name)] > property    /* a property of a class labelled so */
```

`none` and `empty` match what an attribute lacks. `[x=none]` matches a missing
or null attribute, which `:not([x])` can't tell from `false`, `0` or `""`.
`[x=empty]` matches its type's empty value, the one `empty` gives in a
[declaration](declaration.md#auto-none-and-empty). `~=` matches a list holding
an empty item, or a null one in a list of `json`.

Any other use is a [type mismatch](errors.md#type-mismatch), as it never
matches or always does:

```css
property[label=none]    /* no label, or a null one */
class[aliases=empty]    /* no aliases: [] */
class[aliases~=empty]   /* an empty alias among them: "" */
class[title^=empty]     /* error: always matches */
class[rank<none]        /* error: never matches */
```

`[x]` is truthiness, as in JavaScript but for lists and hashes. Presence, CSS's
meaning, wouldn't do, since the schema's defaults fill required attributes in:

```css
[x]   /* fails: missing, null, false, 0, "", an empty list or hash */
      /* passes: anything else, a child node with no attributes too */
```

`.x`, an extension selector, tests an extension, a mark or a child node, and
anything else holding a node: a ref, the parent or a role. It's `[x]` on any of
them.

On primitive data, a primitive, a list or a hash of them or `json`, or on a
relation, it's an [error](errors.md#extension-selector); in a compound selector
naming no type, a warning instead, skipping each node type where `x` holds a
value or is a relation's side.

`.x(subtype-selectors)` is `[x subtype-selectors]`, and `[a.b]` is `[a[b]]`, as
`.b` allows, on a mark, a child node, a ref, the parent or a role:

```css
class.entity                             /* a mark that's truthy */
property.ui-data                         /* a child node that's there */
property.owner                           /* a ref pointing at a node */
method.api-action([http-method="GET"])   /* a child node, or one item of a list, passing */
property.owner(.entity)                  /* the node a ref points at, passing */
```

In `[x ...]`, the subtype selectors after `x` test the node it holds or points
at, in any order, as a compound selector's do, so `[a.b#x]` is `[a#x.b]`: `#x`
tests `a`'s node, not `b`'s. They're checked against the node type `x` holds, as
a selector naming that type is, so `parent.child([rnak])` is an
[error](errors.md#unknown-attribute) when `child` has no `rnak`.

A matcher compares `x` itself, so it follows `x` alone; a selector on what `x`'s
node holds nests in brackets:

```css
property[owner.entity#order]       /* an owner, #order, that has .entity */
property[ui-data[path="orders"]]   /* its ui-data's path, not [ui-data.path="orders"] */
parameter[method[class#order]]     /* its method's parent, at any depth */
```

A mark, a primitive or a list or a hash of either holds a value, not a node, so
subtype selectors after it are an [error](errors.md#selector-on-value), or a
warning in a compound selector naming no type: `[keywords~="sale"]` tests a list
of marks, and `[rank]` a number:

```css
class.entity([id="x"])        /* error: entity is a mark */
class[rank.ranked]            /* error: rank is a number */
class.ui-data([rank#order])   /* error: rank is a number, inside parentheses too */
```

`..x` has the relation `x`, `[x[...]]` tests its far end, as across a ref,
`.role` on the far end is one, and `::x ->` crosses it
([Cross-link](cross-link.md#relations)).

Functions never select: a selector reads attributes, and a function only gives a
value. Order is free within a compound selector; `.a.b` and several brackets
mean "and", `:is(.a, .b)` "or".

## Combinators

```text
class.entity  method#delete      a space walks children, at any depth
class > property > ui-data       > steps into a child
class::locates -> class.entity   -> crosses a ref, a relation or the parent
method.initializer ~ method      ~ reaches later siblings
```

`>` and `->` take one step each; the compound selector after either tests where
it lands, `*` for any. A child is a node an attribute holds, alone or as a
list's item, so `class > property` reaches the items of `properties`. A space
never crosses refs or relations, so nothing walks in circles.

`~` reaches the later items of the same list, as positions count one list at a
time: `method#create ~ *` is the methods after create, never a property.

`->` crosses a node's [parent](tree.md#parent) as it does a ref, so a selector
starting at a node reaches what its parent holds:

```css
property::type -> type > ui-route   /* the ui-route of the property's type */
```

`->` crosses the attribute `::x` names right before it, a ref, a relation or
the parent; with no `::x`, it's a [syntax error](errors.md#syntax-error), and on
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

`NAME` is a pseudo-extension's name, each below with the argument it takes.

Every short selector has a long form, a pseudo-extension, spaces allowed but not
needed:

| Short         | Long                   |
| ------------- | ---------------------- |
| `[id^="Get"]` | `:attr(id ^= "Get")`   |
| `.entity`     | `:attr(entity)`        |
| `..label`     | `:rel(label)`          |
| `:method`     | `:source-type(method)` |

### `:attr()`

`:attr(...)` is the long form of an attribute selector, `[...]`, and of an
extension selector, `.x`, as `[x]`, spaces allowed:

```css
method:attr(id ^= "Get")   /* method[id^="Get"] */
class:attr(entity)         /* class.entity */
```

### `:every()`

`:every(list, ...)` takes what [`:some()`](#some) takes, and holds when its
selectors match for every item; an empty list, or none, matches every node, as
JavaScript's `[].every()` is true:

```css
class:every(var(--required-aliases), [aliases~=item()])   /* holding every alias */
```

### `:first-child`

`:first-child` is `:nth-child(1)`, the first position:

```css
class::keys(:first-child) -> property   /* the first key */
```

### `:has()`

`:has(...)` matches a node with a match under it, ref walks included: its
selectors start at the node, as a nested rule's do, so they may start with `>`
or `::x`:

```css
page:has(property#id)                 /* an Id property at any depth */
method:has(> parameter.from-body)     /* a parameter of its own */
class:has(::values(:nth-child(4)))    /* four values or more */
```

### `:is()`

`:is(...)` matches a node any of its selectors matches. It takes paths, as CSS's
does: a complex selector inside it ends at the node, its ancestors leading down
to it. As in CSS, a path never ends at a pseudo-node, a [syntax
error](errors.md#syntax-error):

```css
parameter:is(class.entity method > *)  /* as class.entity method > parameter */
parameter:is(method#delete > *, #id)   /* a delete's, or any named id */
method:is(class::methods)              /* error: ends at a pseudo-node */
```

### `:last-child`

`:last-child` is `:nth-last-child(1)`, the last position:

```css
class > method:last-child   /* the last method */
```

### `:not()`

`:not(...)` matches a node none of its selectors matches, each a path ending at
the node, as `:is()`'s:

```css
parameter:not(class.entity method > *)  /* any but an entity's method's */
method:not(.initializer, [is-static])   /* neither an initializer nor static */
```

### `:nth-child()`

`:nth-child(n)` matches the nth position, counting from 1, so 0 or less is a
[syntax error](errors.md#syntax-error), and `:nth-child(n of S)` the nth of those
matching `S`, positions counting as [Pseudo-nodes](#pseudo-nodes) says:

```css
class > method:nth-child(2)   /* the second method */
class > method:nth-child(0)   /* syntax-error: positions count from 1 */
```

### `:nth-last-child()`

`:nth-last-child(n of S)` is [`:nth-child()`](#nth-child) counting from the
list's end:

```css
class::methods(:nth-last-child(1))   /* the last method */
```

### `:only-child`

`:only-child` is `:first-child` and `:last-child` at once, alone in its list:

```css
page-title::actions(:only-child)   /* the only action */
```

### `:rel()`

`:rel(x)` is the long form of `..x`, a node having the
[relation](cross-link.md#relations) `x`:

```css
class:rel(label)   /* class..label */
```

### `:root`

`:root` is the tree's top node. With a type, it's still a test, as CSS's
`svg:root` is: `parent:root` is a parent that is the root, checked as a
`parent`, and only `cttl` ever is, so it [hits no node](errors.md#no-hit):

```css
:root { title: "Orders"; }   /* the top node */
parent:root { flag: true; }  /* no-hit: a parent is never the root */
```

### `:scope`

In a rule's selector, `:scope` is the tree's top node, as `:root` is.

In [`select()`](functions/select.md), it's the rule's node, on a target its
source.

A `:has()` keeps it, as CSS's does, so it's the top node in a rule's `:has()`
and the rule's node in one inside `select()`, never the node `:has()` tests:

```css
@map { form-page--input-group { inputs: select(:scope); } }   /* the group's own source */
type { holders: select(:root > namespace:has(:scope)); }        /* the namespaces holding the type */
```

`&` is the parent rule's node, in a nested rule: in `method { parameter { } }`,
`&` is the method. In a rule that isn't nested, `&` is `:scope`, as in CSS.

A nested rule's selector starts at the parent's node, a `>` stepping to a child
only; any other starts at `:root`, so `> class` is `:root > class`, a top-level
node.

`&` may stand in any compound selector of a complex selector,
[once](errors.md#double-ampersand), and puts the parent's selector there, as
written, so a space matters: `&#hit` is `class.entity#hit`, and `& #hit` a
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

### `:some()`

`:some(list, ...)` holds when its subtype selectors match the node for some item
of the list, and `:every(list, ...)` when they do for every item, as
JavaScript's `some()` and `every()` do. [`item()`](functions/item.md) reads the
item, and the list is computed from the node being tested, as `#(...)`'s value
is:

```css
@config {
  --command-names: "Execute", "Process";
  --required-aliases: "Sale", "Deal";
}

method:some(var(--command-names), #(item()))                     /* Execute or Process */
method:some(var(--command-names), [id$=item()].public)           /* ending with either, and public */
class:every(var(--required-aliases), [aliases~=item()])          /* holding every alias */
parameter:some(var(--command-names), :is(method#(item()) > *))   /* a parameter of either */
```

An empty list, or none, matches no node, as JavaScript's `[].some()` is false.
The selectors test the node itself, as `::x(...)`'s do, so a type selector or a
combinator in them is a [syntax error](errors.md#syntax-error): a path or an
alternative goes through `:is()`, as above.

## Pseudo-extensions (Target Only)

Every subtype selector of a target rule reads the node's
[attached source](tree.md#target-tree), never the target node:

```css
button:method.initializer          /* its source is an initializer method */
page:has(property#id)              /* its source has an Id property */
page-title::actions(:only-child)   /* the only attachment */
```

A list's positions are the one part of the target a selector counts.

A hash's entry holds no node, so `> #key` after a target hash finds an entry by
its attachment's source, never by the entry's own key; an entry a target rule
gives directly has no attachment, so no `#key` finds it:

```css
locale::texts > #menu   /* the entry attached to the source's menu entry */
```

A target selector names the target's node type, not its source's, so
[`.x` on a value](errors.md#extension-selector),
[selectors after one](errors.md#selector-on-value), `[x#y]`, and a matcher that
can't match its attribute's [type](errors.md#type-mismatch), `[number="3"]`,
warn per source type, as in a compound naming no type. Naming the source type,
`:source-type(parent)[number="3"]`, makes each an error, as on the source.

`:is()`, `:not()` and `:has()` read the source too, so
`button:is(class.entity *)` holds when the button's source sits under an entity
class, while [`:target-is()`](#target-is) and [`:target-not()`](#target-not)
match the target node's own ancestors.

No selector tests a target node's descendants or siblings, as they may come
later in the build: there's no `:target-has()`, and `~` and `->` read the
source. A target holds no ref, and `->` to the parent, `inner::outer -> outer`,
would hit an outer for an inner below it. Inside `select()`, `->` crosses the
source, as on a source rule.

> [!IMPORTANT]
>
> `~` and `->` are for source nodes only. A target node is matched once, when
> it's built, against its path and its source, so the target builds in one pass;
> what grows around it later must not change that. On a target node either is a
> build [error](errors.md#source-only-selector).

### `:source-type()`

`:source-type(x)`, or `:x` for short, matches a target node whose source is of
type `x`. The language's own pseudo-extensions win the short form, so `:root` is
the tree's top node, while `:source-type(root)` reaches a node type named
`root`:

```css
button:method                 /* a button built on a method */
button:source-type(method)    /* the same */
```

A source node, `select()` included, takes neither, an
[error](errors.md#source-type-on-source): its type selector names its type.

### `:target-is()`

`:target-is(...)` matches its paths against the target node's own ancestors, as
`:is()` does against its source's, each ancestor's subtype selectors still
reading its source:

```css
button:target-is(page.entity *)  /* under a page whose source is an entity */
```

A map rule takes both, as a target rule does: its node is a target node, its
ancestors built before it. A source node takes neither it nor `:target-not()`,
an [error](errors.md#target-only-selector), as it has no target ancestors.

### `:target-not()`

`:target-not(...)` is [`:target-is()`](#target-is) matching none, as `:not()` is
`:is()`:

```css
button:target-not(form-page *)   /* a button outside a form page */
```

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
positions; otherwise it starts a step:

```css
class::locates -> class                     /* the class a query locates */
page-title::actions(:method.initializer)    /* positions holding an initializer */
class::keys(:first-child) -> property       /* the first key */
```

`::x(...)` keeps the positions whose node matches, without descending into it.

After `::x`, `>` steps to the node it holds, a single child node or a
position's, and a space reaches that node or any node below it: `parent::child >
*` is the child node, and `parent::child leaf` a leaf at it or under it.

On a [hash](collection.md#hash) of values or marks, `>` steps to its entries
instead, each a pseudo-node keyed by its key, which `#` matches as it does a
node's [ID](tree.md#id): bare as names match, in backticks exactly. Entries are
children of the hash's node too, so `>` from the node reaches them without
naming the hash, which `::x` does only to settle a clash, two hashes holding the
key, or a child node with that ID:

```css
locale::texts > #greeting       /* the entry keyed greeting */
locale::texts > #`Order Line`   /* a key holding a space, exactly */
locale::texts > #order-line     /* the same key, by its kebab case */
class > #page-title             /* page-title, in any hash the class has */
```

An entry holds a value, not attributes, so a rule's declarations skip it, as
they skip a node lacking the attribute. A hash of child nodes holds nodes,
addressed as a list of them is: `class::badges > #new`.

A rule naming the hash is checked before the run, as any rule is. One not naming
it is checked there for the child nodes `#y` may be, while its entries wait for
the run, as only the tree says whether `y` is one:

```css
parent::texts > #y { content: "v"; }   /* type-mismatch before the run: an entry takes a key and a value */
parent > #y { content: "a" "b"; }      /* type-mismatch before the run: a child node y takes one string */
parent > #y { content: "v"; }          /* fits a child node y; a type-mismatch only if y is an entry */
```

Positions count within their list, as CSS counts an element among its siblings,
but one list at a time, as a node may hold several. On a node, it's the place
the node holds in its owner's list; in `::x(...)`, a list's positions, values
included. With `of S`, only those matching `S` count.

An attribute that isn't a list counts as a list of one item, so its node or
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
