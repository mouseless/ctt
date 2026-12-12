# `:attr()`

`:attr()` matches a node by an attribute, as `[...]` or `.x` does.

## Syntax

```text
<attr> =
──┬─ :attr ── ( ── <attribute-selector> ── ) ────────────┬──▶
  ├─ [ ── <attribute-selector> ── ] ─────────────────────┤
  ╰─ . ── EXTENSION ──┬──────────────────────────────────┤
                      ╰─ ( ── <subtype-selectors> ── ) ──╯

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
  ├─ NAME ────────────────┤
  ├─ true ────────────────┤
  ├─ false ───────────────┤
  ├─ none ────────────────┤
  ├─ empty ───────────────┤
  ╰─ <call> ──────────────╯
```

| Nonterminal           | Defined in                                            |
| --------------------- | ----------------------------------------------------- |
| `<subtype-selectors>` | [Subtype selectors](../selector.md#subtype-selectors) |
| `<call>`              | [Function](../function.md)                            |

```css
:attr(x)
:attr(x ^= "Get")
[x]
[x^="Get"]
.x
.x(selectors)
```

## Parameters

- `<attribute-selector>`: what `[...]` holds. Spaces are allowed around its
  matcher.
- `ATTRIBUTE`: any attribute's name.
- `EXTENSION`: a [mark](../extension.md#marks)'s,
  [child node](../extension.md#child-nodes)'s,
  [ref](../cross-link.md#references)'s, [parent](../tree.md#parent)'s or
  [role](../cross-link.md#roles)'s name.

## Errors

- [type-mismatch](../errors.md#type-mismatch), as the rules compile: a matcher
  that can't match the attribute's type, or its operand's.
- [unquoted-text](../errors.md#unquoted-text), as the rules compile: text
  without quotes, a bare name against an attribute that isn't an enum.
- [extension-selector](../errors.md#extension-selector): `.x` on primitive data
  or a relation.
- [selector-on-value](../errors.md#selector-on-value): subtype selectors after
  an attribute that holds a value.
- [unknown-attribute](../errors.md#unknown-attribute): a subtype selector after
  `x` naming what `x`'s node type lacks.
- [self-comparing-operand](../errors.md#self-comparing-operand), a warning: an
  operand that reads the attribute it's compared with.

In a compound selector that names no type, a type mismatch, an extension
selector and a selector on a value are warnings instead.

## Description

`:attr(...)` is the long form of an attribute selector, `[...]`. It's also the
long form of an extension selector: `.x` is `[x]`, so it's `:attr(x)`.

### Matchers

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
class[label=current()]            /* a node: its label is the current one */
.entity-context[generic-type-arguments~=current()]  /* a type among another's generic arguments */
```

| Matcher              | Matches                                            |
| -------------------- | -------------------------------------------------- |
| `=`                  | the value, exactly                                 |
| `^=`, `$=`, `*=`     | a text that starts with, ends with, or contains it |
| `~=`                 | a list holding it                                  |
| `<`, `<=`, `>`, `>=` | a number less, at most, more, at least             |

Which matchers a type takes, and how its operand is written, is on its page:

| Type                                           | Matchers                   |
| ---------------------------------------------- | -------------------------- |
| [`boolean`](../data-types/boolean.md#matchers) | `=`                        |
| [`enum()`](../data-types/enum.md#matchers)     | `=`, its name bare         |
| [`json`](../data-types/json.md#matchers)       | `=`                        |
| [`number`](../data-types/number.md#matchers)   | `=`, `<`, `<=`, `>`, `>=`  |
| [`string`](../data-types/string.md#matchers)   | `=`, `^=`, `$=`, `*=`      |
| [Union](../data-types/union.md#matchers)       | what any of its types take |

`~=` matches a list that holds the value, as CSS's matches a word in a list of
them. It takes what `=` takes on one item.

A missing attribute fails every matcher except `=` with `none`. A matcher that
can't match the attribute's type is a
[type mismatch](../errors.md#type-mismatch) as the rules compile.

In a compound selector that names no type, it's a warning instead. It then skips
each node type where it can't match:

```css
class[rank="3"]       /* error: rank is a number, never a string */
class[title<3]        /* error: < compares numbers */
class[title~="x"]     /* error: ~= tests a list */
class[aliases^="A"]   /* error: ^= compares one text, not a list */
```

A call computes one operand value from the node being tested, as
[`#(...)`](id.md) does an ID. A call giving none compares as `none`. A call that
reads the attribute it's compared with is a
[warning](../errors.md#self-comparing-operand):

```css
property[label=attr(name)]            /* a property labelled with its own name */
class[label=attr(name)] > property    /* a property of a class labelled so */
```

On a to-one ref or relation, `=` takes a call giving a node, and so does `~=` on
a list of them. They compare nodes, not IDs, as in `class[label=current()]`.

A value against a ref, a node against an attribute holding values, a node type
the ref never holds, `=` on a list and `~=` on a to-one are each a
[type mismatch](../errors.md#type-mismatch) as the rules compile:

```css
class[label="Order/Name"]   /* error: a value against a ref */
class[title=current()]      /* error: a node against a value */
class[keys=current()]       /* error: = on a list */
class[label~=current()]     /* error: ~= on a to-one */
```

`none` and `empty` match what an attribute lacks. `[x=none]` matches a missing
attribute, which `:not([x])` can't tell from `false`, `0` or `""`.
`[x=empty]` matches its type's empty value, the one `empty` gives in a
[declaration](../declaration.md#auto-none-and-empty).

`~=` with them matches a list that holds an empty item.

Any other use is a [type mismatch](../errors.md#type-mismatch), since it never
matches or always does:

```css
property[label=none]    /* no label */
class[aliases=empty]    /* no aliases: [] */
class[aliases~=empty]   /* an empty alias among them: "" */
class[title^=empty]     /* error: always matches */
class[rank<none]        /* error: never matches */
```

### Truthiness

`[x]` is truthiness, as in JavaScript except for lists and hashes. Presence,
CSS's meaning, wouldn't do, since the schema's defaults fill required attributes
in:

```css
[x]   /* fails: missing, false, 0, "", an empty list or hash */
      /* on json too: json(null), json(false), json(0), json(""), json([]), json({}) */
      /* passes: anything else, a child node with no attributes too */
```

### Extension selector

`.x`, an extension selector, tests an extension: a mark or a child node. It also
tests anything else that holds a node: a ref, the parent or a role. It's `[x]`
on any of them.

On primitive data it's an [error](../errors.md#extension-selector). Primitive
data is a primitive, a list or a hash of them, or `json`. A relation is an error
too. In a compound selector that names no type, it's a warning instead. It then
skips each node type where `x` holds a value or is a relation's side.

On a [union](../data-types/union.md) holding an extension, `.x` is `[x]`. It
passes on a node, and on a truthy value. It's an error only on a value union.

`.x(subtype-selectors)` is `[x subtype-selectors]`, and `[a.b]` is `[a[b]]`, as
`.b` allows. That works on a mark, a child node, a ref, the parent or a role:

```css
class.entity                             /* a mark that's truthy */
property.ui-data                         /* a child node that's there */
property.owner                           /* a ref pointing at a node */
method.api-action([http-method="GET"])   /* a child node, or one item of a list, passing */
property.owner(.entity)                  /* the node a ref points at, passing */
```

### Selectors on the node it holds

In `[x ...]`, the subtype selectors after `x` test the node it holds or points
at. They test it in any order, as a compound selector's do. So `[a.b#x]` is
`[a#x.b]`, and `#x` tests `a`'s node, not `b`'s.

They're checked against the node type `x` holds, as a selector that names that
type is. So `parent.child([rnak])` is an [error](../errors.md#unknown-attribute)
when `child` has no `rnak`.

A matcher compares `x` itself, so it follows `x` alone. A selector on what `x`'s
node holds nests in brackets:

```css
property[owner.entity#order]       /* an owner, #order, that has .entity */
property[ui-data[path="orders"]]   /* its ui-data's path, not [ui-data.path="orders"] */
parameter[method[class#order]]     /* its method's parent, at any depth */
```

A mark, a primitive, or a list or hash of either holds a value, not a node. So
subtype selectors after it are an [error](../errors.md#selector-on-value). In a
compound selector that names no type, they're a warning instead.
`[keywords~="sale"]` tests a list of marks, and `[rank]` tests a number:

```css
class.entity([id="x"])        /* error: entity is a mark */
class[rank.ranked]            /* error: rank is a number */
class.ui-data([rank#order])   /* error: rank is a number, inside parentheses too */
```

On a [union](../data-types/union.md) holding a node type, they test the node.
A value fails them, never an error. They're checked against each node type the
union holds, an [error](../errors.md#unknown-attribute) only where none has the
attribute.

`page > label` and `page::title > label` step into the node, as into any child
node:

```css
page[title[text]]       /* a label whose text is truthy; a string fails */
page.title(#main)       /* the node's ID is main */
```

On a [`node`](../extension.md#child-nodes), they're checked against every node
type, an error only where none has the attribute. A node whose type lacks it
fails them:

```css
card[holder[text]]      /* holder: node; a node whose text is truthy */
card.holder(#x)         /* the node's ID is x */
```

On a [family](../schema.md#family), they're checked against each of its
members, a member family's included, an error only where none has the
attribute. A node whose member lacks it fails them:

```css
card[part[text]]        /* part: piece; a member whose text is truthy */
card::part > *          /* the member it holds, of any type */
```

## Examples

```css
method:attr(id ^= "Get")   /* method[id^="Get"] */
class:attr(entity)         /* class.entity */
```

---

**Related:**

- [Selector](../selector.md)
- [Subtype selectors](../selector.md#subtype-selectors)
- [ID selector](id.md)
- [`:rel()`](rel.md)
