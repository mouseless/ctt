# Order

**One sort.** The declarations of every target in a run sort together, by order,
then by where they were written. Every target defaults to `main base`, so
ordering targets against each other is up to the sheets: the two phases, enrich
and compose, are no built-in order. With all four targets in one run and a
`theme` tier after `main`, compose rules can see what enrich rules did:

```css
config {
  order {
    slots: theme base;
    nodes: theme base;
  }
}
```

A rule that reads an annotation another rule adds in the same order slot,
written after it, never sees it: only where the two are written would decide.
Bake warns at the filter, `reads .entity, which rules/domain.bake:9:3 adds later
at the same order`; give one of them an order. The same goes for a property
another rule edits (`.entity([rank])`) or a field (`[abstract]`), and for a
build reading a property that a configure in its tier edits, since the tier's
configures run after its builds: `reads entity.rank, which rules/base.bake:4:3
edits after this build, in the configure phase; build it in a later tier`.
Different orders, or the writer first, work as meant.

**Layers.** Declarations apply by tier, then phase (build before configure),
then level, then position; each tier builds and configures before the next tier
starts. Tiers and levels are layers, defined like CSS's, as a matrix. One tier,
`main`, and one level, `base`, are built in; sheets add the rest:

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

- Any sheet can add to either axis, applied in import order. The built-in
  entries can be placed like any other (`main { after: vendor; }`).
- An entry is placed with `at: first`, `at: last`, `before: <name>` or `after:
  <name>`; with none, it goes last. Placing an existing entry again moves it:
  the last placement wins. A `before:` or `after:` naming no entry warns, and
  places the entry last.
- The phase is never written; the declaration decides it. Declarations that
  place or take away build: they decide what exists. These are `add`, `remove`,
  and a prop given a node or a slot given `none` (`action: remote-action`,
  `action: none`). Every other declaration configures what exists, the block
  after a placement (`add: x { ... }`, `action: x { ... }`) included. So a later
  tier's builds see the earlier tier's values, and a build that reads a
  configured value goes in a later tier:

```css
define layer { tier { derived { after: main; } } }

annotations {
  type[name^="Order"]::entity { rank: 1; }
  /* rank is configured in main, so this builds after it */
  type.entity([rank]) method#delete !derived { add: dangerous; }
}
```

**Orders.** A `!` order goes before `{` on targets and rules, and at the end of
declarations. On a rule with a comma list, the order before `{` is the whole
rule's: `a, b !override { ... }` orders both. Its parts are a tier, a level and
a position, in that order, separated by spaces and each optional; everything
after `!`, up to `{`, `;` or the next `!`, is the order. A deeper order inherits
the parts it doesn't give: config, then target, rule, nested rule, declaration.
A name is a tier or a level by the axis that defines it, so `!main` is a tier
and `!override` a level; a name on both axes is an error.

| Order                                                  | Meaning                             |
| ------------------------------------------------------ | ----------------------------------- |
| `!theme`, `!override`, `!theme override`               | tier, level or both                 |
| `!min`, `!max`                                         | 10 inside the slot's bounds         |
| `!absolutemin`, `!absolutemax`                         | the slot's bounds                   |
| `!+10`, `!-10`                                         | from zero                           |
| `!min+5`, `!max-5`, `!absolutemin+5`, `!absolutemax-5` | from a position                     |
| `!theme override max-5`                                | all three                           |
| `!global absolutemin`, `!global max`, `!global +5`     | ignores tier, phase and level       |

- A position is `min`, `max`, `absolutemin` or `absolutemax`, with an optional
  signed offset right after it, or a signed offset alone, from zero. The four
  words are reserved, so `max-5` is always max minus 5, and tier and level names
  may use dashes freely.
- A slot is a tier, phase and level, and spans 10,000: offsets run from
  `absolutemin` (-5000) to `absolutemax` (+4999), and `min` and `max` sit 10
  inside them, leaving room for what must come first or last. An order past its
  slot's bounds is an error, caught as it's read: `absolutemin-5`,
  `absolutemax+5`, `min-11` and `max+11` never parse.
- Slots are numbered 10,000 apart, with the configure slot of the first tier's
  middle level (the lower of two) at zero: `main base` edit, with only the
  built-in layers. Global orders use the offset alone, across the full 32-bit
  range, and their positions sit at its ends: `!global absolutemax` is the very
  last, `!global max` 10 before it, so it runs after every order that isn't
  global.
- On equal orders, the later sheet in import order wins, then the later line.
  With a glob import, that's file names: when a rule must win over another, give
  it the order that says so (`!override`, `!+10`) rather than lean on where the
  file sorts.
- `min`, `max`, `absolutemin`, `absolutemax`, `global` and `default` are
  reserved; a tier or level can't take those names.
- `!default` isn't an order: it makes a declaration assign only if the property
  is still empty, and a custom property in `config` only if no sheet has set it
  ([Config](sheets.md#config)). `default` is reserved for it, and it combines
  with an order, either way round: `title: x !default !theme max;`.
- Declarations of one rule with different orders compile to separate steps, and
  same-order declarations stay one; a rule that builds and configures compiles
  to both.
