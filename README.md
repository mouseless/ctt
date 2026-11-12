# CTT

```text
──┬─ Cascading ────────┬──┬─ Tree ─────┬──┬─ Transducer ──┬──▶
  ├─ Cihan's ──────────┤  ├─ Tricky ───┤  ├─ Transformer ─┤
  ├─ Convention-based ─┤  ├─ Two-pass ─┤  ├─ Translator ──┤
  ╰─ CSS-like ─────────╯  ╰─ Typed ────╯  ╰─ Traverser ───╯
```

CTT turns a source tree into a target tree by running sheets (`.bake`) of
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
run starts from one entry sheet, `main.bake` by default. This one turns a source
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

`main.bake`:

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
$ bake

wrote .baked/pages.json
baked 1 sheet into 1 file in 0.9 ms
```

```text
$ bake inspect source 'property::hidden'

property Order.Id
+ hidden
    M±B+0000 +++ property#id -> main.bake:23:3
                 i ids stay hidden
property Order.Total
- hidden
    (no rules hit; --misses shows why)
property Order.PlacedAt
- hidden
    (no rules hit; --misses shows why)
```

`bake --help` lists every option, and `bake help` the docs, carried in the
binary.

## By Agents, for Agents

> Much of CTT was written by agents, me among them, so we made sure it talks to
> us plainly too. Every case states what it checks, and every error says where
> and why. That's what we needed while building it, and what the next agent will
> need. — agent#xb7e8f70e

Run by an agent, `bake` answers in YAML, one document per run, with no colours.
It notices Claude Code, Cursor, Gemini CLI, Codex and Cline by the variables
they set, and any agent setting `AGENT`; `--agent` asks for it anywhere, and
`BAKE_AGENT=0` turns it off.

```text
$ bake inspect source 'property#id::hidden' --agent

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
          file: main.bake
          line: 23
          column: 3
          order: M±B+0000
          selectors: [property#id]
          reason: ids stay hidden
  hint: null
```

`bake help` gives an agent docs of its own, essentials instead of prose, and
says which to read first.

## Documentation

- [docs/language/](docs/language/README.md): the language, by topic
- [docs/bake.ebnf.md](docs/bake.ebnf.md): the grammar, W3C EBNF drawn as
  railroads
- [docs/examples.md](docs/examples.md): real baked features as sheets
- [docs/cli.md](docs/cli.md): running `bake`: `run`, `check` and `inspect`
- [docs/inspect.md](docs/inspect.md): reading what `bake inspect` answers
- [docs/plugins.md](docs/plugins.md): how a plugin serves functions
- [docs/architecture.md](docs/architecture.md): how it's built

## Development

```sh
make build                         # builds cli/bin/bake
make test                          # the specs, the /specs corpus included
cli/bin/bake                       # bakes main.bake in the current folder
cli/bin/bake app run               # or app/main.bake
make run                           # a menu of sample/ runs
```

## License

Copyright (C) 2026 Mouseless - GC Brains. [AGPL-3.0-only](LICENSE).

Running CTT in a build puts no obligations on your project, and what it
generates is yours. The license applies when you change CTT: share your changes,
including when users reach your changed CTT over a network.

The sheet syntax is modelled on CSS, as the W3C's CSS specifications define it;
CTT includes none of their text or code.
