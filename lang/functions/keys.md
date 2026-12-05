# `keys()`

`keys()` gives a hash's keys, or each node's ID.

## Syntax

```text
<keys> =
keys ── ( ── <value> ── ) ──▶
```

```css
keys(attr(texts))
```

## Parameters

- `<value>`: a [hash](../collection.md#hash) or nodes.

## Return value

`keys(hash)` gives the hash's keys, in order, as JavaScript's `Object.keys`
does. `keys(nodes)` gives each node's ID, as [`key()`](key.md) gives it.

## Errors

- [call-failed](../errors.md#call-failed): anything but a hash or nodes given.
- [call-failed](../errors.md#call-failed), as the rules are checked: a count of
  arguments its syntax doesn't take.

> [!NOTE]
>
> JavaScript's `Object.keys` puts keys that read as whole numbers first, in
> ascending order. Here every key keeps the order it came in.

## Examples

```css
keys(attr(texts))        /* "Order Line", "Invoice" */
keys(select(> method))   /* "Approve", "Cancel" */
```

---

**Related:**

- [Function](../function.md)
- [List functions](../function.md#list-functions)
- [`key()`](key.md)
- [Collection](../collection.md)
