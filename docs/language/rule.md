# Rule

A rule transforms a tree, or maps the source into the target: its
[selectors](selector.md) pick nodes, as CSS picks elements, and its
[declarations](declaration.md) give their attributes values. There are no `if`s:
kinds and other filters live in the selector. Values can call the standard
library's [functions](function.md), and map and target rules have a page of
their own, [Target](target.md).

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
      ▲ ├─ <rule> ────────┤ ▼
      │ ╰─ ; ─────────────╯ │
      ╰─────────────────────╯
```

| Nonterminal     | Defined in                    |
| --------------- | ----------------------------- |
| `<order>`       | [Layer](layer.md#orders)      |
| `<selectors>`   | [Selector](selector.md)       |
| `<declaration>` | [Declaration](declaration.md) |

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

Map and target rules see the source tree once every source rule has run
([Transformation](transformation.md)). Their filters, `#x`, `.x` and `[x]`, read
a target node's source, so on a node with none, written in place or imported,
they never match, and its kind alone selects it
([Transformation](transformation.md#in-place-and-imported-nodes)). A run checks
the syntax whole, and with no `@export` writes nothing.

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

Selector lists pair each of the parent's selectors with each of the nested
rule's:

```css
type#order, type#line {
  method, property { visible: true; }   /* type#order method, type#order property, */
}                                       /* type#line method, type#line property */
```

Each nested rule is a rule of its own, and declarations and nested rules count
in the order they're written, so of two on an attribute in the same
[order](layer.md#run-flow), the later wins:

```css
type {
  & { rank: 1; }
  rank: 2;          /* wins: written after */
}
```

In a node's `{ ... }`, a nested rule selects from the node the block builds, the
one its attribute holds, at any depth, and its `&` is that node:

```css
type.entity {
  ui-route: {
    path: "/orders";
    > ui-data { visible: false; }   /* type.entity::ui-route > * > ui-data */
    &.public { exported: true; }    /* type.entity::ui-route > *.public */
  }
}
```

---

**Related:**

- [Selector](selector.md)
- [Declaration](declaration.md)
- [Function](function.md)
- [Target](target.md)
- [Layer](layer.md)
