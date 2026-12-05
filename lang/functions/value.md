# `value()`

`value()` gives a hash entry's value, or a node itself.

## Syntax

```text
<value-of> =
value ── ( ── <value> ── ) ──▶
```

```css
value(content())
```

## Parameters

- `<value>`: a hash entry or a node.

## Return value

`value(entry)` gives the entry's value. That's what the entry reads as where a
value goes, so `content()` there is short for `value(content())`. `value(node)`
gives the node itself, as `key(node)` gives its ID.

## Errors

- [call-failed](../errors.md#call-failed), as the rules are checked: a count of
  arguments its syntax doesn't take.

## Examples

```css
:root::names { content: key(content()) value(content()); }   /* the long form */
row { self: value(content()); }                              /* the row itself, into a ref */
```

---

**Related:**

- [Function](../function.md)
- [Collection](../collection.md)
- [`key()`](key.md)
