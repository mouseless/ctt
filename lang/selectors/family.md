# `:family()`

> [!WARNING]
>
> Not built yet: `:family()` and its short form, `*NAME`.

`:family()` matches a node whose type is a member of a family.

## Syntax

```text
<family> =
──┬─ :family ── ( ── NAME ── ) ──┬──▶
  ╰─ * ── NAME ──────────────────╯
```

```css
:family(x)
*x
```

## Parameters

- `NAME`: a [family](../schema.md#family)'s name. A source rule names a source
  family. A map rule or a target rule names a target family.

## Errors

- [unknown-name](../errors.md#unknown-name): a name that isn't a family, such
  as a node type's name. On a target, a source family's name.
- [unknown-name](../errors.md#unknown-name): a family's name used as a type
  selector, such as `panel`. The message says to write `*panel`.
- [syntax-error](../errors.md#syntax-error): `:family()` without a name.
- [unknown-attribute](../errors.md#unknown-attribute), a warning: a rule on the
  family sets an attribute that one member lacks. It's an error when no member
  has the attribute.

## Description

`:family(x)`, or `*x` for short, matches a node whose type is a member of the
family `x`. The members of a family inside `x` count too:

```css
@source schema {
  panel family { data-panel; data-container; }
  component family { panel; text; }
}

@source {
  *panel { visible: true; }       /* a data-panel or a data-container */
  *component { visible: true; }   /* a text, a data-panel or a data-container */
}
```

A type selector names a node type, never a family. So a family's name needs `*`
before it, with no space:

```css
*panel { visible: true; }    /* every member */
panel { visible: true; }     /* unknown-name: 'panel' is a family: write '*panel' */
* panel { visible: true; }   /* unknown-name: a panel below any node */
```

On the source, `*x` tests the source node's type. On a target, it tests the
target node's own type, as a type selector does. To test the target node's
source instead, use [`:source-family()`](source-family.md).

`*x` is a subtype selector. It can follow a type selector or an ID, and two can
follow each other:

```css
#a*panel { }            /* the node a, if it's a panel */
*panel*component { }    /* a node in both families */
data-panel*panel { }    /* the same as data-panel */
:is(*panel, text) { }   /* in a selector list */
```

Members may have different attributes. `*panel { title: "x"; }` gives `title`
to each member that has it. A member without `title` gives a
[warning](../errors.md#unknown-attribute), and the rule skips that member:

```css
@source schema {
  panel family { data-panel; data-container; }
  data-panel { title: string?; }
  data-container;
}

@source {
  *panel { title: "x"; }   /* warning: data-container has no attribute 'title' */
}
```

## Examples

```css
*panel:method[return-type.enumerable]::content { content: data-table; }   /* a panel built on a method */
*panel > text { }                                                         /* a text right under a panel */
page::content > *panel { }                                                /* a panel in page's content */
:family(panel) { }                                                        /* *panel */
```

---

**Related:**

- [Selector](../selector.md)
- [`:source-family()`](source-family.md)
- [Family](../schema.md#family)
- [`:is()`](is.md)
