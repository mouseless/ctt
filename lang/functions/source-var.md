# `source-var()`

`source-var()` reads a source's custom attribute in a target or a map rule.

## Syntax

```text
<source-var> =
source-var ── ( ── CUSTOM-NAME ── ) ──▶
```

```css
source-var(--plural)
```

## Parameters

- `CUSTOM-NAME`: the custom attribute's name, which starts with `--`.

## Return value

What [`var()`](var.md) gives at that spot in a source rule: in a declaration,
the rule's source node's; in `#(...)` or a computed operand, the node being
tested's; in [`scope()`](scope.md) or [`current()`](current.md), their node's.

## Errors

- [unknown-name](../errors.md#unknown-name), as the rules compile: a name that
  no source rule or `@config` sets.
- [call-failed](../errors.md#call-failed), as the rules are checked: in a source
  rule, which reads its own with [`var()`](var.md).

## Description

In a target rule, `var()` reads the target node's custom attribute wherever it
stands, `select()` included, as CSS reads the styled element's. A map rule reads
none.

So a source's custom attribute, which a source rule sets, goes into a target or
a map rule by `source-var()`. A map rule takes it, as a target rule does. A
source rule reads its own with `var()`.

## Examples

```css
@source { parent { --plural: attr(plural); } }

@target {
  outer { plural: source-var(--plural); }   /* its source's plural */

  /* the parent named as the outer's source's plural */
  outer { twin: attr(id of first(select(:root > parent#(scope(source-var(--plural)))))); }
}
```

---

**Related:**

- [Function](../function.md)
- [`var()`](var.md)
- [`select()`](select.md)
