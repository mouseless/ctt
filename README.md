# CTT

Cascading Tree Transformer (CTT) turns a source tree into a target tree by
running sheets (`.ctts`) of cascading rules, in a CSS-like language of its own.

## Documentation

- [lang/](lang/README.md): the language, by topic
- [lang/cttl.ebnf.md](lang/cttl.ebnf.md): the grammar, W3C EBNF drawn as
  railroads
- [lang/examples/](lang/examples/README.md): whole sheets, with the trees they
  run on
- [docs/tool.md](docs/tool.md): running `cttt`: `run`, `check` and `inspect`
- [docs/inspect.md](docs/inspect.md): reading what `cttt inspect` answers
- [docs/architecture.md](docs/architecture.md): how it's built

## Install

The repository is private, so log in with the GitHub CLI once (`gh auth login`).
Then:

```sh
gh api repos/cihandeniz/ctt/contents/misc/install/install.sh \
  -H "Accept: application/vnd.github.raw" | sh
```

```powershell
& ([scriptblock]::Create((gh api repos/cihandeniz/ctt/contents/misc/install/install.ps1 `
  -H "Accept: application/vnd.github.raw" | Out-String)))
```

The script installs the latest release for the machine it runs on. It goes into
`~/.local/bin`, or `%LOCALAPPDATA%\Programs\cttt` on Windows.
[docs/tool.md](docs/tool.md#install) covers a version, another folder and
uninstalling.

## Intro

A sheet imports a source tree and runs rules on it. Then it maps it into a
target tree and exports that:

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
tree of classes, shaped by `domain.schema.json`, into a target tree of pages.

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
  schema: "./domain.schema.json";
  tree: "./source.json";
}

@source schema {
  property { hidden: mark?; }
}

@target schema {
  pages: page*;
  page { component: node; }

  query-page {
    title: string;
    table: table;
  }

  table { columns: column*; }
  column { title: string; }
}

@source {
  /* ids stay hidden */
  property#id { hidden: auto; }
}

@map {
  /* a page per class */
  :root { pages: select(class); }

  /* a query page's table reads its page's class */
  query-page table { columns: select(property:not(.hidden)); }
}

@target {
  /* every page is a query page */
  page { component: query-page; }

  /* a query page is titled after its class's plural */
  query-page { title: plural(attr(id)); }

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
      "component": {
        "$type": "QueryPage",
        "table": {
          "columns": [
            { "title": "Total" },
            { "title": "Placed at" }
          ]
        },
        "title": "Orders"
      }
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
    M±B+0000 +++ auto - property#id -> main.ctts:25:3
                 i ids stay hidden
property Order/Total
- hidden
    (no rules hit; --misses shows why)
property Order/PlacedAt
- hidden
    (no rules hit; --misses shows why)
```

`cttt --help` lists every option. `cttt help` lists the docs, which are carried
in the binary.

## Agent Experience

CTT treats agents as users of their own. Every case states what it checks, and
every error says where and why.

Run by an agent, `cttt` answers in YAML, one document per run, with no colours.
It notices Claude Code, Cursor, Gemini CLI, Codex and Cline by the variables
they set, and any agent that sets `AGENT`. `--agent` asks for it anywhere, and
`CTT_AGENT=0` turns it off.

```text
$ cttt inspect source 'property#id::hidden' --agent

answers:
- rule-kind: source
  selector: property#id::hidden
  nodes:
  - node: Order/Id
    type: property
    names:
    - name: hidden
      has: true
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
```

`cttt help` gives an agent docs of its own, with essentials instead of prose. It
says which to read first.

## Development

Building from source takes Crystal 1.22 or later and `make`, with no other
dependencies. Crystal's [install page](https://crystal-lang.org/install/) covers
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
[.agents/](.agents/). They cover working habits, Crystal code style and this
project's conventions, then the work in progress. Start each session with:

```text
warm up
```

The agent reads them all and answers with the next step.

Each change goes in two steps, and a person reviews each. Specs and docs come
first, then code, one case at a time. The `lang/specs/` corpus holds the
expected results for both.

## Benchmarks

`make bench` times each stage on generated projects and on a coverage case,
with a release build. The latest run, on 2026-12-25, used Linux on Apple silicon
with 4 cores and 15 GB. Each figure is the worst of three runs, single spikes
left out:

| Bench                                         |   Time |
| --------------------------------------------- | -----: |
| Coverage case of 1,268 types: its api run     |  91 ms |
| Its ui run                                    | 113 ms |
| Coverage case of 5,012 types: its api run     | 0.42 s |
| Its ui run                                    | 0.43 s |
| Parsing, per rule                             | 4.2 µs |
| 10,000 rules on 11,000 nodes                  |  10 ms |
| `inspect source 'method'` there               |   3 ms |
| Its three `--misses` questions, each          |  47 ms |
| Loading 20,000 items                          |  22 ms |
| Compiling 10,000 rules                        |  99 ms |
| A target of 2,500 pages, 43 components each   | 158 ms |
| A list function on 20,000 items               |  10 ms |

[speed.md](docs/speed.md) keeps every run and says what each bench does.

### Trees in JSON and in sheets

A tree loads from a JSON file, `@import source tree`, or from a `@source tree`
block in a sheet:

|   Nodes |   Size | JSON file | Sheet block |
| ------: | -----: | --------: | ----------: |
|  10,000 | 488 KB |      5 ms |       10 ms |

The language optimizes runs, not JSON parsing, which a JSON import already does
well. Your sheets may still hold trees of up to 10,000 nodes in place, at a
cost of only 5 ms. Import a large or steady tree from JSON.

## License

Copyright (C) 2026 Mouseless - GC Brains. [AGPL-3.0-only](LICENSE).

Running CTT in a build puts no obligations on your project, and what it
generates is yours. The license applies when you change CTT: share your changes,
including when users reach your changed CTT over a network.

The sheet syntax is modelled on CSS, as the W3C's CSS specifications define it.
CTT includes none of their text or code.
