# Layer

> [!WARNING]
>
> Not built yet: orders on map and target rules, as the rules themselves aren't
> ([Target](target.md)).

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
index ── : ──┬─ first ────────────────────┬── ; ──▶
             ├─ last ─────────────────────┤
             ├─ after ── ( ── NAME ── ) ──┤
             ╰─ before ── ( ── NAME ── ) ─╯
```

```css
@layer {
  tier {
    theme { index: after(main); }
  }
  level {
    infra { index: before(base); }
    override { index: last; }
  }
}
```

An index is `first`, `last`, or `after()` or `before()` another entry. An entry
with no index goes last.

Any sheet adds to either axis, in require order, and can place the built-in
entries too: `main { index: after(vendor); }`. Defining an entry again is
allowed, and the last definition wins.

An `after()` or `before()` naming no entry warns, and the entry goes last. A
name on both axes is an error.

## Orders

An order is a tier, a level and a position, in that order, each optional but
one at least, separated by spaces, written after `!`. Below, `NAME` is a tier
or a level, built in or `@layer`'s, and `NUMBER` a whole number:

```text
<order> =
! ──┬─┬─ global ─────────────┬──┬──────────────┬──┬──▶
    │ ╰─ NAME ──┬──────────┬─╯  ╰─ <position> ─╯  │
    │           ╰─ NAME ───╯                      │
    ╰─ <position> ────────────────────────────────╯

<position> =
──┬─┬─ min ─────────┬──┬────────────┬─┬──▶
  │ ├─ max ─────────┤  ╰─ <offset> ─╯ │
  │ ├─ absolutemin ─┤                 │
  │ ╰─ absolutemax ─╯                 │
  ╰─ <offset> ────────────────────────╯

<offset> =
──┬─ + ─┬── NUMBER ──▶
  ╰─ - ─╯
```

An order goes on an at-rule or a rule before its `{`, and on a declaration at
its end, before the `;`:

```css
@source !theme {
  type.entity, type.view !override {    /* covers both selectors */
    dangerous: auto;
    rank: 1 !+10;
  }
}
```

| Order                                                  | Meaning                       |
| ------------------------------------------------------ | ----------------------------- |
| `!theme`, `!override`, `!theme override`               | tier, level or both           |
| `!min`, `!max`                                         | 10 inside the level's bounds  |
| `!absolutemin`, `!absolutemax`                         | the level's bounds            |
| `!+10`, `!-10`                                         | from zero                     |
| `!min+5`, `!max-5`, `!absolutemin+5`, `!absolutemax-5` | from a position               |
| `!theme override max-5`                                | all three                     |
| `!global absolutemin`, `!global max`, `!global +5`     | ignores tier, phase and level |

> [!NOTE]
>
> `!default` isn't an order: it assigns only if the attribute is still empty,
> and comes before the order: `title: "x" !default !theme max;`.

Within each level, positions run:

```text
absolutemin   min          0          max   absolutemax
  -5000      -4990   ...   0   ...   +4990     +5000
```

A name alone is a tier or a level by its axis: `!main`, `!override`. `min`,
`max`, `absolutemin`, `absolutemax`, `global` and `default` are reserved, so
`max-5` is max minus 5, never a name. An order past its level's bounds, such as
`max+11`, is an error.

### Defaults

Source, map and target rules each have a default tier and level in
[`@config`](config.md)'s `order`, `main base` unless set:

```css
@config {
  order {
    source: main base;
    map: main base;
    target: main base;
  }
}
```

Each order takes the parts it leaves out from the one around it: a declaration
from its rule, a rule from its at-rule, an at-rule from `@config`. In
`@source !theme { type { rank: 1 !+10; } }`, `rank` is `!theme +10`.

## Run flow

Every declaration in a [pass](transformation.md) sorts into one list, by its
[order](#orders), then by where it's written, and the later one wins. An order
places a declaration by tier, then [phase](declaration.md#phases), then level:
each tier builds, then configures, before the next tier starts, and each phase
runs its levels in turn:

```text
    !global min ─╮
╭────────────────╯
│              ┌─ build ───────────────────┐    ┌─ configure ───────────────┐
╰─▶ tier main  │ infra ─▶ base ─▶ override │ ─▶ │ infra ─▶ base ─▶ override │ ─╮
               └───────────────────────────┘    └───────────────────────────┘  │
╭──────────────────────────────────────────────────────────────────────────────╯
│              ┌─ build ───────────────────┐    ┌─ configure ───────────────┐
╰─▶ tier theme │ infra ─▶ base ─▶ override │ ─▶ │ infra ─▶ base ─▶ override │ ─╮
               └───────────────────────────┘    └───────────────────────────┘  │
╭──────────────────────────────────────────────────────────────────────────────╯
╰─▶ !global max
```

A global order ignores tiers, phases and levels: its positions are the pass's
ends, `!global absolutemin` the very first and `!global min` 10 after it, and an
offset alone counts from the first tier's middle level's configure zero, the
lower of two middle levels.

> [!IMPORTANT]
>
> On equal orders, the later sheet in require order wins, then the later line.
> With a glob require, that's file names: give a rule that must win the order
> that says so (`!override`, `!+10`).

> [!WARNING]
>
> A rule never sees what another rule writes later at the same order, nor a
> build what a configure in its tier edits; the run [warns](errors.md) at the
> filter.

---

**Related:**

- [Declaration](declaration.md)
- [Rule](rule.md)
- [Target](target.md)
- [Config](config.md)
- [Sheet](sheet.md)
