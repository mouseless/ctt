# Roadmap

Prototyping; `v0.0.0` released on GitHub, from a `release/*` pull request.

**Strategy.** Mature the language against baked's real conventions: settle the
whole spec's gaps first, then build one tree at a time (the source's marks and
relations, then the target). The heavy probe closes that: an agent
generates real Vue pages for a fixed backend API, once with cttt and once
without, and its result steers product maturization.

The item in progress is in [PLAN.md](PLAN.md), not here; every eval run adds its
agent's spec gaps to it.

## ctt: Other Gaps

- global orders against baked's: in the language, `!global min` runs before
  every order that isn't global and `!global max` after every one
  ([layer](lang/layer.md#run-flow)). baked's don't: its attribute
  conventions (`SetMethodAttribute` and the like) run in a pass of their own,
  before every other convention (`DomainModelPostBuilder`), so
  `Global.AbsoluteMin` opens the second pass, as `InitApiModelConvention` does,
  after `ApiAction` is set at `Max` in the first. Settle whether the language
  needs that, a global order within a phase, or whether `!infra absolutemin`
  (rest.ctts) is enough. Then a
  global order's label in inspect: `M±B+0000` keeps four digits, but a global
  offset spans 32 bits (`!global max` would print `+2147483637`), so it needs
  its own eight-character form, something like `########`
- `inspect --misses` without `::x` doesn't say why a node type was skipped. A
  rule whose selector names no type (`#cancel { entity: auto; }`, `entity` a
  mark of types only) skips a method `Order.Cancel` by design
  ([attribute.md](lang/attribute.md)), so
  `inspect source '#cancel' --misses` reads `(no rules hit or missed)`; with
  `::entity` it already says `(method has no entity)`. Say it without `::x` too,
  under the rule's line: `! entity is on type, not method`
- allow import to import a file into an existing root path. idea is, to allow
  cttt to import what it exports. for instance, the export can export per page,
  but import can't import multi page json files into a tree under pages
  attribute
- create another coverage to challenge the language for any given tree (in
  json) to any tree, especially object to array, array to object conversions

---

milestone: language maturization

---

## ctt: Rules Must Hit

Every rule is expected to hit (decided 2026-10-30), so a misspelled `#name`
stops being silent, the probe gap 7 runs hit:

- a rule, the selector list with its `{ ... }`, must hit at least one node,
  else a build error in both modes, at the rule: `'class#x' hits no node`,
  with `hint: cttt inspect source rules/base.ctts:8:3 --misses`
- a selector of a list that hits nothing while the rule hits is a warning (so
  an error in `--mode production`): `'class#order-lines' hits no node`; it
  catches a typo the rule's other selectors hide
- a hit with no effect (adding what's there, removing what's gone) still counts,
  and never warns for that alone, as `auto`, `remove()` of a value that isn't
  there and a list's repeated value do nothing on purpose (decided 2026-11-11);
  only a `none` that removes nothing while a later step at the same order gives
  the value warns, an order warning as `reads-later` is
- a declaration whose attribute no node the rule hits has is a build error in
  both modes, unless the rule is `!optional`:
  `'abstrct' fits no node #order hits`. It catches a typo in a rule naming no
  type, which can't be checked when it compiles (decided 2026-11-10); a hit node
  whose type lacks the attribute stays skipped, as attribute.md says, so
  `#order` on a type and a property is fine
- `cttt inspect <file:line:col> --misses`, a rule's location, explains it
  against every node it could reach, each with its expectation (decided
  2026-10-31, replacing a `--why-miss` option)
- `!optional` marks a rule, and its selectors, that may miss, inherited like an
  order from any level (at-rule, rule, nested rule), so a package's sheet can
  opt out whole; `optional` becomes a reserved word, as `default` is. No
  per-selector `!optional`: an order ends at `{`, not at a comma, so a selector
  meant to miss goes in a rule of its own
- fixtures that miss on purpose (`102-child-node-edit`'s `Product` rule) take
  `!optional`

## ctt: Calls

The calls of [function.md](lang/function.md) but the functions themselves:
`select()` anywhere but a ref or `remove()`, `attr()` with `of`, `attr()` giving
the node a ref points at, a child node or the parent's shadow attribute holds,
for `of` to read, the one-value rule, a text function or `attr()` given a list
applying to each item, and custom properties: `var()` and `@config`'s, `add()`
gone from the spec, so from `Functions::DESIGNED` too. Each function is a file
in `functions/`, as Functions says. Specced with ctt: Source Gaps, built here:
`select()` ending on `::x` or a hash's entry giving values, a key two hashes
hold two of them; and `of` none reading none, `attr(x of none, fallback)` giving
the fallback.

`content` on a source pseudo-node, `content()` reading a source rule's own
place, and `key()` and `value()`, as
[declaration.md](lang/declaration.md#content) and
[function.md](lang/function.md#content) have them, so the source side is done
before the target builds on it.

## ctt: Defaults

`!default` on a declaration, editing only if still empty
([declaration.md](lang/declaration.md)).

- the parser already reads it (`TokenNonterminals#read_suffix`) and raises "not
  supported"; the run skips a value, a mark or a child node that's already
  there, in the places `auto` does, the history showing `unchanged`
- settle "still empty" first: missing only, as `auto` reads it, so a tree's `""`
  stays (the lean), or `""`, `0` and `[]` too
- a misplaced `!default` on an at-rule or a rule points at the rule's start
  (`14-layer/906-order-syntax-errors`), while every other error points at its
  token: point it at the `!default` then
- `!default` on a custom property waits for custom properties
  ([Calls](#ctt-calls))

## ctt: Declared Errors

`@error "message";` in a rule's block ([rule.md](lang/rule.md#error)): every
node the rule matches fails the build with the message, code `declared-error`,
once every rule of its pass has run; for baked's build-time checks, such as a
GET action with a body.

## ctt: Locations in JSON

A value's error inside a schema or tree file points at its line and column, and
one inside a tree written in place at its `{` ([errors.md](lang/errors.md));
invalid JSON points at where it breaks, in a file or in place.

## ctt: Unions and Enums

Unions of types and enums of strings (`size: number | "auto";`,
`severity: "low" | "high";`, [attribute.md](lang/attribute.md#values)),
an enum's value given as a string checked against the list, so a typo still
fails; a schema file's `anyOf` and `enum`.

## ctt: JSON Values

The `json` type and its literal values, any JSON value: a literal too, and
braces whose first token is a string, brackets, or `null`, a keyword, which only
an attribute typed `json` takes ([declaration.md](lang/declaration.md),
[attribute.md](lang/attribute.md#values)), for baked's free-form inline data;
`empty` on it; and JSON given to a node's place, building the node from it
([declaration.md](lang/declaration.md#from-json)).

## ctt: Functions

The text and list functions of [function.md](lang/function.md), its set first
revised to cover most of what CSS and JavaScript have, named the way the
[syntax](lang/README.md#about-the-syntax) says.
`plural`, `singular` and the word split are ported from Humanizer 3.0.10 (MIT,
baked's version or https://github.com/hrbrmstr/pluralize), its copyright and
licence notice kept in the file; a reference table generated by running
Humanizer (`dotnet` and the package are on this machine) checks them, every
playground name included.

Each function is a file in `functions/`, as `remove()` is, built on a list of
values, one or more: a list function registers in `Functions::LISTS`, and
`ListFunction#apply` grows past a list as the functions need.

Specced with ctt: Source Gaps, built here: `first()`'s default,
`first(list, default)`; `distinct(list)`; `without-words(text, words...)`,
`GetSettings` less `Get` and `Set` giving `Settings`; and
`insert(list, position, item)`, its position the one a layer's `index` takes,
which gains a number then, counting from 1, past the end last.

## ctt: Any Child Nodes

`node` on the source ([extension.md](lang/extension.md#child-nodes)): a child
node of any type, the rule naming it (`badge`, `badge { ... }`), `$Node` in a
schema file, and the tree storing its type under `$type`; export rules'
`type-key` renames that key. `any`, any value: a literal, JSON or a node with
its type, `$Any` in a schema file; read from a tree, an object in it is a node
when it maps to one, and JSON otherwise. Also `ref(node)`, a ref to a node of
any type ([cross-link.md](lang/cross-link.md#references)), a `$Ref` with no
`$type`.

## ctt: Schema Blocks

The rest of a `@source schema` block ([schema.md](lang/schema.md)): inline JSON
Schema, inline node types (one inside another, or nested in its `$defs`, named
`data-table--column`), and every imported schema merging by key in require
order, the last one winning today; a single child node in several trees merging
key by key ([tree.md](lang/tree.md#merging)).

## ctt: Export Rules

A tree's export by rules ([export.md](lang/export.md#tree)): `file` per node
and `type-key`, once the language has `concat()` and `attr()` for their paths.
`<options>` and `<tree-rules>` each get a parser of their own then, as two rules
of [cttl.ebnf.md](lang/cttl.ebnf.md) read each; `ExportParser` skips their
blocks until then. Specced with ctt: Source Gaps, built here: `::x` writes what
it holds, its key left out, a list as an array, a hash as an object (export.md's
File), `locale::texts` a locale's file.

## ctt: Selectors

What the domain and REST sheets lean on most ([selector.md](lang/selector.md)):

- `:not()`, `:has()` and `:is()`, as
  [Pseudo-extensions](lang/selector.md#pseudo-extensions) has them
- attribute selectors' range matchers (`[value>=100]`) and computed operands
  (`[id$=(var(--command-suffix))]`)
- `:source-type()` on target nodes (`button:method`)
- `#(expr)`, the computed `#name`, a list matching any of its items: the coding
  styles' name options read a custom property through it
  (`method#(var(--initializer-names))`)
- `:root`, `:scope`, `~` (on source nodes only), and a list's positions:
  `::x(...)`, `:first-child`, `:nth-child(n of S)` and the rest, on a node too
  (`class > method:nth-child(2)`), an attribute that isn't a list counting as a
  list of one

## ctt: Source Rules Live

With what the source gaps settled built, the coverage check's source rules run
but those needing relations, tested with real runs:

- the coverage check's rules that then run uncommented, each hitting a node of
  its `model.json`, and its `tree.yml` extended
- then a grammar probe run

## ctt: Build Relations

Build `rel()` and `opposite()` and test every source rule with real runs.

- relations and their roles, per [cross-link.md](lang/cross-link.md#relations),
  `rel(node, role)` too, a relation to a node of any type; `opposite()` on it
  `not-supported`
- reading them: `::x ->`, `..x` and `.role`
  ([cross-link.md](lang/cross-link.md#reading)), and `:rel()`
  ([selector.md](lang/selector.md))
- `label`, `id-property` and `initializer` are attributes in baked, but the
  coverage sheets reach them as roles, so the node playing the part needs no
  selecting: one-way relations, as its `abstractions.ctts` declares them
  (`label: rel(property, label)?;`)
- every rule of the check's domain and REST sheets live, its `tree.yml` holding
  baked's result for the model slice, and cttt's output carrying every value of
  the playground's KDL exports
- done with its trace, as marks have: per rule, hit or the first failing
  part; per declaration, won or lost to which rule, with file:line, order and
  reason; and `inspect source` reading it

---

milestone: source tree

---

## ctt: More Targets

UI is the first target schema; an API one (controllers, actions, parameters) and
a database one follow with no new mechanism, as the target is the sheet's own
node types and exports. Open:

- .NET-specific API details (binding, route constraints): plain attributes the
  generator interprets
- how the UI reads API facts: from an exported source tree (pipelined runs) or
  from the API target
- API values that aren't source nodes, the coverage check's former G11: an
  action's parameters hold entries no method parameter backs (LocateViaId's
  target id, `throwNotFound`, a locatable `child` renamed `childId`), built by
  target rules as nodes with no source

## ctt: Target Schemas

The target's schema and tree, as the source has them
([schema.md](lang/schema.md), [tree.md](lang/tree.md#target-tree)): `@target
schema`, `@import target schema`, `@target tree` and `@import target tree`,
loaded and checked as the source's are, and `target-id`, naming the attribute
holding a target node's ID, as `source-id` does the source's
([tree.md](lang/tree.md#id)). No rules yet: a target tree is what its schema,
files and in-place blocks give.

## ctt: Families

Families, in target and source schemas alike
([schema.md](lang/schema.md#family)): `panel family { data-panel;
data-container; }` at a schema's top level, its members node types defined in it
or bare names, another family's members counting too; families and node types
sharing one namespace, `family-conflict`; blocks merging by key, so a later
sheet adds members and a type sits in several families; membership only, no
attributes or inheritance; a family still empty once every sheet merges,
`empty-family`. A bare name adds nothing, taking the kind its name has
elsewhere, else an empty node type, inline inside a node type's block. Cases in
`02-schema`'s `2xx`; `lang/specs/82-families` passes with ctt: Target Rules.

A type selector naming a family behaves exactly as `:is()` of its members, a
member family's too, `panel` as `:is(data-panel, data-container)`
([selector.md](lang/selector.md)).

A ref or relation to a family, `ref(component)`, takes a node of any member,
`wrong-node-type` for another, a relation's `opposite()` `not-supported` there
([cross-link.md](lang/cross-link.md)).

A family in a schema file, a top-level `$def` holding only a `oneOf` of `$ref`s,
read as a family ([schema.md](lang/schema.md#json-schema)).

A field can take a family by name, as in `content: component;`. It works as a
`node` field does, but takes only the family's members, and a node of another
type is a `type-mismatch`. A union can hold a family, as in `title: string |
data;`. A list or hash of a family works as a list or hash of `node` does. A
node in a family field carries the type key
([extension.md](lang/extension.md#child-nodes),
[attribute.md](lang/attribute.md#values)).

## ctt: Map Rules

Build the target tree ([transformation.md](lang/transformation.md)), on ctt:
Target Schemas: `@map` rules filling a target node's lists with source nodes,
each item attached to its source ([target.md](lang/target.md#map-rules)), the
tree built depth first, a required child node built by itself on its parent's
source, and orders on map rules.

- the build and configure phases apart per node: the source runs them as one
  list of steps sorted by tier, then phase (`Layers#value`); the target builds
  each node, its subtree, then configures it
  ([transformation.md](lang/transformation.md#target-tree)), so `Program` needs
  them apart
- built in the shape the speed work needs ([speed.md](docs/speed.md)): selectors
  matched top-down through one automaton, each node's context state and key
  known on entering it, even before a cache uses them
- done with their trace, as for relations, per rule and node, and `inspect map`
  reading it, headed as [inspect.md](docs/inspect.md#the-target) shows, the
  source line's parentheses gray on a terminal

## ctt: Target Rules

`@target` rules ([target.md](lang/target.md#target-rules)): giving node types to
`node` attributes and list items, configuring primitives, `content` and `::x`
ending a selector ([declaration.md](lang/declaration.md#content)), and
`content()` reading a target's source, on what ctt: Calls built for the source.

- their trace, and `inspect target` reading it, as `inspect map` does
- a probe gap (2 runs): a query page can't be expressed without `plural()`, and
  which nodes get a page is unsaid; map rules and the functions settle it, so
  check the probe's task against them
- settle then: the error a target rule's `remove(select(...))` gives, since only
  source and map rules take it

## ctt: Mapped Values

Values and hash maps given to a target node's lists, as
[target.md](lang/target.md#values) has them: a position per value or node,
attached to it and filled by a target rule's `content:`, `required-missing` when
none does, and a node per hash entry, its key the ID and `content()` its value.

- settle then: whether a language no rule added a key for writes `{}` or no file
  ([examples](lang/examples/README.md#locale))

## ctt: Target Export

The target tree's export ([export.md](lang/export.md)), and the UI sheet tested
with real runs, as for the source: the exports write the playground's
`*.page.json` and `locale.*.json` (baked's `ui/playground/.baked/`), in baked's
new shape.

- make `lang/specs/80-locale` pass, the locale as baked writes it, and take it
  out of `IGNORED_FIXTURES`; the last item it needs, it also waits for the
  earlier ones' text functions, `select()` in values, custom properties,
  `:root`, `#(...)` and export rules
- additional:
  - allow import to import a file into an existing root path. idea is, to allow
    cttt to import what it exports. for instance, the export can export per
    page, but import can't import multi page json files into a tree under pages
    attribute

## ctt: Target Selectors

Target spefici selector list ([selector.md](lang/selector.md)):

- `:target-is()` and `:target-not()`, a path matched against a target node's
  own ancestors (`button:target-not(form-page *)`), `target-only-selector` on a
  source node; `:is()`, `:not()` and `:has()` read the source on a target too
  ([On a target](lang/selector.md#on-a-target))

## ctt: Heavy Probe

The AI benchmark drafted in [misc/evals/README.md](misc/evals/README.md).

---

milestone: target tree

---

## ctt: Schema Exports

`@export source schema` and `@export target schema`, with `dialect`
([export.md](lang/export.md#schema)): `dialect: plain` writes marks as their
value's type and refs and relations as strings, so a reader that knows nothing
of the language gets a plain schema.

A family written as a top-level `$def` holding only a `oneOf` of its members'
`$ref`s, each member requiring its type key, `"$type": { "const": "Text" }`, so
the `oneOf` never matches two ([export.md](lang/export.md#type-key)).

## ctt: Performance

Any run under 100 ms on the reference machine (i9-11900H, 8 cores / 16 threads,
32 GB) for a mid-size project (size to pin down); measurements and the ideas
still to try are in [docs/speed.md](docs/speed.md), the target's memoized
subtrees and content-addressed exports first.

## ctt: Incremental Evaluation

Between runs, coarse to fine: per file, per page, per node
([docs/speed.md](docs/speed.md#incremental-evaluation)).

## ctt: Guest Mode

A parent process, such as baked's dotnet and npm tools, starts cttt with
`--guest` (or `CTT_GUEST=1`) and talks to it over a JSON protocol instead of
files and stdout. No functions cross it: the language's functions are all its
own, with no plugins to extend them (decided 2026-11-15).

What carries over from the dropped plugin design:

- JSON-RPC 2.0 over stdin and stdout, each message framed as in LSP: a
  `Content-Length` header, a blank line, the JSON. Both sides answer
  asynchronously, matching responses by ID; cttt's stdout is the protocol only,
  its stderr a log.
- baked installs the cttt version it pins on first use and runs it directly,
  keeping AGPL out of its package graph: `dotnet tool exec` costs about 2 s a
  run and `npm exec` 260-400 ms, against an installed binary's few ms.
- The tools' dumps, assemblies to `model.json` and Vue components to
  `components.ctts`, are baked's, never cttt's.
- A process that stays up pays off with watch and incremental evaluation
  ([docs/speed.md](docs/speed.md)).

Open: what the parent and cttt exchange (a run's inputs, its exports,
inspect's answers), and whether one process serves one run or many.

---

milestone: product maturization

---

## ctt: First Release

- Move the repo to `mouseless` and make it public, then change every
  `cihandeniz/ctt` reference to `mouseless/ctt`: the install scripts, the
  README's commands, `.agents/specific.md`. The Makefile's
  `cihandeniz/config-files` and local paths such as the nvim README's stay.
- Uncomment the five platforms in `regular-checks.yml`'s Pick Platforms, so
  `main` and `release/*` build and test on every platform a release ships;
  other branches stay on Linux x86_64.
- Delete `os-checks.yml`, the check run by hand on picked platforms, once
  `regular-checks.yml` runs them all.
- Once the repo is public, the scripts in `misc/install/` download with `curl`
  and `Invoke-WebRequest` only: drop their `gh` path, and fetch the script with
  `curl ... | sh` and `irm ... | iex` in `README.md` and
  [docs/cli.md](docs/cli.md#install) instead of `gh api`.
- A Nuxt docs site at `ctt.mouseless.codes`, as baked has, deployed the way
  mouseless.org is, not to GitHub Pages; baked's site moves the same way. A
  `.theme/` generates it from `docs/` and `lang/` (`npm run
  generate:production`), and on each release `publish.yml` uploads
  `.theme/.output/public` over SFTP to `/var/www/ctt.mouseless.codes` on the
  server, removing files no longer there (mouseless.org's `deploy.yml` uses
  `wangyucode/sftp-upload-action`, its password in a secret).
- To discuss when the time comes: how CI logs into the server, for this site
  and the apt repository alike: as mouseless.org does, `root` with a password,
  or with an SSH deploy key limited to the upload folders.

## tap: Homebrew

`mouseless/homebrew-tap`, mouseless's one Homebrew tap, for all its tools, as
`mouseless/editors` is for editors. It holds a formula per tool, under
`Formula/`, and a README listing them. `cttt.rb` installs the release's archive
for the machine, macOS or Linux, x86_64 or arm64, checked by its SHA256. Users
run `brew install mouseless/tap/cttt`.

A tool's release opens a pull request here, from a `release/<tool>-v<version>`
branch its own workflow pushes. The tap's checks run on it, `brew audit` and an
install test on macOS and Linux, and it merges by itself once they pass
(auto-merge): the tool's own release was the reviewed step.

## ctt: Packages

After the first release, with the repo public and moved to `mouseless`:
Homebrew, winget and an apt repository, each pulling from the release's
archives; anywhere else, the install script. Every ctt release ships them all:
`publish.yml` updates each one in the same run as the GitHub release, never by
hand. The dotnet and npm tools are baked's, never this repo's. All free, no
signing needed:

- Homebrew: on each release, `publish.yml` pushes a `release/cttt-v<version>`
  branch to `mouseless/homebrew-tap`, the `cttt` formula bumped to the new
  version and checksums, and opens a pull request there ("tap: Homebrew").
  Writing to another repo takes a GitHub App on the `mouseless` org, with
  contents and pull-request write access to the tap, its key in a repo secret;
  the default `GITHUB_TOKEN` can't.
- winget: a PR adding a manifest to `microsoft/winget-pkgs`, written by
  `wingetcreate`, the zip's portable `cttt.exe` as the installer; after the
  first by hand, each release's `wingetcreate update --submit`, with a token in
  a repo secret.
- apt: an apt repository at `apt.mouseless.org`, mouseless's one for all its
  tools, so `apt update` brings each new version, hosted on the user's cloud
  server as static files behind its web server. `publish.yml` builds a `.deb`
  of each static Linux binary with `nfpm`, builds and signs the index in CI
  with a GPG key in a repo secret, and uploads them to the server, logging in
  as the docs site does, so the server only serves files; users add the key
  and the source once, then `apt install cttt`.

## editors: Editors

After the first release, with the repo public: editor plugins, nvim, vim and
vscode only, in `mouseless/editors`, one repo for every mouseless language, as
`mouseless/homebrew-tap` is for packages; `misc/editors/` moves there.
Guillemets joins it too, for `.guil.md` only: a generic name like `.template.md`
would colour other projects' files.

Its vim and nvim folders sit at its root, each language's files beside the
others', so a plugin manager needs no extra config; `tree-sitter-cttl/` and
`vscode/`, one extension for every language, sit beside them. Editors load a
language's files only when a file of its type opens, so carrying every language
costs a user nothing.

Each colours sheets from [cttl.ebnf.md](lang/cttl.ebnf.md) and shows `cttt
check`'s diagnostics (`file:line:col: severity: message [code]`):

- nvim: a tree-sitter grammar from the EBNF replaces today's regex syntax, with
  highlights, folds and indents, tested on every `.ctts` in the repo; `cttt
  check --format json` on save fills `vim.diagnostic`.
- vim: the regex syntax, `ftdetect` and `ftplugin` as nvim has them today, and
  `makeprg=cttt check` with an `errorformat` for the quickfix list.
- vscode: an extension with a TextMate grammar from the EBNF, a language
  configuration (comments, brackets), and `cttt check --format json` on save
  as problems; its `.vsix` on the GitHub release too.
- Publishing, all free: vim and nvim install from `editors`, by plugin manager;
  vscode goes to the Visual Studio Marketplace and Open VSX under the
  publisher `mouseless`. The Marketplace takes a token from a free Azure
  DevOps organisation (Marketplace, Manage) in a repo secret, for `npx
  @vscode/vsce publish`; Open VSX, an Eclipse account and the `mouseless`
  namespace, claimed as verified by an issue on its repo.
- Registering `.ctts`: a PR to `vim/vim` adding it to `filetype.vim`, the syntax
  file with it, which covers both editors, as Neovim takes them from Vim's
  runtime; listing the tree-sitter grammar in nvim-treesitter, from its
  subfolder through `location`, after checking its contributing rules (it
  wants a maintained, released parser). Neither has an adoption bar;
  maintainers want the format public.
- lazy.nvim and LazyVim: `{ "mouseless/editors" }` in a user's config.

---

milestone: distribution

---

## ctt: Simplify for baked

When baked adopts cttt, simplify what the coverage check mimics on purpose
([misc/evals/baked-coverage/](misc/evals/baked-coverage/README.md#scope)): state
conventions overwrite, such as an action's name, and side effects.

---

milestone: adopt in baked

---

## ctt: Richer Cross-links

What [cross-link.md](lang/cross-link.md) leaves out for now: a union as a ref's
or relation's far end, `ref(text | icon)`; and `opposite()` on a relation to a
family or to `node`, which needs its way back and its role to land on each
member, current and later ones, or on every node type, though a family holds no
attributes.

## ctt: Nested Collections

`*` and `#` stack to any depth, mixed too, each wrapping what comes before it:
`string**` a list of lists, `string*#` a hash of lists, `string###` a hash of
hashes of hashes, `string*#*###*`; the JSON nests the same way, `[["a"]]`,
`{ "a": { "b": "x" } }`, a schema file nesting `items` and
`additionalProperties`. It stacks the one-level hashes and hash addresses of
ctt: Source Gaps.

Addresses, settled 2026-11-18: each `#` of a type is a `>` step and `*` none,
so `string*#*###*` is `::x > #a > #b > #c > #d`; a list is no level, its items'
children under the list's parent, and no address picks one item, so `::x > #a`
on `string#*` gives `a` from every item; a type with no `#` is addressed only
whole, `::x`. On a node type the first `#` is the node's own ID and each later
one a pseudo-node: in `button##`, `::actions > #danger > #save` is a
pseudo-node, then the button; in `button#*` IDs are unique per group only, and
`::actions > #save` gives every group's.

Open: a nested child node's ref ID, as `button#*`'s IDs repeat across groups.
Proposed, not settled: refs and relations take a single `*`, never nested, an
`invalid-type` otherwise.

A rule writes a nested collection by commas, one more per level, counting from
the innermost, `,` splitting its items or entries, `,,` the level holding it,
and so on; a space only joins a key to its value, one key per hash level. One
level stays as today, `aliases: "a", "b";`, `texts: "k" "v", "k2" "v2";`:

```css
locale { rows: "a", "b",, "c"; }                         /* string**: [["a", "b"], ["c"]] */
locale { cube: "a",, "b",,, "c"; }                       /* string***: [[["a"], ["b"]], [["c"]]] */
locale { pages: "k1" "v1", "k2" "v2",, "k3" "v3"; }      /* string#*: [{ "k1": "v1", "k2": "v2" }, { "k3": "v3" }] */
locale { groups: "a" "x", "y",, "b" "z"; }               /* string*#: { "a": ["x", "y"], "b": ["z"] } */
locale { nested: "a" "b" "x", "c" "y",, "d" "e" "z"; }   /* string##: { "a": { "b": "x", "c": "y" }, "d": { "e": "z" } } */
```

A call's arguments split the same way, and a call applies at the level where it
stands: an entry's value can be one, working on what that key holds, and
`remove()` on a hash takes keys out:

```css
locale { rows: append("d", "e",, "f"); }   /* adds ["d", "e"] and ["f"] */
locale { rows: remove("c"); }              /* takes out every list equal to ["c"] */
locale { groups: "a" append("z"); }        /* adds "z" to key a's list */
locale { groups: "a" remove("x"); }        /* takes "x" out of key a's list */
locale { texts: remove("a"); }             /* takes key a out of a hash */
```

None of it is in lang/ yet: write the spec first, settling what's open, then
build it.

## ctt: Crystal Style Rules

In [.agents/crystal.md](.agents/crystal.md), as decided.

## ctt: Agent Tools

`--query <selector>`; `--lint` (unmatched rules, always-losing declarations,
`!override` overuse); a diff between two rule sets; a rule's reason (its
comment) in every message about it. `--format` to format the `.ctts` files like
a css file (will reuse whatever already exists)

## ctt: Infer Schema From Tree

With no schema in the sheets, the run infers one from the source tree, so a tree
alone is enough to start: a list's key names its items' node type, singular
(`pages` holds `page` nodes), and each attribute takes its values' data type.
Could move up to right after the heavy probe.

## ctt: Setters in Misses

Ask the user: should `inspect --misses` without `::x` also list a child node's
attributes (`ui-route`'s `path` and `title`) under it? Not needed yet.

## ctt: Runnable Examples

Two outside evaluations (2026-11-11), reading the docs alone, found every page
mixing built and planned features, so an agent learning from them writes sheets
that fail with "not supported yet"; the language README's walkthrough uses
`@map`, `@target` and functions that don't run. A set of examples that run
today, kept apart from the planned ones and checked by `make test`.

---

milestone: later

---

## config-files: Group-Writable Files

`setup-claudedev-sandbox.sh` never makes top-level files group-writable, and
its check only looks at folders.

---

milestone: outside this repo

---
