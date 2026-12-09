# `key()`

`key()` gives a hash entry's key, or a node's ID.

## Syntax

```text
<key-of> =
key ── ( ── <value> ── ) ──▶
```

```css
key(content())
```

## Parameters

- `<value>`: a hash entry or a node.

## Return value

`key(entry)` gives the entry's key, as [`keys()`](keys.md) gives a whole hash's.
`key(node)` gives the node's [ID](../tree.md#id), whatever attribute `source-id`
names, as `#` tests either.

## Errors

- [too-many-nodes](../errors.md#too-many-nodes): several nodes given, as it
  gives one key.
- [call-failed](../errors.md#call-failed), as the rules are checked: a count of
  arguments its syntax doesn't take.

## Examples

```css
:root::names { content: key(content()) content(); }   /* "page-title" "Order Line" */
row { text: key(content()); }                          /* its ID, even under source-id: "name" */
```

---

**Related:**

- [Function](../function.md)
- [Collection](../collection.md)
- [`value()`](value.md)
