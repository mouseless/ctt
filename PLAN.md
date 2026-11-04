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
    - move `inspect` out of `docs/cli.md` into its own `docs/inspect.md`, about
      half of `cli.md`, linked from `cli.md` and the language README, so a task
      that only runs `bake` skips it
    - note which topic files each probe task reads, and trim or split the ones
      every task reads whole but uses a part of
    - record each document's size in tokens with every probe run, so growth
      shows beside cost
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
  - then a grammar probe run, its setup brought up to the new syntax: the
    2026-11-04 parking skipped it, since nothing a task can reach had changed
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
  - the open spec questions:
    - `group-by` in slots is left out until a real case appears: the
      coverage check found one, a tabbed page's tabs (U6 in its README).
    - Scoped slot props: Vue slots hand data to their content (`#body="{ data
      }"`). Could slot props replace the parent context data's
      `prop: "row."` and `prop: "data."` strings, and how would a sheet name
      them?
    - Composites: with list slots (the action column's items slot is
      `slots;`), several components share a slot directly, as the
      data-table actions column does with its buttons. Is a composite still
      needed anywhere, or was it only a workaround for single slots?
    - Typed slots aren't a Vue thing, nor any UI framework's: a component's
      own sub-parts are configured through it, what PrimeVue calls
      pass-through (PT). baked agrees: a data table's columns, a form's
      inputs, a page's tabs and contents are records inside their owner's
      schema, holding a real component only in their content. So is a typed
      slot (`data-table::columns`, `dialog::open`) really a part, a PT-like
      nested definition configured through its owner, with only untyped
      slots being slots? (2026-11-02; baked's PT PBI says yes)
    - A required slot with a default component, next to the
      missing-component placeholder.
    - The coverage check drills a column's, field's and input's content to
      its member's type with a `slots` rule, for baked's property-then-type
      component lookup; should that drill be automatic, as baked's will be?
- [ ] Build `slots`, `nodes`, the `pages` and `locale` exports, JSON values,
  `array` and `object` prop types, and test the UI sheet with real runs, as for
  annotations: the exports write the playground's `*.page.json` and
  `locale.*.json` (baked's `ui/playground/.baked/`), in baked's new shape
- [ ] The heavy probe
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
- [ ] A short agent guide (2,000–3,000 tokens) shipped with the packages, so
  each session doesn't pay for reading all of `docs/`; measure it with a probe
  run using the guide instead of the three documents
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
  cores / 16 threads, 32 GB) for a mid-size project (size to pin down).
  `make bench` parses at about 4 µs per rule, linear, and runs 1,000 rules on
  11,000 members in about 2 ms (10,000 rules: 20 ms); writing joins as it
  grows. Measured 2026-11-02 in the sandbox (4 CPUs, not the reference
  machine), release build, on a dump-shaped model of 3,000 types and about
  100,000 members (4.5 MB), five rules:
  - about 410 ms: prepare 230 (of which `JSON.parse` 35, building the model
    190), run 55, write 130 for a 40 MB pretty-printed export. Loading and
    writing the model dominate, not rules; `make bench` builds its members
    in memory, so it needs a dump-sized model file to see this
  - `make build` is a debug build, about 4 times slower: measure with
    `--release`
  - writing: compact output, and exports split into files so their readers
    can hash them and skip unchanged ones, as baked does
  - nested namespaces cost about 15% against flat types (deeper owner
    chains, deeper indentation)
  - splitting the model into several files saves nothing in a cold run:
    building members costs more than parsing. It pays with a process that
    stays up between runs (watch, guest mode) and incremental evaluation
  - `:has()`, which the domain sheets lean on: evaluate its argument once,
    bottom-up, through the index, and mark the owners its combinator allows
    (the parent for `>`, every owner up to the subject for a space): about
    matches times depth, not candidates times subtree. `:not(:has())` is that
    set's complement. Cache the set per argument, invalid once an annotation
    or field it reads changes: the annotation buckets' versions say so, as
    rules already know what they read for the order warnings
  - `:is()`: each alternative in its own index bucket, a rule's candidates
    their union; a member path inside it matches right to left against the
    owners, as any selector. Bloom filters, as browsers use for both, don't
    pay on a tree this shallow
  - the playground, once built, is guessed at 30 to 70 ms (about 3,000
    members, 400 rules, 15 pages); measure it with `--timings` on a full dump
  - share subtrees within a run: a method renders the same button and dialog
    on many pages. A subtree's result depends only on its member, its root
    component, and a few yes/no questions about the path above it: each rule
    reaching inside splits, right to left, into an inside part and a context
    part (`data-table::actions button` asks "under data-table::actions?").
    Those questions are known when rules compile; key a cache on (member,
    root, the answers, any `c(path, ...)` value read, position filters' answers)
    and copy a subtree whose key was seen. Servo's style sharing cache does
    the same with its "revalidation selectors"
  - shared fragments in the output: a subtree whose key occurs more than once
    is written once (`shared/parent-delete-a3f9.json`, named from member,
    root and key) and referenced from pages, so pages shrink and a change to
    one method rewrites one small file. Automatic, by key, never by an
    unchecked name: a name would promise sameness a context rule can break.
    Needs baked's page format to take a reference (see Outside this repo)
- [ ] Incremental evaluation, between runs: record what each node read (its
  own data, owners, children, references, relations, global sets like
  `c(types)`, function results) and what it produced; next run, reuse a node
  whose reads all kept their fingerprint, recompute the rest. Early cutoff: a
  recomputed node with the same result leaves its readers reused. In stages,
  coarse to fine:
  - per file: one hash of all inputs skips the run; one hash per export file
    leaves an unchanged file unwritten, so its readers skip it
  - per page: the table kept for pages only, in a process that stays up
    (watch, guest mode); pages are the expensive output
  - per member: the full table, only if the two above aren't fast enough
  The dump helps: one model file per assembly, rewritten only when its MVID
  changes

## Tooling (next)

What's decided is in [docs/cli.md](docs/cli.md); this is what isn't.

**For agents:** `--format json` everywhere with meaningful exit codes; `--query
<selector>`; `--lint` (unmatched rules, always-losing declarations, `!override`
overuse); a diff between two rule sets; comment reasons in every message.

**Decided.**

- `l(…)` for computed keys, ``l`…` `` for `l("…")`.
- Expressions have only calls and `.` chaining: `c()` reads the run's context,
  `a()` an annotation, `r()` a relation, each also `ctx`/`context`,
  `anno`/`annotations`, `rel`/`relations`; `var(--x)` a `config` value
  (decided 2026-11-03).
- Any `config` setting can be per mode (syntax open); every warning (required
  slot with no component, a layer placed after nothing) is an error in
  `--mode production`.

## AI benchmark (draft)

Does an AI build UI better writing rules baked into `.page.json`, or writing
`.vue` directly? Same agent, same requirements, the same fixed backend API, and
real Vue pages at the end of both arms; run once `nodes` emits pages. This is
the heavy probe, step 2 of the strategy.

- **Arms.** Rules: `docs/` in, sheets out, bake emits pages. Direct: the
  component library in, `.vue` out.
- **Tasks.** First build of a few pages; cross-cutting changes ("every dangerous
  action confirms"); local changes; a model change.
- **Measures.** Tokens, tool calls, time; correctness against a reference;
  consistency across pages; lines touched per change.
- **Expectation.** Rules cost more up front (about 10,000 tokens to learn) and
  less per cross-cutting or model change.
- Lives in `evals/`; `grammar-probe/` is its first half.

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
- [ ] `--query`, `--lint`, rule-set diff
- [ ] Wireframe, inspector panel, language server
- [ ] Ask the user: should `inspect --misses` without a pseudo-element also list
  property setters (`ui-route.path`, `ui-route.title`) under each annotation?
  Not needed yet

## Packages (decided 2026-10-31, later)

- [ ] `packages/dotnet/` and `packages/npm/`, as below
- [ ] Function results cached between runs, if a run's calls cost too much.
  Each function then needs a version that invalidates its entries: Node, the
  functions module's hash (misses its imports); .NET, the assembly's MVID
  (changes with any code in it). Keys with members hash their JSON. Batching
  calls per phase is the other way to cut IPC cost; inverting the plugin
  direction speeds up nothing by itself

Two tools, no libraries: a dotnet tool and an npm package, each a `bake`
command over the binary. Each runs bake in guest mode with the project's
functions, the host answering calls asynchronously by request id, and dumps
metadata: assemblies to `model.json` in .NET, Vue components to
`components.bake` in npm. Build integration and watch mode (MSBuild targets, a
Vite plugin) belong to the caller; baked provides them for its users.

- Both tools use guest mode, one IPC link each: the tool loads the functions
  and starts bake. Host mode stays for the binary run directly and for the
  Crystal test plugin. `--functions` takes one source; merging an app's
  functions with baked's is baked's job.
- License: AGPL-3.0-only ([LICENSE](LICENSE)). A project that only starts the
  command keeps its own license, baked included. Functions load into the
  tool's process, so they must be AGPL-compatible (MIT is).

baked (MIT) never lists bake as a dependency, keeping AGPL out of its package
graph, where scanners and legal teams would flag it. It installs the version
it pins on first use (skipped once there) and runs it directly:
`dotnet tool install Baked.Tools --version <v> --tool-path obj/…` on the first
build, `npm install --prefix node_modules/.cache/bake/<v> bake@<v>` on the
first run. Checked with SDK 10.0.114 and npm 12.0.1: a tool package can't be a
`PackageReference`; a `PackageDownload` in a package's targets is never
restored; `dotnet tool exec` costs about 2 s per run and `npm exec` 260–400
ms, against an installed binary's few ms.

- **.NET:** `Baked.Tools`, a dotnet tool, command `bake` (`dotnet bake` local,
  `bake` global), the binaries inside it.
  - `--functions "MyApp.BakeFunctions, bin/MyApp.dll"` names a static class of
    static functions and its assembly, loaded in its own `AssemblyLoadContext`
    with the deps.json resolver; no marker attribute, so the app never
    references bake. Plain types only (string, number, bool, JSON).
  - The model dump reads assemblies with `System.Reflection.Metadata`, from a
    list of assemblies and filters, shipping `model.schema.json`. Open: the
    options' shape, what the filters select, whether it is its own command or
    part of a run, and how attributes map to annotations. Generic attributes
    aren't needed (`ComponentGenerator<…>` goes once bake ships).
- **npm:** a package exposing `bake`; platform binaries ship as per-platform
  optional dependencies, as esbuild does.
  - `--functions <file>` imports a JS module and registers its exports.
  - The component dump writes `components.bake` from Vue component metadata;
    the file is committed. Open: how `.vue` marks typed and list slots
    (proposal: a JSDoc tag in `defineSlots`, `/** @bake slots(column) */`, if
    vue-component-meta passes slot tags; untagged is `slot?`), emits from
    `defineEmits`, nesting by folder (`Button/Dialog.vue` = `button--dialog`).
- Undecided: an `annotations` definitions export (e.g. for code generation);
  no use case yet.

## Outside this repo

- [ ] `setup-claudedev-sandbox.sh` (`cihandeniz/config-files`) never makes
  top-level files group-writable, and its check only looks at folders
