# `sort()`

`sort()` sorts the list or hash rules fill, in its keys' order, as JavaScript's
`sort()` does.

## Syntax

```text
<sort> =
sort ── ( ── <value> ── ) ──▶
```

```css
sort(key)
```

## Parameters

- `key`: read once per item, [`item()`](item.md) giving it.

## Return value

None: it changes the list or hash its attribute holds, in place, as
[`move()`](move.md) moves in it. The items go in
[`to-sorted()`](to-sorted.md)'s order.

## Errors

- [fill-outside-map](../errors.md#fill-outside-map), as the rule runs: in a
  target rule, on items map rules attached.
- [call-failed](../errors.md#call-failed): keys mixing numbers and texts.
- [call-failed](../errors.md#call-failed), as the rules are checked: an
  attribute holding one value.
- [call-failed](../errors.md#call-failed), as the rules are checked: a count of
  arguments its syntax doesn't take.

## Description

It runs in its attribute's phase. A source or a map rule takes it. It never
takes a list: it sorts the one its attribute holds, where
[`to-sorted()`](to-sorted.md) gives a list sorted.

A target rule's `sort()` reorders a list of values it gave its items. On items
map rules attached, it's a [fill-outside-map](../errors.md#fill-outside-map) as
the rule runs.

## Examples

```css
@source {
  locale { aliases: sort(item()); }                       /* "en", "fr" */
  locale { texts: sort(key(item())); }                    /* the entries by key */
  class { properties: sort(attr(order of item(), 0)); }   /* -10 first, the rest as they stand */
}

@map {
  fieldset { fields: sort(attr(order of attr(ui-data of item()))); }   /* those without an order last */
}

@target {
  page { names: "Name", "Id"; }
  page { names: sort(item()); }   /* "Id", "Name", a list it gave */
}
```

---

**Related:**

- [Function](../function.md)
- [Collection](../collection.md)
- [`item()`](item.md)
- [`move()`](move.md)
- [`to-sorted()`](to-sorted.md)
