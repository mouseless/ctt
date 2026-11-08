---
order: 8
---

# Layer

Every declaration in a run sorts in one list, by its order, then by where it was
written; the later one wins.

```mermaid
flowchart LR
    subgraph main["tier main"]
        direction LR
        mb["build<br>infra → base → override"] --> mc["configure<br>infra → base → override"]
    end
    subgraph theme["tier theme"]
        direction LR
        tb["build<br>infra → base → override"] --> tc["configure<br>infra → base → override"]
    end
    main --> theme
```

Within each level, a slot, by position:

```text
absolutemin   min          0          max   absolutemax
  -5000      -4990   ...   0   ...   +4989     +4999
```

Each tier builds, then configures, before the next tier starts.

## At-rules

Source, map and target rules each have a default tier and level, `main base`
unless `@config`'s `order` says otherwise, keyed `source`, `map` and `target`.
With a `theme` tier after `main`, target rules see what source rules did:

```css
@config {
  order {
    source: main base;
    map: theme base;
    target: theme base;
  }
}
```

No at-rule runs before another: at equal orders, a `@map` and a `@target` rule,
or any two, go by sheet and line, like every declaration. A sheet that needs one
first gives its at-rule an order in `@config`, as above. Map and target rules
still take turns, but that comes from how the target is built, drilled as
exports ask for it ([Drilling](#drilling)), not from order.

## Layers

Tiers and levels are layers, defined as a matrix, like CSS's. `main` and `base`
are built in; sheets add the rest:

```css
@layer {
  tier {
    theme { after: main; }
  }
  level {
    infra { before: base; }
    override { at: last; }
  }
}
```

- Any sheet adds to either axis, in require order; the built-in entries can be
  placed too (`main { after: vendor; }`).
- `at: first`, `at: last`, `before: <name>` or `after: <name>` places an entry;
  with none, it goes last. Placing an entry again moves it: the last placement
  wins. A `before:` or `after:` naming no entry warns, and the entry goes last.
- A name on both axes is an error.

## Phases

The phase is never written; the attribute's type decides it. Builds decide what
exists, and configures edit what exists:

| Phase     | Declarations                                                                                |
| --------- | ------------------------------------------------------------------------------------------- |
| build     | a mark, a child node, a reference or a relation given a value, `auto` or `none`; a map rule |
| configure | a primitive, the block after a built node (`ui-route: { ... }`) included                    |

So a later tier's builds see an earlier tier's values, and a build that reads a
configured value goes in a later tier:

```css
@layer { tier { derived { after: main; } } }

@source {
  type[id^="Order"] { rank: 1; }
  /* rank is configured in main, so this builds after it */
  type[rank] method#delete !derived { dangerous: auto; }
}
```

## Drilling

The target is built as exports ask for it, so map and target rules take turns.
An export asks for a node; its list attributes ask the map rules for source
nodes, and each becomes a node the target rules hit; then its attributes are
asked in turn:

| Attribute                 | Built                                        |
| ------------------------- | -------------------------------------------- |
| a primitive               | never: target rules configure it             |
| a required, concrete kind | by itself, its parent's source unless mapped |
| an optional or `any` kind | only when a rule asks: `auto`, a kind        |
| a list                    | empty, map rules adding its items            |

A required attribute no rule fills is an error.

## Orders

```text
!theme override max-5
 │     │        └ position: min, max, absolutemin, absolutemax, each with an
 │     │          optional signed offset, or an offset alone (+10) from zero
 │     └ level
 └ tier            each part optional, in this order, separated by spaces
```

```css
@source !theme {                            /* on an at-rule: before { */
  type.entity, type.view !override {        /* on a rule: covers both selectors */
    dangerous: auto;
    rank: 1 !+10;                           /* on a declaration: at its end */
  }
}
```

| Order                                                  | Meaning                       |
| ------------------------------------------------------ | ----------------------------- |
| `!theme`, `!override`, `!theme override`               | tier, level or both           |
| `!min`, `!max`                                         | 10 inside the slot's bounds   |
| `!absolutemin`, `!absolutemax`                         | the slot's bounds             |
| `!+10`, `!-10`                                         | from zero                     |
| `!min+5`, `!max-5`, `!absolutemin+5`, `!absolutemax-5` | from a position               |
| `!theme override max-5`                                | all three                     |
| `!global absolutemin`, `!global max`, `!global +5`     | ignores tier, phase and level |

- The order is everything after `!` up to `{`, `;` or the next `!`.
- A deeper order inherits the parts it leaves out: `@config`, then the at-rule,
  rule, nested rule, declaration.
- A name is a tier or a level by the axis defining it: `!main` is a tier,
  `!override` a level.
- `min`, `max`, `absolutemin`, `absolutemax`, `global` and `default` are
  reserved, so `max-5` is always max minus 5, and layer names may use dashes
  freely.
- An order past its slot's bounds is an error as it's read: `absolutemin-5`,
  `absolutemax+5`, `min-11` and `max+11` never parse.

**Numbers.** Slots are 10,000 apart, with zero at the configure slot of the
first tier's middle level (the lower of two): `main base` configure, with only
the built-in layers. Global orders use the offset alone, over the full 32-bit
range, with their positions at its ends: `!global absolutemax` is the very last,
`!global max` 10 before it, after every order that isn't global.

**Ties.** On equal orders, the later sheet in require order wins, then the later
line. With a glob require, that's file names: when a rule must win, give it the
order that says so (`!override`, `!+10`) rather than lean on file names.

**Steps.** A rule's declarations with different orders compile to separate
steps, and same-order ones to one; a rule that builds and configures compiles to
both.

**`!default`** isn't an order: a declaration with it assigns only if the
attribute is still empty, and a custom property in `@config`'s `custom` only if
no sheet has set it ([Rule](rule.md#values)). It combines with an order
either way round: `title: "x" !default !theme max;`.

## Reading what's written later

A rule reading what another rule writes later in the same order slot never sees
it: only where the two are written would decide. Bake warns at the filter:

```text
reads .entity, which rules/domain.bake:9:3 marks later at the same order
reads rank, which rules/base.bake:4:3 edits after this build, in the configure phase; build it in a later tier
```

The same goes for a node (`.ui-route`), a node's attribute (`[ui-route.path]`),
and a build reading an attribute a configure in its tier edits. Different
orders, or the writer first, work as meant.
