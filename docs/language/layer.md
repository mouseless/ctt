# Layer

> [!WARNING]
>
> Not built yet: orders on map and target rules, as the rules themselves aren't
> ([Target](target.md)).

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
allowed, and the last definition wins. Each index places its entry once, in
require order, among the entries placed so far.

An `after()` or `before()` naming no entry
[warns](errors.md#missing-index-entry), and the entry goes last. A name on both
axes is an [error](errors.md#layer-on-both-axes).

## Orders

An order is a tier, a level and an offset, in that order, each optional but
one at least, separated by spaces, written after `!`. Below, `NAME` is a tier
or a level, built in or `@layer`'s, and `NUMBER` a whole number:

```text
<order> =
! ──┬─┬─ global ─────────────┬──┬────────────┬──┬──▶
    │ ╰─ NAME ──┬──────────┬─╯  ╰─ <offset> ─╯  │
    │           ╰─ NAME ───╯                    │
    ╰─ <offset> ────────────────────────────────╯

<offset> =
──┬─┬─ min ─────────┬──┬───────────┬─┬──▶
  │ ├─ max ─────────┤  ╰─ <shift> ─╯ │
  │ ├─ absolutemin ─┤                │
  │ ╰─ absolutemax ─╯                │
  ╰─ <shift> ────────────────────────╯

<shift> =
──┬─ + ─┬── NUMBER ──▶
  ╰─ - ─╯
```

An order goes on an at-rule or a rule before its `{`, on a declaration at its
end, before the `;`, and on a node before its `{`:

```css
@source !theme {
  class.entity, class.view !override {    /* covers both selectors */
    dangerous: auto;
    rank: 1 !+10;
  }
}
```

| Order                                    | Meaning                       |
| ---------------------------------------- | ----------------------------- |
| `!theme`, `!override`, `!theme override` | tier, level or both           |
| `!min`, `!max`                           | 10 inside the level's bounds  |
| `!absolutemin`, `!absolutemax`           | the level's bounds            |
| `!+10`, `!-10`                           | from zero                     |
| `!min+5`, `!max-5`, `!absolutemin+5`,    | from an anchor                |
| `!absolutemax-5`                         |                               |
| `!theme override max-5`                  | all three                     |
| `!global absolutemin`, `!global max`,    | ignores tier, phase and level |
| `!global +5`                             |                               |

> [!NOTE]
>
> `!default` isn't an order: it assigns only if the attribute is still empty,
> and comes before the order: `title: "x" !default !theme max;`.

Within each level, offsets run, `min`, `max`, `absolutemin` and `absolutemax`
being its anchors:

```text
absolutemin   min          0          max   absolutemax
  -5000      -4990   ...   0   ...   +4990     +5000
```

A name alone is a tier or a level by its axis: `!main`, `!override`. `min`,
`max`, `absolutemin`, `absolutemax`, `global` and `default` are
[reserved](errors.md#reserved-layer-name), so `max-5` is max minus 5, never a
name. An order past its level's bounds, such as `max+11`, is an
[error](errors.md#order-out-of-bounds).

### Defaults

Each order takes the parts it leaves out from the one around it:

- a declaration from its rule
- a node's block from its declaration
- a nested rule from its parent, or from the node's block it's in
- a rule from its at-rule
- an at-rule from `main` and `base`

In `@source !theme { class { rank: 1 !+10; } }`, `rank` is `!theme +10`, and a
rule with no order anywhere is `!main base`.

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

## Run flow

Every declaration in a [pass](transformation.md) sorts into one list, by its
[order](#orders), then by where it's written, and the later one wins.

An order places a declaration by tier, then [phase](declaration.md#phases), then
level: each tier builds, then configures, before the next tier starts, and each
phase runs its levels in turn. A custom property has no phase, and sorts before
its tier's builds:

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

A global order ignores tiers, phases and levels: its offsets are the pass's
ends, `!global absolutemin` the very first and `!global min` 10 after it, and an
offset alone counts from the first tier's middle level's configure zero, the
lower of two middle levels.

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
> Nor does a rule see its own writes: it tests every node it may hit before it
> writes to any.

---

**Related:**

- [Declaration](declaration.md)
- [Rule](rule.md)
- [Target](target.md)
- [Config](config.md)
- [Sheet](sheet.md)
