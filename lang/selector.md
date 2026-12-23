# Selector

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
> | a test on the element | on a target, on its    | `.x`, `#x`, `[x]` and    |
> |                       | source                 | `:source-is()` read it   |
> | `content`, generated  | `content`, the         | it gives what a          |
> |                       | pseudo-node            | pseudo-node holds, a     |
> |                       |                        | node too                 |
> | `!important`          | `!` and an order       | an order places a rule,  |
> |                       |                        | never only raises it     |
> | `@layer`, one list    | `@layer`, tiers and    | two axes, each entry     |
> |                       | levels                 | placed by `index`        |

As in CSS, a selector list holds complex selectors. A complex selector is
compound selectors joined by combinators. A compound selector is a type selector
and its subtype selectors. `TYPE` is a node type's [name](sheet.md#names):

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

A type selector never names a [family](schema.md#family). `*` right before a
family's name matches its members, a member family's included: `*panel` is any
panel, as `*` is any node.

It's [`:family()`](selectors/family.md), a subtype selector, so it follows a
type or an ID. A rule on it is checked as the list of its members:

```css
*panel { visible: true; }            /* a data-panel or a data-container */
page > *panel { title: "x"; }        /* each member checked for title */
data-panel*component { }             /* a data-panel that's a component too */
panel { visible: true; }             /* unknown-name: 'panel' is a family: write '*panel' */
```

## Nesting

In a nested rule, `&` is the parent rule's node: in `method { parameter { } }`,
`&` is the method. In a rule that isn't nested, `&` is
[`:scope`](selectors/scope.md), as in CSS.

A nested selector that doesn't start with `&` takes `& ` before it.
So `> method` is `& > method`, and `::x` is `& ::x`, an attribute of a node
under the parent's; `&::x` is the parent's own. Any other selector starts at
`:root`. So `> class` is `:root > class`, a top-level node.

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

A nested rule's type selector may name its parent's
[inline type](schema.md#inline-node-type) by its own name:
`data-table { column { } }` is `data-table data-table--column`.

A selector inside `select()`, `:has()` or a nested rule is relative to the node
it starts from. It may start with `>`, or with `::x` for that node's own
attribute, as in `select(::locates -> class)`.

## Subtype selectors

Each subtype selector has a page. Every short one but `#x` has a long form as a
pseudo-extension. Spaces are allowed there but not needed:

| Short         | Long                    | Page                                             |
| ------------- | ----------------------- | ------------------------------------------------ |
| `#order`      |                         | [ID selector](selectors/id.md)                   |
| `[id^="Get"]` | `:attr(id ^= "Get")`    | [`:attr()`](selectors/attr.md)                   |
| `.entity`     | `:attr(entity)`         | [`:attr()`](selectors/attr.md)                   |
| `..label`     | `:rel(label)`           | [`:rel()`](selectors/rel.md)                     |
| `*panel`      | `:family(panel)`        | [`:family()`](selectors/family.md)               |
| `:method`     | `:source-type(method)`  | [`:source-type()`](selectors/source-type.md)     |
| `:*`          | `:source-type(*)`       | [`:source-type()`](selectors/source-type.md)     |
| `:*panel`     | `:source-family(panel)` | [`:source-family()`](selectors/source-family.md) |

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
| `FAMILY`    | a [family](schema.md#family)'s                                   |
| `ATTRIBUTE` | any attribute's                                                  |

```text
<subtype-selector> =
──┬─ # ── ID ───────────────────────────────────────────┬──▶
  ├─ #( ── <value> ── ) ────────────────────────────────┤
  ├─ . ── EXTENSION ──┬─────────────────────────────────┤
  │                   ╰─ ( ── <subtype-selectors> ── ) ─┤
  ├─ .. ── RELATION ────────────────────────────────────┤
  ├─ [ ── <attribute-selector> ── ] ────────────────────┤
  ├─ * ── FAMILY ───────────────────────────────────────┤
  ├─ :* ──┬──────────────┬──────────────────────────────┤
  │       ╰─ FAMILY ─────╯                              │
  ╰─ <pseudo-extension> ────────────────────────────────╯

<subtype-selectors> =
──┬── <subtype-selector> ──┬──▶
  ▲                        ▼
  ╰────────────────────────╯
```

| Nonterminal            | Defined in                              |
| ---------------------- | --------------------------------------- |
| `<value>`              | [Declaration](declaration.md#values)    |
| `<attribute-selector>` | [`:attr()`](selectors/attr.md)          |
| `<pseudo-extension>`   | [Pseudo-extensions](#pseudo-extensions) |

Functions never select. A selector reads attributes, and a function only gives
a value. Order is free within a compound selector. `.a.b` and several brackets
mean "and", and `:is(.a, .b)` means "or".

## Combinators

| Combinator | Reaches                                | Page                                                             |
| ---------- | -------------------------------------- | ---------------------------------------------------------------- |
| `SPACE`    | children, at any depth                 | [Descendant combinator](selectors/descendant.md)                 |
| `>`        | a child, one step                      | [Child combinator](selectors/child.md)                           |
| `->`       | across a ref, a relation or the parent | [Cross combinator](selectors/cross.md)                           |
| `~`        | later siblings                         | [Subsequent-sibling combinator](selectors/subsequent-sibling.md) |

## Pseudo-extensions

Each pseudo-extension has a page, which shows the argument it takes. A few take
only a target node, and one only a source node, as their pages say too:

| Pseudo-extension                                   | What it matches                              | Only on     |
| -------------------------------------------------- | -------------------------------------------- | ----------- |
| [`:attr()`](selectors/attr.md)                     | a node by an attribute, as `[...]` or `.x`   |             |
| [`:every()`](selectors/every.md)                   | selectors that hold for every item of a list |             |
| [`:family()`](selectors/family.md)                 | a node whose type is a family's member       |             |
| [`:first-child`](selectors/first-child.md)         | the first position                           |             |
| [`:has()`](selectors/has.md)                       | a source node with a match under it          | source only |
| [`:is()`](selectors/is.md)                         | a node that any of its selectors matches     |             |
| [`:last-child`](selectors/last-child.md)           | the last position                            |             |
| [`:not()`](selectors/not.md)                       | a node that none of its selectors matches    |             |
| [`:nth-child()`](selectors/nth-child.md)           | the nth position                             |             |
| [`:nth-last-child()`](selectors/nth-last-child.md) | the nth position from the end                |             |
| [`:only-child`](selectors/only-child.md)           | a position alone in its list                 |             |
| [`:rel()`](selectors/rel.md)                       | a node that has a relation, as `..x`         |             |
| [`:root`](selectors/root.md)                       | the tree's top node                          |             |
| [`:scope`](selectors/scope.md)                     | the node a selector starts from              |             |
| [`:some()`](selectors/some.md)                     | selectors that hold for some item of a list  |             |
| [`:source-family()`](selectors/source-family.md)   | a target node by its source's family         | target only |
| [`:source-has()`](selectors/source-has.md)         | a target node whose source has a match       | target only |
| [`:source-is()`](selectors/source-is.md)           | a target node by its source's ancestors      | target only |
| [`:source-not()`](selectors/source-not.md)         | a target node whose source's match none      | target only |
| [`:source-type()`](selectors/source-type.md)       | a target node by its source's type           | target only |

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
| `<attribute-selector>` | [`:attr()`](selectors/attr.md)          |
| `<subtype-selectors>`  | [Subtype selectors](#subtype-selectors) |
| `<value>`              | [Declaration](declaration.md#values)    |

`NAME` is a pseudo-extension's name.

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

## Target selectors

Every subtype selector of a target rule reads the node's
[attached source](tree.md#target-tree), never the target node:

```css
button:method.initializer          /* its source is an initializer method */
page:source-has(property#id)       /* its source has an Id property */
page-title::actions(:only-child)   /* the only attachment */
```

[`*x`](selectors/family.md) is one that doesn't. It reads the target node's own
type, as a type selector does, and [`:*x`](selectors/source-family.md) reads its
source's. `:is()` and `:not()` are the others, as below:

```css
*widget { }          /* a member of the target's widget family */
label:*piece { }     /* a label built on a member of the source's piece */
```

A list's positions are the one part of the target a selector counts. After `of`,
the source's type is written `:x`, as in `:is()`. A bare type there is a
[source-only-selector](errors.md#source-only-selector):

```css
button:nth-child(1 of :method)   /* the first button whose source is a method */
button:nth-child(1 of method)    /* source-only-selector: write :method */
```

A hash's entry holds no node. So `> #key` after a target hash finds an entry by
its attachment's source, never by the entry's own key. An entry that a target
rule gives directly has no attachment, so no `#key` finds it:

```css
locale::texts > #menu   /* the entry attached to the source's menu entry */
```

A value attachment's source is the value itself. Its ID is the value, so `#x`
and `[id="x"]` read it, as a locale's texts are found by their text. A value
has no type and no other attribute. So a type selector or a test of another
attribute never matches it:

```css
page::labels(#menu)         /* the value "menu" attached */
page::labels([id="menu"])   /* the same */
page::labels(:property)     /* no value: a value has no type */
```

A target selector names the target's node type, not its source's. So these
warn per source type, as in a compound that names no type:

- [`.x` on a value](errors.md#extension-selector)
- [selectors after one](errors.md#selector-on-value), such as `[x#y]`
- a matcher that can't match its attribute's [type](errors.md#type-mismatch),
  such as `[number="3"]`

Naming the source type makes each an error, as on the source:
`:source-type(parent)[number="3"]`.

[`:is()`](selectors/is.md) and [`:not()`](selectors/not.md) read as the compound
around them does. A type there reads the target node's own type, and its
ancestors are the target node's own. The rest reads their source:

```css
input > :is(select, select-button)   /* a select or select-button under an input */
button:not(form-page *)              /* a button outside a form page */
```

[`:source-is()`](selectors/source-is.md), `:source-not()` and
[`:source-has()`](selectors/source-has.md) read the source whole. So
`button:source-is(class.entity *)` holds when the button's source sits under an
entity class.

No selector tests a target node's descendants or siblings, as they may come
later in the build. So a target node takes no [`:has()`](selectors/has.md), and
`~` and `->` read the source.

A target holds no ref. And `->` to the parent, as in `inner::outer -> outer`,
would hit an outer for an inner below it. Inside `select()`, `~` and `->` read
the source, as on a source rule.

> [!IMPORTANT]
>
> `~` and `->` are for source nodes only. A target node is matched once, when
> it's built, against its path and its source. So the target builds in one pass,
> and what grows around it later must not change that. On a target node either
> is a build [error](errors.md#source-only-selector).

---

**Related:**

- [Rule](rule.md)
- [Attribute](attribute.md)
- [Cross-link](cross-link.md)
- [Tree](tree.md)
