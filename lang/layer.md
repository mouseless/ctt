# Layer

> [!IMPORTANT]
>
> Layers are for advanced builds, where sheets are reused across several, such
> as a package's sheets and an app overriding them. A build of its own sheets
> needs none: every rule runs at `main base`, and the one written later wins.

Tiers and levels are layers, defined as a matrix, like CSS's; an
[order](#orders) places each declaration in them. `main` and `base` are built
in; `@layer` adds the rest, a tier or a level by the axis it's under, each
placed by its `index`:

```text
<layer> =
@layer ── { ──┬───────────────────────────┬── } ──▶
              ╰─┬── <axis> ── <entries> ──┤
                ▲                         ▼
                ╰─────────────────────────╯

<axis> =
──┬─ tier ──┬──▶
  ╰─ level ─╯

<entries> =
{ ──┬─────────────────────────────────────┬── } ──▶
    ╰─┬── NAME ── { ──┬───────────┬── } ──┤
      ▲               ╰─ <index> ─╯       ▼
      ╰───────────────────────────────────╯

<index> =
index ── : ── <position> ── ; ──▶

<position> =
──┬─ first ───────────────────────┬──▶
  ├─ last ────────────────────────┤
  ├─ after ── ( ── <value> ── ) ──┤
  ├─ before ── ( ── <value> ── ) ─┤
  ╰─ INDEX ───────────────────────╯
```

`INDEX` is a whole number from 1.

| Nonterminal | Defined in                           |
| ----------- | ------------------------------------ |
| `<value>`   | [Declaration](declaration.md#values) |

```css
@layer {
  tier {
    derived { index: after(main); }
  }
  level {
    infra { index: before(base); }
    override { index: last; }
  }
}
```

An index is a position, as [`insert()`](functions/insert.md)'s is: `first`,
`last`, `after()` or `before()` another entry, or a whole number from 1, its
place among the entries placed so far, past the end last. An entry with no
index goes last.

Any sheet adds to either axis, in require order, and can place the built-in
entries too: `main { index: after(vendor); }`. Defining an entry again is
allowed, and the last definition wins. Each index places its entry once, in
require order, among the entries placed so far: of two `after(main)`, the later
stands right after `main`.

An `after()` or `before()` naming no entry placed so far
[warns](errors.md#missing-index-entry), and the entry goes last. A name on both
axes is an [error](errors.md#layer-on-both-axes).

## Orders

An order is a tier, a level and an offset, in that order, each optional but
one at least, separated by spaces, written after `!`; two tiers, two levels or
a level before its tier is an [error](errors.md#invalid-order). Below, `NAME`
is a tier or a level, built in or `@layer`'s, and `NUMBER` a whole number:

```text
<order> =
! ──┬─ global ── <anchored> ─────────────────────┬──▶
    ├─ NAME ──┬──────────┬──┬────────────┬──────┤
    │         ╰─ NAME ───╯  ╰─ <offset> ─╯      │
    ╰─ <offset> ─────────────────────────────────╯

<offset> =
──┬─ <anchored> ─┬──▶
  ╰─ <shift> ────╯

<anchored> =
──┬─ min ─────────┬──┬───────────┬──▶
  ├─ max ─────────┤  ╰─ <shift> ─╯
  ├─ absolutemin ─┤
  ╰─ absolutemax ─╯

<shift> =
──┬─ + ─┬── NUMBER ──▶
  ╰─ - ─╯
```

An order goes on an at-rule or a rule before its `{`, on a declaration at its
end, before the `;`, and on a node before its `{`:

```css
@source !derived {
  class.entity, class.view !override {    /* covers both selectors */
    dangerous: auto;
    rank: 1 !+10;
  }
}
```

| Order                                        | Meaning                       |
| -------------------------------------------- | ----------------------------- |
| `!derived`, `!override`, `!derived override` | tier, level or both           |
| `!min`, `!max`                               | 10 inside the level's bounds  |
| `!absolutemin`, `!absolutemax`               | the level's bounds            |
| `!+10`, `!-10`                               | from zero                     |
| `!min+5`, `!max-5`, `!absolutemin+5`,        | from an anchor                |
| `!absolutemax-5`                             |                               |
| `!derived override max-5`                    | all three                     |
| `!global absolutemin`, `!global max-5`       | ignores tier, phase and level |

> [!NOTE]
>
> `!default` and `!optional` aren't orders, and each comes before the order:
> `!default` assigns only if the attribute is still empty, `title: "x" !default
> !derived max;`, and `!optional` lets a [rule](rule.md#optional-rules) miss,
> `class#draft !optional !derived { ... }`.

Within each level, offsets run, `min`, `max`, `absolutemin` and `absolutemax`
being its anchors:

```text
absolutemin   min          0          max   absolutemax
  -5000      -4990   ...   0   ...   +4990     +5000
```

A name alone is a tier or a level by its axis: `!main`, `!override`. `min`,
`max`, `absolutemin`, `absolutemax`, `global`, `default` and `optional` are
[reserved](errors.md#reserved-layer-name), so `max-5` is max minus 5, never a
name. An order past its level's bounds, such as `max+11`, is an
[error](errors.md#order-out-of-bounds). A global order runs over one range of
the same width, -5000 to +5000, so `!global min+20000` is past it too.

### Defaults

Each order takes the parts it leaves out from the one around it:

- a declaration from its rule
- a node's block from its declaration
- a nested rule from its parent, or from the node's block it's in
- a rule from its at-rule
- an at-rule from `main` and `base`

In `@source !derived { class { rank: 1 !+10; } }`, `rank` is `!derived +10`, and
a rule with no order anywhere is `!main base`.

A global order gives nothing to the orders inside it: one there is a global
order again, `!global max-5`, and a tier, a level or a shift alone is an
[error](errors.md#invalid-order).

### Within a rule

Orders differ within a rule, its blocks and nested rules taking theirs as
[above](#defaults), and an attribute given twice in one is no error: the later
to [run](#run-flow) wins, by order, then as written:

```css
class !+20 {
  rank: 1 !+10;           /* +10: wins over rank: 2, which runs first */
  rank: 2 !-10;
  ui-data: !+30 {         /* +30, and so its declarations */
    visible: false;
  }
  & { label: "Class"; }   /* +20, its parent's */
}
```

## Phases

A phase is a step of a tier: a build decides what exists, and a configure edits
what exists. A declaration's attribute type puts it in one, a mark, a child
node, a ref or a relation in the build and a primitive in the configure. Each
tier builds, then configures, before the next tier starts:

```text
         tier main                       tier derived
┌─────────┐     ┌───────────┐     ┌─────────┐     ┌───────────┐
│  build  │ ──▶ │ configure │ ──▶ │  build  │ ──▶ │ configure │
└─────────┘     └───────────┘     └─────────┘     └───────────┘
```

So a later tier's builds see an earlier tier's values, and a build that reads a
configured value goes in a later tier, one its selector reads too, a child
node's included, `class.entity([rank])`:

```css
@layer { tier { derived { index: after(main); } } }

@source {
  class[id^="Order"] { rank: 1; }
  /* rank is configured in main, so this builds after it */
  class[rank] method#delete !derived { dangerous: auto; }
}
```

A [custom attribute](functions/var.md) has no phase: it's set before its tier's
builds, read or not, so both phases see it, and it reads what earlier tiers
left, never a mark its own tier builds nor a value it configures; one reading
either [warns](errors.md#reads-later):

```css
class { --label: attr(rank); }   /* warns: rank is configured in main, after it */
class { --kind: attr(entity); }  /* warns: entity is built in main, after it */
```

### Build

A build gives a mark, a list of marks too, `remove()` on it included, a child
node, a reference or a relation a value, `auto` or `none`, and a built node its
ID, its key. [Map rules](target.md#map-rules) build too.

```css
class#order {
  entity: auto;              /* a mark */
  tags: "new";               /* a list entry, keyed new */
  ui-route: none;            /* a child node, cleared */
}
```

### Configure

A configure gives a primitive its value, in a built node's block too, all but
its ID.

```css
class#order {
  rank: 1;                         /* a primitive */
  ui-data: { visible: false; }     /* the block */
}
```

## Run flow

Every declaration in a [pass](transformation.md) sorts into one list, by its
[order](#orders), then by where it's written, and the later one wins.

An order places a declaration by tier, then [phase](#phases), then level: each
tier builds, then configures, before the next tier starts, and each phase runs
its levels in turn. A custom attribute has no phase, and sorts before its tier's
builds:

```text
    !global min ─╮
╭────────────────╯
│ main
│   ┌╌ set ╌╌╌╌┐    ┌─ build ──┐    ┌─ config ─┐
╰─▶ ╎ infra    ╎ ╭─▶│ infra    │ ╭─▶│ infra    │
    ╎  ▼       ╎ │  │  ▼       │ │  │  ▼       │
    ╎ base     ╎ │  │ base     │ │  │ base     │
    ╎  ▼       ╎ │  │  ▼       │ │  │  ▼       │
    ╎ override ╎─╯  │ override │─╯  │ override │─╮
    └╌╌╌╌╌╌╌╌╌╌┘    └──────────┘    └──────────┘ │
╭────────────────────────────────────────────────╯
│ derived
│   ┌╌ set ╌╌╌╌┐    ┌─ build ──┐    ┌─ config ─┐
╰─▶ ╎ infra    ╎ ╭─▶│ infra    │ ╭─▶│ infra    │
    ╎  ▼       ╎ │  │  ▼       │ │  │  ▼       │
    ╎ base     ╎ │  │ base     │ │  │ base     │
    ╎  ▼       ╎ │  │  ▼       │ │  │  ▼       │
    ╎ override ╎─╯  │ override │─╯  │ override │─╮
    └╌╌╌╌╌╌╌╌╌╌┘    └──────────┘    └──────────┘ │
╭────────────────────────────────────────────────╯
╰─▶ !global max

╌ set ╌   custom attributes, before the phases: not a phase itself
─ build   marks, child nodes, refs and relations
─ config  the configure phase: primitives
▼         a tier's levels, in order
```

A global order ignores tiers, phases and levels and takes an anchor, the pass's
ends: `!global absolutemin` the very first, `!global min` 10 after it. A global
offset can't go past `absolutemax` or before `absolutemin`, an
[error](errors.md#order-out-of-bounds).

> [!IMPORTANT]
>
> On equal orders, the one read later wins, as the sheets read: a required sheet
> where its `@require` stands, so a rule after the `@require` wins over it, and
> one before loses. With a glob require, that's file names: give a rule that
> must win the order that says so (`!override`, `!+10`).

> [!WARNING]
>
> A rule never sees what another rule writes later at the same order, nor a
> build what a configure in its tier edits; the run
> [warns](errors.md#reads-later) at the selector. Any other order between two
> rules says which runs first, and never warns, but for that build.
>
> A later write warns only on a node type the read reaches: the one a selector
> tests, or the node an `attr()` reads, the parent in
> `attr(name of attr(parent))`:
>
> ```css
> /* warn: they read other's marked */
> other.marked { seen: auto; }
> .marked { seen: auto; }         /* naming no type, other's too */
>
> /* doesn't warn: other's marked isn't parent's */
> parent.marked { seen: auto; }
>
> /* the later write */
> other { marked: auto; }
> ```
>
> Nor does a rule see its own writes: it tests every node it may hit before it
> writes to any.

---

**Related:**

- [Declaration](declaration.md)
- [Rule](rule.md)
- [Target](target.md)
- [Config](config.md)
- [Sheet](sheet.md)
