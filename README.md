# CTT

```text
──┬─ Cascading ────────┬──┬─ Tree ─────┬──┬─ Transducer ──┬──▶
  ├─ Cihan's ──────────┤  ├─ Tricky ───┤  ├─ Transformer ─┤
  ├─ Convention-based ─┤  ├─ Two-pass ─┤  ├─ Translator ──┤
  ╰─ CSS-like ─────────╯  ╰─ Typed ────╯  ╰─ Traverser ───╯
```

CTT turns a source tree into a target tree by running sheets (`.ctts`) of
cascading rules, in a CSS-like language of its own:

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

property Order.Id
+ hidden
    M±B+0000 +++ property#id -> main.ctts:23:3
                 i ids stay hidden
property Order.Total
- hidden
    (no rules hit; --misses shows why)
property Order.PlacedAt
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
  - node: Order.Id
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

## Documentation

- [docs/language/](docs/language/README.md): the language, by topic
- [docs/cttl.ebnf.md](docs/cttl.ebnf.md): the grammar, W3C EBNF drawn as
  railroads
- [lang/examples/](lang/examples/README.md): real baked features as sheets
- [docs/cli.md](docs/cli.md): running `cttt`: `run`, `check` and `inspect`
- [docs/inspect.md](docs/inspect.md): reading what `cttt inspect` answers
- [docs/plugins.md](docs/plugins.md): how a plugin serves functions
- [docs/architecture.md](docs/architecture.md): how it's built

## Development

```sh
make build                         # builds cli/bin/cttt
make test                          # the specs, the lang/specs corpus included
cli/bin/cttt                       # runs main.ctts in the current folder
cli/bin/cttt app run               # or app/main.ctts
make run                           # a menu of lang/examples/ runs
```

## License

Copyright (C) 2026 Mouseless - GC Brains. [AGPL-3.0-only](LICENSE).

Running CTT in a build puts no obligations on your project, and what it
generates is yours. The license applies when you change CTT: share your changes,
including when users reach your changed CTT over a network.

The sheet syntax is modelled on CSS, as the W3C's CSS specifications define it;
CTT includes none of their text or code.
