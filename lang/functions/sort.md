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

- `key`: read once per item, which [`item()`](item.md) gives.

## Return value

None: it changes the list or hash its attribute holds in place, as
[`move()`](move.md) does. The items go in [`to-sorted()`](to-sorted.md)'s order.

## Errors

- [fill-outside-map](../errors.md#fill-outside-map), as the rule runs: in a
  target rule, on items map rules attached.
- [fill-outside-map](../errors.md#fill-outside-map), as the rules are checked:
  in a target rule, on a list of child nodes, a union's holding a node type
  too.
- [call-failed](../errors.md#call-failed): keys mixing numbers and texts.
- [call-failed](../errors.md#call-failed), as the rules are checked: keys that
  are JSON, booleans or an enum's names, which have no order.
- [call-failed](../errors.md#call-failed), as the rule runs: a key that is a
  node, or a boolean its type didn't tell.
- [call-failed](../errors.md#call-failed), as the rules are checked: an
  attribute holding one value.
- [call-failed](../errors.md#call-failed), as the rules are checked: a count of
  arguments its syntax doesn't take.

## Description

It runs in its attribute's phase. A source or a map rule takes it. It never
takes a list, but sorts the one its attribute holds.
[`to-sorted()`](to-sorted.md) gives a sorted list instead.

On a list of a union holding a node type, it runs in the configure. Its key
reads each item, a value or a node ([Collection](../collection.md#a-union)).

A target rule's `sort()` reorders a list of values it gave its items. On items
map rules attached, it's a [fill-outside-map](../errors.md#fill-outside-map) as
the rule runs.

`concat()` around a key gives an [enum](../data-types/enum.md)'s name as text,
so the items sort by name, as in
`sort(concat(attr(severity of item())))`.

> [!NOTE]
>
> JavaScript's `sort()` compares items as text unless a compare function is
> given, so `10` comes before `9`. Here a key is read per item, and numbers
> compare as numbers. Keys that mix numbers and texts
> [fail](../errors.md#call-failed) instead of comparing as text.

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
