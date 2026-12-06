# `scope()`

`scope()` gives the node at [`:scope`](../selectors/scope.md).

## Syntax

```text
<scope> =
scope ── ( ──┬─────────────┬── ) ──▶
             ╰── <value> ──╯
```

```css
scope()
scope(var(--plural-name))
```

## Parameters

- `<value>`: optional, a value read at that node.

## Return value

The node at `:scope`. With a value, it gives that value read there.

## Errors

- [call-failed](../errors.md#call-failed), as the rules are checked: a count of
  arguments its syntax doesn't take.

## Description

It reads where a bare `attr()` or `var()` would read the node being
[tested](../selectors/id.md). Only `select()` narrows it. There it's the rule's
node, or on a target its source, inside a `:has()` too. Anywhere else, in a
rule's selector or its block, it's the top node.

In a target rule, `var()` reads the target node's custom attribute wherever it
stands. So `scope(source-var(--x))` reads the custom attribute at `:scope`
([`source-var()`](source-var.md)).

## Examples

```css
type.locatable {
  --plural-name: plural(attr(name));
  query-type: first(select(::namespace > type#(scope(var(--plural-name)))));   /* Orders, for Order */
  queried-by: first(select(::namespace > type#(plural(attr(name of scope())))));  /* the same */
}
```

---

**Related:**

- [Function](../function.md)
- [Selector](../selector.md)
- [`current()`](current.md)
