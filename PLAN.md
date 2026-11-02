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

**Pick up here:** work order step 1, the coverage check in
[evals/baked-coverage/](evals/baked-coverage/README.md): domain metadata, the
REST API and the Ux features are written. Next, Theme.Default, Theme, Ui and
Caching; then the playground's overrides (`Baked.Playground.Application`:
`Override/*`, `Theme/Custom`) as the app's own sheet, checked against its
generated pages, locales and KDLs.

## Work order

- [ ] 1. Coverage check against baked (`../baked`, v1.10.1): every convention
  as sheets, per [evals/baked-coverage/](evals/baked-coverage/README.md)
- [ ] 2. Spec for annotations and relations: settle in
  [docs/language/](docs/language/README.md) what step 1 finds for them, so
  every domain and REST rule can be written to run. Built-in functions must be
  enough; plugin functions come after the heavy probe.
  1. the gaps and questions in the check's
     [README](evals/baked-coverage/README.md#gaps)
  2. enum types for annotation properties (`variant: primary | danger |
     text;`): a bare keyword from the list is then a value, checked against
     it, so a typo still fails
  3. the open spec questions:
     - Casing of what bake writes into the model: annotation names are
       PascalCase, their property keys kebab-case, the dump's fields camelCase.
       camelCase reads best in JSON; maybe a `config` setting (2026-11-02).
     - Naming in navigation: kebab-case like everything else, so a future `-`
       operator would need spaces around it, and lookup would match
       case-insensitively without dashes (`url` finds `URL`). To confirm.
- [ ] 3. Improvements:
  1. `inspect` answers one question: what hit (decided 2026-11-02). `--why`
     and `--why-not` blur it today: `--why` on an annotation a member lacks
     says "(no rules hit)", which reads as if it had it, and a removed
     annotation shows in both, so whether the member has it is hard to tell.
     - A bare `inspect` lists what hit, today's `--why`.
     - `--misses` adds the misses, today's `--why` and `--why-not` together;
       a member nothing hit lists only its misses, so in practice it is
       today's `--why-not`.
     - Each annotation shows whether the member has it, `+` or `-` (or a check
       and a cross), so the answer is seen at once.
     - `--why` and `--why-not` go; so do they from [docs/cli.md](docs/cli.md),
       the corpus's `inspect.yml` and `inspect.txt` commands, the CLI specs,
       the grammar probe's setup and the items below that name them.
  2. probe gaps left from the `evals/grammar-probe` runs:
     1. a query page can't be expressed without `plural()`, and which members
        get a page is unsaid (2 runs; settles with the built-in functions of
        step 2 and the pages of step 6)
     2. `[rank]` is truthiness, so `rank: 0` fails it; there's no filter for
        "the property is set" (2 runs)
- [ ] 4. Build relations and what step 2 settled, and test every annotation
  with real runs:
  1. first the field-name bug: field and reference filters look a field up by
     the sheet's spelling, so `[is-public]` never finds `isPublic`, against
     the naming rule; the corpus has only one-word fields
  2. `relations`: annotations with `of`, both ends written. A role may stand
     alone where baked's attribute does (`locatable` before a query is found),
     and its opposite may not (`query`) (decided 2026-11-02)
  3. every rule of the check's domain and REST sheets live, its `export.yml`
     holding baked's result for the model slice, and bake's output carrying
     every value of the playground's KDL exports
- [ ] 5. Spec for slots and components: settle what step 1 finds for the UI,
  as step 2 does for annotations. baked is heading the same way (its PBIs
  "Simplify Component Schemas" and "Provide PT", 2026-11-02): no schema and
  component distinction, inline data as the literal itself, slots as real Vue
  slots with single components among them, drilled automatically, required
  ones with or without a default, and pass-through (PT) from a component to
  the parts under it (`TabbedPage` to `Tab`). Take that as given:
  1. enum types for component props
  2. the open spec questions:
     - `group-by` in slots is left out until a real case appears: the
       coverage check found one, a tabbed page's tabs (U6 in its README).
     - Scoped slot props: Vue slots hand data to their content (`#body="{ data
       }"`). Could slot props replace the `$fetch.parent("row.")` and
       `$fetch.parent("data.")` strings, and how would a sheet name them?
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
- [ ] 6. Build `slots`, `components`, the `pages` and `locale` exports, JSON
  values, `array` and `object` prop types, and test the UI sheet with real
  runs, as step 4 does: the exports write the playground's `*.page.json` and
  `locale.*.json` (baked's `ui/playground/.baked/`), in baked's new shape
- [ ] 7. The heavy probe
- [ ] 8. Generalize slots and components into one tree mechanism, after
  relations, slots and components are built (decided 2026-10-30): typed
  nodes with props and slots, rules placing them at paths, one JSON export per
  root. UI becomes the first vocabulary (`page`, `layout`, the data and action
  families move into UI definitions; no hard-coded roots or `.page.json`); an
  API vocabulary (controllers, actions, parameters) and a database one would
  follow without new mechanisms. Keep step 6 neutral where it's cheap (roots
  and exports declared, not built in). Open:
  1. naming: nodes are components in the UI, but controller, action and
     parameter in the API, where those words are also annotations today
  2. .NET-specific API details (binding, route constraints): plain props the
     generator interprets, or plugin logic
  3. how the UI reads API facts: from an exported model (pipelined runs) or
     from the API tree

## Next

- [ ] Every rule is expected to hit (decided 2026-10-30), so a misspelled
  `#name` stops being silent, the probe gap 5 runs hit:
  1. a rule, the selector list with its `{ ... }`, must hit at least one
     member, else a build error in both modes, at the rule: `':type#x' hits no
     member`, with `hint: bake inspect rules/base.bake:8:3 --why-not`
  2. a selector of a list that hits nothing while the rule hits is a warning
     (so an error in `--mode production`): `':type#order-lines' hits no member`;
     it catches a typo the rule's other selectors hide
  3. a hit with no effect (adding what's there, removing what's gone) still
     counts; whether it also warns or informs is undecided
  4. `bake inspect <file:line:col> --why-not`, a rule as the target, explains
     it against every member it could reach, each with its expectation
     (decided 2026-10-31, replacing a `--why-miss` option)
  5. `!optional` marks a rule, and its selectors, that may miss, inherited like
     an order from any level (target, rule, nested rule), so a package's sheet
     can opt out whole; `optional` becomes a reserved word, as `default` is. No
     per-selector `!optional`: an order ends at `{`, not at a comma, so a
     selector meant to miss goes in a rule of its own
  6. fixtures that miss on purpose (`003-edit-annotation`'s `Product` rule)
     take `!optional`
- [ ] Functions, to extend bake after the heavy probe, per
  [docs/language/functions.md](docs/language/functions.md) and
  [docs/plugins.md](docs/plugins.md): host mode with the Crystal test plugin,
  guest mode, `--timeout`, the per-run cache
- [ ] A short agent guide (2,000–3,000 tokens) shipped with the packages, so
  each session doesn't pay for reading all of `docs/`; measure it with a probe
  run using the guide instead of the three documents
- [ ] `--why-not` doesn't know targets: a member outside an annotation's
  targets that matches the selector reads as "every rule hits"; say the kind
  is no target instead
- [ ] `:is()` in full (the probe's agent used it with orders)
- [ ] Parser: grows fixture by fixture per [docs/bake.ebnf](docs/bake.ebnf);
  unsupported syntax says "not supported yet"
- [ ] Trace: per rule and node, hit or the first failing part; per declaration,
  won or lost to which rule, with file:line, order and reason. Annotations done
- [ ] Per-mode `config` values
- [ ] Text conversions: `.kebab()`, `.snake()`, `.constant()`, `.camel()`,
  `.pascal()`, `.title()`, `.sentence()`, `.upper()`, `.lower()` (specified)
- [ ] Performance: any run under 100 ms on the reference machine (i9-11900H, 8
  cores / 16 threads, 32 GB) for a mid-size project (size to pin down).
  `make bench` parses at about 4 µs per rule, linear, and runs 1,000 rules on
  11,000 members in about 2 ms (10,000 rules: 20 ms); writing joins as it
  grows. Measured 2026-11-02 in the sandbox (4 CPUs, not the reference
  machine), release build, on a dump-shaped model of 3,000 types and about
  100,000 members (4.5 MB), five rules:
  1. about 410 ms: prepare 230 (of which `JSON.parse` 35, building the model
     190), run 55, write 130 for a 40 MB pretty-printed export. Loading and
     writing the model dominate, not rules; `make bench` builds its members
     in memory, so it needs a dump-sized model file to see this
  2. `make build` is a debug build, about 4 times slower: measure with
     `--release`
  3. writing: compact output, and exports split into files so their readers
     can hash them and skip unchanged ones, as baked does
  4. nested namespaces cost about 15% against flat types (deeper owner
     chains, deeper indentation)
  5. splitting the model into several files saves nothing in a cold run:
     building members costs more than parsing. It pays with a process that
     stays up between runs (watch, guest mode) and incremental evaluation
- [ ] Incremental evaluation: a node whose member, reaching rules and owners'
  results are unchanged reuses its result and skips its subtree

## Tooling (next)

What's decided is in [docs/cli.md](docs/cli.md); this is what isn't.

**For agents:** `--format json` everywhere with meaningful exit codes; `--query
<selector>`; `--lint` (unmatched rules, always-losing declarations, `!override`
overuse); a diff between two rule sets; comment reasons in every message.

**Decided.**

- `l(…)` for computed keys, `l"…"` for `l("…")`; `$` is only the run context.
- Any `config` setting can be per mode (syntax open); every warning (required
  slot with no component, a layer placed after nothing) is an error in
  `--mode production`.

## AI benchmark (draft)

Does an AI build UI better writing rules baked into `.page.json`, or writing
`.vue` directly? Same agent, same requirements, the same fixed backend API, and
real Vue pages at the end of both arms; run once `components` emits pages. This
is the heavy probe, step 2 of the strategy.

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

- [ ] When baked adopts bake, simplify what the coverage check mimics on
  purpose ([evals/baked-coverage/](evals/baked-coverage/README.md#scope)):
  state conventions overwrite, such as an action's name, and side effects
- [ ] Crystal style rules in [.agents/generic.md](.agents/generic.md) as decided
- [ ] CI on windows, with the first release
- [ ] With the first release, a public docs URL at the end of `bake --help`,
  so the JSON shape and the rest are a link away from the binary
- [ ] `--query`, `--lint`, rule-set diff
- [ ] Wireframe, inspector panel, language server
- [ ] Ask the user: should `--why-not` without a name also group property
  setters (`ui-route.path`, `ui-route.title`) under each annotation? Not needed
  yet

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
