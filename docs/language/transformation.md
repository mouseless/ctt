# Transformation

> [!WARNING]
>
> Not built yet: the target tree, map and target rules.

A run transforms in two passes. First the source rules build the source tree,
to the end; then map and target rules build the target tree depth first, over a
source tree that no longer changes.

## Source tree

Every source rule runs, in its [order](layer.md#run-flow), before any target
node is built. Map and target rules see the source tree as the source rules left
it.

## Target tree

The target tree is built whole, depth first from its root, before any
[export](export.md) runs: each node built, map rules giving it its source nodes
and target rules its attributes, then its children in turn.

> [!NOTE]
>
> **Gap: Depth-first build.** How map and target rules apply to a node as it's
> built, how orders sort them there, and the implementation plan, with the
> speed work it allows: memoized subtrees and content-addressed exports
> ([Speed](../speed.md)).

> [!NOTE]
>
> **Gap: Default orders.** Source rules never meet map or target rules, and map
> and target rules never write the same thing, so per at-rule defaults in
> `@config`'s `order` may go, and maybe `order` itself, `main base` being built
> in ([Layer](layer.md#defaults)).

---

**Related:**

- [Rule](rule.md)
- [Target](target.md)
- [Layer](layer.md)
- [Tree](tree.md)
- [Export](export.md)
