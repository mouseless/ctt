# `enum()`

`enum()` gives a text as an enum's name, where an enum goes.

## Syntax

```text
<enum-of> =
enum ── ( ── <value> ── ) ──▶
```

```css
enum(attr(level))
enum("in-progress")
```

## Parameters

- `<value>`: a text, an [enum](../data-types/enum.md)'s name, or a list of
  them.

## Return value

The list's name the text spells. The text is read in any case: it's converted
as [`kebab()`](kebab.md) converts it, then the name of that kebab case is
found. So `"in-progress"`, `"InProgress"`, `"in_progress"` and `"IN PROGRESS"`
all give `InProgress`.

A name is itself. A list gives a list, item by item, and none gives none.

## Errors

- [type-mismatch](../errors.md#type-mismatch), as the rules are checked: a
  number, a boolean, JSON, a node or a hash.
- [call-failed](../errors.md#call-failed), as the rules are checked: a call
  where no enum goes, or a count of arguments its syntax doesn't take.
- [conversion-in-map](../errors.md#conversion-in-map), as the rules are checked:
  a call in a map rule.
- [type-mismatch](../errors.md#type-mismatch), as the rule runs: a text that's
  no name of the list.
- [ambiguous-name](../errors.md#ambiguous-name), as the rule runs: a text whose
  kebab case finds two names and spells neither.

## Description

A text is never given as an enum's name by itself. An enum refuses one as a
[type mismatch](../errors.md#type-mismatch) as the rules compile, whatever it
holds. A call's message names `enum()`. The check can't tell what a text holds,
so the run judges it on each node.

It gives a name where an enum goes: an enum attribute, a union holding one, a
list's item or a hash entry's value of either, and an operand against one.
Anywhere else, the call [fails](../errors.md#call-failed).

The exact spelling wins first. So where the list holds `Get` and `GET`, `"GET"`
gives `GET`. `"get"` spells neither, and its kebab case finds both, so it's
[ambiguous](../errors.md#ambiguous-name).

A source rule and a target rule take it in any value. A selector takes it in a
computed operand. A map rule never does, as it only picks and orders what
`select()` finds.

## Examples

```css
badge { severity: enum(attr(level)); }        /* "high" gives high */
badge { severity: enum("HIGH"); }             /* high */
badge { severity: enum("hihg"); }             /* type-mismatch as it runs */
badge { severity: attr(level); }              /* type-mismatch: a string */
badge { levels: enum(attr(names)); }          /* "low", "high" give low, high */
badge { title: enum(attr(level)); }           /* call-failed: no enum goes there */
badge[severity=enum(attr(level))] { }         /* a computed operand */
```

---

**Related:**

- [Function](../function.md)
- [`enum()`](../data-types/enum.md), the type
- [`kebab()`](kebab.md)
- [`number()`](number.md)
- [`string()`](string.md)
