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

- `CUSTOM-NAME`: the custom attribute's name, which starts with `--`.

## Return value

Its value: a value, a list, hash entries or JSON. It reads none where neither
the node nor an ancestor sets it, or where it's set to `none`. That's what
`attr()` gives for a missing attribute.

One entry, as in `--pair: "k" "v";`, reads as an entry: its value where one
value goes, as a [`select()`](select.md) ending on an entry gives. Two or more
are a hash there, a [type mismatch](../errors.md#type-mismatch).

JSON, as `--data: json([1, 2]);` holds, suits a `json` attribute alone. A value
isn't JSON until [`json(var(--x))`](json.md) makes it so.

An [enum](../data-types/enum.md)'s name, as `--level: attr(severity);` holds,
stays a name, apart from a text. It suits an enum whose list has it, judged as
the rule runs.

## Errors

- [unknown-name](../errors.md#unknown-name), as the rules compile: a name that
  no rule or `@config` sets. So a typo never reads as nothing.
- [type-mismatch](../errors.md#type-mismatch): a value that doesn't suit its
  attribute. `@config`'s is checked as the rules compile, as a literal's is. A
  rule's is checked as it runs, on each node that holds it.
- [value-in-map](../errors.md#value-in-map): a map rule setting one.

## Description

A rule sets one on its nodes, as in `--page-name: attr(id);`.
[`@config`](../config.md) sets one on every node.

A node's descendants inherit it as in CSS, unless they set their own. Refs and
relations pass nothing on, and it's never exported. On a target, a node's own
attributes are never read. So it passes values down to target and map rules, as
a node's custom attributes are set before its map rules run.

In a target or a map rule, it reads the target node's wherever it stands,
`select()` included. A source's goes into a target or a map rule by
[`source-var()`](source-var.md).

In `@config`, `!default` sets it only if no sheet has set it yet, as in Sass. So
a package marks its defaults, and an app's `@config` overrides them wherever it
stands. In a rule, [`!default`](../declaration.md#default) sets it only where
`var()` gives none on the node.

A rule may change an inherited list too: [`append()`](append.md),
[`insert()`](insert.md) and [`remove()`](remove.md) start from what `var()`
gives on the node, as in
`--names: remove("Process");`.

> [!NOTE]
>
> CSS's `var()` takes a fallback after a comma, and a name that nothing sets
> reads as nothing. Here it takes the name alone. A name that nothing sets is an
> [error](../errors.md#unknown-name), so a typo never reads as nothing.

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
