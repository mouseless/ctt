# Order

Every declaration of every target in a run sorts in one list, by its order, then
by where it was written; the later one wins.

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

## Targets

Every target defaults to `main base`, and the two phases, enrich and compose,
have no built-in order: the sheets decide. With a `theme` tier after `main`,
compose rules see what enrich rules did:

```css
config {
  order {
    slots: theme base;
    nodes: theme base;
  }
}
```

No target runs before another: at equal orders, a `slots` and a `nodes` rule, or
any two, go by sheet and line, like every declaration. A sheet that needs one
first gives its target an order in `config`, as above.

## Layers

Tiers and levels are layers, defined as a matrix, like CSS's. `main` and `base`
are built in; sheets add the rest:

```css
define layer {
  tier {
    theme { after: main; }
  }
  level {
    infra { before: base; }
    override { at: last; }
  }
}
```

- Any sheet adds to either axis, in import order; the built-in entries can be
  placed too (`main { after: vendor; }`).
- `at: first`, `at: last`, `before: <name>` or `after: <name>` places an entry;
  with none, it goes last. Placing an entry again moves it: the last placement
  wins. A `before:` or `after:` naming no entry warns, and the entry goes last.
- A name on both axes is an error.

## Phases

The phase is never written; the declaration decides it. Builds decide what
exists, and configures edit what exists:

| Phase     | Declarations                                                                                          |
| --------- | ----------------------------------------------------------------------------------------------------- |
| build     | `add`, `remove`, a prop given a node or a slot given `none` (`action: remote-action`, `action: none`) |
| configure | everything else, the block after a placement (`add: x { ... }`, `action: x { ... }`) included         |

So a later tier's builds see an earlier tier's values, and a build that reads a
configured value goes in a later tier:

```css
define layer { tier { derived { after: main; } } }

annotations {
  type[name^="Order"]::entity { rank: 1; }
  /* rank is configured in main, so this builds after it */
  type.entity([rank]) method#delete !derived { add: dangerous; }
}
```

## Orders

```text
!theme override max-5
 │     │        └ position: min, max, absolutemin, absolutemax, each with an
 │     │          optional signed offset, or an offset alone (+10) from zero
 │     └ level
 └ tier            each part optional, in this order, separated by spaces
```

```css
annotations !theme {                        /* on a target: before { */
  type.entity, type.view !override {        /* on a rule: covers both selectors */
    add: dangerous;
    &::entity { rank: 1 !+10; }             /* on a declaration: at its end */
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
- A deeper order inherits the parts it leaves out: config, then target, rule,
  nested rule, declaration.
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

**Ties.** On equal orders, the later sheet in import order wins, then the later
line. With a glob import, that's file names: when a rule must win, give it the
order that says so (`!override`, `!+10`) rather than lean on file names.

**Steps.** A rule's declarations with different orders compile to separate
steps, and same-order ones to one; a rule that builds and configures compiles to
both.

**`!default`** isn't an order: a declaration with it assigns only if the
property is still empty, and a custom property in `config` only if no sheet has
set it ([Config](sheets.md#config)). It combines with an order either way
round: `title: x !default !theme max;`.

## Reading what's written later

A rule reading what another rule writes later in the same order slot never sees
it: only where the two are written would decide. Bake warns at the filter:

```text
reads .entity, which rules/domain.bake:9:3 adds later at the same order
reads entity.rank, which rules/base.bake:4:3 edits after this build, in the configure phase; build it in a later tier
```

The same goes for a property (`.entity([rank])`), a field (`[abstract]`), and a
build reading a property a configure in its tier edits. Different orders, or
the writer first, work as meant.
