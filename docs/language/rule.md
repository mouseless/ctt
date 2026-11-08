---
order: 7
---

# Rule

> [!WARNING]
>
> Not built yet: nested rules.

A rule transforms a tree, or maps the source into the target: its
[selectors](selector.md) pick nodes, as CSS picks elements, and its
[declarations](declaration.md) give their attributes values. There are no `if`s:
kinds and other filters live in the selector. Values can call the standard
library's [functions](function.md), and map and target rules have a page of
their own, [Mapping](mapping.md).

`@source`, `@map` and `@target` hold the rules, an [order](layer.md#orders)
after the at-rule covering every rule inside, and a block holds declarations
and nested rules:

```text
<rules> =
──┬─ @source ─┬──┬───────────┬── { ──┬──────────────┬── } ──▶
  ├─ @map ────┤  ╰─ <order> ─╯       ╰─┬── <rule> ──┤
  ╰─ @target ─╯                        ▲            ▼
                                       ╰────────────╯

<rule> =
<selectors> ──┬───────────┬── <block> ──▶
              ╰─ <order> ─╯

<block> =
{ ──┬───────────────────────┬── } ──▶
    ╰─┬─┬─ <declaration> ─┬─┤
      ▲ ╰─ <rule> ────────╯ ▼
      ╰─────────────────────╯
```

```css
@source {
  type.entity {
    ui-data: { visible: true; }
    method#delete { dangerous: auto; }
  }
}
```

| At-rule   | Its rules                                | Walk       |
| --------- | ---------------------------------------- | ---------- |
| `@source` | transform the source tree                | the source |
| `@map`    | fill target attributes with source nodes | the target |
| `@target` | transform the target tree                | the target |

Map and target rules see what the source rules did when they run after them, in
a later tier ([Layer](layer.md)). A run does only what its exports need: it
checks the syntax whole, and with no `@export` nothing runs.

## Nested rules

A nested rule only selects, its selector relative to its parent, as in CSS
nesting:

```css
type.entity {
  route: "/orders";
  ui-data { visible: false; }
}

/* without nesting */
type.entity { route: "/orders"; }
type.entity ui-data { visible: false; }
```

---

**Related:**

- [Selector](selector.md)
- [Declaration](declaration.md)
- [Function](function.md)
- [Mapping](mapping.md)
- [Layer](layer.md)
