# Plan

Prototyping; no PRs yet.

**Strategy.** The spec isn't finished; that's known.

1. **Redesign:** bring the built code to the design in
   [docs/language/](docs/language/README.md) (the spec and fixtures already
   are), then build the new features on it, enough for the AI benchmark.
2. **The heavy probe:** an agent generates real Vue pages for a fixed backend
   API, once with bake and once without; its result steers what's next.
3. **Finish the spec** from baked's real C# conventions, settling the spec gaps.
4. **Implement the rest.**

Every eval run adds its agent's spec gaps to the list below.

**Pick up here:** the improvements, first in the work order: the probe gaps and
cutting the probe's cost. Then the grammar probe run again, on the reference
machine; then the baked coverage gaps for annotations and relations, from G10
on, in [evals/baked-coverage/](evals/baked-coverage/README.md#gaps). The enrich
and compose redesign and `inspect`'s one question are done (2026-11-04): spec,
corpus, sheets and code.

## Work order

- [ ] Improvements, before the next probe run:
  - cost cutting, from the 2026-11-04 runs: net tokens rose to about 50,000
    while tool calls and time halved, since the agent reads whole files in a few
    big reads, and the three documents grew 38% in a week (about 18,300 to
    25,200 tokens; `docs/cli.md` 3,400 to 5,100, `selectors.md` 1,050 to 2,000):
    - [x] agent versions of the docs (2026-11-04): `docs/agents/language.md`,
      `cli.md` and `inspect.md`, about 1,050, 270 and 450 words, listed in a
      collapsed agents table in `docs/README.md`. The human `docs/cli.md` (575
      words) and `docs/inspect.md` (790) are text only, trimmed to samples and
      diagrams. The binary carries them all (`bake help`), and the probe's agent
      may learn only from it: whether `bake help` alone leads it to the agent
      docs shows in what it prints
    - note which `bake help` topics each probe task prints, and trim or split
      the ones every task prints whole but uses a part of
    - record each topic's size in tokens with every probe run, so growth shows
      beside cost
  - probe gaps left from the `evals/grammar-probe` runs:
    - a query page can't be expressed without `plural()`, and which members get
      a page is unsaid (2 runs; settles with the built-in functions of the
      annotations gaps and the pages export)
    - `[rank]` is truthiness, so `rank: 0` fails it; there's no filter for "the
      property is set" (3 runs)
    - a miss shows what its rule expected, not the rule's reason, so a comment
      saying why a rule exists never shows on a miss (2026-11-04-2)
    - whether `slots` rules run before `nodes` rules sharing their order slot
      (both `theme base`) is unsaid; a sheet relying on it falls back on file
      order (2026-11-04-2)
  - to review, decided alone on 2026-11-04: the wording of the unbuilt-block
    warning (`'slots' is not supported yet; skipped`), the unknown-kind error
    (`…; did you mean 'table'? The metamodel's kinds are module, table and
    column`) and `--limit`'s usage error (`--limit takes a number of lines above
    0, not '0'`); and a field cleared with `none` (`rank: none;`) reading
    `action: remove` and `---` in inspect, by its effect, not `edit`, as the
    sheet writes it
  - unbuilt blocks (`relations`, `slots`, `nodes`, `define relation`, `define
    node`) warn and are skipped (2026-11-04), so enrich sheets bake beside
    compose ones; each turns back into a real block as it's built
- [ ] The grammar probe run the redesign and `inspect` changed
  ([evals/grammar-probe/](evals/grammar-probe/README.md)): two runs on
  2026-11-04, the second after fixing the first's gaps. Not over: after the
  improvements above, fix every probe gap left and rerun, on the reference
  machine.
- [ ] Baked coverage gaps, annotations and relations: settle in
  [docs/language/](docs/language/README.md) what the coverage check found for
  them, so every domain and REST rule of
  [evals/baked-coverage/](evals/baked-coverage/README.md) can be written to run.
  Built-in functions must be enough, but for REST-specific ones (a route,
  route-part edits), which are baked's plugin functions (decided 2026-11-03);
  plugin functions come after the heavy probe.
  - the gaps (G2 to G16; G7, G8, G9 and G12 settled in
    [docs/language/](docs/language/README.md)) and questions (Q5, Q6; Q3 and Q4
    settled) in its [README](evals/baked-coverage/README.md#gaps), ordered there
    by how many waiting rules each holds back
  - enum types for annotation properties (`variant: primary | danger |
    text;`): a bare keyword from the list is then a value, checked against
    it, so a typo still fails
  - the open spec questions:
    - Suffix options can't read a custom property, as name options do
      (`#(var(--command-names))`): a field filter's value isn't an expression,
      so `[name$="Scoped"]` stays a literal an app overrides by its own rule.
    - Naming in navigation: kebab-case like everything else, so a future `-`
      operator would need spaces around it, and lookup would match
      case-insensitively without dashes (`url` finds `URL`). To confirm.
- [ ] Global orders against baked's: in bake, `!global min` runs before every
  order that isn't global and `!global max` after every one
  ([order](docs/language/order.md)). Check that baked's global min and max do
  the same, before and after anything, and align bake if not. Then a global
  order's label in inspect: `???+0005` keeps four digits, but a global offset
  spans 32 bits (`!global max` would print `???+2147483637`), so it needs its
  own eight-character form, something like `########`.
- [ ] Build what annotations need before relations, and test it with real
  runs: what the annotations gaps settled, so the coverage check's annotation
  rules run without relations.
  - the expression language of [expressions.md](docs/language/expressions.md),
    whole but for what needs a later task: `.r()` (relations), the component
    reads `c(path, …)` and `.member` and in-place `slot: node { … }` (nodes),
    and expressions inside JSON objects (G6, still open). So: `c(member)`,
    `c(type)`, `c(types)` and `c(item)`, calls and `.` chaining, fields,
    `.full-id` and owners by kind, `a()`, navigation over sets with the
    one-value rule, texts joined side by side, comma lists, `none`, ``l`…` ``,
    `map` and `filter`, and `var()` with custom properties in `config`
  - `#(expr)`, selector syntax for the computed `#name`
    ([selectors.md](docs/language/selectors.md)), a list matching any of its
    items: the coding styles' name options read a custom property through it
    (`method#(var(--initializer-names))`), so it's built with the annotations
  - the standard library of [functions.md](docs/language/functions.md),
    comparisons included. `plural`, `singular` and the word split are ported
    from Humanizer 3.0.10 (MIT, baked's version), its copyright and licence
    notice kept in the file; a reference table generated by running Humanizer
    (`dotnet` and the package are on this machine) checks them, every
    playground name included
  - field filters' range operators (`[value>=100]`) and annotation property
    defaults (`visible: true;`, written when the annotation is added); both say
    "not supported yet" today
  - the selectors the domain and REST sheets lean on most: `:not()`, `:has()`,
    `>` and `:is()` (see `:is()` in full, under Next)
  - the coverage check's rules that then run uncommented, each hitting a
    member of its `model.json`, and its `export.yml` extended
  - then a grammar probe run, its setup brought up to the new syntax
- [ ] Build relations, and test every annotation with real runs:
  - `relations`: links between two annotations, per
    [relations.md](docs/language/relations.md). A role may stand alone where
    baked's attribute does (`locatable` before a query is found), and its
    opposite may not (`query`) (decided 2026-11-02)
  - `label`, `id-property` and `initializer` are annotations in baked, but the
    coverage sheets reach them as roles (`c(type).r(label)`), so the member
    playing the part needs no filtering: define them as one-way relations there
    (`type { label; }`)
  - every rule of the check's domain and REST sheets live, its `export.yml`
    holding baked's result for the model slice, and bake's output carrying
    every value of the playground's KDL exports
- [ ] Baked coverage gaps, slots and nodes: settle the UI questions (U1 to U15)
  in the coverage check's [README](evals/baked-coverage/README.md#ui-questions),
  as for annotations above. baked is heading the same way (its PBIs "Simplify
  Component Schemas" and "Provide PT", 2026-11-02): no schema and component
  distinction, inline data as the literal itself, slots as real Vue slots with
  single components among them, drilled automatically, required ones with or
  without a default, and pass-through (PT) from a component to the parts under
  it (`TabbedPage` to `Tab`). Take that as given:
  - enum types for component props
  - the open spec questions, in its
    [README](evals/baked-coverage/README.md#open-spec-questions)
- [ ] Build `slots`, `nodes`, the `pages` and `locale` exports, JSON values,
  `array` and `object` prop types, and test the UI sheet with real runs, as for
  annotations: the exports write the playground's `*.page.json` and
  `locale.*.json` (baked's `ui/playground/.baked/`), in baked's new shape
- [ ] The heavy probe, the AI benchmark drafted in
  [evals/README.md](evals/README.md)
- [ ] Generalize slots and nodes into one tree mechanism, after relations, slots
  and nodes are built (decided 2026-10-30): typed nodes with props and slots,
  rules placing them at paths, one JSON export per root. UI becomes the first
  vocabulary (`page`, `layout`, the data and action families move into UI
  definitions; no hard-coded roots or `.page.json`); an API vocabulary
  (controllers, actions, parameters) and a database one would follow without new
  mechanisms. Keep building them neutral where it's cheap (roots and exports
  declared, not built in); the compose phase and the name node already set the
  frame (2026-11-04). Open:
  - .NET-specific API details (binding, route constraints): plain props the
    generator interprets, or plugin logic
  - how the UI reads API facts: from an exported model (pipelined runs) or
    from the API tree

## Next

- [ ] Flatten the model export (decided 2026-11-04), an option on the export:
  `export { model { path: "obj/model.json"; flatten: true; } }`, never the
  default. Without it the model keeps `$annotations` and `$relations`. With it,
  both go and their keys become keys of the member, so a reader that knows
  nothing of bake gets a plain model:
  - an annotation is a key holding its properties, `"uiRoute": { "path":
    "orders" }`, or `true` without any; a multiple one is a list
  - a relation end is a key holding the other end's full id, `"query":
    "Orders"`; a multiple end is a list of them
  - keys are camelCase, as the dump's fields are
  - a key clashing with a field of the member (an `entity` annotation and an
    `entity` field) fails the export, naming both
- [ ] Every rule is expected to hit (decided 2026-10-30), so a misspelled
  `#name` stops being silent, the probe gap 5 runs hit:
  - a rule, the selector list with its `{ ... }`, must hit at least one member,
    else a build error in both modes, at the rule: `'type#x' hits no member`,
    with `hint: bake inspect rules/base.bake:8:3 --misses`
  - a selector of a list that hits nothing while the rule hits is a warning (so
    an error in `--mode production`): `'type#order-lines' hits no member`; it
    catches a typo the rule's other selectors hide
  - a hit with no effect (adding what's there, removing what's gone) still
    counts; whether it also warns or informs is undecided
  - `bake inspect <file:line:col> --misses`, a rule's location, explains it
    against every member it could reach, each with its expectation (decided
    2026-10-31, replacing a `--why-miss` option)
  - `!optional` marks a rule, and its selectors, that may miss, inherited like
    an order from any level (target, rule, nested rule), so a package's sheet
    can opt out whole; `optional` becomes a reserved word, as `default` is. No
    per-selector `!optional`: an order ends at `{`, not at a comma, so a
    selector meant to miss goes in a rule of its own
  - fixtures that miss on purpose (`003-edit-annotation`'s `Product` rule)
    take `!optional`
- [ ] Functions, to extend bake after the heavy probe, per
  [docs/language/functions.md](docs/language/functions.md) and
  [docs/plugins.md](docs/plugins.md): host mode with the Crystal test plugin,
  guest mode, `--timeout`, the per-run cache
- [ ] The agent guide, `docs/agents/language.md` (2026-11-04, about 1,050
  words): measure it with the next probe run, whose agent learns bake from
  `bake help` alone. The binary carries every doc an agent reads (`bake help`,
  2026-11-04), so the packages need nothing more
- [ ] `inspect --misses` doesn't know targets: a member outside an annotation's
  targets that matches the selector reads as "every rule hits"; say the kind is
  no target instead
- [ ] `:is()` in full (the probe's agent used it with orders)
- [ ] Parser: grows fixture by fixture per [docs/bake.ebnf](docs/bake.ebnf);
  unsupported syntax says "not supported yet"
- [ ] Trace: per rule and node, hit or the first failing part; per declaration,
  won or lost to which rule, with file:line, order and reason. Annotations done
- [ ] Per-mode `config` values
- [ ] Performance: any run under 100 ms on the reference machine (i9-11900H, 8
  cores / 16 threads, 32 GB) for a mid-size project (size to pin down);
  measurements and the ideas still to try are in
  [docs/architecture.md](docs/architecture.md#speed)
- [ ] Incremental evaluation between runs, coarse to fine: per file, per page,
  per member ([docs/architecture.md](docs/architecture.md#speed))

## Later

- [ ] Any JSON Schema as a metamodel: kinds and reference fields declared under
  `define metamodel` instead of `bake:annotations` and `x-ref` in the schema
  (sketch: `type { base: type; } method;`), the schema then coming by `src:`
  only
- [ ] When baked adopts bake, simplify what the coverage check mimics on
  purpose ([evals/baked-coverage/](evals/baked-coverage/README.md#scope)):
  state conventions overwrite, such as an action's name, and side effects
- [ ] Crystal style rules in [.agents/generic.md](.agents/generic.md) as decided
- [ ] CI on windows, with the first release
- [ ] With the first release, a public docs URL at the end of `bake --help`,
  so the JSON shape and the rest are a link away from the binary
- [ ] For agents: `--query <selector>`; `--lint` (unmatched rules, always-losing
  declarations, `!override` overuse); a diff between two rule sets; a rule's
  reason (its comment) in every message about it
- [ ] Wireframe, inspector panel, language server
- [ ] Ask the user: should `inspect --misses` without a pseudo-element also list
  property setters (`ui-route.path`, `ui-route.title`) under each annotation?
  Not needed yet

## Packages (later)

- [ ] `packages/dotnet/` and `packages/npm/`, per
  [docs/packages.md](docs/packages.md) (decided 2026-10-31), with function
  results cached between runs if a run's calls cost too much

## Outside this repo

- [ ] `setup-claudedev-sandbox.sh` (`cihandeniz/config-files`) never makes
  top-level files group-writable, and its check only looks at folders
