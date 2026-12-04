# `var()`

`var()` reads a custom attribute, as in CSS.

## Syntax

```text
<var> =
var ── ( ── CUSTOM-NAME ── ) ──▶
```

```css
var(--page-name)
```

## Parameters

- `CUSTOM-NAME`: the custom attribute, a name starting with `--`.

## Return value

Its value: a value, a list or hash entries. One a sheet sets, but not on the
node or an ancestor, or sets to `none`, reads none, as `attr()` of a missing
attribute does.

## Errors

- [unknown-name](../errors.md#unknown-name), as the rules compile: a name no
  sheet sets, in a rule or `@config`, so a typo never reads as nothing.
- [type-mismatch](../errors.md#type-mismatch): a value not suiting its
  attribute, `@config`'s as the rules compile, as a literal's is, and a rule's
  as it runs, on each node holding it.
- [value-in-map](../errors.md#value-in-map): a map rule setting or reading one.

## Description

A rule sets one on its nodes, e.g. `--page-name: attr(id);`, and
[`@config`](../config.md) on every node.

Its descendants inherit it, as in CSS, unless they set their own; refs and
relations pass nothing on. It's never exported. On a target, where a node's own
attributes are never read, it passes values down to target rules alone, as a map
rule only maps.

`!default` sets it only if no sheet has yet, as in Sass, so a package marks its
defaults and an app's `@config` overrides them, wherever it stands.

## Examples

```css
@config {
  --base-namespace: "Shop.Api";
  --initializer-names: "With" !default;  /* unless a sheet set it already */
}
```

```css
class#order { --page-name: "orders"; }
method { title: var(--page-name); }   /* "orders" under Order, none elsewhere */
method { title: var(--page-nam); }    /* unknown-name: no sheet sets it */
```

---

**Related:**

- [Function](../function.md)
- [Config](../config.md)
- [Declaration](../declaration.md)
