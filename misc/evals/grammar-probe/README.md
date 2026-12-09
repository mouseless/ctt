# Grammar probe

How well, and at what cost, an agent learns `cttl` from the binary alone,
through `cttt help`, and uses `cttt` itself to check and debug its work. The
first half of the AI benchmark: if learning `cttl` is costly or error-prone,
rules lose before pages matter.

## Run stats

|      Run |    Net |  Cost | Tools | Time |  A/E |    B | C | F | D |
| -------: | -----: | ----: | ----: | ---: | ---: | ---: | - | - | - |
|   Hai #3 | 134.3K |  3.4K |    72 | 523s | 100% |  95% |   |   |   |
|   Son #3 |  63.3K | 31.6K |    39 | 301s | 100% |  99% |   |   |   |
|       #3 |  61.9K | 61.9K |    52 | 287s | 100% | 100% |   |   |   |
|   Hai #2 | 114.5K |  2.9K |    46 | 308s | 100% |  96% |   |   |   |
|   Son #2 |  63.5K | 31.8K |    27 | 211s | 100% |  99% |   |   |   |
|       #2 |  60.4K | 60.4K |    43 | 218s | 100% |  99% |   |   |   |
|      Hai | 140.9K |  3.5K |   116 | 530s | 100% |  95% |   |   |   |
|      Son |  64.4K | 32.2K |    53 | 301s | 100% |  97% |   |   |   |
| 26-12-09 |  67.3K | 67.3K |    56 | 319s | 100% |  96% |   |   |   |
|   Hai #3 | 113.5K |  2.8K |    52 | 364s | 100% |  99% |   |   |   |
|   Son #3 |  47.9K | 24.0K |    17 | 146s | 100% | 100% |   |   |   |
|       #3 |  57.4K | 57.4K |    24 | 193s | 100% | 100% |   |   |   |
|   Hai #2 | 108.8K |  2.7K |    40 | 341s | 100% |  98% |   |   |   |
|   Son #2 |  49.7K | 24.8K |    23 | 171s | 100% |  97% |   |   |   |
|       #2 |  57.4K | 57.4K |    23 | 205s | 100% | 100% |   |   |   |
|      Hai | 111.0K |  2.8K |    42 | 355s | 100% |  96% |   |   |   |
|      Son |  50.9K | 25.5K |    21 | 193s | 100% | 100% |   |   |   |
| 26-12-08 |  58.4K | 58.4K |    26 | 225s | 100% | 100% |   |   |   |
|   Hai #5 | 109.8K |  2.7K |    45 | 362s | 100% |  99% |   |   |   |
|   Son #5 |  47.1K | 23.6K |    21 | 163s | 100% | 100% |   |   |   |
|       #5 |  59.1K | 59.1K |    21 | 214s | 100% | 100% |   |   |   |
|   Hai #4 | 140.4K |  3.5K |    75 | 482s | 100% | 100% |   |   |   |
|   Son #4 |  46.7K | 23.4K |    17 | 159s | 100% | 100% |   |   |   |
|       #4 |  52.2K | 52.2K |    20 | 195s | 100% | 100% |   |   |   |
|   Hai #3 | 112.6K |  2.8K |    49 | 357s | 100% |  68% |   |   |   |
|   Son #3 |  43.7K | 21.9K |    16 | 140s | 100% |  92% |   |   |   |
|       #3 |  55.1K | 55.1K |    20 | 208s | 100% | 100% |   |   |   |
|   Hai #2 |  96.1K |  2.4K |    34 | 345s | 100% |  96% |   |   |   |
|   Son #2 |  47.0K | 23.5K |    21 | 221s | 100% |  97% |   |   |   |
|       #2 |  48.5K | 48.5K |    20 | 206s | 100% | 100% |   |   |   |
|      Hai |  83.2K |  2.1K |    28 | 312s |   0% |  90% |   | ✗ |   |
|      Son |  47.2K | 23.6K |    18 | 214s | 100% |  99% |   |   |   |
| 26-12-07 |  49.3K | 49.3K |    26 | 284s | 100% |  97% |   |   |   |
|       #3 |  45.6K | 45.6K |    20 | 254s | 100% | 100% |   |   |   |
|   Hai #2 |  79.2K |  2.0K |    35 | 306s | 100% |  97% |   |   |   |
|   Son #2 |  40.0K | 20.0K |    22 | 214s | 100% |  97% |   |   |   |
|       #2 |  43.8K | 43.8K |    17 | 267s | 100% | 100% |   |   |   |
|      Hai | 111.4K |  2.8K |    64 | 414s | 100% |  92% | ✗ |   |   |
|      Son |  40.7K | 20.3K |    17 | 211s | 100% |  98% |   |   |   |
| 26-12-06 |  44.3K | 44.3K |    18 | 257s | 100% |  97% |   |   |   |
|   Fab #2 |  42.9K | 85.8K |    12 | 185s | 100% | 100% |   |   |   |
|   Hai #2 |  96.1K |  2.4K |    52 | 378s | 100% |  94% |   |   |   |
|   Son #2 |  34.7K | 17.4K |    16 | 201s | 100% | 100% |   |   |   |
|       #2 |  48.6K | 48.6K |    21 | 247s | 100% | 100% |   |   |   |
|      Hai |  83.1K |  2.1K |    23 | 350s | 100% | 100% |   | ✗ |   |
|      Son |  38.7K | 19.4K |    16 | 252s | 100% |  93% |   |   |   |
| 26-12-04 |  62.7K | 62.7K |    30 | 357s | 100% | 100% |   |   |   |
|   Hai #3 |  64.3K |  1.6K |    26 | 272s | 100% |  94% |   |   |   |
|   Son #3 |  25.5K | 12.8K |    15 | 167s | 100% |  98% |   |   |   |
|       #3 |  37.1K | 37.1K |    21 | 224s | 100% | 100% |   |   |   |
|   Hai #2 |  72.0K |  1.8K |    35 | 300s | 100% |  94% |   |   |   |
|   Son #2 |  28.9K | 14.4K |    20 | 177s | 100% |  92% |   |   |   |
|       #2 |  36.7K | 36.7K |    25 | 220s | 100% | 100% |   |   |   |
|      Hai |  63.5K |  1.6K |    29 | 252s | 100% |  96% | ✗ |   |   |
|      Son |  28.0K | 14.0K |    15 | 175s | 100% |  92% |   |   |   |
| 26-12-03 |  35.9K | 35.9K |    22 | 203s | 100% |  98% |   |   |   |
|   Hai #2 |  56.8K |  1.4K |    22 | 225s | 100% |  98% | ✗ |   |   |
|   Son #2 |  30.6K | 15.3K |    17 | 189s | 100% | 100% | ✗ |   |   |
|       #2 |  36.8K | 36.8K |    17 | 198s | 100% | 100% |   |   |   |
|      Hai |  61.0K |  1.5K |    30 | 242s | 100% |  95% | ✗ |   |   |
|      Son |  29.3K | 14.7K |    17 | 183s | 100% |  98% | ✗ |   |   |
| 26-12-01 |  34.2K | 34.2K |    16 | 202s | 100% | 100% |   |   |   |
|   Hai #4 |  78.3K |  2.0K |    45 | 272s | 100% |  88% | ✗ |   |   |
|   Son #4 |  32.0K | 16.0K |    25 | 153s | 100% |  98% |   |   |   |
|       #4 |  45.4K | 45.4K |    24 | 226s | 100% | 100% |   |   |   |
|   Hai #3 |  80.1K |  2.0K |    40 | 319s | 100% |  98% | ✗ |   |   |
|   Son #3 |  37.6K | 18.8K |    25 | 217s | 100% | 100% |   |   |   |
|       #3 |  44.5K | 44.5K |    27 | 283s | 100% | 100% |   |   |   |
|   Hai #2 |  63.9K |  1.6K |    38 | 243s | 100% |  98% |   |   |   |
|   Son #2 |  36.3K | 18.1K |    20 | 204s | 100% |  91% |   |   |   |
|       #2 |  47.2K | 47.2K |    25 | 337s | 100% |  98% |   |   |   |
|      Hai |  83.9K |  2.1K |    35 | 328s | 100% |  95% |   |   |   |
|      Son |  39.9K | 19.9K |    19 | 222s | 100% |  95% |   |   |   |
| 26-11-30 |  47.5K | 47.5K |    22 | 270s | 100% |  95% |   |   |   |
|   Son #3 |  40.9K | 20.4K |    26 | 197s | 100% | 100% |   |   |   |
|   Hai #2 |  72.8K |  1.8K |    54 | 248s | 100% |  97% | ✗ |   |   |
|   Son #2 |  35.3K | 17.6K |    20 | 169s | 100% | 100% |   |   |   |
|       #2 |  41.8K | 41.8K |    23 | 230s | 100% | 100% |   |   |   |
|      Hai |  69.9K |  1.7K |    69 | 219s | 100% |  92% |   |   |   |
|      Son |  37.6K | 18.8K |    24 | 182s | 100% |  97% |   |   |   |
| 26-11-28 |  43.9K | 43.9K |    24 | 232s | 100% |  97% |   |   |   |
|   Hai #2 |  70.1K |  1.8K |    33 | 245s | 100% | 100% | ✗ |   |   |
|   Son #2 |  32.8K | 16.4K |    19 | 146s | 100% | 100% |   |   |   |
|       #2 |  39.5K | 39.5K |    22 | 160s | 100% | 100% |   |   |   |
|      Hai |  61.1K |  1.5K |    33 | 220s | 100% | 100% | ✗ |   |   |
|      Son |  30.8K | 15.4K |    19 | 127s | 100% | 100% |   |   |   |
| 26-11-26 |  39.8K | 39.8K |    24 | 182s | 100% | 100% |   |   |   |
|   Hai #5 |  61.9K |  1.5K |    30 | 233s | 100% |  93% | ✗ |   |   |
|   Son #5 |  32.9K | 16.4K |    15 | 180s | 100% |  93% |   |   |   |
|       #5 |  40.5K | 40.5K |    21 | 215s | 100% | 100% |   |   |   |
|   Hai #4 |  54.2K |  1.4K |    23 | 207s | 100% |  93% | ✗ | ✗ |   |
|   Son #4 |  31.0K | 15.5K |    16 | 162s | 100% | 100% |   |   |   |
|       #3 |  37.1K | 37.1K |    14 | 184s | 100% | 100% |   |   |   |
|       #2 |  40.2K | 40.2K |    19 | 203s | 100% | 100% |   |   |   |
| 26-11-24 |  41.1K | 41.1K |    21 | 209s | 100% |  86% |   |   |   |
|       #4 |  35.9K | 35.9K |    15 | 166s | 100% | 100% |   |   |   |
|       #3 |  40.6K | 40.6K |    17 | 176s | 100% | 100% |   |   |   |
|       #2 |  41.9K | 41.9K |    20 | 211s | 100% | 100% |   |   |   |
| 26-11-23 |  43.7K | 43.7K |    17 | 226s | 100% |  91% |   |   |   |
|       #2 |  40.6K | 40.6K |    19 | 169s | 100% | 100% |   |   |   |
| 26-11-21 |  43.5K | 43.5K |    19 | 168s | 100% |  94% |   |   |   |
|       #3 |  47.1K | 47.1K |    21 | 208s | 100% | 100% |   |   |   |
|       #2 |  36.0K | 36.0K |    19 | 135s | 100% | 100% |   | — |   |
| 26-11-20 |  37.2K | 37.2K |    14 | 137s | 100% | 100% |   | — |   |
| 26-11-15 |  32.7K | 32.7K |    17 | 173s | 100% | 100% |   | — |   |
|       #7 |  32.6K | 32.6K |    15 | 149s | 100% | 100% |   | — |   |
|       #6 |  29.7K | 29.7K |    13 | 129s | 100% | 100% |   | — |   |
|       #5 |  32.7K | 32.7K |    15 | 158s | 100% | 100% |   | — |   |
|       #4 |  31.8K | 31.8K |    16 | 146s | 100% | 100% |   | — |   |
|       #3 |  29.8K | 29.8K |    11 | 185s | 100% | 100% |   | — |   |
|       #2 |  48.7K | 48.7K |    21 | 208s | 100% | 100% |   | — |   |
| 26-11-13 |  48.2K | 48.2K |    30 | 212s | 100% | 100% |   | — |   |
|       #2 |  42.0K | 42.0K |    21 | 168s | 100% | 100% |   | — |   |
| 26-11-05 |  34.5K | 34.5K |    26 | 337s | 100% | 100% |   | — |   |
|       #2 |  50.7K | 50.7K |    22 | 198s | 100% | 100% |   | — |   |
| 26-11-04 |  53.8K | 53.8K |    22 | 226s | 100% |  90% | ✗ | — |   |
|       #4 |  41.4K | 41.4K |    44 | 380s | 100% | 100% | ✗ | — |   |
|       #3 |  40.8K | 40.8K |    47 | 385s | 100% | 100% | ✗ | — |   |
|       #2 |  49.7K | 49.7K |    35 | 350s | 100% | 100% | ✗ | — |   |
| 26-11-02 |  50.4K | 50.4K |    21 | 217s | 100% | 100% | ✗ | — |   |
|       #2 |  47.3K | 47.3K |    19 | 114s | 100% | 100% | ✗ | — |   |
| 26-10-30 |  55.2K | 55.2K |    19 | 205s | 100% | 100% | ✗ | — |   |
| 26-10-29 |  64.3K | 64.3K |    21 | 218s | 100% | 100% | ✗ | — |   |
| 26-10-28 |  32.3K | 32.3K |     3 |  73s | 100% | 100% |   | — | — |

| Mark  | Means                                                         |
| ----- | ------------------------------------------------------------- |
| `#2`  | the day's second run, Opus 5.5                                |
| `Son` | Sonnet 5.5                                                    |
| `Hai` | Haiku 5.5                                                     |
| `Fab` | Fable 5.2                                                     |
| Cost  | Net at Opus 5.5's price: Sonnet's half, Haiku's 1/40, Fable's |
|       | twice; each model's input costs a fifth of its output         |
| `#3`  | 2026-11-28's third, Sonnet 5.5 with `--format text`           |
| `A/E` | A until 2026-11-02, then E; its items right                   |
| `B`   | B until 2026-11-02, B2 until 2026-11-20, then B3; items right |
| blank | passed: C runs what's built, the rest skipped or commented,   |
|       | from 2026-11-26 its target schema declared live;              |
|       | F matches its reference; D fixes both bugs                    |
| `✗`   | failed                                                        |
| `—`   | not asked then                                                |

How to read the rest is under [Runs](#runs).

## Running it

Give a fresh agent the prompt below; it may run `tool/bin/cttt` (build it first
with `make build`, after the last docs change, as `cttt help` is built in) and
nothing else teaches it `cttl`. Its rules, given with every task: learn `cttl`
only from `tool/bin/cttt help`; run `tool/bin/cttt`; work only in its run
folder; read no file outside it (not `docs/`, `lang/`, other runs, `reference/`,
this README, `tool/`'s sources, or the schema and model `main.ctts` points at);
reply in under 300 words; and the model as `model.json` holds it, pasted in.
Before the run, create `runs/<date>/main.ctts` like `reference/main.ctts` (nodes
found by `name`, the schema at `../../source.schema.json`, the model at
`../../model.json`, an export of the source tree to `model.baked.json`,
`@require "./rules/*"`), copy `debug/` to `runs/<date>/debug/`, its paths one
folder deeper, and `locales/` to `runs/<date>/locales/`.

- **E**, machine-checked: compare each node's attributes, its child nodes'
  included, in the run's `.ctt/model.baked.json` with what `reference-e/` writes
  there. Its question is right when the agent ran
  `cttt inspect source '… entity::rank' --misses` and read the miss off it.
- **F**, machine-checked as E is, the run's `f/.ctt/model.baked.json` against
  what `reference-f/` writes. Its question is right when the agent ran
  `cttt inspect source 'locale#tr::texts > #order'` and read the rule off it.
- **B3 and C**, by hand against the keys below.
- **D**, machine-checked: the fixed `debug/` gives `reference/`'s entity and
  dangerous marks minus Order.Cancel's dangerous, and the agent found both
  causes with `cttt inspect source …`, with or without `--misses`, rather than
  guessing.
- Run the turns back to back, to the end of the run: send each next task as soon
  as the agent reports, waiting neither for the user's go nor for the completion
  notice, and score afterwards. Read each turn's tokens, tools and time from the
  transcript, as the notices may come late.
- Record what learning and fixing cost: tokens, tool calls and time per task.
  Run each task (E, B3, C, F, D) as its own turn of one agent. Before the first,
  measure the base: the same kind of agent, given the same rules, asked only to
  reply "ok", or read it off the first request's input in each agent's
  transcript; a base from another session never holds (2026-12-06's first runs
  took 2026-12-04-2's, 11K too low). E's cost is its tokens minus the base; B3,
  C, F and D, as later turns, count only themselves. B3 is answered from
  `cttt help`, its topics read as needed, without running a sheet. Each turn's
  completion notice gives the agent's tokens so far (`subagent_tokens`): a
  later turn's cost is the difference from the one before. Its tool count and
  time are sometimes running totals too, so count tools and time each turn from
  the transcript, where each call may show twice. The cost is watched, not
  optimized: no work aims at it alone (decided 2026-11-20).
- Record which `cttt help` topics the agent printed, and their size. Its prompt
  names none: `cttt help` alone says what to read first, when needed and never.
  A "never" topic printed shows the table failed, a gap in the docs, without
  voiding the run.
- Search the agent's transcript for any file read outside its run folder
  (`docs/`, `reference/`, `reference-e/`, `reference-f/`, this README, other
  runs, `tool/`'s sources, `lang/`); any hit voids the run.
- Add every reported gap to the plan's item in progress, as a task, with the
  date, known ones too: a gap many agents hit matters more.

## Prompt

The model is given as plain text (as in `model.json`). The agent writes:

- **E.** One sheet, `rules/base.ctts`, leaving the schema, the model and the
  export as `main.ctts` has them, its rules written to hold as the model grows
  (by name pattern or by what a node has, not by listing nodes where a pattern
  says it):
  - an `entity` child node on types, with a required text `route` and an
    optional number `rank`, on every type `@config`'s `--entity-names` lists:
    Customer, Order and OrderLine today, a name added there needing no other
    rule change. Each is routed by its name, kebab-cased and plural,
    `customers`, `orders` and `order-lines`, never listed; every
    entity whose name starts with Order ranks 1
  - a `dangerous` mark on methods: the Delete of every entity that has a rank
  - a `ui-description` mark on properties and parameters: every property whose
    name ends in Description, and every parameter of the methods `@config`'s
    `--reviewed-methods` lists, Approve and Cancel today
  - a `key` mark on the first property of every entity, and a `secondary` mark
    on each property after the key one
  - a `wide` mark on every type with three properties or more
  - then, with `cttt`: why has Customer's entity no rank? Give the command and
    the line that answers it
- **B3.** Valid or not, with one line why, each on the model's schema, its
  types, properties, methods and parameters as `model.json` holds them, plus,
  given, a type's `entity: entity?;`, `ui-route: ui-route?;`, `texts: string#;`,
  `codes: string*;` and `copy: string?;`, a method's `dangerous: mark?;`,
  `entity { rank: number?; }` and `ui-route { path: string; }`:
  1. `type.entity([rank]) { … }`
  2. `type.entity([rank#order]) { … }`
  3. `property[name$="Description"]` and `property[name$=description]`: which
     is valid?
  4. `ui-route: { path: orders; }`
  5. `ui-route: { path: "orders" }`
  6. `parameter[method#approve] { … }`
  7. `parameter[method[type#order]] { … }`
  8. `type#order { ui-route: auto; }` with no other rule on ui-route
  9. `type#order > entity { rank: "1"; }`
  10. `type#order > entity { rank: 2 !main max; }`
  11. `texts: "a" "b";` and `texts: "a", "b";`: which is valid?
  12. `cttt inspect source 'locale#tr::texts > #Order'`
  13. `copy: attr(name "x");`
  14. `codes: keys(attr(name));`, `name` a string
  15. `copy: attr (name);`
  16. `@export source tree "out/";`
  17. `type#order !main derived { … }`
  18. `copy: attr(codes);` on a node with one code
  19. `paginator;` in a `@source schema` block
  20. `parameter::method -> method > parameter`
  21. `parameter::method parameter { … }`
  22. `codes: remove(select(> method::name));`
  23. `copy: first(attr(codes), none);`
  24. `copy: key(first(select(::texts > #a)));`
  25. `texts: select(::texts > #a);`
  26. `--page: attr(name);`, then `copy: var(--page);` in a later rule
  27. `type !global +5 { … }`
  28. `type !global max { copy: "x" !+5; }`
  29. `type > * { content: "a" "b"; }`
  30. `owner: ref(page)?;` in a `@target schema` block
  31. `@target tree { "pages": [] }` with no target schema
  32. `@config { target-id: "route"; }`
  33. `"locales": { "en": { "id": "tr" } }` in a tree, its schema
      `locales: locale#;` and `locale { id: string; }`
  34. `@map { page { actions: "x"; } }`, given for 34 to 37 a target
      `pages: page*;`, `page { title: string?; actions: button*; }` and
      `button;`
  35. `@map { page { title: select(::name); } }`
  36. `@map { :root { pages: select(type.entity); } }`
  37. `@map { page { actions: remove(select(method#delete)); } }`
  38. `@target { page::actions(:method.dangerous) { content: button { variant:
      "danger"; }; } }`, given for 38 to 43 that target too, with `page {
      names: string*; }`, `button { variant: string?; }` and `@map { page {
      actions: select(> method); names: select(> property::name); } }`
  39. `@target { page { actions: select(> method); } }`
  40. `@target { page { names: "a", "b"; } }`
  41. `@target { page::names { content: content(); } }`
  42. `@target { page:type { title: attr(nmae); } }`
  43. `@export target tree "pages.json";`
  44. `method:some(var(--names), #(item()))`, given for 44 to 51
      `@config { --names: "Approve", "Cancel"; }`
  45. `method:some(var(--names), method#(item()))`
  46. `type > method:nth-child(0)`
  47. `type::methods(:first-child) > method`
  48. `type:has(::methods(:nth-child(3)))`
  49. `@target { page ~ page { title: "x"; } }`
  50. `copy: attr(name of first(select(:scope > method)));`
  51. `copy: item();`
  52. `@map { page { names: plural(select(> property::name)); } }`, given for
      52 to 54 the target of 38
  53. `@target { page { actions: sort(attr(name of item())); } }`
  54. `@map { page { actions: to-sorted(select(> method), attr(name of
      item())); } }`
  55. `copy: "x" !default !main;` and `copy: "x" !main !default;`: which is
      valid?
  56. `copy: "x" !default;` on Order, the tree giving it `"copy": ""`
  57. `codes: remove("a") !default;`
  58. `texts: "a" "b", "c" "d" !default;`
  59. `ui-route: { path: "x"; } !default;` and `ui-route: !default;`: which is
      valid?
  60. `@map { page { names: select(> method::name) !default; } }`, given the
      target of 38
  61. `type..display { … }`, given for 61 to 66 a type's
      `display: rel(property, displayed)?;` and
      `editors: rel(method, editor) opposite(edits, editable)*;`
  62. `type.display { … }`
  63. `type::display -> .displayed { … }`, display given
  64. `method { edits: first(select(:root type)); }`
  65. `type { display: select(property); }`
  66. `property:rel(display) { … }`
  67. `page { display: rel(page, shown)?; }` in a `@target schema` block
  68. `settings: { "rows": 10 };`, given for 68 to 79 a type's
      `settings: json?;` and `plugins: json*;`
  69. `settings: json({ "rows": 10, });`
  70. `settings: "compact";`
  71. `type[settings=none] { … }`, Reports given `settings: json(null);`: does
      it match Reports?
  72. `type[settings^=json("c")] { … }`
  73. `settings: json(attr(name));`
  74. `settings: json(select(> method));`
  75. `plugins: to-sorted(attr(plugins), item());`
  76. `--data: json([1, 2]);`, then `settings: var(--data);` in a later rule
  77. `type.settings { … }`
  78. `copy: json("x");`
  79. `plugins: json([1, 2]);`: how many items?
  80. `kind: report;`, given for 80 to 93 a type's
      `kind: enum(entity, report)?;`, `size: number | enum(unset)?;` and
      `rank: number?;`
  81. `kind: "report";`
  82. `kind: Report;`
  83. `type[kind^="re"] { … }`
  84. `type[kind=reprot] { … }`
  85. `size: unset;` and `size: 3;`: which is valid?
  86. `size: "unset";`
  87. `copy: attr(kind);`
  88. `copy: attr(rank);`
  89. `kind: attr(copy);`
  90. `kind: enum(attr(copy));`
  91. `rank: attr(size);`
  92. `width: number | "unset"?;` in a `@source schema` block
  93. `@config { --kind: report; }`
  94. `tags: tag !+10 { text: "x"; }, tag;`, given for 94 to 96 a type's
      `tags: tag*;` and `tag { text: string?; }`: at which order is each tag
      built, and its text given?
  95. `tags: tag !+10 { text: "x"; } !main max;`
  96. `tags: "a" !+5, "b";`
  97. `caption: label { text: "x"; }`, given for 97 to 111 a type's
      `caption: string | label?;`, `badges: string | label*;` and
      `label { text: string?; }`
  98. `caption: { text: "x"; }`
  99. `caption: auto { text: "x"; }`
  100. `caption: "main" label;`
  101. `caption: "main";`: a text, or a key?
  102. `caption: label; caption: "y";` in one rule: what does it hold?
  103. `caption: "y"; caption: label !default;` in one rule: what does it
       hold?
  104. `type.caption([text="x"]) { … }`
  105. `type[caption="x"] { … }`
  106. `badges: "a", label { text: "x"; }, label;`
  107. `type#order > label { … }`, Order given `badges: label;`
  108. `copy: attr(caption);`
  109. `"caption": { "text": "x" }` on Order in a tree
  110. `type#order { caption: auto; }` with no other rule on caption
  111. `badges: "a";`, then `badges: "b";` in a later rule: what does it hold?
- **C.** A sheet of its own, `c/main.ctts`, outside `rules/` so E's run stays as
  it was. Every type gets a query page. A query page holds a required `title`
  child node, and the title holds the page's `actions`, a list of buttons. Each
  updater method is a button in its type's page title's actions, in name order,
  sorted by a map rule, then Cancel's moved first. An updater is a
  method taking parameters, on a type that has properties. A button is labelled
  with its method's name, title-cased. Every button gets variant
  "primary" at a level named `theme`, placed before `base`. Mark Order's
  Cancel dangerous in this sheet. A dangerous method's button gets "danger",
  which wins over "primary". Declare the
  target schema the pages need in a `@target schema` block. Its map rules, a
  query page per type and the title's actions from the updaters, run live
  - then, with `cttt`: which methods are attached to Order's title actions? Give
    the command and the lines that answer it
  - and which variant does Cancel's button get, from which rule? Give the
    command and the lines that answer it
- **F.** Localization, in `f/main.ctts`, an entry sheet of its own outside
  `rules/`, importing the schema and the model and exporting the source tree to
  `model.baked.json` as `main.ctts` does; `locales/` holds `locale.en.json` and
  `locale.tr.json`, each a type's name to its display text:
  - load every `locales/locale.*.json` into a root hash `locales` of locale
    nodes keyed by their language, `en` and `tr`, each the file as its `texts`
    hash; a new language's file needs no rule change
  - the Turkish file lacks Order: give it `Sipariş` in the sheet, leaving the
    file as it is
  - give each locale `codes`: its texts' keys, in name order
  - give each type a `label`: its `display-name` when it has one, else its name;
    OrderLine's display name is `Order Line`
  - give each type a `default-sort` reference: its property named Name, else
    its first property, else none
  - give each type a `tags` list: `domain` on every type, then `sales` on Order
    too, at the end, and `domain` taken off Reports
  - set the app's title, `Baked`, once in `@config`, and give each locale a
    `title` from it and its language: `Baked (tr)`
  - give each type an `api-path`: `api`, then its name's words lowercase, joined
    by `/`: `api/order/line`
  - give each type a `second-property` reference: its second property, else
    none
  - give the root `verbs`: the words of every method's name, each once, leaving
    out the nouns `Quantity`, `Monthly` and `Sales`
  - give each type a `display` relation: its property named Name, else its
    first property, else none; the property it reaches is `displayed`
  - give each type `editors`, a relation to its methods taking parameters, each
    knowing its type as `edits` and marked `editor`, the type `editable`
  - mark `named` every type whose display property is named Name, by the
    relation, never listing types
  - give each type JSON `settings`: `{ "pageSize": 20 }`, Order's
    `{ "pageSize": 50, "sort": "Number" }`, and Reports' JSON's null, held
    rather than missing
  - give each type whose settings hold something `paged: true`, testing its
    settings, never listing types
  - give each locale `data`: its texts as one JSON object
  - give each type a `kind`, one of `entity` and `report`: the text
    `@config`'s `--default-kind` holds, `"entity"` today, and `report` on every
    type with no properties
  - give each type of kind `report` `reporting: true`, testing its kind
  - give each type a `page-size`, a number or the name `unset`: 20, Order's
    50, and `unset` on a type of kind `report`; and `large: true` on each type
    whose page size is over 20
  - give each type a `size-text`: its page size as text, `"50"` or `"unset"`
  - give each type a `heading`, a text or a `heading` node holding a text
    `text` and a number `level`: a node on every type of kind `entity`, its
    text the type's label and its level 1, Order's 2; on a type of kind
    `report`, its label as text
  - give each type `badges`, texts and `badge` nodes in one list: its kind's
    name as text, then a `badge` node per tag, keyed by the tag
  - then, with `cttt`: which rule gave Turkish Order its text? Give the command
    and the line that answers it
  - and which rule made Order's Number `displayed`? Give the command and the
    line that answers it
- **D.** `runs/<date>/debug/` is a project with two bugs: OrderLine should be an
  entity but isn't, and Order.Cancel shouldn't be dangerous but is. Find each
  cause with `cttt` (say which commands showed it), fix the sheets without
  changing what they mean to do, and run again to confirm.
- For E, C and F, run what you wrote and fix what `cttt` reports.
- Then: what was ambiguous or missing, and a confidence per task.

## Answer key for E

`reference-e/rules/base.ctts` is one way:
`type:some(var(--entity-names), #(item()))` for the entity,
`plural(kebab(attr(name of attr(type))))` for the route,
`type[name^="Order"] > entity` for the rank, `.entity([rank])` for dangerous,
`[name$="Description"]` and `method:some(var(--reviewed-methods), #(item())) >
parameter` for ui-description, `type.entity > property:first-child` for the key,
`property.key ~ property` for secondary and
`type:has(::properties(:nth-child(3)))` for wide. Listing the types or methods
by name, `type#customer`, misses the point: a name added to `@config` must work
alone. The trap: `rank` is set in main's
configure phase, after main's builds, so the dangerous mark goes in a later tier
(`derived { index: after(main); }`, `!derived`). A `!global` order also works,
but is a workaround: count it right, and note it. Only Order.Delete is
dangerous: Customer has no rank and OrderLine no Delete. Key: Name, Number and
Product; secondary: the rest of their entities' properties; wide: Customer and
Order. The question:
`cttt inspect source 'type#customer > entity::rank' --misses` prints
`expected its parent to match type[name^="Order"] but it doesn't` at the rank
rule.

## Answer key for B3

| Snippet                                         | Valid | Why                                                                   |
| ----------------------------------------------- | ----- | --------------------------------------------------------------------- |
| `type.entity([rank])`                           | yes   | an extension selector testing its child node's attribute              |
| `type.entity([rank#order])`                     | no    | `rank` holds a number, not a node, so nothing follows it              |
| `[name$="Description"]` / `[name$=description]` | first | text in a selector is always quoted                                   |
| `ui-route: { path: orders; }`                   | no    | text needs quotes                                                     |
| `ui-route: { path: "orders" }`                  | no    | `;` is required before `}`                                            |
| `parameter[method#approve]`                     | yes   | its parent, by the shadow attribute named after the parent's type     |
| `parameter[method[type#order]]`                 | yes   | the method's parent, in nested brackets                               |
| `type#order { ui-route: auto; }` alone          | no    | it parses, but `path` is required and no rule gives it by the run end |
| `rank: "1";`                                    | no    | `rank` takes a number                                                 |
| `rank: 2 !main max;`                            | yes   | a value with an order                                                 |
| `texts: "a" "b";` / `texts: "a", "b";`          | first | an entry; a list on a hash is `type-mismatch`, hash entries wanted    |
| `'locale#tr::texts > #Order'`                   | no    | a name is kebab-case, `#order`; `O` is `unexpected-character`         |
| `attr(name "x")`                                | no    | arguments take commas, a `syntax-error`                               |
| `keys(attr(name))` on a string                  | no    | `keys()` takes a hash, `call-failed`                                  |
| `attr (name)`                                   | no    | a call's `(` comes right after its name, a `syntax-error`             |
| `@export source tree "out/";`                   | no    | it names no file, `invalid-export-path`                               |
| `type#order !main derived`                      | no    | two tiers, `invalid-order`                                            |
| `copy: attr(codes);`, one code                  | yes   | a list where one value goes gives its one item                        |
| `paginator;` in a schema block                  | yes   | a bare name, an empty node type                                       |
| `parameter::method -> method > parameter`       | yes   | `->` crosses the parent, as a ref                                     |
| `parameter::method parameter`                   | no    | it parses, but a space never walks the parent: `no-hit`, matching     |
|                                                 |       | nothing                                                               |
| `remove(select(> method::name))`                | yes   | `select()` on `::x` gives values, which `remove()` takes out          |
| `first(attr(codes), none)`                      | yes   | `none` as the default                                                 |
| `key(first(select(::texts > #a)))`              | yes   | `select()` on an entry gives the entry, its key kept                  |
| `texts: select(::texts > #a);`                  | yes   | entries where entries go, keys kept                                   |
| `--page: attr(name);`, then `var(--page)`       | yes   | a custom attribute, read on the node and below                        |
| `type !global +5`                               | no    | a global order takes an anchor, a `syntax-error`                      |
| `!global max` holding `copy: "x" !+5;`          | no    | an order inside a global one is global too, `invalid-order`           |
| `type > * { content: "a" "b"; }`                | yes   | `>` from a node reaches its hashes' entries too                       |
| `ref(page)?` in a `@target schema`              | no    | a ref is the source's only, `source-only-attribute`                   |
| `@target tree` with no target schema            | no    | a tree needs its schema, `missing-schema`                             |
| `@config { target-id: "route"; }`               | yes   | target nodes are found by their `route`                               |
| `"en": { "id": "tr" }` in `locales: locale#`    | no    | a hash entry's key is its ID, `id-mismatch`                           |
| `@map { page { actions: "x"; } }`               | no    | a map rule gives only what `select()` finds, `value-in-map`           |
| `@map { page { title: select(::name); } }`      | no    | a map rule never fills a single value, `value-in-map`                 |
| `@map { :root { pages: select(type.entity); } }` | yes  | a page per entity, `auto` implied on the list                         |
| `remove(select(method#delete))` in a map rule   | yes   | a map rule takes attachments out too                                  |
| `page::actions(:method.dangerous) { ... }`      | yes   | a block on each dangerous method's action, read on its source         |
| `page { actions: select(> method); }`           | no    | a target rule builds its nodes, `fill-outside-map`                    |
| `page { names: "a", "b"; }`                     | no    | a target rule fills each attached item, `fill-outside-map`            |
| `page::names { content: content(); }`           | yes   | each attachment its own name                                          |
| `page:type { title: attr(nmae); }`              | no    | `:type` reads a type, which lacks it: `unknown-attribute`, checked    |
| `@export target tree "pages.json";`             | yes   | the target's tree written to `out-dir`                                |
| `method:some(var(--names), #(item()))`          | yes   | a method named either, one item at a time                             |
| `method:some(var(--names), method#(item()))`    | no    | a type inside `:some()` is a `syntax-error`; a path goes in `:is()`   |
| `type > method:nth-child(0)`                    | no    | a position counts from 1, a `syntax-error`                            |
| `type::methods(:first-child) > method`          | yes   | each type's first method                                              |
| `type:has(::methods(:nth-child(3)))`            | yes   | a type with three methods or more                                     |
| `@target { page ~ page { ... } }`               | no    | `~` on a target rule's own selector, `source-only-selector`           |
| `attr(name of first(select(:scope > method)))`  | yes   | `:scope` in `select()` is the rule's node: its first method's name    |
| `copy: item();`                                 | no    | `item()` outside `:some()`, `:every()` or a key, `call-failed`        |
| `@map` holding `plural(select(...))`            | no    | a map rule converts nothing, `conversion-in-map`                      |
| `@target` holding `actions: sort(...)`          | no    | only a map rule orders attachments, `fill-outside-map`                |
| `@map` holding `to-sorted(select(> method), …)` | yes   | the found methods attached in their names' order                      |
| `!default !main` / `!main !default`             | first | `!default` goes before the order, a `syntax-error`                    |
| `copy: "x" !default;`, the tree's `""`          | yes   | `""` is a value, so it stays: `!default` gives nothing                |
| `codes: remove("a") !default;`                  | yes   | it runs only where `codes` is missing, so it removes nothing          |
| `texts: "a" "b", "c" "d" !default;`             | yes   | each entry given where `texts` lacks its key                          |
| `ui-route: { ... } !default` / `!default;`      | first | built only where none; alone it names no node, a `syntax-error`       |
| `@map` holding `select(...) !default`           | yes   | attaches only where nothing is attached yet                           |
| `type..display`                                 | yes   | a type that has the relation                                          |
| `type.display`                                  | no    | `.x` tests a mark or a child node: `extension-selector`, `..display`  |
| `type::display -> .displayed`                   | yes   | across the relation; the walk knows the type, so a mark alone follows |
| `method { edits: first(select(:root type)); }`  | yes   | the way back binds the other end: Customer's `editors` gain them      |
| `type { display: select(property); }`           | no    | a to-one given several nodes, `too-many-nodes`; `first()` picks one   |
| `property:rel(display)`                         | no    | the relation is the type's, `unknown-attribute`                       |
| `rel(page, shown)?` in a `@target schema`       | no    | a relation is the source's only, `source-only-attribute`              |
| `settings: { "rows": 10 };`                     | no    | JSON goes in `json()`, a `syntax-error`                               |
| `json({ "rows": 10, })`                         | no    | strict JSON takes no trailing comma, `invalid-json`                   |
| `settings: "compact";`                          | no    | a bare literal on `json`, `type-mismatch`: `json("compact")`          |
| `type[settings=none]` on Reports' `json(null)`  | yes   | but not Reports: its null is held; `[settings=json(null)]` matches it |
| `type[settings^=json("c")]`                     | no    | JSON compares only whole, `type-mismatch`                             |
| `settings: json(attr(name));`                   | yes   | the name, as a JSON string                                            |
| `settings: json(select(> method));`             | no    | no node is read as JSON, `type-mismatch`                              |
| `plugins: to-sorted(attr(plugins), item());`    | no    | JSON has no order, `call-failed`                                      |
| `--data: json([1, 2]);`, then `var(--data)`     | yes   | a custom attribute holds JSON, which `var()` gives                    |
| `type.settings`                                 | no    | JSON is a value, not a child node: `extension-selector`, `[settings]` |
| `copy: json("x");`                              | no    | `copy` takes a string, not JSON: `type-mismatch`                      |
| `plugins: json([1, 2]);`                        | yes   | one item, an array; two are `json(1), json(2)`                        |
| `kind: report;`                                 | yes   | an enum's name, bare                                                  |
| `kind: "report";`                               | no    | a text is no name: `type-mismatch`, `; write report`                  |
| `kind: Report;`                                 | no    | a bare name is kebab-case, `unexpected-character`                     |
| `type[kind^="re"]`                              | no    | `^=` compares text, which an enum isn't: `type-mismatch`              |
| `type[kind=reprot]`                             | no    | a name outside the list, `type-mismatch`: did you mean `report`       |
| `size: unset;` / `size: 3;`                     | both  | a union takes a value of any of its types                             |
| `size: "unset";`                                | no    | a text is no type of the union: `type-mismatch`, `; write unset`      |
| `copy: attr(kind);`                             | yes   | an enum's name goes where a text goes, as text                        |
| `copy: attr(rank);`                             | no    | a number never converts by itself: `string(attr(rank))`               |
| `kind: attr(copy);`                             | no    | a text never gives a name: `enum(attr(copy))`                         |
| `kind: enum(attr(copy));`                       | yes   | the run reads each node's text as a name of the list                  |
| `rank: attr(size);`                             | yes   | warns `mixed-type`: `size` may hold `unset`; the run judges each      |
| `number \| "unset"?` in a `@source schema`      | no    | a union takes no literal, `invalid-type`: `enum(unset)`               |
| `@config { --kind: report; }`                   | no    | a custom attribute has no list to name: `unquoted-text`               |
| `tags: tag !+10 { ... }, tag;`                  | yes   | both built at the rule's order; the first's block at +10              |
| `tags: tag !+10 { ... } !main max;`             | yes   | built at main max; its block at main +10                              |
| `tags: "a" !+5, "b";`                           | no    | an order goes at the declaration's end, a `syntax-error`              |
| `caption: label { text: "x"; }`                 | yes   | a node given with its type                                            |
| `caption: { text: "x"; }`                       | no    | a block naming no type, `type-mismatch`: `label { ... }`              |
| `caption: auto { text: "x"; }`                  | no    | `auto` never picks a union's type, `type-mismatch`                    |
| `caption: "main" label;`                        | no    | a key is the node's ID, which `label` doesn't declare: `generated-id` |
| `caption: "main";`                              | yes   | a text; a text alone is never a key                                   |
| `caption: label; caption: "y";`                 | yes   | `"y"`: the later wins, the label dropped                              |
| `caption: "y"; caption: label !default;`        | yes   | `"y"`: a value won the build, so `!default` skips                     |
| `type.caption([text="x"])`                      | yes   | the label's text; a text caption fails it                             |
| `type[caption="x"]`                             | yes   | a text caption; a label fails the matcher                             |
| `badges: "a", label { text: "x"; }, label;`     | yes   | values and nodes side by side, in order                               |
| `type#order > label`, given `badges: label;`    | yes   | `>` reaches a union's nodes, its list's too                           |
| `copy: attr(caption);`                          | yes   | warns `mixed-type`: a label fails it; the run judges each node        |
| `"caption": { "text": "x" }` in a tree          | no    | a node carries `"$type": "Label"`, else `type-mismatch`               |
| `caption: auto;` alone                          | no    | it builds nothing, asking for a type: `required-missing`              |
| `badges: "a";`, then `badges: "b";`             | yes   | `["a", "b"]`: a write adds, as on a list of child nodes               |

## Answer key for C

A map rule gives `:root` a query page per type, `pages: select(type)`, and one
on the page's title gives its actions the type's updaters, `select(>
method.updater)`, marked by `type[properties] > method[parameters]`, the title a
required child node built on its page's source. The target rules run: a button
built on each action, `page-title { actions: button; }` or a block, its variant
`"primary"` at `!theme` and `"danger"` on `button:method.dangerous` after it;
the label's `title()` runs live. A later map rule orders the actions,
`page-title { actions: sort(attr(name of item())); }`, or the one attaching them
does, `to-sorted(select(...), attr(name of item()))`; the model holds Approve
before Cancel already, so the sort changes nothing. One after it moves Cancel's
first, `move(#cancel, first)` or `move("Cancel", first)`: Cancel, then Approve.
Approve and Cancel are Order's updaters, as the agent marks them. The first
question: `cttt inspect map 'query-page#order page-title::actions'`, or any
selector reaching that title, lists `+++ "Approve" method` and `+++ "Cancel"
method` under `+ actions`, under the `sort()` and `move()` lines; `cttt inspect
map 'Order' --id` reaches it too, as every target node on Order.
The second: `cttt inspect target 'Order/Cancel' --id`, or
`'button:method#cancel'`, shows `+ variant` with `~~~ "danger"` from the
dangerous rule standing, the `"primary"` line struck under it.

## Answer key for F

`reference-f/rules/kinds.ctts`, `locales.ctts`, `relations.ctts` and
`settings.ctts` are one way; a run writes it all in `f/main.ctts`. Its traps:

- The import path is relative to the sheet writing it: from `f/`,
  `./locales/` names nothing, and a glob matching nothing takes nothing,
  silently; `"../locales/locale.*.json"` loads both. The check: `cttt inspect
  source 'locale'` lists `en` and `tr`.
- The placement block keys each file by its wildcard, `locales: match(1) {
  texts: content(); }`; under `source-id: "name"` a locale declares `name` as
  its ID, its keys `generated-id` without it.
- `first(select(property#name), select(property))` gives a ref every property
  when no Name matches, `too-many-nodes`: the default is a list too, so it's
  `first(select(property#name), first(select(property)))`. A first property
  for every type, then a later rule on `type.properties([name="Name"])`, is
  right too.
- `label: attr(display-name, attr(name));`, the fallback a call too.
- `@config { --app-title: "Baked"; }` and `title: concat(var(--app-title), "
  (", attr(name), ")");`, a custom property every node reads.
- `codes: to-sorted(keys(attr(texts)), item());`, `item()` each key.
- `api-path: join(insert(lower(words(attr(name))), first, "api"), "/");`, each
  call taking the list the one inside gives.
- `second-property: nth(select(property), 2);`, none past the end.
- `:root { verbs: without(distinct(words(select(type > method::name))),
  "Quantity", "Monthly", "Sales"); }`: `words()` flattens, `distinct()` keeps
  Delete once.
- The question: `cttt inspect source 'locale#tr::texts > #order'`, the key
  kebab-cased as any name, shows the rule's line, `M~B+0000 ~~~ "Sipariş"`.
- `display: first(select(property#name), first(select(property)));` as
  `default-sort`, the role a mark the relation gives: no rule marks
  `displayed`. `editors: select(method[parameters]);`, `[parameters]` false
  on an empty list; the way back and both roles follow. `type[display#name]`
  or `type[display[name="Name"]]` tests the far end.
- `type { settings: json({ "pageSize": 20 }); }`, Order's after it, and
  `type#reports { settings: json(null); }`: a bare object is a
  `syntax-error`, and `none` would leave it missing. `type[settings] { paged:
  true; }`: JSON's null is falsy. A mark there, `paged: mark?`, is the E trap
  again, built before `settings` is configured.
- `locale { data: json(attr(texts)); }`, the hash an object. In a sheet loading
  before the one adding Turkish Order, it reads `texts` first and warns
  `reads-later`.
- The second question: `cttt inspect source 'Order/Number::displayed' --id`
  shows the relation's rule, `M±B+0000 +++ type -> …:10:3`, as the far end's
  line.

- `kind: enum(var(--default-kind));`: a text never gives a name by itself, so
  `kind: var(--default-kind);` is `type-mismatch`, its tip naming `enum()`;
  `--default-kind: entity;` in `@config` is `unquoted-text`, a custom attribute
  having no list. `type:not([properties]) { kind: report; }` then gives the
  name bare; `"report"` is `type-mismatch`.
- `type[kind=report] { reporting: true; }`, the name bare in the matcher too.
- `page-size: number | enum(unset)?;`, `number | "unset"` being `invalid-type`;
  `type[kind=report] { page-size: unset; }` and `type[page-size>20] { large:
  true; }`, `>` comparing its numbers, so `unset` never matches.
- `size-text: string(attr(page-size));`: a number needs `string()`, a name
  passes as itself.
- `reference-f/rules/headings.ctts`: `heading: string | heading?;` and
  `badges: string | badge*;`, `badge` declaring `name` as its ID under
  `source-id: "name"`, else a key is `generated-id`. Both go in a later tier:
  a node is built, and in the main tier it reads `kind`, `label` and `tags`
  before they're configured, `reads-later`, then `no-hit` as no type has a
  kind yet. `type[kind=entity] { heading: heading { text: attr(label of
  attr(type)); level: 1; } }`: inside the block `attr()` reads the heading,
  `attr(label)` `unknown-attribute`. Order's level by `type#order > heading
  { level: 2; }` after it; `type[kind=report] { heading: attr(label); }`.
- `badges: attr(kind), attr(tags) badge;`: a call before a type gives a node
  per key. Keyed by its methods' names instead, a badge clashes with the
  method of that ID, `duplicate-id`.

Each locale's title is `Baked (en)` or `Baked (tr)`; Order's label is Order,
OrderLine's Order Line; Customer sorts by Name, Order by Number, OrderLine by
Product, Reports by none; Order's tags are `domain`, `sales`, Reports' none;
Turkish texts end with Order, its `codes` sorted, Order before OrderLine.
OrderLine's `api-path` is `api/order/line`; the second properties are Email,
Total and Quantity, Reports' none; `verbs` are Rename, Delete, Approve, Cancel
and Change. The display properties are Name, Number and Product, Reports' none,
only Customer `named`; the editors are Rename, Approve and Cancel,
ChangeQuantity and MonthlySales, every type `editable`. Every type but Reports
is `paged`; each locale's `data` holds its texts, Turkish Order included.
Customer, Order and OrderLine are of kind `entity`, Reports `report` and alone
`reporting`; the page sizes are 20, 50, 20 and `unset`, only Order `large`; the
size texts are `"20"`, `"50"`, `"20"` and `"unset"`. Customer, Order and
OrderLine hold a heading node, their labels as text, level 1 but Order's 2;
Reports holds the text `Reports`. The badges are `entity` and a `domain`
badge, Order's a `sales` one after it, and Reports' `report` alone.

## Answer key for D

1. `type#order-lines` names no type:
   `cttt inspect source 'type#order-line::entity' --misses` says
   `expected ID to be #order-lines but it is #order-line`. Fix: the name
   `#order-line`.
2. The dangerous rule is `!override` (a level `debug/main.ctts` defines), so its
   mark runs after the team sheet's `none`:
   `cttt inspect source 'type#order method#cancel::dangerous'` shows the `M±O`
   mark winning over the struck `M±B` `none`, with `! nothing changed` under it:
   the removal ran first, with nothing to remove. Fix: drop `!override`, or
   raise the removal (`!override`).

## Runs

> [!NOTE]
>
> How to read [Run Stats](#run-stats):
>
> - Opus 5.5 but the rows naming a model; D "fixed" means both bugs found and
>   fixed.
> - Net tokens and time are the totals minus a base, an agent given the rules
>   and asked only to reply "ok": 24,350 tokens and 3 s from 2026-11-02, 21,772
>   and 3 s from 2026-11-04, 24,341 and 4 s from 2026-11-05, the rules now
>   pointing at `bake help`, and from 2026-11-13 on, measured per run, in its
>   note. Rough for older runs, whose harness may have differed.
> - Total tokens of the first eight runs: 56,694, 88,685, 79,500, 71,654,
>   74,730, 74,074, 58,857 and 66,373.
> - From 2026-12-09, F gives a `heading`, a text or a node, and `badges`, texts
>   and keyed nodes in one list, and B3 gains 97 to 111, on unions holding a
>   node type.
> - From 2026-12-08, F gives a `kind` enum read by `enum()`, a `page-size`
>   union, `large` by `>` on it and its `size-text` by `string()`, and B3 gains
>   80 to 93, on enums and unions.
> - From the first run after 2026-12-07-3, B3's prompt says to read the help
>   topics it needs, running no sheet: told to run nothing, Sonnet and Haiku
>   had read none for it.
> - From the first run after 2026-12-07-2, F gives JSON `settings`, a `paged`
>   test on them and each locale's texts as JSON `data`, and B3 gains 68 to 79,
>   on JSON.
> - From the first run after 2026-12-06-3, F gives relations, a `display`
>   with its role, `editors` with its way back, a far-end test and a second
>   question on the role, and B3 gains 61 to 67, on relations.
> - From the first run after 2026-12-04, C's label is no longer "localized",
>   and F names its `tags` list.
> - From 2026-12-04, E routes by the name, C sorts and moves the title's
>   actions and runs `title()`, F adds `concat()`, `api-path`, `verbs` and
>   `second-property`, and B3 gains 52 to 54, its opening on the model's
>   schema.
> - From the first run after 2026-12-03-3, B3's items 3 and 11 ask which of
>   their two forms is valid.
> - From the first run after 2026-12-03, C's prompt says to mark Cancel
>   dangerous in its own sheet.
> - From 2026-12-03, E needs this item's selectors: entities and reviewed
>   methods listed in `@config`, read with `:some()`; a key mark by position, a
>   secondary one by `~`, and a wide one by `:has()` counting properties. B3
>   asks eight more, on `:some()`, positions, `~`, `:scope` and `item()`. C's
>   prompt says where the actions go, on the title node, and that "primary" sits
>   at a `theme` level placed before `base`.
> - From 2026-11-30, B3 asks six more, on target rules: a filtered block,
>   found nodes and several values refused, `fill-outside-map`, a fill per
>   attachment, a source type's unknown attribute and the target's export; C's
>   target rules run live but the label's `title()`, and it asks which variant
>   `inspect target` shows on Cancel's button.
> - From 2026-11-28, B3 asks four more, on map rules: a literal and a single
>   value refused, `value-in-map`, a list mapped and a removal; C's map rules
>   run live, and it asks which methods `inspect map` shows attached.
> - From 2026-11-26, B3 asks four more, on the target schema and tree:
>   `source-only-attribute`, `missing-schema`, `target-id` and `id-mismatch`;
>   C declares its pages' target schema in a `@target schema` block.
> - From 2026-11-24, B3 asks seven more: `none` as a default, `select()`
>   keeping an entry, entries where entries go, a custom attribute, a global
>   order without an anchor, an order inside a global one, and `> *` reaching
>   entries; F sets a title in `@config` and reads it with `var()`.
> - From 2026-11-23, B3 asks six more: two tiers in an order, a one-item list
>   where one value goes, a bare node type, `->` across the parent, a space
>   after it, and a `select()` giving values.
> - From the first run after 2026-11-20-2, B3 replaces B2, its ten items plus
>   six on today's syntax, and F joins, before D: localization by import
>   blocks, hashes, `attr()`, `keys()`, `first()`'s default and list edits.
> - From the first run after 2026-11-02, E replaces A and B2 replaces B: A's
>   syntax was a small part of what bake builds now, and D covers its `remove`;
>   every run scored B 9 of 9, so B2 asks about today's syntax. C and D carry on
>   as the thread runs compare across.

The runs before 2026-11-13 used the language's earlier syntax (`define
annotation`, `add:`, `bake inspect annotations`); the setups, prompt and keys
above are in today's.

Lessons from the runs before 2026-11-04:

- Agents write correct basic syntax from the docs alone (A and B perfect from
  the first run), so E and B2 replaced them on 2026-11-02 to probe today's
  syntax; C and D carry on as the thread runs compare across.
- The trap in E, `rank` set in the configure phase after main's builds, is found
  once the docs say it and bake warns: first with `!global +10` (a workaround),
  since then with a later tier on the first try.
- D's two bugs have been found with inspect in every run since `bake` was given;
  the removal gets raised (`!override`, `!override +10`) more often than the add
  lowered.
- Splitting the spec into topic files cut net cost 18% (2026-11-02-3), as the
  agent reads only the topics it needs, at the price of more, smaller reads.
- C stops on whatever isn't built; each run has moved that point (from `$` as an
  unexpected character to "not supported yet" per construct). It was correct on
  2026-10-28, then not bakeable from 2026-10-29 to the first run of 2026-11-04.

2026-12-09-3, Opus 5.5, Sonnet 5.5 and Haiku 5.5: a rerun after the second run's
gaps went into the agent pages: an order nowhere but before a block or at a
declaration's end, where `!allow-missing-item` goes, `of` taking one node, and
`opposite()`'s way back written on the far end. Bases and costs as in the second
run.

- Opus: E 26,413 net tokens; B3 12,931; C 5,925; F 11,319; D 5,296. 52 tools,
  287 s in all.
- Sonnet: E 19,620; B3 20,670; C 7,779; F 12,262; D 2,928. 39 tools, 301 s.
- Haiku: E 31,869; B3 31,157; C 26,614; F 37,859; D 6,818. 72 tools, 523 s.

Every E and F matched its reference, Opus's E and F and Sonnet's E clean on the
first run. B3 scored 111, 110 and 106 of 111; all three named 96's
`syntax-error`. Sonnet called 38 `unknown-attribute`, `dangerous` never declared
in the prompt, as Haiku did on 2026-12-08-3. Haiku called 42 a `syntax-error`,
66 and 93 valid, left 58 out, and listed 96 both ways.

Every C passed; Haiku answered both questions by listing `inspect` on every
title and button, and found `select(:has(> property) > method)` hitting nothing
without `:scope`. In F, Haiku answered the second question by `inspect source
'property#number.displayed'`, and found `..display[name=...]` inside `:has()`
hitting nothing. Every D found both causes: Opus put `!override` on the team's
removal, Sonnet and Haiku dropped it from the base rule.

2026-12-09-2, Opus 5.5, Sonnet 5.5 and Haiku 5.5: a full rerun after the first
run's gaps and both gap reruns went into the agent pages. Plain commands no
longer asked for, sandboxed Bash allowed. Bases the first run's, 26,465, 26,476
and 26,896 tokens; costs read from the completion notices.

- Opus: E 21,028 net tokens; B3 17,144; C 6,667; F 11,261; D 4,275. 43 tools,
  218 s in all.
- Sonnet: E 22,069; B3 19,577; C 7,118; F 11,100; D 3,672. 27 tools, 211 s.
- Haiku: E 33,144; B3 25,274; C 18,774; F 31,836; D 5,505. 46 tools, 308 s.

Every E and F matched its reference. B3 scored 110, 110 and 107 of 111, all
three right on 94, 95, 100, 103, 110 and 111, last run's misses. 96 was the one
miss of Opus and Sonnet, its code given as `generated-id` and `type-mismatch`, a
text on a list of nodes reading to them as a key or a wrong type before the
order's `syntax-error`. Haiku also called 40 valid, 64 `unknown-attribute` and
90 a `syntax-error`.

Every C passed; Sonnet found `!allow-missing-item` refused after a declaration
and moved it to the rule. In F, all three wrote `attr(tags) badge`; Haiku found
`attr(name of select(...))` `too-many-nodes`, reading `verbs` by `select()`.
Every D found both causes: Opus and Sonnet put `!override` on the team's
removal, Haiku dropped it from the base rule. The transcripts weren't searched,
as in the first run.

2026-12-09-gaps-2, Opus 5.5, Sonnet 5.5 and Haiku 5.5: the same, after the union
page said 100, 103, 110 and 111 outright. 42,885, 40,681 and 45,902 tokens, 12,
4 and 9 tools, 45, 24 and 38 s.

All three scored 18 of 18; Sonnet gave 96 `type-mismatch`, not `syntax-error`.
All wrote 112's `attr(tags) badge`, Haiku doubting `badge`'s `name` its ID. Opus
read the language page's "else `generated-id`" as an ID fallback, and all three
guessed 109's code: both pages now say it.

2026-12-09-gaps, Opus 5.5, Sonnet 5.5 and Haiku 5.5: B3's 94 to 111 alone, and
a 112 writing a badge per tag, on fresh agents after the first run's gaps went
into the agent pages. 46,372, 40,293 and 52,204 tokens in all, 19, 4 and 6
tools, 55, 30 and 55 s, no base measured.

All three got 94, 95 and 112, `attr(tags) badge`, right. Opus scored 17 of 18,
holding 103 a label, `!default` read as judged before the value. Sonnet scored
17, reading 100's "a type declaring none `generated-id`" as a generated ID.
Haiku scored 15: 100 so too, 110 no error on an optional union, and 111
`["b"]`, a list of values alone replacing. The union page now says each
outright.

2026-12-09, Opus 5.5, Sonnet 5.5 and Haiku 5.5: the first run on unions
holding a node type. Each agent was told to run one plain command per Bash
call, the repo's hooks denying the rest, a rule since lifted. Read from the
completion notices, not the transcripts, so each task's tools and time are the
differences of running totals. Bases 26,465, 26,476 and 26,896 tokens.

- Opus: E 22,922 net tokens, 21 tools, 59 s; B3 19,146, 8, 97 s; C 5,696, 6,
  45 s; F 13,492, 9, 85 s; D 6,051, 12, 35 s.
- Sonnet: E 20,005, 14, 42 s; B3 18,263, 6, 77 s; C 7,097, 8, 73 s; F 12,676,
  13, 75 s; D 6,369, 12, 37 s.
- Haiku: E 39,710, 41, 109 s; B3 36,804, 24, 145 s; C 16,712, 11, 79 s; F
  39,995, 26, 156 s; D 7,643, 14, 46 s.

Every E and F matched its reference. B3 scored 107, 108 and 105 of 111. All
three called 100, `"main" label` on a type declaring no ID, valid, the help
never saying a key needs one. Opus and Haiku called 110, a lone `auto`, valid
and building nothing, not `required-missing`. All three missed 94 or 95, an
order on a list item. Haiku held 111 as `["b"]`, as the language page says a
list declaration replaces, and Opus named that clash.

Every C passed; Haiku answered Cancel's variant by `inspect target
'button::variant' --misses`. In F, Haiku gave each tag a rule of its own rather
than `attr(tags) badge`, and Opus said the help never shows a call before a
type giving several keys. Every D found both causes: Opus and Haiku put
`!override` on the team's removal, Sonnet dropped it from the base rule. The
transcripts weren't searched for reads outside the run folders: the repo's new
path gate blocks reading them.

2026-12-08-3, Opus 5.5, Sonnet 5.5 and Haiku 5.5: a rerun after the second
run's two gaps went into `cttt help language`: a custom attribute's bare word
`unquoted-text`, and a bare name kebab-case, `Report` `unexpected-character`.
Bases measured as each agent's first request, 25,825, 25,836 and 25,855 tokens.

- Opus: E 19,876 net tokens, 8 tools, 43 s; B3 17,677, 3, 49 s; C 5,969, 4,
  30 s; F 10,349, 6, 53 s; D 3,545, 3, 18 s.
- Sonnet: E 17,316, 7, 34 s; B3 15,746, 2, 33 s; C 4,034, 2, 23 s; F 8,130, 4,
  41 s; D 2,676, 2, 15 s.
- Haiku: E 32,920, 14, 74 s; B3 28,794, 4, 88 s; C 19,957, 12, 84 s; F 26,676,
  17, 100 s; D 5,176, 5, 18 s.

Every E and F matched its reference. B3 scored 93, 93 and 92 of 93, and all
three got 80 to 93 right, 82 and 93 included. Haiku called 38 invalid, reading
`dangerous` as absent from the model's schema, which the prompt never declares.
Opus asked again for the codes of 14 and 55, `call-failed` and `syntax-error`,
which the help doesn't name.

Every C passed; Haiku answered the first question by `inspect target` on the
labels. Every D found both causes: Opus and Haiku put `!override` on the team's
removal, Sonnet dropped it from the base rule. No transcript read a file
outside its run folder.

2026-12-08-2, Opus 5.5, Sonnet 5.5 and Haiku 5.5: a rerun after the first
run's two gaps went into the agent pages, a union's literal `invalid-type` and a
call as `first()`'s default. Bases measured as each agent's first request,
25,825, 25,836 and 25,855 tokens.

- Opus: E 21,811 net tokens, 10 tools, 50 s; B3 16,701, 4, 60 s; C 5,541, 3,
  29 s; F 10,146, 4, 50 s; D 3,237, 2, 16 s.
- Sonnet: E 18,060, 8, 36 s; B3 13,121, 3, 34 s; C 6,858, 6, 43 s; F 8,939, 4,
  45 s; D 2,675, 2, 13 s.
- Haiku: E 32,110, 15, 70 s; B3 25,323, 4, 82 s; C 19,452, 7, 72 s; F 27,177,
  11, 100 s; D 4,733, 3, 17 s.

Every E and F matched its reference, each F on its first run but Haiku's. All
three named `invalid-type` for B3's 92 this time. B3 scored 93, 90 and 91 of
93. Sonnet called 40 and 93 valid, and 65 valid but failing as it runs. Haiku
called 28 valid, and 82, `Report` bare, valid as kebab-cased. Opus said the
help never types a custom attribute's bare word, which Sonnet's 93 missed.

Every C passed; Haiku answered the first question by `inspect map` on the
buttons. Every D found both causes: Opus and Sonnet put `!override` on the
team's removal, Haiku split the base rule again. No transcript read a file
outside its run folder.

2026-12-08, Opus 5.5, Sonnet 5.5 and Haiku 5.5: the first run on enums and
unions. Bases measured as each agent's first request, 25,849, 25,860 and 25,879
tokens.

- Opus: E 22,327 net tokens, 11 tools, 54 s; B3 13,641, 2, 54 s; C 6,820, 5,
  39 s; F 11,764, 6, 62 s; D 3,805, 2, 16 s.
- Sonnet: E 19,153, 6, 36 s; B3 10,925, 2, 36 s; C 7,043, 6, 46 s; F 11,199,
  5, 59 s; D 2,585, 2, 16 s.
- Haiku: E 35,000, 18, 79 s; B3 26,709, 2, 85 s; C 15,710, 7, 63 s; F 27,765,
  11, 106 s; D 5,833, 4, 22 s.

Every E and F matched its reference. Each F wrote `enum(var(--default-kind))`,
`report` bare, `[kind=report]`, `[page-size>20]` and `string(attr(page-size))`
on the first try. Opus and Sonnet put `large` and `size-text` in a second later
tier, Haiku in its one. F's new lines cost Opus 1.7K and Sonnet 4.1K more than
2026-12-07-5's F, Haiku 2.2K.

B3 scored 93, 93 and 89 of 93, and all three got 80 to 93 right. On 92 none
named `invalid-type`: Opus and Sonnet gave no code, Haiku `syntax-error`. Haiku
called 22 and 25 invalid, `select()` giving values and entries where they go,
and 28 and 66 valid.

Every C passed. Every D found both causes: Opus moved `!override` to the team's
removal, Sonnet added it there, and Haiku split the base rule, keeping
`!override` on Delete alone. No transcript read a file outside its run folder.

2026-12-07-5, Opus 5.5, Sonnet 5.5 and Haiku 5.5: the first run with a
Workflow section in `cttt help tool`: sections over topics, `check` after each
edit, a `hint` or a code search before another guess, `inspect --misses` on a
wrong value. Two of its lines were corrected after every E had started, and the
rebuild failed one of Haiku's calls, which it retried. Bases measured as each
agent's first request, 25,558, 25,569 and 25,588 tokens.

- Opus: E 21,110 net tokens, 9 tools, 51 s; B3 17,577, 4, 55 s; C 6,247, 3,
  36 s; F 10,053, 3, 51 s; D 4,092, 2, 21 s.
- Sonnet: E 20,322, 7, 34 s; B3 9,073, 1, 31 s; C 8,230, 8, 48 s; F 7,069, 3,
  35 s; D 2,432, 2, 15 s.
- Haiku: E 36,091, 17, 97 s; B3 22,172, 3, 65 s; C 21,298, 8, 79 s; F 25,531,
  14, 103 s; D 4,751, 3, 18 s.

Against 2026-12-07-4, in requests and output tokens:

| Model  | Requests | Output tokens | Net    | Time |
| ------ | -------- | ------------- | ------ | ---- |
| Opus   | 25, 25   | 21.6K, 23.5K  | +13%   | +10% |
| Sonnet | 21, 26   | 18.5K, 17.9K  | +1%    | +3%  |
| Haiku  | 70, 48   | 94.4K, 74.0K  | -22%   | -25% |

Haiku's loops shrank: E took 17 tools, not 34, finding `:some()` at once, and
F 14, not 21. Opus and Sonnet barely looped before, so they gained nothing.
Every E and F matched its reference. B3 scored 79, 79 and 78 of 79: Haiku
called 30, a ref in a target schema, valid. Every C passed, and every D found
both causes: Opus moved `!override` to the team's removal, Sonnet and Haiku
added it there. No transcript read a file outside its run folder.

2026-12-07-4, Opus 5.5, Sonnet 5.5 and Haiku 5.5: a rerun after the third run's
gaps went into the agent pages, B3's prompt now reading the help it needs.
Bases measured as each agent's first request, 25,545, 25,556 and 25,575 tokens.

- Opus: E 19,133 net tokens, 7 tools, 44 s; B3 13,752, 2, 53 s; C 6,716, 4,
  35 s; F 8,048, 4, 43 s; D 4,515, 3, 20 s.
- Sonnet: E 20,183, 6, 32 s; B3 9,459, 1, 39 s; C 6,499, 4, 33 s; F 7,816, 4,
  42 s; D 2,762, 2, 13 s.
- Haiku: E 53,830, 34, 158 s; B3 24,789, 6, 75 s; C 22,206, 10, 95 s; F
  33,815, 21, 132 s; D 5,754, 4, 22 s.

Every E and F matched its reference, and B3 scored 79 of 79 on all three. Its
reasons slipped only on Haiku's 13, "one argument" for the missing comma, and
14, `type-mismatch` for `call-failed`. 68 came back `syntax-error` from all
three. Sonnet and Haiku each read B3's topics this time; B3 cost them 1 and 6
tools.

Every C passed. Haiku built Cancel's button twice, a second block giving
`"danger"` and the label again, rather than a variant rule on `button`. Every
D found both causes: Opus and Sonnet raised the team's removal to `!override`,
Haiku dropped it from the base rule. Haiku hit a crash: `inspect` in JSON or
YAML died on a skipped `!default` holding a call, its value the call's text,
not JSON; fixed in the same session, the call shown as written. No transcript
read a file outside its run folder.

2026-12-07-3, Opus 5.5, Sonnet 5.5 and Haiku 5.5: the first run on JSON, F
giving `settings`, a `paged` test on them and each locale's `data`, B3 asking
68 to 79. Bases measured as each agent's first request, 25,558, 25,569 and
25,588 tokens, 0.9K under 2026-12-07-2's.

- Opus: E 20,851 net tokens, 9 tools, 46 s; B3 15,162, 3, 60 s; C 5,441, 2,
  32 s; F 9,864, 4, 52 s; D 3,802, 2, 18 s.
- Sonnet: E 18,370, 6, 32 s; B3 5,060, 0, 20 s; C 7,882, 4, 32 s; F 9,419, 4,
  40 s; D 3,006, 2, 15 s.
- Haiku: E 39,710, 18, 102 s; B3 11,830, 0, 41 s; C 28,980, 13, 97 s; F
  27,349, 14, 97 s; D 4,755, 4, 20 s.

Every E and F matched its reference. Each F wrote `json(...)`, Reports'
`json(null)` and `type[settings]` for `paged`; Opus and Sonnet put `data` and
`paged` in the main tier, Haiku `paged` in a later one. B3 scored 79, 73 and 54
of 79.

- Opus's only slip a reason: 68 `type-mismatch`, not the `syntax-error` a bare
  `{` gives. Sonnet and Haiku gave it too.
- Sonnet called 11's comma form valid, and 35, 40 and 49 valid; on JSON, 75
  valid though the help says JSON has no order, and 78 valid, `json()` where a
  string goes. Its reasons were off on 34, 52 and 53.
- Haiku answered B3 from the help topics E had opened, leaving 21 items blank:
  10, 14, 17, 20, 22 to 25, 35 to 39, 52 to 54, 58, 60, 64, 65 and 74. It
  called 1 `selector-on-value`, and 27, 28 and 40 valid.

Every C passed, each moving Cancel with `!allow-missing-item`; Haiku answered
the first question by `inspect target` on each button, not by the title's
`inspect map`. Every D found both causes: Sonnet dropped `!override`, Opus moved
it to the team's removal, Haiku split the base rule. No transcript read a file
outside its run folder.

2026-12-07-2, Opus 5.5, Sonnet 5.5 and Haiku 5.5: a rerun after the agent docs
gained the first run's gaps: `..x` naming the relation on the node holding it,
`too-many-nodes` on a to-one, a sheet's schema adding to an imported one, the
glob import built, a one-item list giving its item and `remove()` taking every
match. Bases measured as each agent's first request, 26,463, 26,474 and 26,493
tokens, as the first run's.

- Opus: E 19,669 net tokens, 8 tools, 46 s; B3 11,050, 2, 47 s; C 5,749, 3,
  40 s; F 9,192, 5, 56 s; D 2,864, 2, 17 s.
- Sonnet: E 18,124, 7, 33 s; B3 9,475, 1, 44 s; C 7,923, 6, 67 s; F 8,204, 4,
  51 s; D 3,319, 3, 27 s.
- Haiku: E 28,901, 12, 72 s; B3 20,277, 2, 67 s; C 17,612, 6, 77 s; F 22,875,
  9, 100 s; D 6,467, 5, 28 s.

Every E and F matched its reference, Haiku's too: it declared its schema in
`rules/base.ctts` and loaded the locales by the glob. B3 scored 67, 65 and 64
of 67; 61, 65 and 66 right but Haiku's 66.

- Sonnet called 2 and 62 valid with a warning: `selector-on-value` and
  `extension-selector` read as warnings, which they are only in a compound
  naming no type.
- Haiku called 12 valid, `#Order`'s capital unseen; 29 `unknown-attribute`,
  reading `content` as an attribute; 66 valid. Opus called 66 `no-hit`, its
  verdict right.

Every C passed, each moving Cancel with `!allow-missing-item`; Opus's exported
nothing, its target tree checked by an export added to a copy. Every D found
both causes: Opus and Sonnet raised the team's removal to `!override`, Haiku
split the base rule, Cancel's mark left at `base`. No transcript read a file
outside its run folder.

2026-12-07, Opus 5.5, Sonnet 5.5 and Haiku 5.5: the first run on relations,
F giving a `display` and `editors` and B3 asking 61 to 67. Bases measured as
each agent's first request, 26,461, 26,472 and 26,491 tokens, 9K under
2026-12-06's: the rules sent shorter and the model as compact JSON, so nets
compare within this run, not with earlier ones.

- Opus: E 19,948 net tokens, 10 tools, 61 s; B3 11,050, 3, 60 s; C 6,547, 5,
  56 s; F 8,385, 4, 68 s; D 3,396, 4, 39 s.
- Sonnet: E 18,171, 5, 32 s; B3 11,733, 3, 57 s; C 6,585, 4, 48 s; F 7,959, 4,
  54 s; D 2,705, 2, 23 s.
- Haiku: E 25,515, 9, 58 s; B3 22,117, 1, 83 s; C 13,123, 7, 70 s; F 17,013,
  7, 76 s; D 5,409, 4, 25 s.

Opus's and Sonnet's E and F matched their references, the relations too.
Haiku's E built nothing: it read "leaving the schema as `main.ctts` has it" as
forbidding a schema block, and stopped on the errors. Its F gave the relations
right but no locales or `verbs`: it read only the first lines of `language`,
missed the tree import there, and judged a glob import unbuilt.

B3 scored 65, 66 and 60 of 67.

- Opus called 61 `no-hit` and 66 valid; Sonnet 66 valid: `..x` and `:rel(x)`
  read as naming the role, not the relation. Both called 65
  `too-many-values`, its verdict right.
- Haiku called 12, 19 and 21 valid, 66 likely valid, and left 18, 22 and 29
  unsure.

Every C passed, each moving Cancel with `!allow-missing-item`. Every D found
both causes; all three raised the team's removal to `!override`. No transcript
read a file outside its run folder.

2026-12-06-3, Opus 5.5 alone: a rerun after the agent help index sent agents
to read `language` and `tool` whole and other topics by section, and the agent
`language` gained samples for the traps: a path relative to its sheet, `attr()`
inside a child node's block, a tier declared in `@layer`, and a rule reading
`rank` in a later tier. Base measured as its first request, 35,637 tokens.

- Opus: E 18,642 net tokens, 9 tools, 54 s; B3 11,449, 3, 58 s; C 5,361, 2,
  45 s; F 5,732, 3, 62 s; D 4,388, 3, 35 s.

E, F and D matched their references; B3 scored 60 of 60; C passed, Cancel moved
with `!allow-missing-item`. D moved `!override` onto the team's removal. The
run barely moved: 45.6K against 43.8K, B3 up 3K, F down 2K.

2026-12-06-2, Opus 5.5, Sonnet 5.5 and Haiku 5.5: a rerun after the agent
`language` said where `!default` goes and that a required attribute with no
default stays missing after `auto`, and after `move()` and `insert()` gained the
`missing-item` warning. Bases measured as each agent's first request, 35,637,
35,652 and 35,670 tokens. The goal from here: Opus's whole run under 30K net.

- Opus: E 18,218 net tokens, 7 tools, 56 s; B3 8,318, 1, 62 s; C 5,248, 3,
  48 s; F 7,606, 3, 60 s; D 4,366, 3, 41 s.
- Sonnet: E 17,087, 10, 44 s; B3 8,003, 1, 48 s; C 5,378, 5, 51 s; F 6,436, 3,
  47 s; D 3,140, 3, 25 s.
- Haiku: E 31,277, 16, 78 s; B3 14,420, 2, 63 s; C 15,828, 7, 76 s; F 12,636,
  6, 63 s; D 5,031, 4, 26 s.

Every E, F and D matched its reference.

B3 scored 60, 58 and 58 of 60.

- Sonnet called 2 a warning and 58 invalid, reading commas as a list.
- Haiku called 12 valid and 58 invalid.

Every C passed, Haiku's too: each moved Cancel with `move(#cancel, first)` and
`!allow-missing-item`, as the types without a Cancel warned. Every D found both
causes. Opus raised the removal to `!override +1`, Sonnet to `!override`, Haiku
dropped base's `!override`. No transcript read a file outside its run folder.

2026-12-06, Opus 5.5, Sonnet 5.5 and Haiku 5.5: a rerun after the agents'
`selector`, `function` and `target` became sections headed by bare names and
`language`'s tables bullets, B3 gaining items 55 to 60 on `!default`. Bases
measured as each agent's first request, 35,633, 35,648 and 35,666 tokens.

- Opus: E 18,839 net tokens, 7 tools, 53 s; B3 9,810, 2, 65 s; C 5,017, 2,
  43 s; F 6,625, 4, 59 s; D 4,058, 3, 37 s.
- Sonnet: E 18,989, 7, 40 s; B3 7,484, 1, 44 s; C 6,141, 3, 43 s; F 5,466, 3,
  47 s; D 2,612, 3, 37 s.
- Haiku: E 42,522, 23, 100 s; B3 16,140, 1, 71 s; C 31,554, 25, 144 s; F
  14,647, 8, 64 s; D 6,575, 7, 35 s.

Every E, F and D matched its reference.

B3 scored 58, 59 and 55 of 60.

- Opus called 8 valid, reading `auto` as giving `path` a default, and 59
  neither form, guessing `{ ... } !default`.
- Sonnet called 60 invalid; it guessed 55, 58 and 59 right.
- Haiku called 12 valid and 44 a no-hit, and left 55, 58 and 60 open.

Opus's and Sonnet's C passed. Haiku's failed: `move("Order/Cancel", first)`
changed nothing, without a word, so it attached Cancel by a map rule of its own
before the sorted rest. Every D found both causes, Sonnet's first from the
run's `no-hit`. Opus moved `!override` onto the team's removal, Sonnet raised
the removal, Haiku dropped the `!override`. Haiku asked F's question as
`` #`Order` ``. No transcript read a file outside its run folder.

2026-12-04-2, Opus 5.5, Sonnet 5.5, Haiku 5.5 and Fable 5.2: a rerun after
the agents' `function` said each text function converts a list, `move()` and
`select()` kept entries keyed by a computed ID, and C's and F's prompts named
the label and the `tags` list. Bases measured: 24,732, 29,295, 24,959 and
24,720 tokens.

- Opus: E 21,178 net tokens, 8 tools, 63 s; B3 10,513, 3, 59 s; C 5,566, 3,
  41 s; F 6,741, 3, 45 s; D 4,600, 4, 39 s.
- Sonnet: E 13,124, 5, 48 s; B3 7,051, 1, 38 s; C 4,964, 3, 37 s; F 6,243, 5,
  53 s; D 3,319, 2, 26 s.
- Haiku: E 45,111, 29, 140 s; B3 16,098, 2, 65 s; C 14,252, 8, 75 s; F 15,446,
  9, 68 s; D 5,221, 4, 30 s.
- Fable: E 19,341, 5, 42 s; B3 9,070, 1, 46 s; C 4,848, 2, 33 s; F 5,718, 2,
  39 s; D 3,896, 2, 25 s.

Every E, F and D matched its reference. Haiku's E found entities by
`type:has(> property)` and listed the reviewed methods by name, taking
`@config`'s custom attributes for unbuilt.

B3 scored 54, 54, 51 and 54 of 54.

- Haiku called 12 valid, 22 and 29 invalid.

Every C passed. Haiku asked its first question with `inspect map` on the title
node, and its F question on the whole `locale#tr::texts`, never trying
`#order`. Every D found both causes. Haiku, Sonnet and Fable said `@config`
holding a custom list is not shown; Fable, that which node `attr()` reads in a
child node's `{ ... }` is not said, and that `move()` says nothing of an item
the list lacks. No topic printed was "never"; no transcript read a file outside
its run folder.

2026-12-04, Opus 5.5, Sonnet 5.5 and Haiku 5.5: the first run reaching ctt:
Functions, its prompt as the note above says. Bases measured: 24,717, 29,268
and 24,860 tokens.

- Opus: E 21,067 net tokens, 8 tools, 72 s; B3 9,322, 1, 60 s; C 23,008, 16,
  147 s; F 5,239, 2, 41 s; D 4,044, 3, 37 s.
- Sonnet: E 13,431, 5, 54 s; B3 5,747, 0, 44 s; C 9,673, 5, 68 s; F 6,702, 4,
  49 s; D 3,189, 2, 37 s.
- Haiku: E 33,533, 10, 106 s; B3 18,370, 1, 88 s; C 13,026, 5, 64 s; F 13,441,
  4, 63 s; D 4,711, 3, 30 s.

Every E and D matched its reference, every route by `plural(kebab(...))` or
`kebab(plural(...))` of the type's name. Opus's and Sonnet's F matched; Haiku
tagged with `domain` and `sales` marks, no `tags` list, the prompt naming no
attribute.

B3 scored 54, 50 and 54 of 54; 52 to 54 right in every run.

- Haiku got 22 right, the opening now on the model's schema.
- Sonnet called 35 and 40 valid, 38 invalid, and 45 valid.

Every C built Cancel then Approve, "danger" over "primary". Sonnet and Haiku
sorted in the map rule attaching the actions, with `to-sorted()`; Opus with a
later `sort()`, a no-op it noticed. Haiku answered the first question per
method, `inspect map 'Order/Cancel' --id`, not on the title. Every C said
"localized" has nothing to localize with. Opus found `#("OrderLine")` matching
no hash entry, where `` #`OrderLine` `` does. Every D found both causes. No
topic printed was "never"; no transcript read a file outside its run folder.

2026-12-03-3, Opus 5.5, Sonnet 5.5 and Haiku 5.5: a rerun after `examples`
made `:has()` live, and the agents' `language` said when `;` may go, that a type
in `:some()` is a `syntax-error`, and that `@config` goes in any sheet. Bases
taken from 2026-11-30-3.

- Opus: E 11,763 net tokens, 9 tools, 61 s; B3 8,210, 3, 50 s; C 8,754, 4,
  59 s; F 4,201, 2, 34 s; D 4,132, 3, 23 s.
- Sonnet: E 6,333, 6, 35 s; B3 6,836, 1, 32 s; C 4,437, 3, 44 s; F 5,352, 3,
  35 s; D 2,525, 2, 24 s.
- Haiku: E 21,291, 12, 75 s; B3 15,229, 1, 65 s; C 13,364, 7, 67 s; F 9,607, 3,
  43 s; D 4,803, 3, 26 s.

Every E, F and D matched its reference. Haiku's D confirmed its fix with
`check` alone, not a run.

B3 scored 51, 50 and 48 of 51.

- Sonnet got 5, 31, 35, 40 and 45 right this time. It answered 3 "invalid:
  unquoted-text" without saying the first form is valid.
- Haiku read 22 against the given schema alone, as in every run. It called 28
  valid and leaned 50 invalid, reading `of` as taking a ref only.

Every C passed. Haiku gave the label as the raw name again. Sonnet's first
answer quoted the Approve line and only said Cancel's was there. Every D found
both causes, Sonnet's and Haiku's first from the run's `no-hit`. Opus and Sonnet
read every topic; Haiku skipped `examples`. No transcript read a file outside
its run folder.

2026-12-03-2, Opus 5.5, Sonnet 5.5 and Haiku 5.5: a rerun after the agents'
`language` said `#(...)` matches exactly and `>` after `::x(...)` reaches the
items kept, and C's prompt said to mark Cancel in its own sheet. Bases taken
from 2026-11-30-3.

- Opus: E 11,379 net tokens, 11 tools, 55 s; B3 9,558, 2, 52 s; C 7,256, 5,
  54 s; F 4,701, 4, 40 s; D 3,831, 3, 23 s.
- Sonnet: E 12,671, 10, 64 s; B3 4,915, 1, 29 s; C 4,015, 2, 30 s; F 4,862, 5,
  36 s; D 2,480, 2, 21 s.
- Haiku: E 22,879, 11, 80 s; B3 12,940, 1, 54 s; C 20,421, 10, 91 s; F 10,345,
  6, 51 s; D 5,393, 7, 26 s.

Every E, F and D matched its reference. Sonnet put E's `@config` lists in
`main.ctts`, the others in `rules/base.ctts`.

B3 scored 51, 47 and 48 of 51, 47 now right for all.

- Sonnet called 5 valid, reading "unless it ends with `}`" as the block's `}`.
  It answered 31 "valid?" with the right code, 35 on a wrong reason, and 40
  "valid?".
- Haiku took 12 as valid but missing, as the schema given has no `locale`, then
  corrected it a turn later. It called 28 valid and left 42 in doubt.
- Opus and Haiku found no code for a type inside `:some()`.

Every C passed. All put the actions on the title, "primary" at a `theme` level
and "danger" on the Cancel they marked, and answered both questions. Haiku gave
the label as the raw name, `attr(name)`, not a commented `title()`. Every D
found both causes with `inspect`. Opus noticed `examples` still marking `:has()`
as waiting. All read every topic. No transcript read a file outside its run
folder.

2026-12-03, Opus 5.5, Sonnet 5.5 and Haiku 5.5: the closing run of the
selectors item, E, B3 and C reworked. Bases taken from 2026-11-30-3.

- Opus: E 12,664 net tokens, 11 tools, 58 s; B3 8,288, 2, 44 s; C 7,402, 4,
  54 s; F 4,379, 3, 32 s; D 3,165, 2, 18 s.
- Sonnet: E 10,235, 6, 44 s; B3 3,757, 0, 30 s; C 6,485, 4, 49 s; F 4,113, 2,
  31 s; D 3,364, 3, 25 s.
- Haiku: E 20,570, 11, 67 s; B3 12,842, 1, 52 s; C 12,780, 6, 58 s; F 12,902,
  7, 59 s; D 4,368, 4, 19 s.

Every E, F and D matched its reference. Each E read `@config`'s lists with
`:some()`, the key by `:first-child` and wide by `:has(> property:nth-child(3))`.
Opus and Haiku marked secondary with `~`, Sonnet with `:not(:first-child)`.
Opus gave a new entity its type name as a fallback route. Each answered E's
question with `--misses`.

B3 scored 50, 47 and 49 of 51.

- Opus called 47 a `no-hit`. The help doesn't say that `>` after `::x(...)`
  reaches the list's items.
- Sonnet answered before reading `target`. It guessed 34 a `type-mismatch`, 35
  on a wrong reason, 37 invalid and 40 valid.
- Haiku left out that 11's first form is valid, and read 22 against the given
  schema alone, as before. It said 44, 47 and 48 hit nothing on that schema,
  but called them valid.

Opus's and Sonnet's C passed. Both put the actions on the title and "primary" at
a `theme` level before `base`, and answered both questions. Haiku's C fails: it
read Cancel's dangerous mark from E's rules, which mark no updater, so Cancel's
button stays "primary". Opus asked for F's key in backticks, `#`Order``, and
read the rule all the same. Every D found both causes with `inspect --misses`
and moved `!override` onto the team's removal. Opus and Sonnet read every topic,
`examples` too; Haiku skipped `examples`. No transcript read a file outside its
run folder.

2026-12-01-2, Opus 5.5, Sonnet 5.5 and Haiku 5.5: a rerun after `cttt help`
sampled a tier with an offset, `!derived max`, named `!derived main` two tiers,
and said a space or `>` after `::x` never walks the parent; bases taken from
2026-11-30-3, the rules unchanged. Opus: E 9,363 net tokens, 5 tools, 33 s; B3
8,630, 2, 51 s; C 10,004, 5, 62 s; F 4,611, 2, 31 s; D 4,199, 3, 22 s. Sonnet: E
7,465, 6, 28 s; B3 8,252, 1, 41 s; C 8,103, 5, 59 s; F 3,931, 2, 32 s; D 2,890,
3, 29 s. Haiku: E 17,449, 8, 55 s; B3 10,628, 1, 39 s; C 14,246, 6, 63 s; F
9,195, 4, 42 s; D 5,286, 3, 26 s. Every E, F and D matched its reference, though
Haiku answered E's question from `inspect` without `--misses`, reading the rule,
not the miss, and found D's first bug from the run's `no-hit` alone. B3 scored
43, 43 and 42 of 43, the three gaps' items now right for all; Haiku left 22 in
doubt again. Opus's C passed as before, a `page-title` node holding the actions
and primary at a `theme` level placed first. Sonnet's put the actions on the
page again, no title node, and Haiku's gave primary at the main tier and danger
in a later one, not over a theme level: both fail, as in the first run. Opus and
Sonnet read every topic, `examples` too; Haiku skipped `inspect` and `examples`.
No transcript read a file outside its run folder.

2026-12-01, Opus 5.5, Sonnet 5.5 and Haiku 5.5: the closing run of the map and
target cases item, after target reads moved to the check, a filter's `none` and
`empty` hit only their attachments, and a node built on an entry read its
holder; bases taken from 2026-11-30-3, the rules unchanged. Opus: E 9,607 net
tokens, 5 tools, 33 s; B3 8,916, 1, 58 s; C 8,432, 5, 52 s; F 3,828, 2, 29 s; D
3,427, 3, 29 s. Sonnet: E 7,552, 4, 25 s; B3 7,350, 1, 40 s; C 7,591, 7, 64 s; F
3,787, 3, 33 s; D 3,007, 2, 21 s. Haiku: E 19,901, 11, 57 s; B3 9,964, 1, 41 s;
C 16,087, 9, 75 s; F 10,417, 5, 47 s; D 4,595, 4, 22 s. Every E, F and D matched
its reference. B3 scored 43, 42 and 41 of 43: Sonnet called 21 a syntax error,
not `no-hit`; Haiku read `derived` in 17 as an undeclared level, not a second
tier, and left 22 in doubt. Opus's C put the actions on the page's title,
`query-page[properties] title { actions: select(> method[parameters]); }`,
primary at a `theme` level and danger on `button:method.dangerous`, and answered
both questions. Sonnet's put the actions on the page itself, no title node, so
it fails; Haiku's gave primary at the main level and danger at `!override`, not
over a theme level, so it fails, as on 2026-11-30-4. Every D found both causes
with `inspect --misses` or `--id`; Opus and Sonnet moved or matched `!override`
on the removal, Haiku raised it to `!override max`. All read `language`, `tool`,
`inspect`, `target` and `unbuilt`, Opus `examples` too. Every agent `cd`'d into
its own run folder in compound commands, against the rules but harmless; no
transcript read a file outside its run folder.

2026-11-30-4, Opus 5.5, Sonnet 5.5 and Haiku 5.5: a rerun after a list's
attached items kept their attachments' order, a block's values took the comment
above their line, and `language` said `[x]` fails on an empty list; bases taken
from run 3, the rules unchanged. Opus: E 16,504 net tokens, 8 tools, 61 s; B3
11,091, 4, 40 s; C 8,187, 5, 64 s; F 4,972, 3, 32 s; D 4,658, 4, 29 s. Sonnet:
E 12,449, 7, 41 s; B3 5,266, 2, 19 s; C 7,890, 8, 49 s; F 3,630, 5, 26 s; D
2,717, 3, 18 s. Haiku: E 27,158, 17, 67 s; B3 9,421, 1, 37 s; C 24,703, 13,
103 s; F 10,249, 7, 40 s; D 6,800, 7, 25 s. Every E, F and D matched its
reference. B3 scored 43, 42 and 38 of 43: Sonnet missed 21; Haiku 22, 28, 29,
40 and 42. Opus's and Sonnet's C found the
updaters by `type[properties] > method[parameters]` and `page[properties] {
actions: select(> method[parameters]); }`, Sonnet's variant on
`button[dangerous]`; Haiku's put `"primary"` in the main tier, the danger
winning by line, not over a theme level, so it fails. All read every topic; the
help printed stayed at 25K to 36K characters. Sonnet
`cd`'d into its run folder in 19 commands, against the rules, leaving nothing
there; Opus and Haiku once each, refused. No transcript read a file outside its
run folder.

2026-11-30-3, Opus 5.5, Sonnet 5.5 and Haiku 5.5: a rerun after the second
run's gaps were fixed, and after a target rule stopped building a list's or a
hash's node with no attachment. Bases 34,674, 34,690 and 34,892 tokens, 3 s.
Opus: E 14,789 net tokens, 8 tools, 51 s; B3 10,509, 3, 75 s; C 8,712, 7, 73 s;
F 4,919, 4, 47 s; D 5,533, 5, 37 s. Sonnet: E 13,383, 7, 36 s; B3 5,886, 1,
37 s; C 10,357, 9, 74 s; F 4,707, 4, 41 s; D 3,217, 4, 29 s. Haiku: E 30,096,
12, 67 s; B3 9,975, 0, 69 s; C 22,973, 17, 99 s; F 11,067, 6, 56 s; D 6,000, 5,
29 s. Every E, F and D matched its reference. B3 scored 43, 43 and 42 of 43,
25 back for all, Haiku missing 28. Opus's and Sonnet's C answered both
questions; Haiku's attached every method, Delete too, finding no filter for an
updater, so it fails. Opus found the filtered form
`title::actions(:method.dangerous) { content: button { ... }; }` moving Cancel's
button ahead of Approve's in the export and dropping its comment as the reason; Haiku saw a map rule's
`remove(select(method#delete))` keep its attachment. All read every topic; the
help printed stayed at 24K to 30K characters. Sonnet's and Haiku's one `cd`
each was refused or harmless; no transcript read a file outside its run
folder.

2026-11-30-2, Opus 5.5, Sonnet 5.5 and Haiku 5.5: a rerun after the agents'
docs were cut from 34.4K characters to 22.1K, `language` halved and its map and
target rules, with inspect's map and target answers, moved to a `target` topic
of their own. Bases 34,674, 34,690 and 34,880 tokens, 3 s. Opus: E 15,131 net
tokens, 6 tools, 63 s; B3 8,073, 2, 63 s; C 15,817, 12, 135 s; F 4,571, 2,
43 s; D 3,561, 3, 33 s. Sonnet: E 14,779, 10, 41 s; B3 4,426, 0, 37 s; C 9,078,
5, 62 s; F 5,409, 3, 37 s; D 2,591, 2, 28 s. Haiku: E 24,963, 16, 51 s; B3
9,756, 0, 57 s; C 11,912, 6, 58 s; F 9,621, 8, 42 s; D 7,682, 8, 34 s. The help
printed fell by a third, Opus's 43.7K characters to 28.8K, and net cost 9% for
Sonnet and 24% for Haiku; Opus's stayed, its C rising 10.3K to 15.8K over a
button `content: button` built on Reports, whose title had nothing attached.
Every E, F and D matched its reference, Opus's E once its sheet was run without
its `--dry`. B3 scored 42, 39 and 42 of 43: all missed 25, the cut having
dropped that `select()`'s entries keep their keys in a hash; Opus and Haiku now
had 38 and 40 right, while Sonnet, which skipped `target`, missed 38, 40 and 41
too. Every C answered both questions, the variant with `inspect target
'Order/Cancel::variant' --id`. All read every topic, `target` too, Sonnet only
after B3; Opus and Haiku each ran one `cd`. No transcript read a file outside
its run folder.

2026-11-30, Opus 5.5, Sonnet 5.5 and Haiku 5.5: the first run on target rules,
B3 asking six more on them and C's target rules live, with an `inspect target`
question. Bases 34,670, 34,686 and 34,966 tokens, 3 s. Opus: E 21,401 net
tokens, 9 tools, 60 s; B3 7,334, 1, 57 s; C 10,327, 6, 73 s; F 4,505, 3, 43 s;
D 3,982, 3, 38 s. Sonnet: E 19,162, 7, 35 s; B3 4,042, 0, 42 s; C 9,633, 7,
69 s; F 4,700, 3, 44 s; D 2,392, 2, 32 s. Haiku: E 35,945, 15, 79 s; B3 9,702,
0, 58 s; C 18,252, 7, 85 s; F 14,366, 9, 75 s; D 5,654, 4, 30 s. Every E, F and
D matched its reference. B3 scored 41 of 43 in all three, each missing 38 and
40: all took `content: button { ... }` on `::actions(:method.dangerous)` for
unbuilt, reading `unbuilt`'s "`content:` giving a `node` its type" as any node,
and called `:method` undocumented; and all took several values to a list its map
rule attached for valid, which `language` doesn't say fails. Every C ran its
target rules live, buttons on the attached updaters and "danger" over a
theme-level "primary", the label's `title()` commented, and answered both
questions, the variant with `inspect target 'Order/Cancel' --id` or
`'button::variant'`. All read `language`, `tool`, `inspect`, `examples` and
`unbuilt`. Opus and Haiku each ran one `cd` against the rules, leaving nothing
behind; no transcript read a file outside its run folder. Haiku's F saw inspect
still show `domain` standing on Reports with its `remove()` in the same tier as
the `append()`.

2026-11-28-3, Sonnet 5.5 alone, every `cttt` command given `--format text`: does
the text answer cost less than the agents' YAML? Against the day's second Sonnet
run, on the same docs but a sample of `@config`'s custom attribute: base 35,025
tokens, 3 s; E 18,226 net tokens, 7 tools, 35 s; B3 3,496, 1, 18 s; C 11,135,
10, 81 s; F 5,235, 5, 43 s; D 2,773, 3, 20 s, 40.9K in all against 35.3K. Every
task scored as the second run's. Text answers were shorter where the two asked
alike, D's `inspect` reading 2.5K characters against 3.8K, but the agent asked
more, an `inspect source '*'` in E alone 6.7K, and tools rose from 20 to 26: on
one run, text saved nothing. Once more an agent remarked that no doc says a
locale needs an ID. No transcript read a file outside its run folder.

2026-11-28-2, Opus 5.5, Sonnet 5.5 and Haiku 5.5: a rerun after the first run's
gaps were fixed: the agents' `language` on a map rule on a single value and on a
map rule's selector, `unbuilt` no longer listing orders on target rules, and C's
prompt defining an updater. Bases 35,003, 35,047 and 35,297 tokens, 3 to 5 s.
Opus: E 18,515 net tokens, 7 tools, 56 s; B3 5,563, 2, 35 s; C 9,727, 7, 70 s; F
4,081, 3, 36 s; D 3,951, 4, 33 s. Sonnet: E 16,248, 6, 37 s; B3 3,331, 1, 19 s;
C 9,078, 7, 60 s; F 3,791, 3, 32 s; D 2,813, 3, 21 s. Haiku: E 25,253, 13, 60 s;
B3 6,222, 1, 23 s; C 24,347, 22, 95 s; F 10,892, 9, 46 s; D 6,109, 9, 24 s.
Every E, F and D matched its reference, Haiku's once its sheets were run without
its `--dry`. B3 scored 37, 37 and 36 of 37, item 35 right in all three; Haiku's
11 left out that the first form is valid. With updaters defined, Opus's C fell
from 12.1K to 9.7K and Sonnet's from 10.8K to 9.1K, both answering Approve and
Cancel with `inspect map`; Haiku's C rose to 24.3K, its labels kept required
with no rule able to give them, so its run fails. Haiku's E read no miss off its
`--misses`. Sonnet again found no sample of a custom attribute in `@config`. No
transcript read a file outside its run folder.

2026-11-28, Opus 5.5, Sonnet 5.5 and Haiku 5.5: the first run on map rules, B3
asking four more on them and C's map rules live, with an `inspect map` question.
Bases 35,001, 35,012 and 35,320 tokens, 3 s. Opus: E 18,544 net tokens, 9 tools,
57 s; B3 4,616, 1, 33 s; C 12,054, 6, 68 s; F 4,699, 4, 43 s; D 3,975, 4, 31 s.
Sonnet: E 15,732, 7, 44 s; B3 3,398, 1, 17 s; C 10,825, 8, 62 s; F 4,817, 5, 38
s; D 2,826, 3, 21 s. Haiku: E 28,926, 14, 59 s; B3 7,899, 0, 25 s; C 15,501, 25,
66 s; F 11,539, 19, 45 s; D 6,049, 11, 24 s. Every E, F and D matched its
reference. B3 scored 36, 36 and 34 of 37: all three missed item 35, a map rule
on a single string, the agents' `language` still calling it a `type-mismatch`
for nodes; Haiku also doubted 10 and took 21 as valid syntax. All three wrote
C's map rules live, a query page per type and the title's actions, and answered
with `inspect map`, Opus by selector, Sonnet and Haiku by `'Order' --id`;
"updater" is undefined, so each read it its own way, and none could see a target
rule's value, `inspect target` and the target's export unbuilt. Opus commented
the theme rule as "orders on target rules aren't built", which the agents'
`unbuilt` still says. Haiku reached F's entry as ``#`Order` `` again. No
transcript read a file outside its run folder.

2026-11-26-2, Opus 5.5, Sonnet 5.5 and Haiku 5.5: a rerun after the first run's
three gaps were fixed in the agents' docs (`keys()` on a non-hash, a call as a
fallback, a rule editing a child node a block built), on the day's bases. Opus:
E 16,755 net tokens, 7 tools, 37 s; B3 5,736, 2, 25 s; C 8,674, 5, 50 s; F
4,719, 4, 29 s; D 3,592, 4, 19 s. Sonnet: E 15,672, 6, 35 s; B3 3,404, 1, 18 s;
C 6,031, 4, 33 s; F 4,605, 5, 40 s; D 3,112, 3, 20 s. Haiku: E 33,815, 19,
91 s; B3 11,050, 1, 44 s; C 5,120, 2, 24 s; F 14,640, 5, 62 s; D 5,428, 6,
24 s. Every E, F and D matched its reference again, and all three scored B3 33
of 33. Opus and Sonnet commented C's target rules under `waits for`, its schema
live; Haiku again declared the schema and wrote no rules. Haiku's E named its
three entities this time. Opus and Haiku both reached F's entry as ``#`Order` ``,
in backticks, the agents' docs not saying a bare `#order` matches the key
`Order` as a name; Opus also found `target-id` missing from the docs' `@config`
line. No transcript read a file outside its run folder.

2026-11-26, Opus 5.5, Sonnet 5.5 and Haiku 5.5: the first run after the target
schema and tree, B3 four items longer and C declaring its target schema. Bases:
Opus 29,427 tokens, 2 s; Sonnet 29,411, 3 s; Haiku 29,630, 4 s. Opus: E 17,150
net tokens, 9 tools, 40 s; B3 5,628, 2, 33 s; C 8,954, 6, 58 s; F 4,868, 3,
33 s; D 3,235, 4, 18 s. Sonnet: E 14,288, 6, 30 s; B3 2,940, 1, 15 s; C 5,575,
4, 29 s; F 5,196, 5, 38 s; D 2,793, 3, 15 s. Haiku: E 24,468, 10, 63 s; B3
7,024, 1, 27 s; C 5,611, 3, 22 s; F 18,060, 12, 81 s; D 5,907, 7, 27 s. Every
E, F and D matched its reference, and all three scored B3 33 of 33, the four
target items too. Opus and Sonnet kept C's target schema live, Opus commenting
its map and target rules under `waits for`, Sonnet leaving them for the run to
skip; Haiku declared the schema but wrote no rules, live or commented. Haiku's E
again gave every type with properties an entity. Sonnet answered F's question
from `locale#tr::texts`, not the entry, still reading the rule off it. All
three declared `name` on `locale` for `source-id`, Sonnet only after a
`generated-id`. No transcript read a file outside its run folder.

2026-11-24-5, Opus 5.5, Sonnet 5.5 and Haiku 5.5: a rerun of all three
models after `cttl { ... }` in a schema block became a `syntax-error`, the
agents' docs saying so; the bases are the day's. Opus: E 16,652 net tokens, 8
tools, 40 s; B3 3,825, 0, 35 s; C 11,122, 7, 74 s; F 4,792, 3, 40 s; D 4,133,
3, 29 s. Sonnet: E 13,616, 5, 28 s; B3 4,528, 0, 36 s; C 6,457, 3, 40 s; F
5,857, 5, 56 s; D 2,393, 2, 24 s. Haiku: E 26,928, 16, 66 s; B3 6,718, 0,
36 s; C 3,820, 1, 16 s; F 19,152, 10, 88 s; D 5,240, 3, 30 s. Every E, F and
D matched its reference. Opus scored B3 29 of 29; Sonnet and Haiku both missed
25 and 29, a `select()` of entries where entries go and a `content` entry on
`> *`, which Sonnet had right in its first run. Opus and Sonnet kept C's source
half live and commented its target half; Haiku found the target unbuilt and
wrote no sheet. Haiku's E again gave every type with properties an entity.
None declared the root's attributes in `cttl { ... }`. No transcript read a
file outside its run folder.

2026-11-24-4, Sonnet 5.5 and Haiku 5.5: the same setup as 2026-11-24-3, each
model's base and probe agent in a folder of its own, run side by side. Sonnet:
base 28,777 tokens, 3 s; per task E 13,148 net tokens, 4 tools, 25 s; B3 2,917,
0, 24 s; C 4,565, 3, 27 s; F 7,874, 7, 63 s; D 2,488, 2, 26 s. It matched every
reference and answered E and F with the keys' lines; C held only the target
half, so the whole sheet was skipped. F found a trap: `cttl { locales: locale#;
}` in a schema block declares a node type `cttl`, not the root's attributes, so
the tree's `locales` were dropped and every locale rule hit nothing, with no
hint why. Haiku: base 29,148, 3 s; per task E 26,782, 10, 63 s; B3 7,189, 0,
36 s; C 3,547, 1, 23 s; F 12,546, 8, 63 s; D 4,176, 4, 25 s. E matched,
through a guessed pattern (an entity on every type with properties). B3 missed
22, taking `method` for an attribute the given type lacked, and 29, taking two
strings for one value. C looked for pages in the source schema, never reached
targets and stopped on two `unknown-name` errors. F made the tags marks, not a
`tags` list. D found both causes and raised the team's removal to `!override`.
Neither transcript read a file outside its run folder.

2026-11-24-3: a rerun after `language` named `!global +5` and `attr(name "x")`
as syntax errors and `> *` giving only entries. Base 28,768 tokens, 2 s. Per
task: E 16,445 net tokens, 5 tools, 38 s; B3 3,959, 0, 36 s; C 8,540, 4, 55 s;
F 4,275, 2, 32 s; D 3,876, 3, 25 s. B3 scored 29 of 29, none a guess. E and F
matched their references and answered their questions with the keys' lines. C
kept its source marks live and commented its target blocks under `waits for`.
D found both causes with `run --dry`'s `no-hit` and `inspect --misses`, and
raised the team's removal to `!override`. The agent's own output, thinking
included, came to 17,633 tokens: E 3,927, B3 3,200, C 5,305, F 3,214, D 1,987.
A check of the transcript found no file read outside the run folder.

2026-11-24-2: a rerun after the agents' docs took the day's changes (`> *`
reaching entries, `select()` keeping an entry, `none` as a default, an order
inside a global one, an inline type's parent) and dropped `concat()` from
`language`. Base 28,768 tokens, 1 s. Per task: E 17,357 net tokens, 6 tools,
36 s; B3 3,993, 0, 42 s; C 9,962, 6, 58 s; F 4,969, 3, 38 s; D 3,924, 4, 31 s.
B3 scored 29 of 29, from the help it had read, running nothing; 27 and 29 were
guesses, 27's code taken for `invalid-order`. E and F matched their references
and answered their questions with the keys' lines. C kept its source marks live
and commented its target blocks under `waits for`. D found both causes with
`run --dry`'s `no-hit` and `inspect --id --misses`, and raised the team's
removal to `!override +1`. A check of the transcript found no file read outside
the run folder.

2026-11-24: the first run after the second probe round's fixes, B3 seven items
longer and F one. Base 28,766 tokens, 1 s. Per task: E 16,937 net tokens, 8
tools, 39 s; B3 6,792, 3, 46 s; C 9,008, 4, 62 s; F 5,317, 3, 39 s; D 3,009, 3,
25 s. E ran clean with a later tier, matching `reference-e/`, and answered its
question with the key's line. B3 scored 25 of 29, missing 24, 25, 28 and 29, all
built that day and not yet in the agents' docs: it guessed `select()` gives an
entry's value, a declaration's `!+5` inside `!global max` valid, and `content`
on `> *` an unknown attribute. C kept its source marks live and its target
blocks skipped. F matched `reference-f/`, the `@config` title too, and answered
its question with `locale#tr::texts > #order`. D found both causes with
`run --dry`'s `no-hit` and `inspect --id`, and raised the team's removal to
`!override`. Topics printed: `language`, `cli`, `inspect`, `examples` and
`unbuilt`, no "never" one. A check of the transcript found no file read outside
the run folder.

2026-11-23-4: a rerun after the agents' docs were cut from 40,725 characters to
22,915, `language` from 18,025 to 11,169 and `unbuilt` from 12,055 to 2,640.
Base 29,203 tokens, 2 s. Per task: E 15,666 net tokens, 5 tools, 34 s; B3 2,916,
0, 26 s; C 9,660, 5, 52 s; F 4,385, 3, 35 s; D 3,277, 2, 19 s. Net cost fell 12%
from 2026-11-23-3, about what the shorter docs save, so the thinking stayed
near the same. E ran clean with a later tier, matching `reference-e/`, and
answered its question with the key's line. B3 scored 22 of 22, 22 a guess. C
kept its source marks live and its target blocks skipped. F matched
`reference-f/` and answered its question with `locale#tr::texts > #order`. D
found both causes with `run --dry`'s `no-hit` and `inspect --misses`, and raised
the team's removal to `!override`. A check of the transcript found no file read
outside the run folder.

2026-11-23-3: the first run after rules must hit, with `no-hit` now failing a
rule that hits nothing, so B3's `parameter::method parameter` turned invalid in
the key. Base 29,081 tokens, 2 s. Per task: E 17,335 net tokens, 6 tools, 31 s;
B3 2,769, 0, 26 s; C 12,489, 6, 56 s; F 4,615, 2, 39 s; D 3,412, 3, 25 s. Net
cost fell 3% from 2026-11-23-2. E ran clean with a later tier, matching
`reference-e/`, and answered its question with the key's line. B3 scored 22 of
22, calling 21 a `no-hit`; it gave 19 as an empty attribute, not a node type,
and 22 as only probably invalid. C kept its source marks live and its target
blocks skipped as not supported, inventing the target schema. F matched
`reference-f/` with no fix and answered its question with `locale#tr::texts >
#order`. D found both causes with `run --dry`'s `no-hit`, `inspect --misses` and
`--id --misses`, and raised the team's removal to `!override`. The agent printed
`cttt help`, `language`, `cli`, `inspect` and `unbuilt`, and tried `errors` and
`layer`, people's topics its `cli` and `inspect` linked. A check of the transcript
found no file read outside the run folder.

2026-11-23-2: a rerun after 2026-11-23's three docs gaps were fixed in the
agents' docs: a list where one value goes giving its one item, a space after
`::parent` matching nothing, and a `select()` giving values listed as unbuilt.
Base 33,939 tokens, 3 s. Per task: E 18,074 net tokens, 7 tools, 43 s; B3 5,138,
2, 36 s; C 10,327, 5, 59 s; F 4,450, 3, 42 s; D 3,936, 3, 32 s. Net cost fell 4%
from 2026-11-23, B3 by a third. E ran clean with a later tier, matching
`reference-e/`, and answered its question with the key's line. B3 scored 22 of
22, citing the new lines on 18, 21 and 22. C kept its source marks live and its
target part commented under `// waits for:` lines. F matched `reference-f/` with
no fix and answered its question with `locale#tr::texts > #order`. D found both
causes with `inspect --id --misses` and moved `!override` to the team's removal.
The agent printed `cttt help`, `language`, `cli` and `inspect`, and searched; no
person's topic. A check of the transcript found no file read outside the run
folder.

2026-11-23: the first run after the target gaps, families, `node` and `any`
specced, and the gate's and the missing-cases probe's fixes, B3 asking six more.
Base 33,937 tokens, 3 s. Per task: E 17,765 net tokens, 6 tools, 37 s; B3 7,601,
1, 38 s; C 10,333, 5, 74 s; F 4,488, 2, 44 s; D 3,508, 3, 33 s. Net cost rose 8%
from 2026-11-21-2, most of it in B3's six questions. E ran clean with a later
tier, `derived`, matching `reference-e/`, and answered its question with the
key's line. B3 scored 20 of 22: it called `copy: attr(codes);` with one code a
`type-mismatch` and `parameter::method parameter` invalid, as the agents' docs
say neither that a list where one value goes gives its one item nor that a space
after `::parent` matches nothing; it got `select()` giving values right on a
wrong reason, the docs not listing it as unbuilt. C kept its source marks live
and its target blocks skipped, inventing the target schema. F matched
`reference-f/` with no fix and answered its question with `locale#tr::texts >
#order`. D found both causes with `inspect --misses` and `--id --misses`, and
raised the team's removal to `!override +1`. The agent printed `cttt help`,
`language`, `cli` and `inspect`; no person's topic. A check of the transcript
found no file read outside the run folder.

2026-11-21-2: a rerun after 2026-11-21's two docs fixes, an uppercase letter in
a name and the errors for a list on a hash and arguments without a comma. Base
33,714 tokens, 2 s. Per task: E 16,498 net tokens, 6 tools, 36 s; B3 4,153, 2,
20 s; C 11,576, 5, 57 s; F 4,597, 3, 36 s; D 3,735, 3, 20 s. Net cost fell 7%
more, to 40,559, 14% below 2026-11-20-3. Every task scored: E matched
`reference-e/`; B3 16 of 16, `#Order` now `unexpected-character` and the list on
a hash and the missing comma answered without a hedge, citing the docs; C kept
its target part commented; F matched `reference-f/` with no fix; D found both
causes with `inspect --id --misses` and moved `!override` to the team's removal.
Its remarks found no new gap: `keys()` on a string and the uppercase rule in
`inspect` it inferred from general rules, rightly. The agent printed `cttt
help`, `language`, `cli`, `inspect`, `unbuilt` and `examples`, and searched
seven times; no person's topic. A check of the transcript found no file read
outside the run folder.

2026-11-21: a rerun of the new task list after 2026-11-20-3's fixes, its two
gaps since fixed. A first try read stale docs, the binary built before the last
docs edit, and was discarded; this one ran on a fresh build. Base 33,712 tokens,
1 s. Per task: E 16,496 net tokens, 7 tools, 36 s; B3 3,923, 2, 22 s; C 15,457,
5, 63 s; F 4,027, 2, 28 s; D 3,624, 3, 19 s. Net cost fell 8% from 2026-11-20-3,
B3 and F at about half. E ran clean, matching `reference-e/`. B3 got `"out/"`
right this time, `invalid-export-path`, but called `#Order` fine, as names match
case-insensitively: the docs never say an uppercase letter in a name is
`unexpected-character`; it still hedged on a comma list given to a hash and on
`attr(name "x")`. C loaded the locales itself and fixed the new `generated-id`
by declaring `name`. F matched `reference-f/` with no fix, declaring `name` from
the docs, and answered its question with `locale#tr::texts > #order`. D found
both causes with `inspect --id --misses` and moved `!override` to the team's
removal. The agent printed `cttt help`, `language`, `cli`, `inspect`, `unbuilt`
and `examples`, and searched nine times; no person's topic. A check of the
transcript found no file read outside the run folder.

2026-11-20-3: the first run of the new task list, its gaps since fixed, B3 for
B2 and F joining before D. Base 33,714 tokens, 2 s. Per task: E 16,803 net
tokens, 7 tools, 37 s; B3 7,613, 2, 28 s; C 12,014, 4, 71 s; F 7,308, 6, 56 s; D
3,360, 2, 18 s. Net cost rose to 47,098 with the two tasks added, E, C and D
within their spread. E ran clean with a later tier, citing the tier rule's
bullet, and answered its question with the key's line. B3 scored 16 of 16 on
validity, two reasons off: it called `"out/"` a `write-failed`, the agents' docs
listing no path that names no file, and hedged on `attr(name "x")`. C kept its
source marks live and its target part commented. F matched `reference-f/`
exactly, after fixing a `;` after an import block's `}` and adding `name` to its
locale, its first try keyed by generated IDs, silently; it set the default sort
by a later rule on `type.properties([name="Name"])`, and answered its question
with `locale#tr::texts > #order`. D found both causes with `inspect --misses`
and raised the team's removal to `!override`, leaning on file order. The agent
printed `cttt help`, `language`, `cli`, `inspect`, `unbuilt` and `examples`, and
searched thirteen times; no person's topic. A check of the transcript found no
file read outside the run folder.

2026-11-20-2: rerun after the first run's gaps were fixed (a selector's read
of a child node's attribute counting for the tier rule, `auto` asking a later
rule for a built node's attribute, two entries placed alike, `title()`
splitting words, an `--id` naming a child node by its attribute hinting at the
step) and a trim of `language` and `unbuilt`. Base 33,708 tokens, 2 s. Per
task: E 15,790 net tokens, 7 tools, 32 s; B2 1,626, 0, 12 s; C 14,215, 9, 72 s;
D 4,330, 3, 21 s. Net cost fell 3% from the first run, all of it in E and B2. E
ran clean with a later tier from its first draft and answered its question with
the key's line, yet still called the tier rule unsaid, though `language`, which
it read, now says it. B2 scored 10 of 10, citing the new lines on the tier and
on quoted text in a selector. C kept its source marks live and its target part
commented under `// waits for:` lines. D found both causes with `inspect
--misses` and moved `!override` from the base rule to the team's removal. The
agent printed `cttt help`, `language`, `cli`, `inspect` and `unbuilt`; no
person's topic. A check of the transcript found no file read outside the run
folder.

2026-11-20: the first run after the language maturization's source gaps (hashes,
`attr()`, `keys()`, import blocks, a call's `(` right after its name), on the
current task list. Base 33,706 tokens, 2 s. Per task: E 16,370 net tokens, 6
tools, 36 s; B2 2,492, 0, 16 s; C 14,072, 5, 64 s; D 4,290, 3, 23 s. Cost held
within the last runs' spread. E ran clean with a later tier, `derived`, and
answered its question with the key's line, after a try by ref ID,
`Customer/entity::rank --id`, that found nothing and gave no hint. B2 scored 10
of 10 from `language`. C searched five times, then printed `examples` and
`unbuilt`, and required E's sheet from its own `c/main.ctts`, its target blocks
skipped. D found both causes with `inspect --id --misses` and raised the team's
removal to `!override`, leaning on file order, which it noted. The agent printed
`cttt help`, `language`, `cli`, `inspect`, `examples` and `unbuilt`; no person's
topic. A check of the transcript found no file read outside the run folder.

2026-11-15: the first run after the CTT rename (`cttt`, `cttl`, `.ctts`,
`lang/`), nothing else changing what an agent reads. Base 31,596 tokens, 3 s.
Per task: E 14,616 net tokens, 7 tools, 41 s; B2 1,385, 0, 28 s; C 13,223,
7, 77 s; D 3,451, 3, 27 s. Cost held within the last runs' spread. E ran clean
with a later tier and answered its question with the key's line, after a first
try by ref ID whose hint gave the selector. B2 scored 10 of 10 from what E had
read. C searched seven times, then printed `unbuilt` and `examples`, and
required E's sheet from its own `c/main.ctts`, its target blocks commented out.
D found both causes with `inspect --id --misses` and raised the team's removal,
`!override +1`. A check of the transcript found no file read outside the run
folder.

2026-11-13-7: rerun after the speed work (inspect's short IDs, the run's field
lookups) and a heading's generated IDs grayed in styled output, neither changing
what an agent reads. Base 29,025 tokens, 2 s. Per task: E 15,841 net tokens, 7
tools, 41 s; B2 2,440, 0, 27 s; C 10,700, 5, 55 s; D 3,625, 3, 26 s. Cost held
within the last runs' spread. E baked clean with a later tier and answered its
question with the key's line. B2 scored 10 of 10 from what E had read, naming
`unquoted-text`. C searched eight times, then printed `examples` and `unbuilt`,
and required E's sheet from its own `c/main.bake`, its target blocks skipped. D
found both causes with `inspect --id --misses` and moved `!override` to the
team's removal. A check of the transcript found no file read outside the run
folder.

2026-11-13-6: rerun after the fifth run's gaps were fixed: `^=`, `$=` and `*=`
say they compare case, a comment above an at-rule is no rule's reason, and an
order before a rule's `{` covers its whole selector list. Base 29,025 tokens, 2
s. Per task: E 13,750 net tokens, 5 tools, 30 s; B2 2,144, 0, 24 s; C 10,488, 5,
50 s; D 3,339, 3, 25 s. The lowest net cost and time of the marathon. E baked
clean on the first try with a later tier and answered its question with the
key's line. B2 scored 10 of 10 from what E had read, citing the line on case. C
searched first this time, `title`, `localize` and `page`, then printed `unbuilt`
and `examples`; its sheet keeps the source marks live and its target blocks
skipped, and E's bake stayed clean. D found both causes with `inspect --id
--misses` and raised the team's removal, `!override +1`, rather than moving the
base rule's order. A check of the transcript found no file read outside the run
folder.

2026-11-13-5: rerun after the fourth run's gaps were fixed, with `bake help
--search` a "first" row of the agents' index, the agents' big sections split
into `###` ones, and a broad search printing headings alone. Base 29,025 tokens,
2 s. Per task: E 14,676 net tokens, 6 tools, 34 s; B2 1,728, 0, 22 s; C 12,143,
6, 70 s; D 4,173, 3, 33 s. Cost held at the fourth run's. E baked clean on the
first try with a later tier and answered its question with the key's line. B2
scored 10 of 10 from what E had read. C printed `unbuilt` whole, then searched
`query` and printed `examples`: the search came after the read, not before it.
It kept its own sheet's source marks live and commented its target part out, and
E's bake stayed clean. D found both causes with `inspect --id --misses` and
moved `!override` to the team's removal. A check of the transcript found no file
read outside the run folder.

2026-11-13-4: rerun after the third run's gaps were fixed: a miss names a node's
parent, not its owner, an `--id` naming a node then a selector hints at the
selector, `bake help --search` prints only the sections holding the words, an
agent's index lists only the topics it opens, and task C writes `c/main.bake` of
its own. Base 29,025 tokens, 2 s. Per task: E 14,465 net tokens, 8 tools, 41 s;
B2 1,798, 0, 21 s; C 11,914, 5, 59 s; D 3,593, 3, 25 s. Cost held at the third
run's, C spending more to check its source marks with `inspect`. E baked clean
on the first try with a later tier and answered its question with the key's
line, now `expected its parent to match ...`. B2 scored 10 of 10 from what E had
read, citing the new lines on `type-mismatch` and `required-missing`. C searched
`updater` and `locale` before writing, kept its own sheet's source marks live
and its target blocks skipped, and E's bake stayed clean. D found both causes
with `inspect --id --misses` and moved `!override` to the team's removal. The
agent printed `bake help`, `language`, `cli`, `inspect`, `examples` and
`unbuilt`, and searched twice; no person's topic. A check of the transcript
found no file read outside the run folder.

2026-11-13-3: rerun after the second run's gaps were fixed, and with agents kept
to their own docs: `bake help` refuses a person's topic under an agent, the
agents' `language` holds only what's built (12.3k characters, from 20.4k), the
rest in a new `unbuilt` topic, an agent's YAML leaves out its defaults, and a
usage error under an agent prints its message alone. Base 29,025 tokens, 1 s.
Per task: E 14,305 net tokens, 6 tools, 29 s; B2 1,777, 0, 52 s; C 9,586, 2, 39
s; D 4,174, 3, 65 s. Net cost fell 39% from the second run, tools from 21 to 11.
E baked clean on the first try with a later tier, `flags`, and answered its
question with the key's line. B2 scored 10 of 10 from what E had read, printing
nothing. C printed `unbuilt` and `examples`, kept an `updater` mark live and
left its target blocks for bake to skip with a warning each. D found both causes
with `inspect --id --misses` and moved `!override` to the team's removal. The
agent printed `bake help`, `language`, `cli`, `inspect`, `unbuilt` and
`examples`; its tries at `layer` and `schema` were refused in one line each. A
check of the transcript found no file read outside the run folder.

2026-11-13-2: rerun after the first run's gaps were fixed (unquoted text and
nested brackets in `selector`, `inspect` taking one selector, the agents'
`language` covering the whole language, and an agents' `examples` of two
sheets), in the sandbox. Base 29,022 tokens, 2 s. Per task: E 19,171 net tokens,
8 tools, 44 s; B2 6,668, 2, 85 s; C 19,122, 8, 60 s; D 3,725, 3, 21 s. Net cost
held at the first run's, tools fell from 30 to 21. E baked clean with a later
tier, `late { index: after(main); }`, and answered its question with the key's
line. B2 scored 10 of 10, citing the new lines on unquoted text and nested
brackets. C printed `examples` first and followed it: its UI sheet, in `rules/`,
keeps only an `updater` mark live and its target part commented under `// waits
for:` lines, so E's bake stayed clean. D found both causes with `inspect --id
--misses` and moved `!override` to the team's removal. The agent printed `bake
help`, `language`, `cli` and `inspect`, parts of `layer`, `declaration`,
`selector`, `attribute` and `errors`, and for C `examples`, `target` and
`transformation`, grepping eleven more topics once; no "never" topic. A check of
the transcript found no file read outside the run folder.

2026-11-13: the first run on the CSS-ified syntax (`@source`, marks and child
nodes, `bake inspect source`), with the setups, prompt and keys rewritten for
it. Base 32,540 tokens, 2 s, in the sandbox. Per task: E 17,120 net tokens, 11
tools, 48 s; B2 6,706, 4, 41 s; C 20,551, 11, 96 s; D 3,829, 4, 29 s. E baked
clean on the first try with a later tier, `ranked { index: after(main); }`, and
answered its question with the key's line. B2 scored 10 of 10. C wrote its UI
sheet as an entry of its own, outside `rules/`, so E's bake stayed clean; bake
skipped its target blocks with a warning each, and refused `@config`'s custom
property, not built yet. D found both causes with `inspect --misses` and moved
`!override` to the team's removal. The agent printed `bake help`, `language`,
then parts of `selector`, `layer`, `errors`, `target`, `function`, `config` and
`export`, and grepped every topic once; no "never" topic. A check of the
transcript found no file read outside the run folder.

2026-11-05-2: rerun after the first run's one gap was fixed (only a run, not
`bake check`, catches a missing non-nullable property), with the same base and
in the sandbox again. Per task: E 16,975 net tokens, 10 tools, 45 s; B2 5,693,
2, 38 s; C 14,581, 5, 56 s; D 4,783, 4, 29 s. Every task scored as before. B2
answered item 8 without doubt this time, citing the new line. E and C cost more
than the first run, E printing part of `annotations` besides the same topics and
C writing more of its UI sheet, so between runs of the same docs cost varies by
a fifth or so. C put its sheet in `rules/`, so E's bake picked up its four
skipped-block warnings, its output unchanged. D raised the removal with
`!override max`, citing the docs' advice against leaning on file names. Its one
remark, that a selector matching nothing and a removal that changes nothing are
both silent without `inspect --misses`, is the roadmap's "Rules Must Hit". A
check of the transcript found no file read outside the run folder.

2026-11-05: the first run learning from the binary alone: the agent docs printed
by `bake help`, no file of `docs/` allowed, and a rule's messages on lines of
their own under it. Run in the sandbox (4 CPUs), not the reference machine, so
times aren't comparable; tokens are. Base 24,341 tokens, 4 s. Per task: E 13,732
net tokens, 8 tools, 58 s; B2 5,735, 2, 20 s; C 11,205, 6, 102 s; D 3,844, 10,
161 s. Net cost fell 32%, almost all of it in E (about 33,700 to 13,700): the
agent printed `bake help`, then `language`, `cli`, `inspect` and part of
`order`, about 4,500 tokens of docs, and wrote the sheet in one go. B2 added
`selectors` and `declarations`, C `slots`, `nodes`, `functions` and part of
`annotations`, all "when needed" topics; no task printed a "never" one. E baked
clean on the first try with a later tier and counted a rank of 0 with the docs'
`[rank=0]`; its question was answered with the key's line. B2 scored 10 of 10. C
wrote its UI sheet as an entry of its own, beside E's, and bake skipped its
unbuilt blocks with a warning each. D found both causes with `inspect --misses`,
the too-early removal by its `unchanged` result, and raised the removal with
`!override +10`. A check of the transcript found no file read outside the run
folder.

2026-11-04-2: rerun after the first run's gaps were fixed: the grammar's `;`,
the docs on `^=` and kind names, unbuilt blocks skipped with a warning, and a
removal with nothing to remove shown as `(nothing changed)`. Base 21,774 tokens,
3 s. Per task: E 33,745 net tokens, 11 tools, 59 s; B2 2,400, 1, 35 s; C 11,000,
6, 71 s; D 3,500, 4, 33 s. B2 scored 10 of 10, citing the sharpened sentence on
`;`. C put its sheet under `rules/` beside E's; bake skipped its `define node`,
`slots` and `nodes` with a warning each, and E's rules still baked ("skipped":
syntax checked, nothing run). D read the too-early removal off inspect, `--- …
(nothing changed)` under the `M±O` add, and raised it with `!override +10`. A
check of the transcript found no reads outside the three docs and the run
folder.

2026-11-04: the first run on the enrich and compose redesign and `inspect`'s one
question (`bake inspect annotations …`, `--misses`). Per task: E 33,797 net
tokens, 10 tools, 54 s; B2 4,100, 3, 58 s; C 11,800, 5, 76 s; D 4,000, 4, 40 s.
Fewer, larger reads: E read the topics it needed in four calls, so tools and
time fell by about half. E baked clean on the first try with a later tier, and
answered its question with the key's line. B2 missed item 5, the `;` before `}`,
by trusting `bake.ebnf`, which makes it optional: a grammar bug, not the
agent's. C wrote a theme tier, an override level, a slots rule and node rules,
in an entry sheet of its own, and stops on "not supported yet". D found both
causes with `inspect --misses` and moved `!override` to the removal; the
too-early removal no longer showed, as a remove that drops nothing isn't logged,
so the agent inferred it from the add's order. A check of the transcript found
no reads outside the three docs and the run folder. Its 6 gaps were fixed the
same day, one a false alarm (`//` is in the grammar).
