# `current()`

`current()` gives the rule's node. On a target, it gives its source.

## Syntax

```text
<current> =
current ── ( ──┬─────────────┬── ) ──▶
               ╰── <value> ──╯
```

```css
current()
current(attr(name))
```

## Parameters

- `<value>`: optional. A value read at the rule's node, a custom attribute
  included.

## Return value

The rule's node, or on a target its source. With a value, it gives that value
read there.

## Errors

- [call-failed](../errors.md#call-failed), as the rules are checked: a count of
  arguments its syntax doesn't take.

## Description

In a selector, a bare `attr()` or `var()` reads the node being
[tested](../selectors/id.md). There `current()` reads the node the rule applies
to. Any other node is reached from either, as its [parent](../tree.md#parent)
is.

In a target or a map rule, `var()` reads the target node's custom attribute
wherever it stands, and [`source-var()`](source-var.md) reads a source's.

## Examples

```css
class:has(> method#(attr(name of current())))   /* a method named as the class */
class:has(> method#(current(attr(name))))       /* the same */
```

```css
type:has(> method#(attr(name of attr(type)))) > property   /* the method's type */
```

---

**Related:**

- [Function](../function.md)
- [Selector](../selector.md)
- [`scope()`](scope.md)
