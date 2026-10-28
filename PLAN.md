# Plan

Prototyping; no PRs yet.

**Strategy.** The spec isn't finished; that's known.

1. **Prototype all four targets** (`annotations`, `relations`, `slots`,
   `components`) with only what the spec settles, enough for the AI benchmark.
2. **The heavy probe:** an agent generates real Vue pages for a fixed backend
   API, once with bake and once without; its result steers what's next.
3. **Finish the spec** from baked's real C# conventions, settling the spec gaps.
4. **Implement the rest.**

Every eval run adds its agent's spec gaps to the list below.

**First:** CI's coverage didn't run on the first push to `main`; find out
why (the kcov install, the spec binary under kcov, or the report path) and fix
it.

**Pick up here:** phase 1, `relations`: fixtures (`define relation`, roles,
opposites, `relations { … }`, `:relation(…)`), then code, then grow `sample/`.
Then `slots`, then `components`, then the heavy probe.

## Next

- [ ] The rule index and evaluation order per run, in the first version but
  only once a target needs it (every annotation indexed, live during add
  phases, frozen for edits and the UI run); before the metamodel
- [ ] Targets, in order, each with fixtures and its output shape recorded in
  [.agents/specific.md](.agents/specific.md):
  1. `relations`, into `model.baked.json`
  2. `slots`, into `slots.baked.json`
  3. `components` and pages, one `.page.json` per page
- [ ] Spec gaps, settled in phase 2 in [docs/specs.md](docs/specs.md). From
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
  2. nullable annotation props (`path: string?`) fail to parse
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
  12. "query page" can't be expressed without a registered `plural()`
- [ ] `:is()` in full (the probe's agent used it with orders)
- [ ] `!default`, with the first edits: parsed, says "not supported yet"
- [ ] Parser: grows fixture by fixture per [docs/bake.ebnf](docs/bake.ebnf);
  unsupported syntax says "not supported yet"
- [ ] Trace: per rule and node, hit or the first failing part; per declaration,
  won or lost to which rule, with file:line, order and reason. Annotations done
- [ ] Per-mode `config` values
- [ ] Model from several files (list or glob), merged by type name
- [ ] Text conversions: `.kebab()`, `.snake()`, `.constant()`, `.camel()`,
  `.pascal()`, `.title()`, `.sentence()`, `.upper()`, `.lower()` (specified)
- [ ] Localization: `locales` in `config`, a file or folder, one JSON per
  language; each `l(…)` hit emits its key and writes it, with each language's
  text, to one output locale file per language
- [ ] Performance: any run under 100 ms on the reference machine (i9-11900H, 8
  cores / 16 threads, 32 GB) for a mid-size project (size to pin down).
  `make bench` parses at about 4 µs per rule, linear; baking and emitting join
  it as they grow
- [ ] Incremental evaluation: a node whose member, reaching rules and owners'
  results are unchanged reuses its result and skips its subtree
- [ ] Converters: a per-file command for inputs and outputs (see Tooling)
- [ ] `emit: definitions`: `annotations.json`, `relations.json`,
  `components.json`

## Tooling (next)

What's built is in [docs/cli.md](docs/cli.md); this is what isn't.

**Converters (draft).** A command run once per file, on each input before
reading and each output before writing; named on `import` or in `config`,
syntax open. It reads stdin and writes stdout; `BAKE_FILE` holds the source
path for diagnostics. A failing command stops the run.

**For agents:** `--json` everywhere with meaningful exit codes; `--query
<selector>`; `--lint` (unmatched rules, always-losing declarations, `!override`
overuse); a diff between two rule sets; comment reasons in every message.

**Decided.**

- Day one still missing: `--json`.
- Locale files are JSON only; other formats via converters. A missing key warns
  and writes the key as its value; prod can fail. `--why` on a localized value
  shows every language's text.
- `l(…)` for computed keys, `l"…"` for `l("…")`; `$` is only the run context.
- Converted output names use `{name}`: `"{name}.page.kdl"`.
- Definitions: `annotations.json`, `relations.json`, `components.json`. Slots
  belong to components, so no `slots.json`; `slots.baked.json` is a run result.
- Any `config` setting can be per mode (syntax open); every warning (missing
  translation, required slot with no component, a layer placed after nothing)
  is an error in `--mode prod`.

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
- [ ] Undecided: the metamodel in sheets (kinds, ownership, references; other
  JSON passes through)
- [ ] CI runs on every push to `main` and on pull requests (the first waits):
  confirm the kcov install, the report path and that coverage clears
  `MIN_COVERAGE` (85, unmeasured); windows joins with the first release
- [ ] `--query`, `--lint`, rule-set diff
- [ ] `--watch`: rerun on any sheet or model change
- [ ] `packages/dotnet/` and `packages/npm/`: wrappers shipping `cli/`'s binary
- [ ] Wireframe, inspector panel, language server

## Outside this repo

- [ ] `setup-claudedev-sandbox.sh` (`cihandeniz/config-files`) never makes
  top-level files group-writable, and its check only looks at folders
