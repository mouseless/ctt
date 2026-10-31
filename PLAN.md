# Plan

Prototyping; no PRs yet.

**Strategy.** The spec isn't finished; that's known.

1. **Redesign:** bring the built code to the design in
   [docs/specs.md](docs/specs.md) (the spec and fixtures already are), then
   build the new features on it, enough for the AI benchmark.
2. **The heavy probe:** an agent generates real Vue pages for a fixed backend
   API, once with bake and once without; its result steers what's next.
3. **Finish the spec** from baked's real C# conventions, settling the spec gaps.
4. **Implement the rest.**

Every eval run adds its agent's spec gaps to the list below.

**Pick up here:** the quick wins below, then work order step 1, the coverage
check against baked.

**Quick wins first.** The 2026-10-31 commands, per [docs/cli.md](docs/cli.md),
easiest first:

- [x] `run` as the default command, `bake` alone the same
- [ ] the entry sheet before the command (decided 2026-10-31):
  `bake [<entry>] [<command>]`, as `bake app/main.bake inspect …`; a folder
  means its `main.bake` (`bake .`, `bake app run`)
- [x] `--dry`: a run that writes nothing
- [x] `--functions`, `--guest` (and `BAKE_GUEST`), `--timeout`,
  `--skip-functions`: parsed, each saying "not supported yet"
- [x] `--format json` and the corpus on it (decided 2026-10-31), so a format
  change no longer rewrites every case. Checkpoint: the shape in
  [docs/cli.md](docs/cli.md#json), for review. Then:
  1. [x] answers as data: the explainer builds answer records, rendered as
     text or JSON; today's transcripts must render unchanged
  2. [x] `--format json`: files, `dry`, diagnostics and answers
  3. [x] the fixture runner calls the library, not the CLI, so cases don't
     depend on command syntax
  4. [x] every case to JSON, generated from the text-verified answers:
     `inspect.json` (a list of answers), `warnings.json`, `error.json`; the
     text and `.styled` files go
  5. [x] `specs/10-output/` keeps text and `.styled` transcripts covering every
     layout element once: struck lines, model values, properties, comma
     lists, each `(…)` note, expectations, both questions together, nothing
     matching, diagnostics with hints, links
- [ ] `bake inspect <selector> [<name>] [--why] [--why-not]`, replacing
  `--why`, `--why-not` and `--show-every-miss`. One selector and one name
  serve both flags, and together the flags give both answers. The name
  narrows `--why` too, to that annotation's or property's history
  (`bake inspect ':method#cancel' dangerous --why`,
  `bake inspect ':type#order' ui-route.path --why`). `'*'` is every member;
  neither flag is a usage error. Then everything naming the old options: the
  hints in the code, the fixtures' `$ bake` lines, `make run`'s `SHOWS`, the
  `make run` line in `README.md` and the probe's README. Checkpoint
  (2026-10-31): fixtures, specs and docs rewritten and red against the old
  code; the hint cases in `IGNORED_FIXTURES` and 11 CLI specs pending. The
  narrowed `--why` and both flags together go into `10-output` (text) and
  `inspect.json` (data) as inspect lands. A name
  narrows `--why` as `--why-not`: `ui-route` to the annotation alone,
  `ui-route.path` to the property
- [ ] a full id as inspect's target (`Order.Cancel`)
- [ ] a rule's location as inspect's target with `--why`
  (`bake inspect rules/base.bake:8:3 --why`): the members it hit and what each
  declaration won or lost to, from the trace; `--why-not` on a rule comes with
  "every rule is expected to hit" below
- [ ] `bake check`: parse and prepare without loading the model
- [ ] `--agent` (and `BAKE_AGENT`)

Then the 2026-10-30 probe's:

- [ ] one "not supported yet" for every unbuilt construct (`$` expressions,
  `@` emits, slot selectors, `define component` …), as `:is()` already says
  (probe gap 2; `@action?;` seen in the 2026-10-30-2 rerun)
- [ ] a "Not built yet" section in [docs/specs.md](docs/specs.md) listing
  them, kept current (probe gap 1)
- [ ] discuss probe gap 11: a warning when rules depend on another target's
  results at the same order, or only a line in the docs
- [ ] merge the probe gaps that repeat across runs into single entries, each
  with how many runs hit it
- [ ] reshape the probe in `evals/grammar-probe/README.md` so its table moves
  with the tool: a task E for what's built since it was written (annotation
  properties, `:annotation(...)`, field filters, references, `--why-not` on a
  property), with an answer key; retire A (E covers it, D its `remove`);
  rotate B to B2, new snippets on today's syntax (B stays the one task without
  `bake`); keep C and D as the comparable thread. Old columns stay with `—`,
  and a line under the table says which run retired what, and why

## Work order

- [ ] 1. Coverage check against baked (`../baked`, v1.10.1): every existing
  convention, all three kinds, written as a sheet with today's syntax and
  marked covered, partial or gap. Results go to `evals/baked-coverage/`
  (a `README.md` with one row per baked feature: the sheet, the status, what's
  missing); every gap becomes a task or a spec question here. Read each
  feature's C# and its test spec, so sheets match behaviour, not names.

  | Kind            | Where in `core/src/Baked`                                                                                                     | Size                                                  | Bake target                                       |
  | --------------- | ----------------------------------------------------------------------------------------------------------------------------- | ----------------------------------------------------- | ------------------------------------------------- |
  | Domain metadata | `CodingStyle/*` (22 features), `Business/DomainAssemblies`, `Orm/AutoMap`, `Authorization/ClaimBased`, `Domain/Configuration` | about 70 `Set*`/`Add*Attribute` calls                 | `annotations`, `relations`                        |
  | UI              | `Ux/*` (17 features), `Theme/Default`                                                                                         | about 270 `Add*`/`Edit*Component` and `*Schema` calls | `slots`, `components`                             |
  | REST API        | `Binding/Rest`, `CodingStyle/*` action and parameter conventions                                                              | about 60 `IDomainModelConvention<…>` classes          | an API vocabulary on the tree mechanism (step 6)? |

  What the conventions' predicates read, most used first: attributes
  (`Has`/`TryGet`/`Get`, 300+), name suffixes and prefixes (`EndsWith`,
  `StartsWith`, `Contains`), a method's default overload, its parameters and
  return type, `IsAssignableTo` (the type hierarchy), `IsEnum`, nullability,
  generic type arguments, `IsPublic`/`IsStatic`/`IsAbstract`, default values.
  So the check also settles what the .NET dump's metamodel must carry
  (overloads, return and parameter types as `x-ref`s, base types and
  interfaces, generics, flags) and whether selectors need more than `[...]`
  filters for it (assignability, attribute arguments).
- [ ] 2. `relations`: annotations with `of`, both ends written
- [ ] 3. Functions, per [docs/specs.md](docs/specs.md#functions): host mode
  with the Crystal test plugin, guest mode, `--timeout`, the per-run cache
- [ ] 4. `slots`, `components`, the `pages` and `locale` exports, JSON values,
  `array` and `object` prop types
- [ ] 5. The heavy probe
- [ ] 6. Generalize slots and components into one tree mechanism, after
  relations, slots and components are built (decided 2026-10-30): typed
  nodes with props and slots, rules placing them at paths, one JSON export per
  root. UI becomes the first vocabulary (`page`, `layout`, the data and action
  families move into UI definitions; no hard-coded roots or `.page.json`); an
  API vocabulary (controllers, actions, parameters) and a database one would
  follow without new mechanisms. Keep step 4 neutral where it's cheap (roots
  and exports declared, not built in). Open:
  1. naming: nodes are components in the UI, but controller, action and
     parameter in the API, where those words are also annotations today
  2. .NET-specific API details (binding, route constraints): plain props the
     generator interprets, or plugin logic
  3. how the UI reads API facts: from an exported model (pipelined runs) or
     from the API tree

## Next

- [ ] Spec gaps, settled in phase 3 in [docs/specs.md](docs/specs.md). From
  `evals/grammar-probe`, 2026-10-28 (its order gaps are settled by the
  redesign):
  1. brackets nest through a pseudo (`[method:has([type#order])]`); nested
     brackets are a build error in the spec but a parse error in the grammar
  2. `.title` without parentheses on text
  3. `l"…"` as one token (longest match); `compound` can be empty in the
     production
- [ ] Gaps from `evals/grammar-probe`, 2026-10-29:
  1. unimplemented syntax fails three ways (unexpected character, a parse
     error, "unknown pseudo-class ':is'"); all should say "not supported yet"
  2. "unknown annotation 'entityy'" has no "did you mean" hint
  3. a `#name` that matches no member is silent; warn
  4. `--why-not` lists only adding rules, so a later removal never shows; point
     to `--why` there
  5. plain `--why-not` can't tell which path of a list a line is about
  6. "nothing matches …" isn't in `docs/cli.md`
  7. the EBNF header's `add:button { ... }` example contradicts `block-decl`
  8. which components and slots are built in (`page-title`, `button`, page's
     `::title`) is unsaid
  9. what `!global max` and `!global absolutemax` resolve to
  10. "query page" can't be expressed without a `plural()` (work order 3)
- [ ] Gaps from `evals/grammar-probe`, 2026-10-30:
  1. the docs don't mark what isn't built yet (`:is()`, `$` expressions,
     `define component`, `slots`, `components`, slot selectors); only bake's
     errors tell
  2. those errors still differ: `:is()` says "not supported yet", but `$` is
     "unexpected character" and `page.query ::title` "expected '{', found '::'"
  3. whether `#delete` alone matches any kind is unsaid
  4. that a `remove` in a later sheet undoes an `add` at the same order is only
     implied
  5. that filters see annotations added earlier in the same phase is only
     implied
  6. exported members get `"annotations": []`; no example shows it
  7. what `.title` without parentheses reads on a plain string is unsaid
  8. that `[method#update]` reaches an owner by its kind's name isn't stated as
     a rule
  9. what a bare name means as a component prop value is unsaid (annotation
     properties reject it)
  10. which members get a page, and what makes a query page without a
      `plural()`, is unsaid
  11. with everything at `main base`, import order decides between targets;
      the docs never warn about it
  12. a misspelled `#name` is silent (known: warn on a `#name` that matches no
      member)
- [ ] Every rule is expected to hit (decided 2026-10-30), replacing the
  planned warning for a `#name` that matches no member (probe gaps 2026-10-29
  4 and 2026-10-30 12):
  1. a rule, the selector list with its `{ ... }`, must hit at least one
     member, else a build error in both modes, at the rule: `':type#x' hits no
     member`, with `hint: bake inspect rules/base.bake:8:3 --why-not`
  2. a selector of a list that hits nothing while the rule hits is a warning
     (so an error in `--mode prod`): `':type#order-lines' hits no member`;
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
- [ ] A short agent guide (2,000–3,000 tokens) shipped with the packages, so
  each session doesn't pay for reading all of `docs/`; measure it with a probe
  run using the guide instead of the three documents
- [ ] `--why-not` doesn't know targets: a member outside an annotation's
  targets that matches the selector reads as "every rule hits"; say the kind
  is no target instead
- [ ] `:is()` in full (the probe's agent used it with orders)
- [ ] `!default`, with the first edits: parsed, says "not supported yet"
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
  grows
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
  `--mode prod`.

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

- [ ] Crystal style rules in [.agents/generic.md](.agents/generic.md) as decided
- [ ] CI on windows, with the first release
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
