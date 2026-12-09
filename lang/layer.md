# Layer

> [!IMPORTANT]
>
> Layers are for advanced builds that reuse sheets across several builds, such
> as a package's sheets and an app that overrides them. A build of its own
> sheets needs none. Every rule runs at `main base`, and the one written later
> wins.

Tiers and levels are layers, defined as a matrix like CSS's. An
[order](#orders) places each declaration in them. `main` and `base` are built
in, and `@layer` adds the rest. Each entry is a tier or a level by the axis it's
under, and its `index` places it:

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

An index is a position, as [`insert()`](functions/insert.md)'s is. It's
`first`, `last`, or `after()` or `before()` another entry. It can also be a
whole number from 1: the place among the entries placed so far, where one past
the end means last. An entry with no index goes last.

Any sheet adds to either axis, in require order. It can place the built-in
entries too: `main { index: after(vendor); }`. Defining an entry again is
allowed, and the last definition wins.

Each index places its entry once, in require order, among the entries placed so
far. So of two `after(main)`, the later stands right after `main`.

An `after()` or `before()` naming no entry placed so far
[warns](errors.md#missing-index-entry), and the entry goes last. A name on both
axes is an [error](errors.md#layer-on-both-axes).

## Orders

An order is written after `!`: a tier, a level and an offset, in that order,
separated by spaces. Each is optional, but one is needed. Two tiers, two levels
or a level before its tier is an [error](errors.md#invalid-order).

Below, `NAME` is a tier or a level, built in or from `@layer`. `NUMBER` is a
whole number:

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

An order goes in these places:

- on an at-rule or a rule, before its `{`
- on a declaration at its end, before the `;`
- on a node, before its `{`

```css
@source !derived {
  class.entity, class.view !override {    /* covers both selectors */
    dangerous: auto;
    rank: 1 !+10;
  }
}
```

A node's order covers only its block, as a nested rule's does. The node is
built at its declaration's order. So a node can be built in one tier and
configured in another:

```css
class {
  tags: tag !derived { text: "New"; };     /* built in main, its block in derived */
  labels: label { text: "Old"; } !derived;   /* both in derived: the block takes it */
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
> `!default`, `!optional` and `!allow-` aren't orders, and each comes before the
> order:
>
> - [`!default`](declaration.md#default) gives only where the attribute has
>   none: `title: "x" !default !derived max;`
> - `!optional` lets a [rule](rule.md#optional-rules) miss:
>   `class#draft !optional !derived { ... }`
> - `!allow-` silences one [code](rule.md#allowed-codes) for a rule:
>   `class#draft !allow-no-hit !derived { ... }`

Offsets run within each level. `min`, `max`, `absolutemin` and `absolutemax`
are its anchors:

```text
absolutemin   min          0          max   absolutemax
  -5000      -4990   ...   0   ...   +4990     +5000
```

A name alone is a tier or a level by its axis: `!main`, `!override`. `min`,
`max`, `absolutemin`, `absolutemax`, `global`, `default` and `optional` are
[reserved](errors.md#reserved-layer-name). So `max-5` is max minus 5, never a
name.

An order past its level's bounds, such as `max+11`, is an
[error](errors.md#order-out-of-bounds). A global order runs over one range of
the same width, -5000 to +5000. So `!global min+20000` is past it too.

### Defaults

Each order takes the parts it leaves out from the one around it:

- a declaration from its rule
- a node's block from its declaration
- a nested rule from its parent, or from the node's block it's in
- a rule from its at-rule
- an at-rule from `main` and `base`

In `@source !derived { class { rank: 1 !+10; } }`, `rank` is `!derived +10`. A
rule with no order anywhere is `!main base`.

A global order gives nothing to the orders inside it. An order there is a global
order again, as in `!global max-5`. A tier, a level or a shift alone there is an
[error](errors.md#invalid-order).

### Within a rule

Orders can differ within a rule, as its blocks and nested rules take theirs
[above](#defaults). An attribute given twice in one rule is no error. The later
to [run](#run-flow) wins, by order and then as written:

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

A phase is a step of a tier. A build decides what exists, and a configure edits
what exists. A declaration's attribute type puts it in one:

- a mark, a child node, a ref or a relation goes in the build
- a primitive goes in the configure

Each tier builds, then configures, before the next tier starts:

```text
         tier main                       tier derived
┌─────────┐     ┌───────────┐     ┌─────────┐     ┌───────────┐
│  build  │ ──▶ │ configure │ ──▶ │  build  │ ──▶ │ configure │
└─────────┘     └───────────┘     └─────────┘     └───────────┘
```

So a later tier's builds see an earlier tier's values. A build that reads a
configured value goes in a later tier. That includes a value its selector reads,
even a child node's, as in `class.entity([rank])`:

```css
@layer { tier { derived { index: after(main); } } }

@source {
  class[id^="Order"] { rank: 1; }
  /* rank is configured in main, so this builds after it */
  class[rank] method#delete !derived { dangerous: auto; }
}
```

A [custom attribute](functions/var.md) has no phase. It's set before its tier's
builds, whether it's read or not, so both phases see it. It reads what earlier
tiers left. It never reads a mark its own tier builds or a value it configures,
and one that does [warns](errors.md#reads-later):

```css
class { --label: attr(rank); }   /* warns: rank is configured in main, after it */
class { --kind: attr(entity); }  /* warns: entity is built in main, after it */
```

### Build

A build gives a value, `auto` or `none` to a mark, a child node, a reference or
a relation. That includes a list of marks and `remove()` on it. A build also
gives a built node its ID, which is its key. [Map rules](target.md#map-rules)
build too.

```css
class#order {
  entity: auto;              /* a mark */
  tags: "new";               /* a list entry, keyed new */
  ui-route: none;            /* a child node, cleared */
}
```

### Configure

A configure gives a primitive its value, in a built node's block too. A built
node's ID is the one exception.

```css
class#order {
  rank: 1;                         /* a primitive */
  ui-data: { visible: false; }     /* the block */
}
```

> [!NOTE]
>
> A mixed union's declaration takes both phases. Its build decides whether it
> holds a node or a value, and a winning value is given in the configure
> ([Union](data-types/union.md#mixed-union)).

## Run flow

Every declaration in a [pass](transformation.md) sorts into one list, by its
[order](#orders), then by where it's written, and the later one wins.

An order places a declaration by tier, then [phase](#phases), then level. Each
tier builds, then configures, before the next tier starts. Each phase runs its
levels in turn. A custom attribute has no phase, and sorts before its tier's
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

A global order ignores tiers, phases and levels. It takes an anchor at the
pass's ends: `!global absolutemin` is the very first, and `!global min` is 10
after it. A global offset past `absolutemax` or before `absolutemin` is an
[error](errors.md#order-out-of-bounds).

> [!IMPORTANT]
>
> On equal orders, the one read later wins, in the order the sheets are read. A
> required sheet is read where its `@require` stands. So a rule after the
> `@require` wins over it, and one before loses. With a glob require, that's
> file name order. Give a rule that must win the order that says so
> (`!override`, `!+10`).

> [!WARNING]
>
> A rule never sees what another rule writes later at the same order. A build
> never sees what a configure in its tier edits. In both cases the run
> [warns](errors.md#reads-later) at the selector. Any other order between two
> rules says which runs first, and never warns, except for that build.
>
> A later write warns only on a node type the read reaches. That's the type a
> selector tests, or the node an `attr()` reads, such as the parent in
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
> Nor does a rule see its own writes. It tests every node it may hit before it
> writes to any.

---

**Related:**

- [Declaration](declaration.md)
- [Rule](rule.md)
- [Target](target.md)
- [Config](config.md)
- [Sheet](sheet.md)
