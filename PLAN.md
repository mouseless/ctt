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

**Pick up here:** work order step 1, what's left of the foundation.

## Work order

- [ ] 1. Foundation, what's left (the stages, `define model` and
  `define metamodel`, `export`, `--lib` and `--timings` are built):
  1. one body rule: `define annotation` and `define layer` still parse their
     own bodies; `setting-term` absorbs `member-def`'s forms
  2. speed by design: interned names and the rule index
     ([docs/architecture.md](docs/architecture.md))
  3. `x-ref` references and full ids, with the first filter or expression
     that reads one (likely step 2)
- [ ] 2. Annotation properties: declared, set, filtered (`[…]`,
  `:annotation(…)`), exported; today an annotation is only a name
- [ ] 3. `relations`: annotations with `of`, both ends written
- [ ] 4. Plugins: JSON-RPC, `describe`, cache, the Crystal test plugin
- [ ] 5. `slots`, `components`, the `pages` and `locale` exports, JSON values,
  `array` and `object` prop types
- [ ] 6. The heavy probe

## Packages (decided, not soon)

- NuGet: the binary in `runtimes/<rid>/native` behind a dotnet tool `bake`,
  with `bake dump-model`: assemblies → `model.json`, shipping
  `model.schema.json`, maybe an `annotations.bake` from attribute classes.
  How attributes map to annotations is settled with the dump; generic
  attributes aren't needed (`ComponentGenerator<…>` goes once bake ships).
- npm: the binary via per-platform `optionalDependencies` behind a `bake` bin,
  with `bake dump-components`: `.vue` → `components.bake` or `.json`, cached
  per file; and the plugin helper.
- Each wrapper passes its package folders as `--lib`; everything but its dump
  command goes to the native binary, which has no subcommands.
- Open: how `.vue` marks typed and list slots (proposal: a JSDoc tag in
  `defineSlots`, `/** @bake slots(column) */`, if vue-component-meta passes
  slot tags; untagged is `slot?`), emits from `defineEmits`, nesting by folder
  (`Button/Dialog.vue` = `button--dialog`); an MSBuild target running bake on
  build; a Vite plugin or watch.
- Undecided: an `annotations` definitions export (e.g. for code generation);
  no use case yet.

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
- [ ] CI on windows, with the first release
- [ ] `--query`, `--lint`, rule-set diff
- [ ] `--watch`: rerun on any sheet or model change; plugins stay warm
- [ ] `packages/dotnet/` and `packages/npm/`: wrappers, dumps and the Node
  plugin helper (see Packages)
- [ ] Wireframe, inspector panel, language server

## Outside this repo

- [ ] `setup-claudedev-sandbox.sh` (`cihandeniz/config-files`) never makes
  top-level files group-writable, and its check only looks at folders
