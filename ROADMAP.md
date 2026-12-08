# Roadmap

Prototyping; `v0.0.0` released on GitHub, from a `release/*` pull request.

**Strategy.** Grow the language on baked's real conventions until it holds
everything baked needs, in the order that brings the most of the coverage
check's rules to life: selectors, functions, then the rest. A heavy probe closes
it: an agent builds real Vue pages for a fixed backend API, once with cttt and
once without, and its result steers what comes after. Then release it and move
baked onto ctt, fixing every gap found along the way; distribution waits until
baked runs on it.

This week's items are in [PLAN.md](PLAN.md), not here; every eval run adds its
agent's spec gaps to the one in progress.

## ctt: Families

Families, in target and source schemas alike, as
[schema.md](lang/schema.md#family), [selector.md](lang/selector.md),
[cross-link.md](lang/cross-link.md),
[extension.md](lang/extension.md#child-nodes) and
[union.md](lang/data-types/union.md) have them. Cases in `02-schema`'s
`2xx`; `lang/specs/82-families` passes with it.

- `auto` and `auto { ... }` on a family are a `type-mismatch`, as on a `node`
  ([declaration.md](lang/declaration.md#building-child-nodes)). A line in that
  error's case.
- a family in a union, baked's `json | data?` among them
  ([union.md](lang/data-types/union.md)), on what ctt: Node Unions built.

## ctt: Target Selectors

`:target-is()` and `:target-not()`, as
[selector.md](lang/selector.md#pseudo-extensions-target-only) has them.

## ctt: More Targets

UI is the first target schema; an API one (controllers, actions, parameters) and
a database one follow with no new mechanism, as the target is the sheet's own
node types and exports. The UI reads API facts through pipelined runs (decided
2026-11-23): the .NET run, baked's .NET tool with cttt in guest mode, exports
the enriched source schema and tree, and the API target for the REST code; the
UI run, baked's npm tool with cttt in guest mode, imports the source schema and
tree. baked's two passes, attribute conventions then the rest, both happen in
the .NET run: `!global min` stands in for the attribute pass while that pass
only builds, and should it ever need its own phases, the .NET side splits into
two runs too. Open:

- .NET-specific API details (binding, route constraints): plain attributes the
  generator interprets
- API values that aren't source nodes, the coverage check's former G11: an
  action's parameters hold entries no method parameter backs (LocateViaId's
  target id, `throwNotFound`, a locatable `child` renamed `childId`), built by
  source rules as source child nodes, which map rules then map, as the target
  never builds without a source

## ctt: UI Sheet Runs

The UI sheet tested with real runs, as for the source: the exports write the
playground's `*.page.json` and `locale.*.json` (baked's
`ui/playground/.baked/`), in baked's new shape, on the built `@export target
tree`.

- make `lang/specs/80-locale` pass, the locale as baked writes it, and take it
  out of `IGNORED_FIXTURES`: the last item it needs
- settle where the `l` texts live. Baked gives a text only where it builds the
  component. The coverage sheets give them on the source, to every member, so
  111 of 144 aren't in `locale.en.json`. A source rule can't see the target.
  So either target rules give them on the component node, or the locale export
  takes only the texts a built component reads. No new syntax either way.
  Two more wait on the same: `ux/data-table-defaults.ctts` renames an action's
  event, and baked does it only in a table's actions. `ux/actions-as-buttons.ctts`
  gives a `back` alias, for a form page's title only.

## ctt: Heavy Probe

The AI benchmark drafted in [misc/evals/README.md](misc/evals/README.md).

---

milestone: target specifics

---

## ctt: Performance Gate

Any run under 100 ms on the reference machine (i9-11900H, 8 cores / 16 threads,
32 GB) for a mid-size project (size to pin down); measurements and the ideas
still to try are in [docs/speed.md](docs/speed.md), the target's memoized
subtrees and content-addressed exports first.

- GC off for a one-shot run, on in guest mode, a memory ceiling turning it back
  on as a big project's memory grows unbounded: on B (2026-12-02,
  `GC_DONT_GC=1`), nodes built on 10,000 types saved 46 ms of 476 for 652 MB
  against 407, and on 1,000 types nothing, for 71 MB against 47.
- compact output: an export written without indentation, how a sheet asks for it
  to settle; writing took 130 ms of a 40 MB pretty-printed export's run
  ([docs/speed.md](docs/speed.md#still-to-come))
- additional: Incremental Evaluation
  - Between runs, coarse to fine: per file, per page, per node
    ([docs/speed.md](docs/speed.md#incremental-evaluation)).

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
  [docs/tool.md](docs/tool.md#install) instead of `gh api`.
- A Nuxt docs site at `ctt.mouseless.codes`, as baked has, deployed the way
  mouseless.org is, not to GitHub Pages; baked's site moves the same way. A
  `.theme/` generates it from `docs/` and `lang/` (`npm run
  generate:production`), and on each release `publish.yml` uploads
  `.theme/.output/public` over SFTP to `/var/www/ctt.mouseless.codes` on the
  server, removing files no longer there (mouseless.org's `deploy.yml` uses
  `wangyucode/sftp-upload-action`, its password in a secret).
  - user's note: ask for a logo that discussed in another session
  - keep the website very simple (like vim's, go's or crystal's page)
    - except that use mouseless brand
- To discuss when the time comes: how CI logs into the server, for this site
  and the apt repository alike: as mouseless.org does, `root` with a password,
  or with an SSH deploy key limited to the upload folders.

---

milestone: product maturization

---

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
- Answering several `inspect --misses` questions on one run, it keeps the
  replay's copy of the tree from before the run and that copy's node index,
  built anew for every question today.

Open: what the parent and cttt exchange (a run's inputs, its exports,
inspect's answers), and whether one process serves one run or many.

## ctt: Simplify for baked

When baked adopts cttt, simplify what the coverage check mimics on purpose
([misc/evals/baked-coverage/](misc/evals/baked-coverage/README.md#scope)): state
conventions overwrite, such as an action's name, and side effects.

---

milestone: adopt in baked

---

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

Editor plugins, nvim, vim and vscode only, in `mouseless/editors`, one repo for
every mouseless language, as `mouseless/homebrew-tap` is for packages;
`misc/editors/` moves there. Guillemets joins it too, for `.guil.md` only: a
generic name like `.template.md` would colour other projects' files.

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

## ctt: XML & KDL Trees

A tree written as XML (and KDL), in the shape selectors see it: a node is an
element named after its node type, a primitive an XML attribute, and an
attribute holding nodes, a single child node or a list alike, an `<attr #name>`
element around them, which `>` steps through as it does a place (`class >
method`):

```xml
<cttl note="top">
  <attr #classes>
    <class id="Order" entity="true">
      <attr #ui-route>
        <ui-route path="/orders"/>
      </attr>
      <attr #methods>
        <method id="Cancel"/>
        <method id="Delete" dangerous="true"/>
      </attr>
    </class>
  </attr>
</cttl>
```

`#name` is HTML, as Vue's `<template #slot>` is, not strict XML. Not settled:
where it's used (import, export, inspect). `name="classes"` is the long and xml
form, and should be supported on `<attr name="classes">...</attr>`.

> [!NOTE]
>
> JSON would be a text content under an `<attr>` tag.

For source and target trees, there should be a lang support to switch to xml:

```css
@source tree xml { /* or kdl */
  <cttl note="top">
    ...
  </cttl>
}

@target tree json {
  { ... }
}
```

- Trees will still merge
- Consider XML Schema support on top of JSON Schema

## ctt: Nested Collections

`*` and `#` stack to any depth, mixed too, each wrapping what comes before it:
`string**` a list of lists, `string*#` a hash of lists, `string###` a hash of
hashes of hashes, `string*#*###*`; the JSON nests the same way, `[["a"]]`,
`{ "a": { "b": "x" } }`, a schema file nesting `items` and
`additionalProperties`. It stacks the one-level hashes and hash addresses, both
built.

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
level stays as today, `aliases: "a", "b";`, `texts: "k" "v", "k2" "v2";`.

Beside the commas, a readable form, opened by a `-` ending the line after the
attribute's name, the only place where lines and indentation count: the outer
level an item per line, a key heading the lines it holds, indented one more, a
`-` heading those of an item with no key, and the `;` on its own line under the
attribute's name ending it.

The parser reads its depth from each line's first token, as every token knows
its column; a `-` before a line break, a negative sign or a name's joint
nowhere else, becomes a token of its own.

Each sample in the comma form, on one line and then over lines as any value
may be, and in the readable form:

```css
/* string**: [["a", "b"], ["c"]] */
locale { rows: "a", "b",, "c"; }
locale {
  rows:
    "a", "b",,
    "c";
}
locale {
  rows: -
    "a", "b"
    "c"
  ;
}

/* string#*: [{ "k1": "v1", "k2": "v2" }, { "k3": "v3" }] */
locale { pages: "k1" "v1", "k2" "v2",, "k3" "v3"; }
locale {
  pages:
    "k1" "v1", "k2" "v2",,
    "k3" "v3";
}
locale {
  pages: -
    "k1" "v1", "k2" "v2"
    "k3" "v3"
  ;
}

/* string*#: { "a": ["x", "y"], "b": ["z"] } */
locale { groups: "a" "x", "y",, "b" "z"; }
locale {
  groups:
    "a" "x", "y",,
    "b" "z";
}
locale {
  groups: -
    "a" "x", "y"
    "b" "z"
  ;
}

/* string##: { "a": { "b": "x", "c": "y" }, "d": { "e": "z" } } */
locale { nested: "a" "b" "x", "c" "y",, "d" "e" "z"; }
locale {
  nested:
    "a"
      "b" "x",
      "c" "y",,
    "d"
      "e" "z";
}
locale {
  nested: -
    "a"
      "b" "x"
      "c" "y"
    "d"
      "e" "z"
  ;
}

/* string***: [[["a", "b"], ["c"]], [["d"], ["e", "f"]]] */
locale { cube: "a", "b",, "c",,, "d",, "e", "f"; }
locale {
  cube:
    "a", "b",,
    "c",,,

    "d",,
    "e", "f";
}
locale {
  cube: -
    -
      "a", "b"
      "c"
    -
      "d"
      "e", "f"
  ;
}
```

`empty` stands as an item where a nested collection holds an empty one, the one
thing commas alone can't write:

```css
/* string**: [["a"], [], ["c"]] */
locale { rows: "a",, empty,, "c"; }
locale {
  rows:
    "a",,
    empty,,
    "c";
}
locale {
  rows: -
    "a"
    empty
    "c"
  ;
}
```

To settle: a tab inside the readable form, one column or refused; and the
error a line indented between two levels gets.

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

## ctt: Infer Schema From Tree

With no schema in the sheets, the run infers one from the source tree, so a tree
alone is enough to start: a list's key names its items' node type, singular
(`pages` holds `page` nodes), and each attribute takes its values' data type.
Could move up to right after the heavy probe.

## ctt: Richer Cross-links

What [cross-link.md](lang/cross-link.md) leaves out for now: a union as a ref's
or relation's far end, and `opposite()` on a relation to a family or to `node`.
A ref or relation in a union, as in `ref(order) | ref(invoice)`, is an
`invalid-type` until then ([union.md](lang/data-types/union.md)).

## ctt: Setters in Misses

Ask the user: should `inspect --misses` without `::x` also list a child node's
attributes (`ui-route`'s `path` and `title`) under it? Not needed yet.

## ctt: Agent Tools

`--query <selector>`; `--lint` (unmatched rules, always-losing declarations,
`!override` overuse); a diff between two rule sets; a rule's reason (its
comment) in every message about it. `cttt format` to format the `.ctts` files
like a css file (will reuse whatever already exists), `--format` being the
output's ([tool.md](docs/tool.md#options))

## ctt: Skills

Two agent skills, each thin over `cttt help` so no rule has a second owner:
- **Writing sheets.** When it applies: a `.ctts` file, or rules asked for a
  tree. It reads `cttt help` first, then only the topics the task needs. It
  loops write, `cttt check`, `cttt run`, then `inspect --misses` when a value
  is wrong, never guessing. It names the traps the grammar probe keeps finding,
  each pointing at its topic, and comments out the unbuilt under
  `// waits for:`.
- **Metaprogramming with `cttt`.** When it applies: the same shape three times
  or more, driven by a model. It dumps the model to JSON, writes the
  convention as sheets through the skill above, renders the target tree to
  files outside ctt, and diffs the output against the hand-written copies
  before deleting them. It says when not to: two copies, or no stable model.

`cttt` ships the first, `cttt help skill` or `cttt skill install`, so its
version follows the binary's. The grammar probe gains an arm with it loaded;
the second is the heavy probe's "with cttt" arm
([Heavy Probe](#ctt-heavy-probe)).

## ctt: External Refs

A `$ref` into another file, `common.json#/$defs/Base`, is valid JSON Schema,
but ctt fails it as [not-supported](lang/errors.md#not-supported). The import
loads that file, resolved against the schema's own place, and takes the
definition the pointer names.

## ctt: Local Schema

A helper attribute or node type a sheet declares for its own rules shows to
every sheet and in the output tree. One case:
- `extension-via-locatable-initializer.ctts` in the coverage sheets declares
  `id-info { original: rel(id-info)?; }`, a relation to the locatable's.
- It copies the node's attributes through that relation, as baked copies the
  `IdProperty` attribute whole.

A `local` attribute or node type is seen only by its own file, which alone
reads, writes or builds it. It's never exported. The word goes before its name:
- `id-info { local original: rel(id-info)?; }`
- `local helper { ... }`, and so its nodes too

`local`, after CSS Modules' `:local`:
- `private` reads as C# or Java.
- A leading `-` means vendor-specific in CSS, and sits next to `--x` and an
  order's `-10`.
- Vue's `scoped` sits next to `:scope` and `scope()`, which mean a node.

An attribute alone has a second way, to choose against it: a custom attribute
holding a node or a relation. Today `--x` never holds one
([declaration.md](lang/declaration.md)). It's never exported, but it's scoped to
a node and its children, not a file.

## ctt: Declaration Allows

`!allow-` on a declaration, covering it alone, as in `width: attr(size)
!allow-mixed-type;`. It would take the codes a declaration raises:
`mixed-type`, `reads-later` and `missing-item`, before the order as a rule's
does. Today `!allow-` goes on at-rules and rules alone
([rule.md](lang/rule.md#allowed-codes)), and on a declaration it's a syntax
error.

> [!WARNING]
>
> A declaration already takes `!default` and an order, so a third flag makes a
> crowded tail, as in `title: attr(note) !default !allow-reads-later
> !override;`, and an order among the three to settle and remember.

---

milestone: later

---

## config-files: Group-Writable Files

`setup-claudedev-sandbox.sh` never makes top-level files group-writable, and
its check only looks at folders.

---

milestone: outside this repo

---
