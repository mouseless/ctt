# `:nth-last-child()`

`:nth-last-child()` matches the nth position from a list's end.

## Syntax

```text
<nth-last-child> =
:nth-last-child ── ( ── NUMBER ──┬────────────────────────────┬── ) ──▶
                                 ╰─ of ── <selector-list> ────╯
```

| Nonterminal       | Defined in                          |
| ----------------- | ----------------------------------- |
| `<selector-list>` | [Selector](../selector.md#selector) |

```css
:nth-last-child(n)
:nth-last-child(n of S)
```

## Parameters

- `NUMBER`: the position, counting from 1 at the end.
- `of <selector-list>`: optional. Only the positions whose node matches it
  count.

## Errors

- [syntax-error](../errors.md#syntax-error): a position of 0 or less.

## Description

`:nth-last-child()` is [`:nth-child()`](nth-child.md) counting from the list's
end.

> [!NOTE]
>
> CSS counts an element among all its siblings. Here positions count within one
> list, as a node may hold several. An attribute that isn't a list counts as a
> list of one.

## Examples

```css
class::methods(:nth-last-child(1))   /* the last method */
```

---

**Related:**

- [Selector](../selector.md)
- [`:nth-child()`](nth-child.md)
- [`:last-child`](last-child.md)
