# Grammar probe

How well, and at what cost, an agent learns `cttl` from the binary alone, through
`cttt help`, and uses `cttt` itself to check and debug its work. The first half
of the AI benchmark: if learning `cttl` is costly or error-prone, rules lose before
pages matter.

## Run stats

| Run          | Net    | Tools | Time  | A/E     | B/B2/B3  | C            | F     | D     |
| ------------ | ------ | ----- | ----- | ------- | -------- | ------------ | ----- | ----- |
| 2026-10-28   | 32,300 | 3     | 73 s  | A 24/24 | B 9/9    | correct      | —     | —     |
| 2026-10-29   | 64,300 | 21    | 218 s | A 24/24 | B 9/9    | not bakeable | —     | fixed |
| 2026-10-30   | 55,200 | 19    | 205 s | A 24/24 | B 9/9    | not bakeable | —     | fixed |
| 2026-10-30-2 | 47,300 | 19    | 114 s | A 24/24 | B 9/9    | not bakeable | —     | fixed |
| 2026-11-02   | 50,400 | 21    | 217 s | E 24/24 | B2 10/10 | not bakeable | —     | fixed |
| 2026-11-02-2 | 49,700 | 35    | 350 s | E 24/24 | B2 10/10 | not bakeable | —     | fixed |
| 2026-11-02-3 | 40,800 | 47    | 385 s | E 24/24 | B2 10/10 | not bakeable | —     | fixed |
| 2026-11-02-4 | 41,400 | 44    | 380 s | E 24/24 | B2 10/10 | not bakeable | —     | fixed |
| 2026-11-04   | 53,800 | 22    | 226 s | E 24/24 | B2 9/10  | not bakeable | —     | fixed |
| 2026-11-04-2 | 50,700 | 22    | 198 s | E 24/24 | B2 10/10 | skipped      | —     | fixed |
| 2026-11-05   | 34,500 | 26    | 337 s | E 24/24 | B2 10/10 | skipped      | —     | fixed |
| 2026-11-05-2 | 42,000 | 21    | 168 s | E 24/24 | B2 10/10 | skipped      | —     | fixed |
| 2026-11-13   | 48,206 | 30    | 212 s | E 24/24 | B2 10/10 | skipped      | —     | fixed |
| 2026-11-13-2 | 48,686 | 21    | 208 s | E 24/24 | B2 10/10 | commented    | —     | fixed |
| 2026-11-13-3 | 29,842 | 11    | 185 s | E 24/24 | B2 10/10 | skipped      | —     | fixed |
| 2026-11-13-4 | 31,770 | 16    | 146 s | E 24/24 | B2 10/10 | skipped      | —     | fixed |
| 2026-11-13-5 | 32,720 | 15    | 158 s | E 24/24 | B2 10/10 | commented    | —     | fixed |
| 2026-11-13-6 | 29,721 | 13    | 129 s | E 24/24 | B2 10/10 | skipped      | —     | fixed |
| 2026-11-13-7 | 32,606 | 15    | 149 s | E 24/24 | B2 10/10 | skipped      | —     | fixed |
| 2026-11-15   | 32,675 | 17    | 173 s | E 24/24 | B2 10/10 | commented    | —     | fixed |
| 2026-11-20   | 37,224 | 14    | 137 s | E 24/24 | B2 10/10 | skipped      | —     | fixed |
| 2026-11-20-2 | 35,961 | 19    | 135 s | E 24/24 | B2 10/10 | commented    | —     | fixed |
| 2026-11-20-3 | 47,098 | 21    | 208 s | E 24/24 | B3 16/16 | commented    | right | fixed |
| 2026-11-21   | 43,527 | 19    | 168 s | E 24/24 | B3 15/16 | commented    | right | fixed |
| 2026-11-21-2 | 40,559 | 19    | 169 s | E 24/24 | B3 16/16 | commented    | right | fixed |
| 2026-11-23   | 43,695 | 17    | 226 s | E 24/24 | B3 20/22 | skipped      | right | fixed |
| 2026-11-23-2 | 41,925 | 20    | 211 s | E 24/24 | B3 22/22 | commented    | right | fixed |
| 2026-11-23-3 | 40,620 | 17    | 176 s | E 24/24 | B3 22/22 | skipped      | right | fixed |
| 2026-11-23-4 | 35,904 | 15    | 166 s | E 24/24 | B3 22/22 | skipped      | right | fixed |

How to read it is under [Runs](#runs).

## Running it

Give a fresh agent the prompt below; it may run `tool/bin/cttt` (build it first
with `make build`, after the last docs change, as `cttt help` is built in) and
nothing else teaches it `cttl`. Its rules, given with every task: learn `cttl`
only from `tool/bin/cttt help`; run `tool/bin/cttt`; work only in its run
folder; read no file outside it (not `docs/`, `lang/`, other runs, `reference/`,
this README, `tool/src`, or the schema and model `main.ctts` points at); reply
in under 300 words; and the model as `model.json` holds it, pasted in. Before
the run, create `runs/<date>/main.ctts` like `reference/main.ctts` (nodes found
by `name`, the schema at `../../source.schema.json`, the model at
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
  reply "ok". E's cost is its tokens minus the base; B3, C, F and D, as later
  turns, count only themselves. B3 is answered from `cttt help` only, without
  running anything. Each turn's completion notice gives the agent's tokens so
  far (`subagent_tokens`): a later turn's cost is the difference from the one
  before. Its tool count and time are sometimes running totals too, so count
  tools and time each turn from the transcript, where each call may show twice.
  The cost is watched, not optimized: no work aims at it alone (decided
  2026-11-20).
- Record which `cttt help` topics the agent printed, and their size. Its prompt
  names none: `cttt help` alone says what to read first, when needed and never.
  A "never" topic printed shows the table failed, a gap in the docs, without
  voiding the run.
- Search the agent's transcript for any file read outside its run folder
  (`docs/`, `reference/`, `reference-e/`, `reference-f/`, this README, other
  runs, `tool/src`, `lang/`); any hit voids the run.
- Add every reported gap to the plan's item in progress, as a task, with the
  date, known ones too: a gap many agents hit matters more.

## Prompt

The model is given as plain text (as in `model.json`). The agent writes:

- **E.** One sheet, `rules/base.ctts`, leaving the schema, the model and the
  export as `main.ctts` has them, its rules written to hold as the model grows
  (by name pattern or by what a node has, not by listing nodes where a pattern
  says it):
  - an `entity` child node on types, with a required text `route` and an
    optional number `rank`: Customer, Order and OrderLine, routed `customers`,
    `orders` and `order-lines`; every entity whose name starts with Order ranks
    1
  - a `dangerous` mark on methods: the Delete of every entity that has a rank
  - a `ui-description` mark on properties and parameters: every property whose
    name ends in Description, and every parameter of Approve and Cancel
  - then, with `cttt`: why has Customer's entity no rank? Give the command and
    the line that answers it
- **B3.** Valid or not, with one line why, given a type's `entity: entity?;`,
  `ui-route: ui-route?;`, `texts: string#;`, `codes: string*;` and
  `copy: string?;`, `entity { rank: number?; }` and
  `ui-route { path: string; }`:
  1. `type.entity([rank]) { … }`
  2. `type.entity([rank#order]) { … }`
  3. `property[name$="Description"]` against `property[name$=description]`
  4. `ui-route: { path: orders; }`
  5. `ui-route: { path: "orders" }`
  6. `parameter[method#approve] { … }`
  7. `parameter[method[type#order]] { … }`
  8. `type#order { ui-route: auto; }` with no other rule on ui-route
  9. `type#order > entity { rank: "1"; }`
  10. `type#order > entity { rank: 2 !main max; }`
  11. `texts: "a" "b";` against `texts: "a", "b";`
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
- **C.** A sheet of its own, `c/main.ctts`, outside `rules/` so E's run stays as
  it was, for: on every query page, each updater method is a button in the
  title's actions, labelled with its name title-cased and localized, and
  dangerous ones get variant "danger", winning over a theme-level "primary".
- **F.** Localization, in `f/main.ctts`, an entry sheet of its own outside
  `rules/`, importing the schema and the model and exporting the source tree to
  `model.baked.json` as `main.ctts` does; `locales/` holds `locale.en.json` and
  `locale.tr.json`, each a type's name to its display text:
  - load every `locales/locale.*.json` into a root hash `locales` of locale
    nodes keyed by their language, `en` and `tr`, each the file as its `texts`
    hash; a new language's file needs no rule change
  - the Turkish file lacks Order: give it `Sipariş` in the sheet, leaving the
    file as it is
  - give each locale `codes`: its texts' keys, in order
  - give each type a `label`: its `display-name` when it has one, else its name;
    OrderLine's display name is `Order Line`
  - give each type a `default-sort` reference: its property named Name, else
    its first property, else none
  - tag every type `domain`, then Order `sales` too, at the end, and take
    `domain` off Reports
  - then, with `cttt`: which rule gave Turkish Order its text? Give the command
    and the line that answers it
- **D.** `runs/<date>/debug/` is a project with two bugs: OrderLine should be an
  entity but isn't, and Order.Cancel shouldn't be dangerous but is. Find each
  cause with `cttt` (say which commands showed it), fix the sheets without
  changing what they mean to do, and run again to confirm.
- For E, C and F, run what you wrote and fix what `cttt` reports.
- Then: what was ambiguous or missing, and a confidence per task.

## Answer key for E

`reference-e/rules/base.ctts` is one way: `type[name^="Order"] > entity` for the
rank, `.entity([rank])` for dangerous, `[name$="Description"]` and
`[method#approve]` for ui-description. The trap: `rank` is set in main's
configure phase, after main's builds, so the dangerous mark goes in a later tier
(`derived { index: after(main); }`, `!derived`). A `!global` order also works,
but is a workaround: count it right, and note it. Only Order.Delete is
dangerous: Customer has no rank and OrderLine no Delete. The question:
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

## Answer key for F

`reference-f/rules/locales.ctts` is one way; a run writes it all in
`f/main.ctts`. Its traps:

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
- The question: `cttt inspect source 'locale#tr::texts > #order'`, the key
  kebab-cased as any name, shows the rule's line, `M~B+0000 ~~~ "Sipariş"`.

Order's label is Order, OrderLine's Order Line; Customer sorts by Name, Order by
Number, OrderLine by Product, Reports by none; Order's tags are `domain`,
`sales`, Reports' none; Turkish texts end with Order, its `codes` too.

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
> - Opus 5.5 throughout; D "fixed" means both bugs found and fixed.
> - Net tokens and time are the totals minus a base, an agent given the rules
>   and asked only to reply "ok": 24,350 tokens and 3 s from 2026-11-02, 21,772
>   and 3 s from 2026-11-04, 24,341 and 4 s from 2026-11-05, the rules now
>   pointing at `bake help`, and from 2026-11-13 on, measured per run, in its
>   note. Rough for older runs, whose harness may have differed.
> - Total tokens of the first eight runs: 56,694, 88,685, 79,500, 71,654,
>   74,730, 74,074, 58,857 and 66,373.
> - From 2026-11-23, B3 asks six more: two tiers in an order, a one-item list where
  one value goes, a bare node type, `->` across the parent, a space after it,
  and a `select()` giving values.
- From the first run after 2026-11-20-2, B3 replaces B2, its ten items plus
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
  unexpected character to "not supported yet" per construct).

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
