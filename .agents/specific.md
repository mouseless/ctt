# ctt

Project conventions; general ones are in [.agents/generic.md](generic.md),
Crystal's in [.agents/crystal.md](crystal.md).

## Project

CTT: Cascading Tree Transformer (`ctts` sheets, `cttl` language, `cttt` tool).
Sheets and a JSON source tree in, JSON out. The repo holds the spec and the one
implementation, in Crystal. It's `github.com/mouseless/ctt`. Cold start adds
[docs/architecture.md](../docs/architecture.md) after PLAN.

Docs, in precedence order:

- [lang/](../lang/README.md): behaviour, a page per concept.
- [lang/cttl.ebnf.md](../lang/cttl.ebnf.md): syntax, edited first, in W3C EBNF:
  one mermaid `railroad-ebnf-beta` block, a comment heading each section, tokens
  last, a character class as a quoted name (`"a-z"`), an optional part as
  `[ ... ]`, never a postfix `?`. The ASCII railroads in the pages are drawn
  from it and change with it, in one edit.
- [docs/tool.md](../docs/tool.md), [docs/inspect.md](../docs/inspect.md),
  [docs/utils.md](../docs/utils.md): the command line, answers, utilities.
- [lang/agents/](../lang/agents/) and [docs/agents/](../docs/agents/): agent
  versions, changed with their human docs. A gap in them, where the human docs
  already settle the point, is fixed directly, never asked.
- [docs/architecture.md](../docs/architecture.md) and
  [docs/speed.md](../docs/speed.md).

**Never edit the spec in bulk or on your own:** make the one edit asked for,
where it was asked, no rewording or moving around it; a second change it needs
is asked first; anything else noticed goes to PLAN. A spec ambiguity is settled
in its owning doc with the code change, never patched around.

A railroad, one per keyword, sits in its concept's page before the samples it
explains; a railroad of its own is a grammar rule of its own, named alike. It
starts at its first token, or `──` on a branch, and ends `──▶`; its first line
is `<nonterminal> =`, other nonterminals in angle brackets, keywords bare, what
the writer fills in uppercase (`NAME`); corners round (`╭ ╮ ╰ ╯`). Only a loop
has arrows, `▲` where it climbs back, `▼` where it leaves. A nonterminal defined
elsewhere is linked in a `| Nonterminal | Defined in |` table right below.

Docs prose says "the language" and "the run", never "cttt"; "ID" and "ref ID".
A construct takes CSS's word, else JavaScript's, kebab-cased, checked before
proposing one; tree counterparts are `pseudo-node`, `pseudo-extension`,
`subtype selector`, each in [selector.md](../lang/selector.md)'s table of
departures. Where a word alone is ambiguous, say "node type" or "data type".

[lang/README.md](../lang/README.md)'s Key Concepts has a bullet per page in
reading order, and `cttt help`'s topics (`tool/cli/src/ctt/help.cr`) keep it: a
new concept gets its page, its bullet and its topic.

Pages: each stands alone, ends with `**Related:**`. Paragraphs under 5 lines, a
sample for every rule, ASCII diagrams, alerts for what must not be missed,
sheets fenced ```` ```css ````, tables fit 80 columns, no bold lead-in on a
paragraph or a bullet: a heading, a table or a sample instead. A function's page
reads as MDN's: Syntax, Parameters, Return value, Errors, Description, Examples.
[errors.md](../lang/errors.md) has a section per code, sorted, one sample each:
faulty code, messages, fix.

A link sits on the word it explains, never after it. In a transcript, each `$`
line is followed by an empty line, then its output. A table fits 80 columns as
`cttt help` prints it; a row too wide continues on the rows below, its other
cells empty, never breaking a code span or a link.

[schema.md](../lang/schema.md), [attribute.md](../lang/attribute.md),
[extension.md](../lang/extension.md) and
[cross-link.md](../lang/cross-link.md) give a section per type: its railroad,
its schema sample, its JSON Schema in a collapsed `<details>` right below, what
rules give it, an `### Example`. [function.md](../lang/function.md) is the table
of contents of `lang/functions/`, a page per function headed in backticks;
`lang/selectors/` holds a page per pseudo-extension and combinator, and `id.md`,
a shorthand's rules on its long form's page (`.x` on `attr.md`). A page
departing from what CSS or JavaScript does ends its Description with a
`> [!NOTE]` saying how. A rule a group of functions shares stays in the group's
opening in function.md.

An error's section in errors.md runs: when it occurs, the faulty code, the
messages pointing at the faulty token (`main.ctts:1:8: error: ...
[unknown-attribute]`), the fix. A doc naming an error links its section. A new
case melts into that sample, a line in each part; one that can't goes to the
user, never a sample of its own.

What waits for a later release isn't "not built": the pages drop it, and the
build fails it with an error saying what to write instead.

A message quotes every name from the sheet or tree; a node type stays bare; the
root is `cttl`: `type 'Order' is missing 'path'`.

A doc gets an agent version, in an `agents/` folder beside it, where agents need
other content: YAML instead of text, essentials, no visuals, sheets fenced
```` ```cttl ````. The human doc carries nothing only agents use.
[lang/agents/language.md](../lang/agents/language.md) is the spec's short form,
its own syntax summary in place of the EBNF. `tool/cli/spec/agent_docs_spec.cr`
runs each agent doc's ```` ```cttl ```` blocks as one sheet, failing on any
diagnostic. Under an agent, `cttt help` refuses a topic with no agent version.

Words, in docs, output and code: a rule gives an attribute a value; a map rule
fills a target attribute with source nodes; "set" is only for a setting, a
custom attribute or an environment variable.

## Stack

`lang/` the language, `tool/` the shards, `docs/` the tool's docs, `.theme/` the
docs site, `misc/` the rest. Crystal 1.22, no dependencies. `tool/` ties the
shards and holds no code: `shard.yml` (the version, the `cttt` target),
`cttt.cr`, `shard.override.yml`. A shard per stage, `parse/`, `prepare/`,
`run/`, `write/`, `cli/`, each naming the one below by `path:`; a lower one
never names a later one, and reaches up through a module or abstract defs the
later one implements (`Diagnostics::NextStep`). `parse/`, `prepare/` and `run/`
each run the corpus as far as their stage goes, in `spec/corpus_spec.cr`.

Utilities in `utils/` (`ctt_wording`) know nothing of the language. A change to
a utility's function runs `make bench-utils` before and after, the function and
its callers timed; time that grew is explained, the run recorded in
[speed.md](../docs/speed.md). `plural` and `singular` are ported from Humanizer
3.0.10; updating means dumping `Vocabularies.Default` into `vocabulary.cr`,
porting `Pluralize`, `Singularize` and `ApplyRules`, diffing both over
`/usr/share/dict/words` (every difference a departure the unit specs hold), and
bumping the version in `NOTICE` and [utils.md](../docs/utils.md).

Each bench times one shape; a performance fix adds the shape it fixed
(`change_bench.cr`). A bench is a module of its own with a `run`, listed in
`bench/benches.cr`. Specs and benches remove every temporary folder they make.
Run tables, the grammar probe's and speed.md's, read newest first.

A member lives in the lowest stage using it; later stages reopen the type.
`cttt help` compiles `docs/` and `lang/` in, so a docs change needs
`make build`.

### The corpus, `lang/specs/`

The language's acceptance contract. Never edit a fixture to pass.

- A failing case is fixed one at a time, the pages read first: the fix and its
  why, from the pages, never "to make it pass". A line breaking the pages gets
  the valid form that keeps its intent; no line is dropped to go green. A
  fixture needing disproportionate code: check whether its sheet is awkward.
- A bulk's specs step stops twice: the pages first, reviewed, then the corpus,
  reviewed, and only then code.

- A case is a folder with `main.ctts` and `tree.yml` or `error.yml`; optional
  `inspect.yml` and `warnings.yml`. Shared schemas at the root, reached by
  `../../`, literal: `parents: parent*` with `flag` and `children: child*`; the
  target's `outers: outer*` with `flag` and `inners: inner*`. No node type is
  named `node`.
- Cases hold data, never layout; layout is `98-output`'s alone. `tree.yml` is
  the in-memory result, so a case needs no `@export`. Its `files:` is what the
  case's `@export`s write, made in memory: each file's JSON keyed by its path in
  out-dir.
- A case writes what it can in place: `@source tree { ... }`, and from
  `02-schema/001-schema-block` on, its schema as a `@source schema` block; a
  file stays where it's what the case checks, named for what it holds
  (`source.json`, `target.schema.json`; `sources/`, `sheets/`).
- `main.ctts` opens with `/* CASE: ... */`, at most 10 words. Side notes go
  beside the line they're about, never above, as a comment above a rule is its
  reason. Names are literal (`parent`, `child`, `Truthy`), not a domain; a case
  naming real things uses reflection on the source (`class`, `method`) and UI on
  the target (`page`, `component`).
- `inspect.yml` only when what the case checks doesn't show in the tree: who
  gave a value, a selector written out, a history, misses or reasons. Its
  `command` is split as a shell would and asked of the library.
- A new check melts into the case about its concept, the CASE line widened to
  mean it; a new case only when none is. A target or map twin melts in too; a
  case without one says why in a NOTE below its CASE line, a blank line between.
- A target twin writes the case's schema and tree again for the target, its
  nodes keeping the source's IDs. A map twin builds the target's nodes into a
  root list of their own, `:root { built: select(parent); }`, then fills a list
  named after the attribute, `found-by: hit*`, with every node the selector hit.
  A map rule's own behaviour goes to `11-target`, never into a twin.
- A syntax-only error, or a case where one code serves every rule kind, isn't
  repeated per tree or kind: its lines roll among `@source`, `@map` and
  `@target` (`12-import/908-import-errors`), checked in the code first.
- Groups follow [lang/README.md](../lang/README.md)'s Key Concepts. Errors are
  `9xx`; a stage with errors hides the later ones, so each stage gets its case.
  Combination and use-case groups come next, real names kept; `97-regression`
  and `98-output` (layout) come last.
- A fixture uses no syntax a later group introduces; before `04-extension`, no
  mark. A group of several parts numbers each by hundreds, in its page's section
  order, its errors by tens of `9xx`. Errors one run reports together share a
  case.
- `98-output` holds `inspect.txt`, `warnings.txt` and `error.txt` transcripts,
  plain, each with a `.styled.txt` markup twin (`[red bold]error:[/]`), and an
  `inspect.yml` with every answer field, `exact`. A map or target transcript
  sits beside the source's; a case of its own from `015`.
- `10-function` and `08-selector` give each function or selector a band of ten,
  in its overview page's table order: `append` 100 to `without` 550, `id` 110 to
  `scope` 290. Spanning cases sit after: text functions `80x`, list
  functions `81x`, selectors' general `00x` and `::x` steps `50x`. A move
  renames only and is staged apart.
- `expected` is a subset unless `match: exact`: a key left out isn't checked,
  an array's items match in order. A case keeps what it's about: `node`s,
  names, `standing`, `action`, `result`, a non-null `value`, a miss's
  `expected`; `rule.line`, orders and `selectors` only where they're the point.
  A diagnostic leaves out `column` unless it's the point, and `hint` always.
- YAML is block style, flow only for `[]`, `{}` or a short scalar list.
  Selectors are always quoted, as YAML reads a leading `*` as an alias and ` #`
  as a comment; a `command:` holding ` #` is quoted whole.
- Sheet style: schema, tree, rules; one declaration a line; every declaration
  ends with `;`. One-line rules sit together; a multi-line rule, or a comment
  line heading a rule, gets a blank line before and after, but first and last.
  JSON reads as laid out: a list opens on lines of its own, one node a line, a
  node with only attributes on one line.

## Working on this repo

- Errors come through `ErrorMacros` (`sheet_error`, `located_error`,
  `plain_error`); the code is the class name in kebab case without `Error`.
  Errors sharing a code extend the base stating it
  (`sheet_error ExpectedError < SyntaxError, ...`); a stage reporting several
  raises them with `Errors.fail`.
- The library never names a command; a hint is `Diagnostics::NextStep` data.
- Code no case can reach raises `raise "BUG: ..."`, no new error class. A BUG
  raised means a way to reach it exists: it gets a case, or its cause is fixed.
- Unit specs cover only what the corpus can't see; utilities are unit-specced,
  every edge of a conversion.
- `tool/cli/spec/cli/` covers the command line only, a file per command and per
  shared concern, on its own sheets in `tool/cli/spec/sheets.cr`, never the
  corpus's; what an answer holds is the corpus's.
- Contract specs, in `prepare/spec/` and `run/spec/`, cross every enum value of
  two places that must agree (`*_contract_spec.cr`, `contract_samples.cr`);
  `prepare/spec/functions_spec.cr` checks each function's argument counts.
- `tool/cli/spec/help_spec.cr` converts `help/input.md`, each conversion once,
  against `people.txt`, `people.styled.txt` and `agent.md`; a new conversion
  adds to all four.
- `make test` runs everything; `IGNORED_FIXTURES` pends a case. It reads docs
  only through agent docs' ```` ```cttl ```` blocks and help's sample.
  `make build`, `make format`, `make build EACH=1` before an item is done, the
  last in its refactor stage.
- Under an agent cttt prints YAML; `CTT_AGENT=0` shows what people see.
- One-off scripts go in `tool/.tmp/`, deleted after; a Crystal one
  `require "ctt_write"`, run with `crystal run` from `tool/`.
- `make run` runs `tool/bin/cttt` in `lang/examples/`, a menu on a terminal,
  `make run SHOW=map COLOR=never` otherwise; each menu keeps seven shows at
  most. `lang/examples/` grows with every feature. The menu's `app-probe` runs
  the [app probe](../misc/evals/app-probe/README.md)'s starting apps.
- [README.md](../README.md)'s sample is small and generic, as if all were built;
  an answer that runs today is its real output.
- CI (`regular-checks-project.yml`): format check, release build, each shard
  alone, `make coverage` failing below `MIN_COVERAGE`; `regular-checks-docs.yml`
  generates the docs site. Each runs on a pull request that changes a folder it
  depends on, listed under `paths`: a new dependency joins the list. A release
  goes from a `release/*` pull request labelled `publish`, the docs site
  uploaded beside it; the version lives in `tool/shard.yml` alone, the docs
  writing `<version>`.
- [misc/evals/](../misc/evals/README.md) runs propose their spec gaps for PLAN.
- A proposed rule rewrite uses only what CTT can express today, checked
  against the spec and `tool/run/src/ctt/functions/`; never one that waits on
  a feature.
- A sheet's blocks go schemas first, then its source, map and target rules, one
  kind after the other, the corpus's and the coverage check's alike.
- In the coverage check a sheet has one block per at-rule and flags (one
  `@map !theme`), and only a run's `main.ctts` requires.
- `misc/evals/baked-coverage/` runs as a case; a live rule hits a node of its
  `model.json`; the rest is commented with what it waits for, `(U12)` naming a
  UI question, the README counting them. A name the model lacks becomes a
  source node (`groups`, `aliases`); a value a component holds is written as a
  source fact target rules copy.
- A keyword or symbol added to the grammar goes into
  `misc/editors/nvim/syntax/ctts.vim` too, checked with
  `nvim --headless --clean -n`, `NVIM_LOG_FILE` in the scratch folder.
- `make init` runs a sudo setup script, pinned by commit and SHA256; never run
  it.

## Parking

Per [generic.md](generic.md), with `make test` and `make format`. When built
behaviour changed, run a [grammar probe](../misc/evals/grammar-probe/README.md),
or say in PLAN why not, its gaps proposed for PLAN. When cttt builds something
no probe task reaches, extend or rotate a task.

An iteration closes with a gate, run in a new session by
[gate-probe](../misc/evals/gate-probe/README.md)'s steps: the pages against the
corpus, the pages the source of truth, only what a user would hit. It writes the
missing cases under `95-missing-cases` and changes no page or existing case:
what would is discussed first, its fix following as specs, then code. A bug
probe runs as [bug-probe](../misc/evals/bug-probe/README.md)'s workflow. In
both, every agent knows the whole project, its lens only where it works.
