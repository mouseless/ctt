# `:attr()`

`:attr()` matches a node by an attribute, as `[...]` or `.x` does.

## Syntax

```text
<attr> =
:attr ── ( ── <attribute-selector> ── ) ──▶
```

| Nonterminal            | Defined in                                            |
| ---------------------- | ----------------------------------------------------- |
| `<attribute-selector>` | [Subtype selectors](../selector.md#subtype-selectors) |

```css
:attr(x)
:attr(x ^= "Get")
```

## Parameters

- `<attribute-selector>`: what `[...]` holds. Spaces are allowed around its
  matcher.

## Description

`:attr(...)` is the long form of an attribute selector, `[...]`. It's also the
long form of an extension selector: `.x` is `[x]`, so it's `:attr(x)`.

## Examples

```css
method:attr(id ^= "Get")   /* method[id^="Get"] */
class:attr(entity)         /* class.entity */
```

---

**Related:**

- [Selector](../selector.md)
- [Subtype selectors](../selector.md#subtype-selectors)
- [`:rel()`](rel.md)
