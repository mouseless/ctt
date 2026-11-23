# Rule

> [!WARNING]
>
> Not built yet: `@error`.

A rule transforms a tree, or maps the source into the target: its
[selectors](selector.md) pick nodes, as CSS picks elements, and its
[declarations](declaration.md) give their attributes values. There are no `if`s:
types and other tests live in the selector.

Values can call the language's [functions](function.md), and map and target
rules have a page of their own, [Target](target.md).

`@source`, `@map` and `@target` hold the rules, an [order](layer.md#orders)
after the at-rule covering every rule inside, and a block holds declarations
and nested rules:

```text
<rules> =
──┬─ @source ─┬──┬─────────────┬──┬───────────┬── { ──┬──────────────┬── } ──▶
  ├─ @map ────┤  ╰─ !optional ─╯  ╰─ <order> ─╯       ╰─┬── <rule> ──┤
  ╰─ @target ─╯                                         ▲            ▼
                                                        ╰────────────╯

<rule> =
<selector-list> ──┬─────────────┬──┬───────────┬── <block> ──▶
                  ╰─ !optional ─╯  ╰─ <order> ─╯

<block> =
{ ──┬───────────────────────┬── } ──▶
    ╰─┬─┬─ <declaration> ─┬─┤
      ▲ ├─ <rule> ────────┤ ▼
      │ ├─ <error> ───────┤ │
      │ ╰─ ; ─────────────╯ │
      ╰─────────────────────╯
```

| Nonterminal       | Defined in                    |
| ----------------- | ----------------------------- |
| `<order>`         | [Layer](layer.md#orders)      |
| `<selector-list>` | [Selector](selector.md)       |
| `<declaration>`   | [Declaration](declaration.md) |
| `<error>`         | [Error](#error)               |

```css
@source {
  class.entity {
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
([Transformation](transformation.md)). Their selectors, `#x`, `.x` and `[x]`,
read a target node's source, so on a node with none, written in place or
imported, they never match, and its type alone selects it
([Transformation](transformation.md#in-place-and-imported-nodes)).

## Nested rules

A nested rule only selects, its selector relative to its parent, as in CSS
nesting:

```css
class.entity {
  route: "/orders";
  ui-data { visible: false; }
}

/* without nesting */
class.entity { route: "/orders"; }
class.entity ui-data { visible: false; }
```

Selector lists pair each of the parent's selectors with each of the nested
rule's:

```css
class#order, class#line {
  method, property { visible: true; }   /* class#order method, class#order property, */
}                                       /* class#line method, class#line property */
```

Each nested rule is a rule of its own, and declarations and nested rules count
in the order they're written, so of two on an attribute in the same
[order](layer.md#run-flow), the later wins:

```css
class {
  & { rank: 1; }
  rank: 2;          /* wins: written after */
}
```

In a node's `{ ... }`, a nested rule selects from the node the block builds, the
one its attribute holds, at any depth, and its `&` is that node:

```css
class.entity {
  ui-route: {
    path: "/orders";
    > ui-data { visible: false; }   /* class.entity::ui-route > * > ui-data */
    &.public { exported: true; }    /* class.entity::ui-route > *.public */
  }
}
```

## Optional rules

A rule must hit a node when it runs, else the build [fails](errors.md#no-hit),
so a misspelled `#name` never passes unnoticed; each selector of its list must
too, else it [warns](errors.md#no-hit).

`!optional`, after a rule's selectors, marks one that may miss, its selectors
with it. It covers what an [order](layer.md#defaults) does: on an at-rule, every
rule inside, so a package's sheet can opt out whole; on a rule, its nested rules
too:

```css
@source !optional {                       /* a package's: any rule may miss */
  class.entity { visible: true; }
}

@source {
  class#order !optional {                 /* and its nested rule */
    > method#legacy { visible: false; }
  }
}
```

It ends at the `{`, not at a comma, so a selector meant to miss goes in a rule
of its own:

```css
class#order { visible: true; }
class#draft !optional { visible: true; }  /* may miss, class#order not */
```

A rule with an empty block runs nothing, so it never fails for hitting no node;
it [warns](errors.md#empty-block) instead.

## Error

`@error` fails the build on every node its rule matches, in a node's `{ ... }`
the node the block builds, with its text as the
[message](errors.md#declared-error), as Sass's `@error` does:

```text
<error> =
@error ── STRING ── ; ──▶
```

```css
method.api-action([http-method="GET"]):has(> parameter.from-body) {
  @error "a GET action can't take a body";
}
```

It checks the tree as its pass leaves it, once every rule of the pass has run,
so it takes no [order](layer.md#orders), and one around it doesn't move it. It
gives no attribute, so `error` stays an attribute's name like any other.

---

**Related:**

- [Selector](selector.md)
- [Declaration](declaration.md)
- [Function](function.md)
- [Target](target.md)
- [Layer](layer.md)
