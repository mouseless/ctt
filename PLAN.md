# Plan

Prototyping stage: no PRs yet, work comes from here.

## Next

- [ ] Decide the JSON shape of the input model (`model.json`) and record it in
  [.agents/specific.md](.agents/specific.md)
- [ ] Decide the JSON shape of the emitted files (`.page.json`, and the opt-in
  `model.baked.json`, `slots.baked.json`, `trace.json`) and record it in
  [.agents/specific.md](.agents/specific.md)
- [ ] First fixture group (`00-basics`) and the minimal implementation behind it
- [ ] Hand-written tokenizer and recursive-descent parser following
  [docs/bake.ebnf](docs/bake.ebnf), grown fixture by fixture; syntax errors
  carry file, line and column for `error` fixtures
- [ ] Trace from day one: every run records, per rule and node, whether it hit
  or the first selector part that failed, and per declaration whether it won or
  lost and to which rule, with file:line, order and the rule's comment reason.
  `--why` and `--why-not` only print this trace, so they can never disagree with
  the run. See Tooling (draft) below
- [ ] `Bakefile.yml` defaults in the CLI, so a bare `bake` runs a project; the
  corpus runner then runs a case that has one as a bare `bake` in its folder
- [ ] `why` transcripts in the corpus runner: each `$ bake --why …` /
  `$ bake --why-not …` line runs against the case's rules and model, and its
  plain output must match the lines below it
- [ ] Decide the remaining tooling questions below, then move the settled design
  into its own doc

## Tooling (draft)

The debugging story of CSS, aimed at agents first: text in, text out, nothing
running. Adapted from the earlier CRS tooling draft (`crs inspect`, `query`,
`lint`, `diff`).

**A run.** Rules come from many sheets, the model from one JSON file, and the
output is many files.

```text
bake <rules>... --model <model.json> [--out <dir>] [--emit model,slots,trace]
```

- `<rules>` are `.bake` files, folders (every `.bake` below them) or quoted
  globs (`'rules/**/*.bake'`).
- Files are written to `.baked/` where `bake` is run, or to `--out`.
- By default only one `.page.json` per page is emitted. `--emit` opts into
  `model.baked.json` (the model with annotations and relations applied),
  `slots.baked.json` (the slots) and `trace.json` (the full why / why-not
  trace).
- Sheets are read in path order. When two rules tie on order, the later path
  wins, then the later line, like CSS stylesheets in link order: the result
  never depends on how the paths were passed.

**Defaults.** A `Bakefile.yml` holds a project's defaults, so a bare `bake` just
works, the way `make` reads a `Makefile` and `task` a `Taskfile.yml`; arguments
on the command line override it. `bake` finds it by walking up from the current
directory, as git does, and its paths are relative to the file itself.

It is YAML for now, which needs no grammar change and which Crystal parses out
of the box; the extension gets it highlighting and schema support in editors. If
it ever moves to bake's own syntax (a `bake { … }` block, in the `Rakefile` /
`justfile` tradition), it drops the extension and becomes `Bakefile`.

```yaml
rules:
  - rules/
model: obj/model.json
out: out/
emit: [model]
```

**why / why-not.** Flags on a run, not commands: `--why <selector>` and
`--why-not <selector>`, repeatable. A run with either only answers the question:
it writes no files. The target is named with a selector, so a question is asked
in the sheet's own language. `--why` shows, for every node the selector matches,
each value's history the way browser devtools show CSS: the winner first, then
every value it overrode, struck through, each with file:line, selector, order
and the rule's comment reason. A `!default` that didn't apply shows as struck
too, with why. `--why-not` lists the rules that didn't hit those nodes, each
with the exact part that failed and what the member actually has.

Output is ASCII only. On a terminal, strikethrough and dimming are ANSI escape
codes, which are ASCII too; some terminals ignore strikethrough and only dim.
Plain output (piped, `--no-color`, and what `why` fixtures pin) writes
strikethrough as `~~…~~`, which still reads as struck in any markdown viewer and
stays greppable.

```text
$ bake rules/ --model model.json --why 'button:method#delete'
button <- method Customer.Delete
  placed by rules/base.bake:30  ::actions(:method.updater)   "updaters show up as title actions"
  variant
    "primary"          rules/theme.bake:118  ::actions button             !theme.max
    ~~"danger"~~       rules/base.bake:42    :method.dangerous            !theme
    ~~"text"~~         rules/base.bake:12    data-table::actions button   !10
  label
    "Delete"           rules/base.bake:31    ::actions(:method.updater)   !theme
    ~~"Remove"~~       rules/base.bake:70    button:method.updater        !default (skipped: already set)

$ bake rules/ --model model.json --why-not 'button:method#archive'
rules/base.bake:30  ::actions(:method.updater)   x .updater -- Archive has: entity-command
rules/base.bake:51  page.query ::title ...       x page.query -- page Orders is not a query
```

**For a good agentic experience:**

1. `--json` on every output, with a stable schema and meaningful exit codes
2. Deterministic output: sorted, no timestamps, diffable between runs
3. One diagnostic format, `file:line:col: severity: message`, with a hint where
   one exists (`unknown component data-tabel; did you mean data-table?`)
4. `--query <selector>`: what a selector matches, before writing the rule
5. `--lint`: rules that match nothing, declarations that always lose,
   `!override` overuse
6. A diff of what a sheet change does to the output, same model, two rule sets
7. Comment reasons surface everywhere: why, why-not, lint and errors

Human-facing tooling (watch, wireframe, inspector panel, language server) waits
until this is in place.

**Open questions,** with the current leaning:

- Day-one scope: `--why`, `--why-not`, `--json`, the diagnostic format and
  `Bakefile.yml`; `--query`, `--lint` and the diff after

## Later

- [ ] Crystal style rules in [.agents/generic.md](.agents/generic.md), as they
  get decided
- [ ] Decide the canonical GitHub repo and add it to
  [.agents/specific.md](.agents/specific.md)
- [ ] CI workflow (guillemets' is .NET-specific)
- [ ] Coverage: Crystal has no built-in tool; `kcov` is the usual route
- [ ] `--query`, `--lint`, the rule-set diff
- [ ] Human-facing tooling: watch, wireframe, inspector panel, language server

## Outside this repo

- [ ] `setup-claudedev-sandbox.sh` in `cihandeniz/config-files` never makes
  top-level files group-writable (its `chmod -R g+rwX` only runs on
  directories), and `worktree_perms_ok` only checks directories, so a re-run
  doesn't notice either
