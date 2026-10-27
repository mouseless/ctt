# Plan

Prototyping stage: no PRs yet, work comes from here.

**Pick up here:** `relations`, the first of the targets below: a fixture group
first (`define relation`, roles and opposites, `relations { … }`), then the
code, then grow `sample/` with it. `make run` shows the sample, `make test` the
corpus.

## Next

- [x] Decide the JSON shape of the input model (`model.json`) and record it in
  [.agents/specific.md](.agents/specific.md): types, properties, methods,
  parameters, annotations by name; annotation properties still open
- [ ] Targets in this order, each with its fixture group and the JSON shape it
  emits recorded in [.agents/specific.md](.agents/specific.md):
  1. `relations`: `define relation`, roles and opposites, written into
     `model.baked.json`
  2. `slots`: which members fill which slots, in `slots.baked.json`
  3. `components` and pages: one `.page.json` per page
- [x] First fixture group (`00-basics`) and the minimal implementation behind
  it: `define annotation`, the `annotations` target, kind / name / annotation
  filters, ownership paths, `add` and `remove`, later sheet wins, three syntax
  and name errors
- [ ] Hand-written tokenizer and recursive-descent parser following
  [docs/bake.ebnf](docs/bake.ebnf), grown fixture by fixture; syntax errors
  carry file, line and column for `error` fixtures. Started: the `00-basics`
  subset parses, everything else reports "not supported yet"; one parser class
  per construct on a shared `TokenCursor`, as in guillemets
- [ ] Trace from day one (started: annotations are traced, `--why` and
  `--why-not` work for them; orders and other targets follow as they land):
  every run records, per rule and node, whether it hit or the first selector
  part that failed, and per declaration whether it won or lost and to which
  rule, with file:line, order and the rule's comment reason. `--why` and
  `--why-not` only print this trace, so they can never disagree with the run.
  See Tooling (draft) below
- [ ] Review the `--why` layout: member, then annotation, then history newest
  first with overridden entries struck as `~~…~~`. Seen in `make run`: a rule
  with a selector list shows the whole list; showing only the selector that
  matched would read better
- [ ] Dev and prod modes: `--mode`, and per-mode values for any `Bakefile.yml`
  setting. See Dev and prod below
- [ ] Model from several files: `model` and `--model` take a list or a glob,
  merged into one model by type name
- [ ] Text conversions, called with parentheses on a text value: `.kebab()`
  (`get-users`), `.snake()` (`get_users`), `.camel()` (`getUsers`), `.pascal()`
  (`GetUsers`), `.constant()` (`GET_USERS`), `.title()` (`Get Users`),
  `.sentence()` (`Get users`), `.upper()` and `.lower()`, as in
  `l($member.name.title())`. Decided and in [docs/specs.md](docs/specs.md); not
  implemented yet
- [ ] Localization from day one. Input: locale files in any number of languages
  (`--locales <file|folder>`, one file per language). Every `l(...)` a run hits
  evaluates to a key (`l($member.name)` on `GetUsers` is the key `GetUsers`),
  the emitted value is that key, and the key is looked up in every input
  language and written to one output locale file per language, holding exactly
  the keys the run used. See the localization questions below
- [ ] Performance goal: any run under 100 ms on the reference machine, an Intel
  Core i9-11900H (8 cores, 16 threads, up to 4.9 GHz) with 32 GB, for a mid-size
  project; the project size is to pin down. A benchmark lives in the repo from
  the first fixture group on, so every change is measured against it. Started:
  `make bench` times parsing, about 4 µs per rule and linear (1,000 rules in
  about 4 ms, 10,000 in about 42 ms); baking and emitting join it as they grow
- [ ] Incremental evaluation: memoize per node, so a node whose inputs (its
  member, the rules that can reach it, its owners' results) haven't changed
  reuses its previous result and its subtree is skipped. `--watch` and repeated
  runs depend on it
- [x] `Bakefile.yml` defaults in the CLI, so a bare `bake` runs a project; the
  corpus runner then runs a case that has one as a bare `bake` in its folder.
  `rules`, `model`, `out` and `emit` so far; converters and per-mode values next
- [ ] Converters: a command called per file, for any input (rules, model,
  locales) matched by a glob and for any output (pages, opt-in files) before it
  is written. See Converters (draft) below
- [ ] `--emit definitions`: everything the sheets declared, as
  `annotations.json`, `relations.json` and `components.json`, through the same
  output converters
- [x] `why` transcripts in the corpus runner: each `$ bake --why …` /
  `$ bake --why-not …` line runs against the case's rules and model, and its
  plain output must match the lines below it
- [ ] Move the settled tooling design below into its own doc, once the CLI's
  shape stops changing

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
- Every run ends with a summary on stderr
  (`baked 3 sheets into 1 file in 1.1 ms`), which says so when nothing was
  emitted. Stdout carries only data (`wrote …` lines, `--why` answers), so it
  stays deterministic.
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

**Converters (draft).** `bake` only reads `.bake` sheets and JSON, and only
writes JSON, but a project's files don't have to be either. `Bakefile.yml` can
name a command that `bake` calls once per file: on each input file before
reading it, and on each emitted file before writing it:

```yaml
rules:
  - rules/
  - from: rules/**/*.yml           # each match is converted to a sheet
    run: ./scripts/yml-to-bake
model:
  from: obj/model/**/*.yml         # converted, then merged into one model
  run: yq -o=json
locales:
  - locales/
emit: [model, definitions]
convert:
  page:                            # every .page.json goes through this
    run: ./scripts/page-to-kdl
    to: "{name}.page.kdl"
```

- A command reads the file on stdin and writes the converted content to stdout;
  the source path is in `BAKE_FILE`, so diagnostics and `--why` still point at
  the original file and line where a converter keeps lines.
- Inputs are converted per file and outputs per emitted file, so a converter
  never changes what a run means, only the files' format. A failing command
  stops the run with its stderr and the file it was converting.
- `definitions` emits what the sheets declared: `annotations.json`,
  `relations.json` and `components.json`; each goes through `convert` like any
  other output.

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

**Decided.**

- Day one: `--why`, `--why-not`, `--json`, the diagnostic format and
  `Bakefile.yml`; `--query`, `--lint` and the diff after.
- Locale files are JSON only (`en.json`, `tr.json`, key to text); any other
  format comes in through a converter.
- A key missing from an input language warns, naming the key and the language,
  and writes the key itself as the value so the output stays complete; prod mode
  can make it fail (see dev and prod below). `--lint` lists them all.
- `--why` on a localized value shows the key and its text in every language.
- The model can come from several files (`model` takes a list or a glob, each
  match converted on its own); a run always merges them into one model, by type
  name.
- Localized text: `l(...)` for a computed key (`l($member.name)`), and
  `l"Save changes"` as short for `l("Save changes")`. `$` stays for the run
  context only.
- Converted output is named with a `{name}` placeholder, the emitted file's name
  without extensions: `"{name}.page.kdl"`.
- Definitions are `annotations.json`, `relations.json` and `components.json`;
  slots are part of the components that declare them, so there is no separate
  `slots.json`. `slots.baked.json` stays: it is a run's result, which members
  fill which slots.

**Dev and prod.** A run has a mode, `--mode dev` (the default) or `--mode prod`.
Dev warns where prod fails: a missing translation, a required slot with no
component. Any `Bakefile.yml` setting can take one value, or a value per mode:

```yaml
missing-translation: { dev: warn, prod: fail }
```

## Later

- [ ] Crystal style rules in [.agents/generic.md](.agents/generic.md), as they
  get decided
- [ ] Decide the canonical GitHub repo and add it to
  [.agents/specific.md](.agents/specific.md)
- [ ] CI workflow (guillemets' is .NET-specific)
- [ ] Coverage: Crystal has no built-in tool; `kcov` is the usual route
- [ ] `--query`, `--lint`, the rule-set diff
- [ ] `--watch`: rerun on any change to a sheet, the model or `Bakefile.yml`
- [ ] Distribution: a `dotnet tool` in `packages/dotnet/` and an npm package in
  `packages/npm/`, both thin wrappers that ship and call the `bake` binary from
  `cli/` for the user's platform
- [ ] Human-facing tooling: wireframe, inspector panel, language server

## Outside this repo

- [ ] `setup-claudedev-sandbox.sh` in `cihandeniz/config-files` never makes
  top-level files group-writable (its `chmod -R g+rwX` only runs on
  directories), and `worktree_perms_ok` only checks directories, so a re-run
  doesn't notice either
