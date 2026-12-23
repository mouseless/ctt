# ID selector

`#x`, an ID selector, matches a node by its [ID](../tree.md#id).

## Syntax

```text
<id-selector> =
──┬─ # ── ID ─────────────┬──▶
  ╰─ #( ── <value> ── ) ──╯
```

| Nonterminal | Defined in                              |
| ----------- | --------------------------------------- |
| `<value>`   | [Declaration](../declaration.md#values) |

```css
#x
#(value)
```

## Parameters

- `ID`: a node's [ID](../tree.md#id), as a [name](../sheet.md#names).
- `<value>`: one computed value, matched exactly.

## Errors

- [type-mismatch](../errors.md#type-mismatch): a list given to `#(...)`.

## Description

A name finds the tree name whose [kebab case](../functions/kebab.md) it is, as
[Schema](../schema.md#json-schema) kebab-cases a key. So `#order-line` finds
`OrderLine` and `order_line`, and `#orderline` doesn't.

Two tree names of one kebab case, `HTTPServer` and `HttpServer`, both match
`#http-server`. Backticks match one exactly.

A [name](../sheet.md#names) escapes a `.` as `\.`. `#(...)` takes one computed
value and matches it exactly, and none matches no node. A list there is a [type
mismatch](../errors.md#type-mismatch), and [`:some()`](some.md) matches it an
item at a time.

A [generated ID](../tree.md#id) is matched by a prefix of at least 6 lowercase
hex digits, or whole in backticks:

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
> being tested. On a target `attr()` reads its source, as it always does. So a
> selector means the same nested or flat, in `:has()` and `select()` too.
>
> In a target or a map rule, `var()` reads the target node's custom attribute
> instead, wherever it stands. [`source-var()`](../functions/source-var.md) reads the
> tested node's, in a target or a map rule.
>
> [`current()`](../functions/current.md) reads the rule's node instead: the last
> compound selector of the rule's own. [`scope()`](../functions/scope.md) reads
> at `:scope`, which is the rule's node in `select()`.
>
> [`content()`](../functions/content.md) reads what the rule reads from there
> too, never the node being tested. One of each:
>
> ```css
> class:has(> method#(attr(name of current())))   /* a method named as the class */
>
> class.entity {
>   queried-by: first(select(:root class#(scope(plural(attr(name))))));   /* Orders, for Order */
> }
>
> locale::texts {
>   content: content() first(select(:root locale#en::texts > #(content())));   /* en's text for this one */
> }
> ```

## Examples

```css
method#cancel                       /* Cancel, cancel */
method#(var(--initializer-names))   /* With, matched exactly */
```

---

**Related:**

- [Selector](../selector.md)
- [Tree](../tree.md#id)
- [`:attr()`](attr.md)
- [`:some()`](some.md)
