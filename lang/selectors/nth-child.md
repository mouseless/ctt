# `:nth-child()`

`:nth-child()` matches the nth position in a list.

## Syntax

```text
<nth-child> =
:nth-child ── ( ── NUMBER ──┬────────────────────────────┬── ) ──▶
                            ╰─ of ── <selector-list> ────╯
```

| Nonterminal       | Defined in                          |
| ----------------- | ----------------------------------- |
| `<selector-list>` | [Selector](../selector.md#selector) |

```css
:nth-child(n)
:nth-child(n of S)
```

## Parameters

- `NUMBER`: the position, counting from 1.
- `of <selector-list>`: optional. Only the positions whose node matches it
  count.

## Errors

- [syntax-error](../errors.md#syntax-error): a position of 0 or less.

## Description

Positions count within their list, as
[Pseudo-nodes](../selector.md#pseudo-nodes) says.

> [!NOTE]
>
> CSS counts an element among all its siblings. Here positions count within one
> list, as a node may hold several. An attribute that isn't a list counts as a
> list of one.
>
> CSS also takes `An+B`, `odd` and `even`. Here it takes one number.

## Examples

```css
class > method:nth-child(2)   /* the second method */
class > method:nth-child(0)   /* syntax-error: positions count from 1 */
```

---

**Related:**

- [Selector](../selector.md)
- [`:nth-last-child()`](nth-last-child.md)
- [`:first-child`](first-child.md)
- [`nth()`](../functions/nth.md)
