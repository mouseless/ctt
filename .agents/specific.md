# bake

Project conventions; general ones are in [.agents/generic.md](generic.md).

## Project

bake: Baked Rule Sheets (`.bake`), a CSS-like language compiled at build time
into a code generator's conventions, replacing C# conventions. This repo holds
the spec and the one implementation, in Crystal: sheets plus a JSON model in,
JSON out; it never loads C#.

Docs, each owning one kind of fact, in precedence order:

- [docs/language/](../docs/language/README.md): behaviour, over this file, one
  file per topic.
- [docs/bake.ebnf](../docs/bake.ebnf): syntax, in W3C EBNF (railroad tools read
  it). Syntax changes edit it first; it and `language/` never restate each
  other.
- [docs/symbols.md](../docs/symbols.md): the tokenizer's symbols.
- [docs/cli.md](../docs/cli.md): the command line and its output.
- [docs/architecture.md](../docs/architecture.md): how it's built.

Settle a spec ambiguity in its owning doc with the code change; don't patch
around it.

Naming a language construct: CSS's word if CSS has one, else JavaScript's,
kebab-cased; bake invents only what neither has (the user's rule, in
[docs/language/README.md](../docs/language/README.md)). Check this before
proposing any new function, filter or keyword.

Each `docs/language/` file starts with what of it isn't built yet, and that
changes with the code: building a construct takes it off; anything unbuilt says
"not supported yet" when a sheet uses it.

`docs/language/README.md` is the index readers start from: a topic table,
grouped, saying when to read each file, so an agent reads only what its task
needs. A new topic gets its own file and a row there; keep each file whole on
its own, and link instead of repeating another topic. `docs/cli.md` owns what
the command prints (inspect output, order names), the language files what sheets
mean.

**Cold start:** [PLAN.md](../PLAN.md), then
[docs/architecture.md](../docs/architecture.md). The repo is
`github.com/cihandeniz/bake`, private; no PRs yet.

## Stack

Crystal 1.22, no dependencies. `cli/` is a self-contained shard: `src/bake.cr`
the library, `src/bake/` its types (one folder and namespace per concern, with
`CLI`, `Project`, `Position` and `Error` at the root), `src/cli.cr` the binary,
`spec/` the tests, `bench/` the benchmark. `specs/` at the root is the
language's contract. The root `Makefile` runs everything.

### The `/specs` corpus

The acceptance contract. Don't edit a fixture to pass; fix a wrong one
deliberately and say why. If a fixture needs disproportionate code, check
whether its sheet is awkward first.

Each case is a folder, run as a bare `bake` in it, like a real project:

```text
specs/model.schema.json      the C#-shaped metamodel most cases share
specs/layers.bake            the tiers and levels the order cases share
specs/00-basics/001-plain-page/
  main.bake                  the entry sheet; defines the model, metamodel
  model.json                 the model it defines
  export.yml                 what the run exports, by export name
  inspect.yml                optional; inspect commands and their answers
  warnings.yml               optional; the run's warnings, as diagnostics

specs/00-basics/901-unclosed-rule/
  main.bake
  error.yml                  the expected error, as a diagnostic
```

- Cases hold data, never layout, so a change to how bake prints touches only
  `10-output` ([docs/cli.md](../docs/cli.md#json) has the JSON shape).
- Expectations are YAML (`.yml`, as `shard.yml`), read as the JSON values they
  hold. A case has `export.yml` or `error.yml`, not both. `export.yml` holds
  what the run exports, by export name (`model`, later `pages`, `locale`),
  compared with its in-memory result whatever paths the sheet's `export` names;
  so a case needs no `export` block, and writing files has its own CLI specs.
  Exports are `exact` today.
- Shared files sit at the corpus root, reached with `../../`: the metamodel
  through `define metamodel { src: "../../model.schema.json"; }`, sheets
  through `import "../../layers";`. A CLI spec copying a case copies them
  along (`SHARED_FILES`). Cases in `08-model` use their own, unrelated
  metamodels, so nothing about the C# shape gets hard-coded.
- `inspect.yml` is a list of entries: a `command` (`bake inspect annotations
  'type::entity' --misses`, as a `$` line writes it) and the `expected` answer,
  a list of one. The runner splits the command as a shell would and asks the
  library, not the CLI. `warnings.yml` and `error.yml` hold the `expected`
  diagnostics.
- `expected` is a subset, unless the file or entry says `match: exact`,
  recursively: a key left out isn't checked, and an array's expected items each
  match an actual one, in order, each used once; `[]` means empty. A case keeps
  what it's about: every answer its `member`s, names, `standing`, `action`,
  `result`, a non-null `value`, `rule.line` and a miss's `expected`, plus
  `rules` where there are no misses. Orders only in `07-orders`, `rule.file` in
  `06-import`, `paths` and `selectors` in `004-selector-list`, `reason` in
  `001-add-annotation`, `kind` in `08-model`. A diagnostic leaves out `hint`:
  next steps are the command line's wording, covered by `10-output` and the CLI
  specs.
- `10-output` is the layout: text transcripts covering each element once, and an
  `inspect.yml` with every answer field, matched `exact`, no `export.yml`.
  `inspect.txt` holds `$ bake inspect <target> '<selector>' [<property>] [--id]
  [--misses]` lines, each followed by its plain output (ASCII, no colour,
  strikethrough as `X … X`); `warnings.txt` and `error.txt` the plain text. Each
  has a `.styled.txt` twin holding the same text in markup (`[red
  bold]error:[/]`, `[[` for a literal `[`, `link` for a location's hyperlink),
  rendered to ANSI.
- Data is compared as values (key order ignored, array order not); text line by
  line.
- Groups, in teaching order: `00-basics`, `01-annotations`, `02-relations`,
  `03-slots`, `04-nodes`, `05-config`, `06-import`, `07-orders`,
  `08-model`, `09-export`, `10-output`. `00-basics` introduces a plain import,
  so any case can share sheets; `06-import` covers the details. A fixture MUST
  NOT use syntax no earlier group introduced; a case needing a later feature
  moves to that group. New groups take the next free number; gaps stay. Refer to
  fixtures by name. Errors live with the feature they break, `9xx-` prefixed.

**Sheet style**, in fixtures, the sample and the docs' examples: a block with
more than one declaration puts each on its own line, as CSS does; a block with
one stays on one line (`entity { target: type; }`). Every setting and
declaration ends with `;`, the last one too, unless it ends with `}`, where none
follows. Lists are comma-separated. A comment gets a blank line before it,
unless it follows a `{`, a blank line or another comment; a rule's reason stays
right above its rule.

Shapes still to come (relations, pages) are recorded here as fixtures need
them.

## Working on this repo

- Every error comes through a macro of `ErrorMacros` (`error.cr`), which each
  `errors.cr` includes, as C# `using static` would: `sheet_error Name, params…,
  message: "…"` takes a position first, `located_error` a position or a file,
  `plain_error Name, Base, …` none. `message:` is any expression of the params;
  `hint:` and a `do … end` body (a constant, a helper) are optional. Only the
  bases, `SheetError` and `ModelError`, are classes.
- The library never names a command or an option: a diagnostic says what
  happened, and its next step is data (`Diagnostics::NextStep`) that
  `Output::NextStepText` words for the command line.
- `cli/spec/cli/` covers the command line only, a file per command (`run`,
  `inspect`, `check`) and one per shared concern (`arguments`, `format`,
  `agent`, `search_paths`, `functions`, `diagnostics`): arguments, commands,
  options, exit codes, streams, files written, environment variables, and the
  envelope it wraps output in (the JSON document, styling). What an answer or an
  export holds belongs to the corpus, never to a CLI spec.
- `make test` runs the suite, one spec per case, named by its path.
  `IGNORED_FIXTURES` in `cli/spec/fixtures_spec.cr` marks cases pending; remove
  a name once it's green. Work group by group, simplest first; confirm
  `make test` turns exactly that group green.
- `make run` rebuilds `cli/bin/bake` if needed and runs it once in `sample/`: on
  a terminal, a menu (`bake`, `check`, then `inspect` and `error`, each with a
  submenu; `MENU` in the `Makefile`), styled or plain; otherwise `make run
  SHOW=inspect COLOR=never ARGS=…` (any name in `SHOWS`), or a plain bake. Grow
  the sample with every feature.
- One-off Crystal scripts (generating fixtures, say) go in `cli/` as
  `require "./src/bake"`, run with `crystal run`, then get deleted; from the
  scratch folder the compiler can't require the repo's files.
- Under an agent (`CLAUDECODE` and the like), bake prints YAML by itself: run
  it with `BAKE_AGENT=0` to see what people see. The spec helper clears those
  variables, and `make run` sets `BAKE_AGENT=0`.
- `README.md` shows a small sample and its real output; rerun it when that
  output changes.
- `.github/workflows/regular-checks.yml`, on pushes and pull requests to
  `main`: Build (format check, release build), Test (the specs as one binary
  under kcov) and Coverage (job summary with each file's missed lines; fails
  below `MIN_COVERAGE`, 95). The Test job finds every `*_spec.cr`, subfolders
  included; a spec glob that misses one drops it silently.
- `evals/` holds AI evaluations of bake from its docs alone; each `README.md`
  says how to run and score it and keeps a table of runs. Every run adds its
  spec gaps to [PLAN.md](../PLAN.md).
- `evals/baked-coverage/` is baked's conventions as sheets, run by `make test`
  as one more case, `baked-coverage` (`BAKED_COVERAGE` in
  `cli/spec/fixtures_spec.cr`). Rules bake runs today are live and checked by
  its `export.yml`; the rest is commented out with `//`, saying what it waits
  for. Every live rule hits a member of its `model.json`, the user's rule: one
  that can't yet stays commented, or the slice grows by the playground members
  it names (from `../baked`). Until bake checks it ([PLAN.md](../PLAN.md), every
  rule is expected to hit), check by hand with a one-off script reopening
  `Baking::Program` to record each step's matched rule. Building a construct
  means uncommenting what now runs. The folder goes once `specs/` holds it all.
- `editors/nvim/` is a temporary Neovim syntax for the user to review, regex
  only: a keyword or symbol added to [docs/bake.ebnf](../docs/bake.ebnf) goes
  into `syntax/bake.vim` too. Check it headlessly with `nvim --headless
  --clean -n`, printing `synIDattr(synID(…))` per token, and
  `NVIM_LOG_FILE` in the scratch folder: in the sandbox nvim otherwise writes
  `nvim.log` into the repo.
- `make init` (alias `make fix-owners`) runs a setup script from
  `cihandeniz/config-files` with `sudo`, pinned by commit and SHA256; bump both
  together.

## Parking

See [.agents/generic.md](generic.md). Here: `make test`, `make format`,
[PLAN.md](../PLAN.md), [docs/architecture.md](../docs/architecture.md), this
file, and, when built behaviour a task can reach changed since its last run, a
run of the grammar probe (`evals/grammar-probe/README.md`): first bring its
setup up to date with the syntax, then give each task to a fresh agent as its
own turn, recording tokens, tool calls and time per task, and add its gaps to
[PLAN.md](../PLAN.md). When bake builds something a task can't reach, add it to
a task or rotate one, as E and B2 did. A parking without a run says why in
[PLAN.md](../PLAN.md).
