# Plan

Prototyping; no PRs yet.

**Strategy.** The spec isn't finished; that's known.

1. **Redesign:** bring the spec, the fixtures and the built code to the
   settled design below, then build the new features on it, enough for the AI
   benchmark.
2. **The heavy probe:** an agent generates real Vue pages for a fixed backend
   API, once with bake and once without; its result steers what's next.
3. **Finish the spec** from baked's real C# conventions, settling the spec gaps.
4. **Implement the rest.**

Every eval run adds its agent's spec gaps to the list below.

**First:** confirm CI's coverage on the next push to `main`. Specs now run
under kcov (fixed: no `bin/` in a fresh checkout; the group-write spec
depended on the runner's umask; kcov's report is found, not assumed at
`kcov-merged/`; `CodeCoverageSummary` couldn't parse it, so the line rate is
read from it directly). Never run yet: the summary and the minimum check.

**Pick up here:** work order step 1, the checkpoint.

## Work order

- [ ] 1. Checkpoint: rewrite [docs/specs.md](docs/specs.md),
  [docs/bake.ebnf](docs/bake.ebnf) and [docs/cli.md](docs/cli.md) to the
  design below; move the existing fixtures over (`config { model }` →
  `define model`, `emit` → `export`, order names without `-`/`+`, no
  `trace.json`); add the stages below to
  [docs/architecture.md](docs/architecture.md); confirm red, mark pending,
  stop for review
- [ ] 2. Foundation, starting with the stages: one body rule for `define`,
  `config` and `export`; `define model` (merge, glob `src`, inline JSON);
  `define metamodel` (kinds, children, `x-ref`, `default`, ids and full ids);
  `export`; one order across targets; `--lib` and `BAKE_LIB`

**Stages.** Each a layer with its own seam, so a `Program` and `Model` built in
memory run without any syntax:

| Stage   | In → out                                                                                                                                | Side effects    |
| ------- | --------------------------------------------------------------------------------------------------------------------------------------- | --------------- |
| Parse   | text → tokens → syntax tree, per sheet                                                                                                  | none            |
| Prepare | imports, model, metamodel, plugins and `describe`; every name resolved, selectors compiled, declarations sorted → `Program` and `Model` | disk, processes |
| Run     | `program.run(model)` → `Result`: model, pages, locale keys, trace if asked                                                              | plugin calls    |
| Write   | `Result` → files, or stdout for `--why` and `--json`                                                                                    | disk, stdout    |

Every name error is found in Prepare. No streaming between stages (orders are
global and `--why` needs the whole trace); Write serializes straight to each
file. Today's gaps: no Prepare (the baker matches on syntax and compares
strings), `Run` takes `emit` and the output path, and `Model` copies members
out of a `JSON::Any` tree.

**Speed by design**, from the first version; shape, not tuning:

1. Names interned in Prepare; matching compares integers, and the kebab to
   Pascal mapping runs once per name.
2. A rule index: rules bucketed by the most selective part of their last
   compound (id, then annotation, then kind), as browsers bucket CSS rules.
3. Right-to-left matching; owners are walked only on a hit.
4. One JSON parse, no copy: members wrap their `JSON::Any` objects.
5. Plugins start right after parsing, in parallel with loading the model;
   calls go in batches.
6. Trace recorded only for `--why` and `--why-not`.
7. `--timings` per stage on stderr, and a `make bench` per stage.
- [ ] 3. Annotation properties: declared, set, filtered (`[…]`,
  `:annotation(…)`), exported; today an annotation is only a name
- [ ] 4. `relations`: annotations with `of`, both ends written
- [ ] 5. Plugins: JSON-RPC, `describe`, cache, the Crystal test plugin
- [ ] 6. `slots`, `components`, the `pages` and `locale` exports, JSON values,
  `array` and `object` prop types
- [ ] 7. The heavy probe

## Redesign (settled)

Decided 2026-10-29; [docs/specs.md](docs/specs.md) takes these over in step 1,
and this section goes.

1. No runs in the interpreter. A run applies whatever targets its sheets hold
   and exports what they say; domain then UI is two runs chained by the user.
   Declarations of all targets sort together by order, then sheet and line.
   Every target defaults to `business base`; ordering targets against each
   other is the user's job (`config` `order`, `define layer`, `!` orders).
   Drops "Two runs", the `-`/`+` run prefix in order names and `!global`'s
   "stays in its run".
2. Exports: `model` (what `annotations` and `relations` edit; roles are
   annotations), `pages` (what `slots` and `components` build; slots alone are
   only a step towards pages) and `locale` (20). No `slots.baked.json`. The
   input keeps the name model.
3. An export owns its path: `model: "obj/model.baked.json"`,
   `pages: "pages/{name}.page.json"`. `out` goes away.
4. Top-level `export { model: "…"; pages: "…"; }`, read like `config`, last
   per key wins. Only the entry sheet exports, so paths are relative to it;
   `export` in an imported sheet is a build error.
5. No trace file or export. `--why` and `--why-not` print to stdout, as JSON
   with `--json`; a whole-run trace is `--why` with a match-all selector
   `:member`: any kind, reserved so no `$defs` name takes it.
6. Runs share definitions by importing a common sheet; annotations and
   relations live in rule sheets. Undecided: an `annotations` definitions
   export (e.g. for code generation); no use case yet. The .NET tool may write
   an `annotations.bake` from a dll to import.
7. `config` stays for run settings any sheet may set, last per key winning:
   only `order` now. Its `model`, `out` and `emit` go away.
8. Bake never parses the model or its schema as language; both go to a JSON
   parser. A `$def` that refers to the built-in annotations schema is a kind;
   that's how kinds are found, and only kinds hold annotations. The block is
   `define metamodel`. No validation and no library: the schema is plain JSON,
   read for `$defs`, local `$ref`s, `x-ref` and `default`; other keywords are
   ignored. Inline bodies are strict JSON for now.
9. A relation is an annotation whose definition has an `opposite` or is
   one-way; `of` holds the other end's id, any kind. Bake writes both ends.
   References (`x-ref`) are separate model data that rules only read. They
   point by full id: the owners' ids and the member's own, joined by `.`
   (`Order.Cancel.note`). Naming a duplicated full id (overloads) is a build
   error; duplicates alone are fine.
10. Bake knows only `id` (the `name` field): `#orders` is short for
    `:id(orders)`, which is short for `[id=orders]`. Every other metamodel
    field that isn't a link to a kind (`primitive`) is plain data, filterable
    with `[…]`.
11. `[field]` follows JS truthiness: missing, `null`, `false`, `0` and `""`
    are falsy; `[]` and `{}` are truthy. No test for a field's presence.
12. (Folded into 8.)
13. `define model` blocks, in any sheet, deep-merge by id at every level: the
    later wins per field, child arrays merge the same way, `annotations`
    append. `src` takes a glob, read in path order. `define metamodel` goes in
    any sheet too, but never merges: the last in import order wins whole.
14. Plugins are functions only. A function returning a boolean is also a
    filter, the member passed first: `:has-icon` calls `has-icon($member)`.
    `apply:` is dropped; its helpers become rules and functions or wait.
15. One body rule for every `define`, `config` and `export`: settings and
    nested `name { … }` entries; the block kind decides what's allowed.
    `setting-term` absorbs `member-def`'s forms (`|`, `?`, `slot(x)`, `@x`).
    Any `define` takes `src:` for its JSON form. `define model` and
    `define metamodel` take inline JSON when the first token is a quoted key.
16. `functions:` lists names only; `describe` gives their types, so every
    listed name and call site is checked at build time, matched or not. A
    listed name the plugin doesn't describe is a build error; a described one
    not listed stays hidden. JSON-RPC 2.0, one message per line, methods
    `describe` and `call`.
17. `describe` types are bake's prop types plus members: `string`, `number`,
    `boolean`, `member`, `members`, `any`, `?` for nullable. A member goes
    over the wire as its own JSON object, with its full id but no child
    arrays.
18. A listed function sharing a name with anything built in (`l`, a pseudo,
    a kind, a text conversion) or another plugin's function is a build
    error.
19. The cache lives as long as its plugin process: one run, or the whole of
    `--watch`. A changed `define plugin` restarts that plugin and clears its
    cache; changes to the plugin's own code need a restart of bake.
20. No converters: bake reads and writes JSON only; converting is a pipeline
    step outside bake. Localization is the `locale` export: a sorted JSON
    array of every key `l(…)` hit in the run. Bake reads no translations.
21. The corpus tests plugins with a Crystal test plugin built next to `bake`
    (fixed functions, one failing on purpose); the runner puts `cli/bin/` on
    `PATH`. A plugin starts in its sheet's folder; a `run` program with a `/`
    is relative to it, a bare name is found on `PATH`.
22. Values take JSON arrays and objects, strict JSON. A `{` or `[` right
    after `:` opens one; a `{` after a value or a bare `add` opens a block.
    Prop types gain `array` and `object` (with `?`).
23. Wrappers. NuGet: the binary in `runtimes/<rid>/native` behind a dotnet
    tool `bake`, the reflection dump (`model.json`, `model.schema.json`,
    maybe `annotations.bake`). npm: the binary via per-platform
    `optionalDependencies` behind a `bake` bin, the Vue dump
    (`components.bake` or `.json`, cached per file), the plugin helper. Each
    passes its package folders as `--lib`. Open, not soon: an MSBuild target
    running bake on build; a Vite plugin or watch.
24. A dump is a subcommand of the wrapper's `bake`, named for what it writes:
    `dotnet bake dump-model`, `npx bake dump-components`. Everything else
    goes to the native binary, which has no subcommands.
25. Open, decided with the Vue dump: how `.vue` marks typed and list slots
    (proposal: a JSDoc tag in `defineSlots`, `/** @bake slots(column) */`,
    if vue-component-meta passes slot tags; untagged is `slot?`), emits from
    `defineEmits`, nesting by folder (`Button/Dialog.vue` = `button--dialog`).
26. No generic attributes: `ComponentGenerator<…>` goes away once bake ships,
    so that open question leaves the spec. How the .NET dump maps attributes
    stays open until the dump.
27. No `url(…)`. Packages come through npm or NuGet; bake gets search paths
    from `--lib <dir>` (repeatable) and `BAKE_LIB` (split like `PATH`),
    arguments searched first; never from `config`. A path not starting with
    `.` or `/` is looked up there (`import "@acme/bake-theme/**"`). Bake knows
    only folders; each wrapper passes its package folders (23).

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
  2. nullable annotation props (`path: string?`) fail to parse (work order 3)
  3. "unknown annotation 'entityy'" has no "did you mean" hint
  4. a `#name` that matches no member is silent; warn
  5. `--why-not` lists only adding rules, so a later removal never shows; point
     to `--why` there
  6. plain `--why-not` can't tell which path of a list a line is about
  7. "nothing matches …" isn't in `docs/cli.md`
  8. the EBNF header's `add:button { ... }` example contradicts `block-decl`
  9. which components and slots are built in (`page-title`, `button`, page's
     `::title`) is unsaid
  10. whether a bare name is a legal prop value (`title: x`)
  11. what `!global max` and `!global absolutemax` resolve to
  12. "query page" can't be expressed without a `plural()` (work order 5)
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
  `make bench` parses at about 4 µs per rule, linear; baking and emitting join
  it as they grow
- [ ] Incremental evaluation: a node whose member, reaching rules and owners'
  results are unchanged reuses its result and skips its subtree

## Tooling (next)

What's built is in [docs/cli.md](docs/cli.md); this is what isn't.

**For agents:** `--json` everywhere with meaningful exit codes; `--query
<selector>`; `--lint` (unmatched rules, always-losing declarations, `!override`
overuse); a diff between two rule sets; comment reasons in every message.

**Decided.**

- Day one still missing: `--json`.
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
- [ ] Canonical GitHub repo in [.agents/specific.md](.agents/specific.md)
- [ ] CI runs on every push to `main` and on pull requests (the first waits):
  confirm the kcov install, the report path and that coverage clears
  `MIN_COVERAGE` (85, unmeasured); windows joins with the first release
- [ ] `--query`, `--lint`, rule-set diff
- [ ] `--watch`: rerun on any sheet or model change; plugins stay warm
- [ ] `packages/dotnet/` and `packages/npm/`: wrappers, dumps and the Node
  plugin helper (redesign 23–26)
- [ ] Wireframe, inspector panel, language server

## Outside this repo

- [ ] `setup-claudedev-sandbox.sh` (`cihandeniz/config-files`) never makes
  top-level files group-writable, and its check only looks at folders
