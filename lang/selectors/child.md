# Child combinator

`>`, the child combinator, steps into a child.

## Syntax

```text
<child-combinator> =
<compound-selector> ── > ── <compound-selector> ──▶
```

| Nonterminal           | Defined in                          |
| --------------------- | ----------------------------------- |
| `<compound-selector>` | [Selector](../selector.md#selector) |

```css
a > b
```

## Description

`>` takes one step. The compound selector after it tests where it lands, with
`*` for any. A child is a node an attribute holds, alone or as a list's item. So
`class > property` reaches the items of `properties`.

## Examples

```css
class > property > ui-data   /* a property's ui-data, a class's property */
```

---

**Related:**

- [Selector](../selector.md)
- [Descendant combinator](descendant.md)
- [Cross combinator](cross.md)
