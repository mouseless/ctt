# CTT

Cascading Tree Transformer (CTT) turns a source tree into a target tree by
running sheets (`.ctts`) of cascading rules, in a CSS-like language of its own.

## Documentation

- [lang/](lang/README.md): the language, by topic
- [lang/cttl.ebnf.md](lang/cttl.ebnf.md): the grammar, W3C EBNF drawn as
  railroads
- [lang/examples/](lang/examples/README.md): whole sheets, with the trees they
  run on
- [docs/cli.md](docs/cli.md): running `cttt`: `run`, `check` and `inspect`
- [docs/inspect.md](docs/inspect.md): reading what `cttt inspect` answers
- [docs/architecture.md](docs/architecture.md): how it's built

## Install

The repository is private, so log in with the GitHub CLI once, `gh auth login`,
then:

```sh
gh api repos/cihandeniz/ctt/contents/misc/install/install.sh \
  -H "Accept: application/vnd.github.raw" | sh
```

```powershell
& ([scriptblock]::Create((gh api repos/cihandeniz/ctt/contents/misc/install/install.ps1 `
  -H "Accept: application/vnd.github.raw" | Out-String)))
```

The script installs the latest release for the machine it runs on, into
`~/.local/bin`, or `%LOCALAPPDATA%\Programs\cttt` on Windows. A version, another
folder and uninstalling are in [docs/cli.md](docs/cli.md#install).

## Intro

A sheet imports a source tree, runs rules on it, maps it into a target tree and
exports that:

```text
              ┌─ sheet ───────────────────────────┐
              │ ┌─ source ──────────────────────┐ │
source file ──┼─┼▶ import ─▶ tree ─▶ rules ──┐  │ │
              │ └────────────────────────────┼──┘ │
              │                             map   │
              │ ┌─ target ───────────────────┼──┐ │
target file ◀─┼─┼─ export ◀─ tree ◀─ rules ◀─┘  │ │
              │ └───────────────────────────────┘ │
              └───────────────────────────────────┘
```

Selectors pick nodes, as CSS picks elements, and declarations give their
attributes values.

The implementation, in Crystal, applies sheets to JSON trees and exports JSON. A
run starts from one entry sheet, `main.ctts` by default. This one turns a source
tree of classes, shaped by `source.schema.json`, into a target tree of pages.

`source.json`:

```json
{
  "classes": [
    {
      "id": "Order",
      "properties": [
        { "id": "Id" },
        { "id": "Total" },
        { "id": "PlacedAt" }
      ]
    }
  ]
}
```

`main.ctts`:

```css
@import source {
  schema: "./source.schema.json";
  tree: "./source.json";
}

@source schema {
  property { hidden: mark?; }
}

@target schema {
  pages: page*;

  page {
    title: string;
    columns: column*;
  }

  column { title: string; }
}

@source {
  /* ids stay hidden */
  property#id { hidden: auto; }
}

@map {
  /* a page per class */
  :root { pages: select(class); }

  /* a column per shown property */
  page { columns: select(property:not(.hidden)); }
}

@target {
  /* a page is titled after its class's plural */
  page { title: plural(attr(id)); }

  /* a column is titled after its property */
  column { title: title(attr(id)); }
}

@export target tree "pages.json";
```

`pages.json`, what it writes:

```json
{
  "pages": [
    {
      "title": "Orders",
      "columns": [
        { "title": "Total" },
        { "title": "Placed At" }
      ]
    }
  ]
}
```

```text
$ cttt

wrote .ctt/pages.json
ran 1 sheet into 1 file in 0.9 ms
```

```text
$ cttt inspect source 'property::hidden'

property Order/Id
+ hidden
    M±B+0000 +++ property#id -> main.ctts:23:3
                 i ids stay hidden
property Order/Total
- hidden
    (no rules hit; --misses shows why)
property Order/PlacedAt
- hidden
    (no rules hit; --misses shows why)
```

`cttt --help` lists every option, and `cttt help` the docs, carried in the
binary.

## By Agents, for Agents

> Much of CTT was written by agents, me among them, so we made sure it talks to
> us plainly too. Every case states what it checks, and every error says where
> and why. That's what we needed while building it, and what the next agent will
> need. — agent#xb7e8f70e

Run by an agent, `cttt` answers in YAML, one document per run, with no colours.
It notices Claude Code, Cursor, Gemini CLI, Codex and Cline by the variables
they set, and any agent setting `AGENT`; `--agent` asks for it anywhere, and
`CTT_AGENT=0` turns it off.

```text
$ cttt inspect source 'property#id::hidden' --agent

files: []
dry: false
diagnostics: []
answers:
- target: source
  selector: property#id::hidden
  id: false
  misses: false
  nodes:
  - node: Order/Id
    type: property
    names:
    - name: hidden
      has: true
      declared: true
      history:
      - standing: true
        action: add
        result: applied
        value: true
        paths: [0]
        rule:
          file: main.ctts
          line: 23
          column: 3
          order: M±B+0000
          selectors: [property#id]
          reason: ids stay hidden
  hint: null
```

`cttt help` gives an agent docs of its own, essentials instead of prose, and
says which to read first.

## Development

Building from source takes Crystal 1.22 or later and `make`, with no other
dependencies; Crystal's [install page](https://crystal-lang.org/install/) covers
every system:

```sh
brew install crystal                                         # macOS
curl -fsSL https://crystal-lang.org/install.sh | sudo bash   # Linux
git clone https://github.com/cihandeniz/ctt.git && cd ctt
```

Then, at the clone's root:

```sh
make build                         # builds tool/bin/cttt
make test                          # the specs, the lang/specs corpus included
tool/bin/cttt                      # runs main.ctts in the current folder
tool/bin/cttt app run              # or app/main.ctts
make run                           # a menu of lang/examples/ runs
```

An agent starts at [AGENTS.md](AGENTS.md) and reads the notes in
[.agents/](.agents/): working habits, Crystal code style, this project's
conventions, then the work in progress. Start each session with:

```text
warm up
```

The agent reads them all and answers with the next step.

Each change goes in two steps, and a person reviews each: specs and docs first,
then code, one case at a time. The `lang/specs/` corpus holds the expected
results for both.

## License

Copyright (C) 2026 Mouseless - GC Brains. [AGPL-3.0-only](LICENSE).

Running CTT in a build puts no obligations on your project, and what it
generates is yours. The license applies when you change CTT: share your changes,
including when users reach your changed CTT over a network.

The sheet syntax is modelled on CSS, as the W3C's CSS specifications define it;
CTT includes none of their text or code.
