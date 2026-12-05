# ctt

Project conventions; general ones are in [.agents/generic.md](generic.md),
Crystal's in [.agents/crystal.md](crystal.md).

## Project

CTT: Cascading Tree Transformer; `ctts` is CTT Sheets, `cttl` CTT Language,
`cttt` CTT Tool, and CTT alone names the project. Its cascading rules, in sheets
(`.ctts`), compile at build time into a code generator's conventions, replacing
C# conventions. This repo holds the spec and the one implementation, in Crystal:
sheets and a JSON source tree in, JSON out; it never loads C#.

Docs, each owning one kind of fact, in precedence order:

- the pages in [lang/](../lang/README.md): behaviour, over this file, one file
  per concept.
- [lang/cttl.ebnf.md](../lang/cttl.ebnf.md): syntax, in W3C EBNF, one mermaid
  `railroad-ebnf-beta` block drawing every rule, a comment heading each section,
  the tokens last, a character class as a quoted name (`"a-z"`). Mermaid ends
  every rule with ` ;` and writes an optional part `[ ... ]`, never a postfix
  `?`: it pairs two `?` in a rule into an ISO special sequence, swallowing
  what's between. Syntax changes edit it first.
- The ASCII railroads in `lang/`, drawn from the grammar, one per keyword, in
  its concept's file, before the samples it explains; otherwise the grammar and
  the pages never restate each other. Both change in one edit, each nonterminal
  named alike and drawn with the same structure: a railroad of its own is a rule
  of its own. A railroad naming what the grammar lacks means the grammar is
  behind; after a change, compare their names.
- A railroad starts at its first token, or `──` when it opens on a branch, and
  ends with `──▶`. Its first line names it, `<nonterminal> =`; it refers to
  others in angle brackets, as CSS's value definition syntax does; keywords stay
  bare, and what the writer fills in is uppercase, as in the grammar (`NAME`,
  `TYPE`, `STRING`), spelled out in [sheet.md](../lang/sheet.md)'s Names; its
  corners are round (`╭ ╮ ╰ ╯`). Only a loop has arrows: `▲` on its left
  vertical, where it climbs back, and `▼` on its right, where it leaves, each
  right under the main line. A nonterminal defined elsewhere is linked in a
  table right below the railroad, `| Nonterminal | Defined in |`, never in
  prose; in [function.md](../lang/function.md), only `<call>`'s and `select()`'s
  have one.
- [docs/utils.md](../docs/utils.md): the utilities, a section each: what
  each is and does, its details being its unit specs.
- [docs/tool.md](../docs/tool.md): the command line and its output.
- [docs/inspect.md](../docs/inspect.md): `inspect`'s answers, as text.
- [lang/agents/](../lang/agents/) and [docs/agents/](../docs/agents/): the agent
  version of a doc that has one, beside it
  ([language.md](../lang/agents/language.md), [tool.md](../docs/agents/tool.md),
  [inspect.md](../docs/agents/inspect.md),
  [examples.md](../lang/agents/examples.md)), and
  [unbuilt.md](../lang/agents/unbuilt.md), an agent-only topic.
- [docs/architecture.md](../docs/architecture.md): how it's built.
- [docs/speed.md](../docs/speed.md): the target build's speed work, not built
  yet.

Settle a spec ambiguity in its owning doc with the code change; don't patch
around it.

**Hard rule: never edit the spec in bulk or on your own initiative,** its pages,
the grammar, [errors.md](../lang/errors.md) or the examples: make exactly the
one edit asked for, where it was asked, nothing around it, no rewording, moving
or sibling pages for consistency. A second change it needs is asked first;
anything else noticed goes to [PLAN.md](../PLAN.md) per
[generic.md](generic.md)'s Gaps.

The name may change, so docs prose avoids it: "the language", and a run or a
build for what the tool does ("the run warns", never "cttt warns"); commands,
`.ctts` files and titles keep it. Docs prose writes "ID" and "ref ID" (a node's
IDs joined with `.`), never "id" or "full id"; code keeps `id`.

Naming a language construct: CSS's word if CSS has one, else JavaScript's,
kebab-cased; the language invents only what neither has (the user's rule, in
[lang/README.md](../lang/README.md)). Check it before proposing a function,
selector or keyword. Where CSS's word is named after something a tree lacks, the
tree's counterpart replaces that part (element to node, class to extension:
`pseudo-node`, `pseudo-extension`, `subtype selector`), each listed in
[selector.md](../lang/selector.md)'s table of departures. Where a word alone is
ambiguous, say "node type" or "data type", in messages too.

[lang/README.md](../lang/README.md) opens with the not-built warning, the
process as a diagram, a source tree, the sheet run on it and the target tree it
builds, then Key Concepts, a bullet per page in reading order; `cttt help`'s
topics (`tool/cli/src/ctt/help.cr`) keep that order, a topic per page. Prose
calls them docs or pages, never concepts. A new concept gets its page, its
bullet and its topic.

Each page stands alone. It opens with what of it isn't built yet, which building
a construct takes off, and no other doc lists it, [README.md](../lang/README.md)
and [errors.md](../lang/errors.md) included; anything unbuilt says "not
supported yet". It holds its
concept's details only, naming another and linking there, and ends with a `---`
line, `**Related:**` and links to the pages it touches. The parser grows with
the pages, case by case per [lang/cttl.ebnf.md](../lang/cttl.ebnf.md), never
ahead of a construct.

Pages prefer paragraphs, one context each, to bullets, and samples and visuals
to prose, never dropping a rule: an example for every rule. A paragraph of 5
lines or more is too long: split it by context, or show it as a sample, a table
or a list.

Diagrams are ASCII, as `cttt help` prints them as they are. A link sits on the
word it explains, `[selector](selector.md)`, never after it as
`([Rule](rule.md))`. What must not be missed, "not built yet" included, is an
alert: `> [!WARNING]`, `[!IMPORTANT]` or `[!NOTE]`.

Sheets are fenced as ```` ```css ````. In a transcript, each `$` line is
followed by an empty line, then its output.

Here a table doesn't ignore the width: it fits 80 columns as `cttt help` prints
it, links turned into their commands, or, in a doc it doesn't carry, as a reader
sees it. A row too wide continues on the rows below it, its other cells empty, a
cell breaking between words, never inside a code span or a link.

[schema.md](../lang/schema.md) holds the schema block, node types and the JSON
Schema file; values and lists live in [attribute.md](../lang/attribute.md),
marks and child nodes in [extension.md](../lang/extension.md), references and
relations in [cross-link.md](../lang/cross-link.md), a section per type with its
railroad and its schema sample, its JSON Schema in a collapsed `<details>` block
right below that sample, then what rules give it and an `### Example`.

Rules span five pages: [rule.md](../lang/rule.md) (the at-rules, blocks,
nesting), [selector.md](../lang/selector.md),
[declaration.md](../lang/declaration.md) (values, phases, building child nodes),
[function.md](../lang/function.md) (calls, and a table of contents of
`lang/functions/`, a page per function headed in backticks, e.g.
`functions/select.md`'s `` # `select()` ``, grouped in tables under `## Tree
functions`, `## Text functions` and `## List functions`, the last two stating
their rule; `var()` and `add()` holding custom properties) and
[target.md](../lang/target.md) (map and target rules).
[layer.md](../lang/layer.md) orders them, and
[transformation.md](../lang/transformation.md) holds the run's two passes, the
target's depth-first build and how each kind of child node is built.

`lang/selectors/` holds a page per pseudo-extension, e.g. `selectors/has.md`'s
`` # `:has()` ``, listed in tables under selector.md's `## Pseudo-extensions`
and `## Pseudo-extensions (Target Only)`. It reads as a function's page does,
with no Return value. `&` and nesting stay in selector.md's `## Nesting`.

A function or pseudo-extension that CSS has too, but that behaves differently
here, ends its Description with a `> [!NOTE]` that says how CSS differs. One
that CSS lacks needs none. A JavaScript-inspired function does the same where it
drifts from JavaScript.

A function's page reads as MDN's reference pages do. A line under its heading
says what it gives, then `##` headings, in this order: Syntax, its railroad, the
table of nonterminals defined elsewhere if any, and a line per form of the call;
Parameters, a bullet per argument, what it takes; Return value, what it gives in
words, never linking [docs/utils.md](../docs/utils.md), which help doesn't
carry; Errors, a bullet per error, linking its section, when it comes and what
causes it; Description, where it goes, which rule kinds and selectors take it
and which don't, and any other rule; Examples, calls or a sheet using it. A rule
a group of functions shares stays in the group's opening in function.md, and
each page links there. A page ends with `---`, `**Related:**`, Function and its
other links.

[errors.md](../lang/errors.md) holds a section per error or warning, headed by
its code in backticks and sorted by it, e.g. `` ## `unknown-name` ``. A doc
naming an error links its section, `errors.md#unknown-name`, never the page; a
new error gets its section.

A section has one sample, in this order: when it occurs, the faulty code, the
messages the run prints, pointing at the faulty token
(`main.ctts:1:8: error: ... [unknown-attribute]`, gcc's form), then the fix, as
code where one fits, else prose. A new case melts into that sample: a line in
its faulty code, its message, its line in the fix. One that can't, e.g. a line
hiding the sample's other errors, goes to the user; it never gets a sample of
its own.

A message quotes every name it takes from the sheet or the tree, an attribute,
an ID, a path or a word written there, while a node type stays bare, reading as
a noun: `type 'Order' is missing 'path'`. The root is shown by its node type,
`cttl`, as browsers' tools show `html`; `:root` stays its selector only: `cttl
is missing 'title'`.

A doc gets an agent version, in an `agents/` folder, where agents need other
content: YAML instead of text, essentials instead of prose, no visuals, sheets
fenced as ```` ```cttl ````. The human doc carries nothing only agents use, and
the two change together. [lang/agents/language.md](../lang/agents/language.md)
is the spec's short form, built constructs only, with its own syntax summary in
place of the EBNF; [lang/agents/unbuilt.md](../lang/agents/unbuilt.md) the rest,
in short, its samples fenced ```` ```cttl unbuilt ````: building a construct
moves it from there to [language.md](../lang/agents/language.md), its sample
into a ```` ```cttl ```` block. `tool/cli/spec/agent_docs_spec.cr` runs each
agent doc's ```` ```cttl ```` blocks, joined into one sheet, on the examples'
schema and a small tree, failing on any error or warning. Split another doc only
with the user's go. Under an agent, `cttt help` refuses a topic with no agent
version.

**Cold start** adds [docs/architecture.md](../docs/architecture.md), read after
[PLAN.md](../PLAN.md). The repo is `github.com/cihandeniz/ctt`, private.

## Stack

The repo is laid out by product: `lang/` the language (its pages,
[cttl.ebnf.md](../lang/cttl.ebnf.md), `specs/`, `agents/`, `examples/`), `tool/`
the shard, `docs/` the tool's docs, `misc/` what is neither (`editors/`,
`evals/`, `install/`).

Crystal 1.22, no dependencies. `tool/` ties its shards together, as a solution
does its projects, and holds no code of its own: `shard.yml` with the version
and the `cttt` target, and `cttt.cr` starting the binary. Its code is a local
shard per stage, `parse/`, `prepare/`, `run/` and `write/`, and `cli/`, the
command line, on top (`ctt_parse` to `ctt_cli`), each naming the one below it by
`path:` in its `shard.yml`, with `src/ctt_<name>.cr`, its library, `src/ctt/`,
its types, and `spec/`, the specs of its own code; `cli/` has `bench/`, the
benchmark, too. `tool/` names `cli/`, and its `shard.override.yml` gives the
other four's paths from where it stands, as Shards reads a nested shard's `../`
from the top folder.

Beside the five stacked shards sit the utilities, a shard each in `utils/`:
`utils/wording/` (`ctt_wording`, `Ctt::Wording`, read as `text.wording.kebab`,
as `String#naming` is). A utility keeps a stage's layout but knows nothing of
the language. The stage that needs one names it by `path:`, and
`shard.override.yml` gives its path too. A utility has a `bench/`
too, as its functions run once per value; `utils/wording/` memoizes each by its
text. A work item that adds or changes a utility's function runs the utilities'
benches, `make bench-utils`, before and after, timing that function and every
one calling it. A function it adds gets its own lines in its bench. The times
stay where they were, or as near as the change allows, and the item says why
any one grew, its run recorded in [speed.md](../docs/speed.md). Other items
leave them: `make bench` doesn't run them.

`plural` and `singular` are ported from Humanizer 3.0.10, as the shard's
`NOTICE` says, and matched it on every word of `/usr/share/dict/words` when
built. Updating to a later Humanizer needs the .NET SDK, the `Humanizer.Core`
package of that version, and that word list. The update takes these steps:

1. Dump `Vocabularies.Default` by reflection, its private `plurals`,
   `singulars` and `uncountables`, and write them into `vocabulary.cr` in the
   same order, `$1` becoming `\\1`.
2. Port any change to Humanizer's `Pluralize`, `Singularize` and `ApplyRules`,
   the rules applying the vocabulary.
3. Run both over the list's single words, Humanizer's with
   `inputIsKnownToBeSingular` and `inputIsKnownToBePlural` false. Every
   difference must be a departure the unit specs hold: an all-caps word keeping
   its case, and the `-man` words taking an `s`.
4. Bring the version up to date in `NOTICE`, this paragraph and
   [utils.md](../docs/utils.md), and run `make bench-utils`.

Every shard keeps the same layout: one folder and namespace per concern, with
`Project`, `Prepare`, `Position`, `Error`, and the `String#naming` and
`Path#shown_from` extensions in `string.cr` and `path.cr`, at the root, and
`CLI` and `Help` in `cli/`. A type's file sits at the same path in every shard
holding a part of it. A member lives in the lowest stage that uses it, and a
later stage reopens the type to add its own: `selectors/type_selector.cr` reads
a type selector in `parse/` and matches a node in `run/`. A lower shard never
names a later one; where it has to reach up, it declares a module or abstract
defs the later one implements (`Diagnostics::NextStep`, which
`Diagnostics::Question` includes). The binary still compiles a knot between
shards, so each shard's specs run without the shards above it: `parse/`,
`prepare/` and `run/` each have a `spec/corpus_spec.cr` running the corpus as
far as their stage goes, parsing, preparing or running every case; `write/spec/`
holds the corpus runner, which renders every expectation without the command
line, and `cli/spec/` the command line's specs.

It compiles `docs/` and `lang/` into the binary for `cttt help` (`Help`), so it
builds only inside the repo, and a docs change needs `make build` before
anything reads `cttt help`. Each bench times one shape; a performance fix adds
the shape it fixed (`change_bench.cr` holds the once-quadratic ones). Specs and
benches remove every temporary folder they make. The root `Makefile` runs
everything.

### The `lang/specs/` corpus

The language's acceptance contract. Don't edit a fixture to pass; fix a wrong
one deliberately and say why. If a fixture needs disproportionate code, check
whether its sheet is awkward first.

A bulk's specs step stops twice: the pages in [lang/](../lang/README.md) first,
reviewed, then the corpus, reviewed, and only then code.

Each case is a folder, run as a bare `cttt` in it, like a real project:

```text
lang/specs/source.schema.json  the literal source schema most cases share
lang/specs/target.schema.json  the literal target schema most cases share
lang/specs/layers.ctts         the tiers and levels the order cases share
lang/specs/00-sheet/101-require/
  main.ctts                    the entry sheet; requires base.ctts
  base.ctts                    a sheet it requires; imports both trees, schemas too
  source.json                  the source tree it imports
  target.json                  the target tree it imports
  tree.yml                     the trees as the run leaves them, by name
  inspect.yml                  optional; inspect commands and their answers
  warnings.yml                 optional; the run's warnings, as diagnostics

lang/specs/00-sheet/902-unclosed-rule/
  main.ctts
  error.yml                    the expected error, as a diagnostic
```

- Cases hold data, never layout, so a change to how cttt prints touches only
  `98-output` ([docs/agents/tool.md](../docs/agents/tool.md) and
  [docs/agents/inspect.md](../docs/agents/inspect.md) have the data's shape).
- Expectations are YAML (`.yml`, as `shard.yml`), read as the JSON values they
  hold. A case has `tree.yml` or `error.yml`, not both. `tree.yml` takes its
  trees (`source`, later `target`) from the run's in-memory result, whatever the
  sheet's `@export` writes, so a case needs no `@export`; writing files has its
  own CLI specs. Trees are `exact` today.
- Shared files sit at the corpus root, reached with `../../`: the source schema
  through `@import source schema "../../source.schema.json";`, sheets through
  `@require "../../layers";`. A CLI spec copying a case copies them along
  (`SHARED_FILES`). The shared schemas are literal too: the source's a root list
  `parents: parent*`, a `parent` with a boolean `flag` and `children: child*`, a
  `child` with only its ID; the target's the same shape with node types of its
  own, `outers: outer*`, an `outer` with `flag` and `inners: inner*`, an
  `inner`, so a check made against the wrong schema fails. Cases about schemas,
  attributes and references use their own schemas. No case names a node type
  `node`, the keyword for a node of any type.
- A case writes what it can in place: its source tree as `@source tree { ... }`,
  and, from `02-schema/001-schema-block` on, its schema as a `@source schema`
  block over a JSON Schema file, nodes coming from the shared schema it imports
  and adds to; a file stays where it's what the case checks. `00-sheet` imports
  a tree file, as `@source tree` comes with `01-tree`. A case's files and
  folders say what they hold: its source tree is `source.json`, its own schema
  `source.schema.json`, and the target's `target.json` and `target.schema.json`;
  several trees go in `sources/` and `targets/`, required sheets in `sheets/`.
- A case's `main.ctts` opens with its intention, one sentence of at most 10
  words in a comment, then a blank line (`/* CASE: A rule nested in another
  selects from its parent's nodes. */`). Its rules' comments are side notes, beside the line
  they're about, never above it, as one above a rule is its reason (but in a
  case checking reasons), and never repeat it.
- A case's names are literal, not a domain: an attribute is named after what the
  case checks on it (`default-false: mark(false);`), a node after its use in the
  case (`Truthy`, `Falsy`), not `Order` or `entity`, and a node type after its
  role (`parent` holding a `child`), as the shared schema's are. A case naming
  real things uses reflection on the source (`class`, `method`, `ui-data` as a
  reflection extension) and UI on the target (`page`, `component`, `data-table`,
  `text`); `locale`, real on both, stays `locale` on both.
- A case has an `inspect.yml` only when what it checks doesn't show in the tree
  it leaves: who gave a value and at which order, a selector written out, a
  history (a removal, a hit that changed nothing), misses or reasons.
  `inspect.yml` is a list of entries: a `command`
  (`cttt inspect source 'class#order' --misses`, as a `$` line writes it) and
  the `expected` answer, a list of one. The runner splits the command as a shell
  would and asks the library, not the CLI. `warnings.yml` and `error.yml` hold
  the `expected` diagnostics; a case without one expects none. A diagnostic
  leaves out `column`, unless where it points is what the case checks.
- A target twin melts into its source's case, as any new check does: the case's
  schema and tree written again for the target, node types named the target's
  way, its nodes keeping the source's IDs so map rules pair them by ID. A name
  the case checks, a keyword in backticks or a capital run, stays as it is.
- A map twin melts in the same way: a first rule builds the target's nodes into
  a root list of their own, `:root { built: select(parent); }`, apart from the
  loaded ones, then the source rule's selector on the target type fills a list
  named after its attribute, `found-by: hit*`, with every parent, so tree.yml
  shows which nodes it hit. A twin on a child type takes a second first rule,
  `outer { inners: select(> child); }`, a grandchild a third; a case with no
  rule gets no map twin. A map rule's own behaviour, target.md's (merging,
  values, hashes, `auto`, its errors), goes to `11-target`, never into a
  concept's twin, and transformation.md's to `15-transformation`; a case the
  move leaves without a twin says so in a NOTE.
- A syntax-only error isn't repeated per tree or rule kind: its cases roll among
  the places that use that syntax (`@source`, `@map`, `@target`, either tree's
  schema, tree and import), so coverage spreads across them rather than staying
  on the source for being built first (`12-import/908-import-errors`). This
  holds while one parser reads that syntax for all of them; a parser split per
  tree or kind brings back a case for each. A case left without a twin on
  purpose, for this or because a tree check runs the same code for both trees,
  says so in a line below its CASE line, a blank line between: `/* NOTE: no twin
  on purpose; one parser reads this syntax for every tree and kind. */`.
- Any other case rolls the same way where one code serves every rule kind: a
  function that only computes, an order the compiler sorts, the export. Check it
  in the code first, never assume it: one parser reads a comma list, yet its
  hits are found by other code on the target, so that case is twinned. A rolled
  case moves whole under another at-rule, or deals its lines among `@source`,
  `@map` and `@target` in turn, skipping a kind a line can't be written in. A
  case with no target form at all, one about giving a mark or a ref, says so in
  its NOTE too.
- A new check melts into the existing case about its concept: a line in its
  sheet with a side note, its data and its expectation, the CASE line widened to
  mean it, in about as many words. A new case only when no case is about that
  concept.
- Case YAML is block style, one key a line; flow style only for `[]`, `{}` or a
  short list of scalars, `[Sale, Deal]`.
- A selector in case YAML, a `selector:` value or a `selectors:` item, is always
  quoted, `"node#order::held > *"`, or `'node#dotted\.name'` when it holds `\`
  or `"`; never bare, even when it would parse. YAML reads a leading `*` as an
  alias and ` #` as a comment, and libyaml versions disagree on `::` in a flow
  list (macOS's refuses it, Linux's takes it). An inspect `command:` holding one
  with ` #`, `'node::l > #key'`, is quoted whole too, `"cttt ..."`, or YAML cuts
  it at the `#`.
- `expected` is a subset, unless the file or entry says `match: exact`,
  recursively: a key left out isn't checked, and an array's expected items each
  match an actual one, in order, each used once; `[]` means empty. A case keeps
  what it's about: every answer its `node`s, names, `standing`, `action`,
  `result`, a non-null `value` and a miss's `expected`, plus, in a `--misses`
  answer, a name's `rules` when no miss line shows what tried it (`rules: 0` for
  none). `rule.line` only where a case is about where a rule sits
  (`07-rule/103-rule-in-block`, a block's rule at its `{`), a value telling a
  history's lines apart elsewhere; orders only in `14-layer`, `rule.file` in
  `00-sheet`, `paths` and `selectors` in `002-selector-list`, `selectors` also
  in `01-tree/102-ref-id` (a name escaped as written) and `07-rule` (nesting
  written out), `reason` in `001-mark` and `00-sheet/301-line-comment` (comments
  as reasons), `type` in `02-schema` and `05-cross-link`. A diagnostic leaves
  out `hint`: next steps are the command line's wording, covered by `98-output`
  and the CLI specs.
- `98-output` is the layout: text transcripts covering each element once, and an
  `inspect.yml` with every answer field, matched `exact`, no `tree.yml`.
  `inspect.txt` holds `$ cttt inspect <pass> '<selector>' [--id] [--misses]
  [--limit <n>]` lines, each followed by its plain output (ASCII, no colour,
  strikethrough as `X ... X`); `warnings.txt` and `error.txt` the plain text.
  Each has a `.styled.txt` twin holding the same text in markup
  (`[red bold]error:[/]`, `[[` for a literal `[`, `link` for a location's
  hyperlink), rendered to ANSI.
  A check on map or target answers rolls into the existing case whose element it
  shows, a transcript beside the source's (`003-selector-list`'s map one); a
  case of its own only for what map or target answers alone show, numbered after
  the source's, from `015` (`015-long-path`).
- Data is compared as values (key order ignored, array order not); text line by
  line.
- Groups: a folder per concept, numbered by its place in
  [lang/README.md](../lang/README.md)'s Key Concepts, e.g. `00-sheet`; then use
  cases, each a whole case across concepts, its real names kept, pending until
  built (`80-locale`); then, last, the groups that aren't concepts:
  `97-regression`, a case per batch of fixed bugs, only their lines,
  `98-output`, the layout, and `99-not-supported`, what isn't built yet. A
  concept with no case keeps its number free (`15-transformation`). A case goes
  to the concept it's about; `00-sheet` covers requiring sheets, so any case can
  share them. Refer to fixtures by name.
- `99-not-supported` mirrors the pages' warnings, each concept's cases numbered
  in a run of ten from its group's number and named after the concept and the
  stage reporting them, `read`, `load` or `check` (`080-selector-read`,
  `081-selector-check` for `08-selector`): a page whose unbuilt parts fail at
  different stages gets a case per stage, as a stage with errors hides the later
  ones'. Its cases are free to use any syntax; building a construct takes its
  line out there and gives it a case in its concept's group. These cases stay
  light: a construct's warning line, not every path an unbuilt syntax could
  take, which goes when it's built.
- A fixture MUST NOT use syntax no earlier group introduced; a case needing a
  later feature moves to that group. A case before `04-extension` shows what
  rules did with a primitive attribute, such as the shared schema's `flag`,
  never a mark.
- Other errors live with the feature they break, `9xx-` prefixed; errors one run
  can report together share a case, never a case per message
  (`03-attribute/902-declaration-errors`). A group of several parts numbers each
  by hundreds, and its errors by tens of `9xx`, the parts being its page's
  sections in the page's order, what comes before the first one `0xx`:
  `01-tree`'s intro `0xx`, ID `1xx`, Parent `2xx`, Target tree `3xx` and Merging
  `4xx`, their errors `90x` to `94x`. A case is never left out for how the code
  is built: a tokenizer's error gets its target twin too.
- **Sheet style**, in fixtures, `lang/examples/` and the docs' examples: a sheet
  reads schema, then tree, then rules, a blank line between at-rules, but for
  one-line imports back to back. A block puts each declaration on its own line,
  indented, as CSS does, a single one too, when the attention is on the rule;
  when it's on a bulk of rules, each with one declaration and its side note, a
  block stays on one line (`node { flag: true; } /* a note */`). Two
  declarations never share a line. Every setting and declaration ends with `;`,
  the last one too, unless it ends with `}`, where none follows. Lists are
  comma-separated. A comment gets a blank line before it, unless it follows a
  `{`, a blank line or another comment; a rule's reason stays right above its
  rule. The README's sample carries only rule reasons, as `inspect` shows them;
  no comments on at-rules, schemas or declarations. JSON, in place or in a file,
  is laid out to read: a node holding a list opens it on lines of its own, one
  node per line, and a node with only attributes stays on one line
  (`{ "id": "Id" }`).
- **Words**, in docs, output and code: a rule gives an attribute a value,
  building (`auto`, a node, a ref, `none`) or configuring (a primitive); a map
  rule fills a target attribute with source nodes. "Set" is only for a setting,
  a custom attribute or an environment variable, never for what a rule gives.
  Inspect's JSON today: `action` is the intention (`add`, `remove`, `edit`,
  `init`), `result` what came of it (`applied`, `unchanged`, `missed`); the
  migration renames them after inspect's marks.

## Working on this repo

- Every error comes through a macro of `ErrorMacros` (`error.cr`), which each
  `errors.cr` includes: `sheet_error Name, params..., message: "..."` takes a
  position first, `located_error` a position or a file,
  `plain_error Name, Base, ...` none. `message:` is any expression of the
  params; `hint:` and a `do ... end` body (a constant, a helper) are optional.
  An error's code, its section in [errors.md](../lang/errors.md), is its name in
  kebab case without the last `Error` (`MissingFileError` is `missing-file`);
  errors sharing a code extend the base class stating it
  (`sheet_error ExpectedError < SyntaxError, ...`,
  `located_error IdTypeError < InvalidTypeError, ...`). Bases are classes:
  `SheetError` and the ones shared across folders in `diagnostics/errors.cr`,
  the home of the error mechanism, and a folder's own first in its `errors.cr`
  (`CallFailedError`, `InvalidTypeError`). A stage reporting several errors
  raises them with `Errors.fail`.
- The library never names a command or an option: a diagnostic says what
  happened, and its next step is data (`Diagnostics::NextStep`) that
  `Output::NextStepText` words for the command line.
- Unit specs cover only what the corpus can't observe, such as how `cttt help`
  converts a doc; what a case can check end to end is a case, a tokenizer's
  detail too (`00-sheet/401-names`). A utility is the exception: a conversion's
  every edge is a unit spec in its shard (`utils/wording/spec/`). The corpus
  keeps how a function meets the language: its usages, its errors, nested
  calls.
- `tool/cli/spec/cli/` covers the command line only, a file per command (`run`,
  `inspect`, `check`, `help`) and one per shared concern (`arguments`, `format`,
  `agent`, `search_paths`, `guest`, `diagnostics`): arguments, commands,
  options, exit codes, streams, files written, environment variables, and the
  envelope it wraps output in (the JSON document, styling). What an answer or an
  export holds belongs to the corpus, never to a CLI spec.
- `tool/prepare/spec/functions_spec.cr` runs per built function, from the
  registry: its `arguments` count passes and one outside it fails, so a new
  function is checked as it's built; `10-function/902-argument-counts` holds the
  messages.
- A contract spec holds two places that must agree to each other, crossing every
  value of the enums or lists they read, so a new one is covered as it's added,
  never by remembering a case: `tool/run/spec/matcher_contract_spec.cr` (the
  check's matcher refusals against the run's matching),
  `tool/prepare/spec/defaults_contract_spec.cr` (a block's collection default
  against a rule's value) and `tool/prepare/spec/schema_forms_contract_spec.cr`
  (a block attribute against its schema file twin). Two places that must agree
  get one. They loop the enums and `TYPE_PRIMITIVES` themselves, and
  `tool/prepare/spec/contract_samples.cr` maps each enum value with a `case ...
  in`, so a new one runs, or the build fails until it's mapped.
- How `cttt help` converts a doc (links, tables, code, alerts) is
  `tool/cli/spec/help_spec.cr`'s: it converts `tool/cli/spec/help/input.md`, a
  sample using each conversion once, and compares the whole with `people.txt`,
  its styled twin `people.styled.txt` and `agent.md`. A new conversion adds its
  case to all four.
- `make test` runs every shard's specs, the suite among them, one spec per case,
  named by its path. `IGNORED_FIXTURES` in `tool/write/spec/fixtures_spec.cr`
  marks a case pending, its name removed once it's green. It reads docs only
  through the agent docs' ```` ```cttl ```` blocks and help's sample, so a prose
  edit elsewhere in [lang/](../lang/README.md) or `docs/` can't fail it: run it
  once at the end of a docs bulk, or when an edit touches an agent doc, help's
  input, code or fixtures.
- `make build` builds the one `cttt` binary, and `make format` formats every
  shard. `make build EACH=1` first builds each stage shard alone and runs its
  own specs: a lower shard naming an upper one compiles in the binary and fails
  only there. Run it in an item's refactor stage, once its code is finished and
  before the item is done.
- Run tables read newest first, the grammar probe's stats and
  [speed.md](../docs/speed.md)'s: a new row goes on top, a day's first run
  carrying its date and its later ones, `#2` and on, standing above it.
- `make run` rebuilds `tool/bin/cttt` if its sources, `docs/` or `lang/` changed
  and runs it once in `lang/examples/`: on a terminal, a menu (`run`, `check`,
  `help`, and `inspect` and `error`, each with a submenu; the `run` target's
  `case`), styled, the inspect submenu's `unstyled` showing plain output;
  otherwise `make run SHOW=map COLOR=never ARGS=...` (a show's name), or a
  plain `cttt`; the menu picks a show and runs it that way. Each run first
  prints its `$ cttt ...` line. Grow `lang/examples/` with every feature; keep
  each menu at seven shows at most, merging shows where one command covers
  several features (warnings never print beside errors, nor meaning errors
  beside syntax errors, so those stay apart). The inspect submenu goes source,
  map and target first, each showing as much as it can, then edge cases.
- One-off Crystal scripts (generating fixtures, say) go in `tool/.tmp/`, which
  git ignores, as `require "ctt_write"`, run with `crystal run` from `tool/`,
  then deleted; the compiler can't require the repo's files from the scratch
  folder.
- Under an agent (`CLAUDECODE` and the like), cttt prints YAML by itself: run it
  with `CTT_AGENT=0` to see what people see. The spec helper clears those
  variables, and `make run` sets `CTT_AGENT=0`.
- [README.md](../README.md) shows a small, generic sample, never baked's, as if
  everything were built: no "not supported yet", and its output what a full run
  gives; an answer that runs today is its real output, rerun when it changes.
  `lang/examples/` is baked's conventions in the language, what isn't built yet
  commented out with `//`, a line above saying what it waits for, to comment
  back in as it's built.
- CI (`.github/workflows/regular-checks.yml`): format check (`make format`
  leaving no file changed), release build, each shard alone, then `make
  coverage`, the specs of `write/` and `cli/` under kcov, failing below
  `MIN_COVERAGE` (99). Build and Test run per platform, every one on `main` and
  `release/*`, Linux x86_64 alone elsewhere; all but Linux x86_64 are commented
  out until "ctt: First Release". `os-checks.yml` runs the suite by hand on the
  platforms picked.
- A release goes out from a `release/*` pull request labelled `publish`:
  `publish.yml` builds every platform and creates the GitHub release, its
  archives and `SHA256SUMS`, for the version in `tool/shard.yml`, the one place
  it's kept (`Ctt::VERSION` reads it as cttt compiles); the stage shards stay at
  `0.0.0`. `misc/install/` holds the install scripts reading those releases.
- [misc/evals/](../misc/evals/README.md) holds AI evaluations of CTT from its
  docs alone; every run proposes its spec gaps for [PLAN.md](../PLAN.md), as
  tasks of the item in progress.
- `misc/evals/baked-coverage/` is baked's conventions as sheets, run by `make
  test` as one more case (`BAKED_COVERAGE` in
  `tool/write/spec/fixtures_spec.cr`). Rules cttt runs today are live and
  checked by its `tree.yml`; the rest is commented out with `//`, saying what it
  waits for; building a construct means uncommenting what now runs. A waiting
  rule names the UI question it waits for, `(U12)`, and the README's UI
  questions count those places, most first, kept in step. Every live rule hits a
  node of its `model.json` (the user's rule): one that can't yet stays
  commented, or the slice grows by the playground members it names (from
  `../baked`); `no-hit` checks it on every run, each selector of a list too. The
  folder goes once `lang/specs/` holds it all.
- In the coverage sheets, a name baked drills under a model that the model lacks
  (a tab, a section, a form page's back button) becomes a source node for the
  target to sit on, so `#name` finds it as any source ID: a member's `groups`
  (`name` the name, `key` what it groups) or its `aliases`, the member its parent.
  A position never carries a key of its own.
- In the coverage sheets, a convention that tests a value its component already
  holds, a publish event still being its default, is written on the source, as
  no selector reads a target node's own attribute: the value becomes a source
  fact, `event` on `ui-action`, which a source rule gives and later source rules
  change, and target rules only copy it, `attr(event of attr(ui-action))`.
- `misc/editors/nvim/` is a temporary, regex-only Neovim syntax: a keyword or
  symbol added to [lang/cttl.ebnf.md](../lang/cttl.ebnf.md) goes into
  `syntax/ctts.vim` too. Check it with `nvim --headless --clean -n`, printing
  `synIDattr(synID(...))` per token, `NVIM_LOG_FILE` in the scratch folder (else
  nvim writes `nvim.log` into the repo).
- `make init` (alias `make fix-owners`) runs a setup script from
  `cihandeniz/config-files` with `sudo`, pinned by commit and SHA256; bump both
  together.

## Parking

Per [.agents/generic.md](generic.md), with `make test` and `make format`. When
built behaviour a task can reach changed since the last run, also run a [grammar
probe](../misc/evals/grammar-probe/README.md) per its README, its gaps proposed
for [PLAN.md](../PLAN.md); a parking without a run says why there. When cttt builds
something no task reaches, extend or rotate a task, as E and B2 did.

An iteration closes with a gate after its work: a spec versus corpus check on
the running cases, by read-only agent probes, each on a few groups of pages and
their cases, reading only the pages in [lang/](../lang/README.md) and the cases
in `lang/specs/`. It reports only what's crucial, with no count asked and
nothing to fill: a case contradicting the spec, or a decision a case relies on
that the spec doesn't state. It speaks for the language's users, not its
developers: what a user would hit, a page and the tool disagreeing or a rule left
unsaid, never how the tests are written. Findings are reported first and
discussed; fixes follow as specs, then code.
