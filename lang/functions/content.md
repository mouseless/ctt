# `content()`

`content()` reads what a rule reads from.

## Syntax

```text
<content> =
content ── ( ── ) ──▶
```

```css
content()
```

## Parameters

None.

## Return value

On the target, what a node's or [attachment](../target.md#map-rules)'s source
holds: a value, a node or a [hash](../collection.md#hash) entry. On the source,
the node or pseudo-node the rule is on.

A hash entry reads as its value where a value goes. In an import block, it's the
file being [placed](../import.md#placing-files).

## Errors

- [call-failed](../errors.md#call-failed), as the rules are checked: a count of
  arguments its syntax doesn't take.

## Description

A rule builds from it what [`content`](../declaration.md#content) gives a
pseudo-node.

## Examples

```css
@map    { :root { names: select(class::aliases); } }     /* an attachment per alias */
@target { :root::names { content: kebab(content()); } }  /* "Sale Order" -> "sale-order" */
```

---

**Related:**

- [Function](../function.md)
- [Target](../target.md)
- [Declaration](../declaration.md)
