# Sheets

Not built yet: the `pages` and `locale` exports, and custom properties in
`config`.

## Sheet structure

A run starts from one entry sheet, `main.bake` in the current folder unless the
command line names another, and sheets are its only input. A sheet holds
imports, config and export blocks, definitions and target blocks, in any order.
Each target holds rules, and each rule is a selector with declarations. There
are no `if`s: kinds and other member filters live in the selector.

```css
import "./theme/*";
config { order { nodes: theme base; } }
export {
  model: "obj/model.baked.json";
  pages: "pages/{name;}.page.json";
}

define model      { src: "./model.json"; }
define metamodel  { src: "./model.schema.json"; }
define annotation { name { ... } }
define relation   { kind { ... } }
define node       { name { ... } }
define layer      { tier { ... } level { ... } }

annotations { selector { declarations; } }
relations   { selector { declarations; } }
slots       { selector { declarations; } }
nodes       { selector { declarations; } }
```

| Phase   | Target        | Element in the selector | A pseudo-element (`::x`) | A space walks    |
| ------- | ------------- | ----------------------- | ------------------------ | ---------------- |
| enrich  | `annotations` | the member's kind       | an annotation            | member ownership |
| enrich  | `relations`   | the member's kind       | a relation's links       | member ownership |
| compose | `slots`       | a node                  | a slot                   | nodes            |
| compose | `nodes`       | a node                  | a slot                   | nodes            |

The element is the node type of the tree the target walks: in enrich, the input
model's members (`type`, `method`); in compose, the output tree's nodes
(`data-table`). `*` is any, and leaving the element out means `*`, as in CSS. A
node inherits the id, fields, annotations and relations of the member it
renders, as an HTML element has its id, attributes and classes, so the same
filters work in both phases ([Selectors](selectors.md)).

**Runs.** A run applies whatever targets its sheets hold, and writes what they
export ([Export](sheets.md#export)); it knows nothing of domain or UI. One run
holds every target: compose rules see what enrich rules did when they sort
later, in a later tier ([Order](order.md)).

**Block bodies.** Every `define`, `config` and `export` block has the same body:
settings (`name: value;`) and nested entries (`name { ... }`). The block's kind
decides which are allowed. Any `define` also takes `src:`, reading its entries
from a JSON file (the shape is settled with the first dump that writes one).
`define model` and `define metamodel` also take inline JSON ([Model](model.md)).

## Imports

`import` reads another sheet right where it stands, anywhere in a sheet. As in
Crystal's `require`, the `.bake` extension is left out, and `*` and `**` import
a folder's sheets:

```css
import "./base";          /* base.bake, next to this sheet */
import "./theme/*";       /* every sheet in theme/, in path order */
import "./theme/**";      /* every sheet below theme/, in path order */
import "@acme/theme/**";  /* from a search path */
```

- **Paths.** A path starting with `./`, `../` or `/` is relative to the
  importing sheet, or absolute. Any other path is looked up in the search paths
  (`--lib`, `BAKE_LIB`; see [cli.md](../cli.md)), in order. Every `src:` works
  the same way. Writing the `.bake` extension is allowed but not needed.
- Sheets apply in import order, depth first: an imported sheet's contents apply
  where its `import` stands.
- A sheet is read once: imported twice, it applies at its first import, so
  import cycles end by themselves.
- A path naming no file is a build error; a glob matching nothing imports
  nothing.
- Every sheet is read before any rule runs, so a `define` is visible from every
  sheet, wherever it stands.

## Config

`config` holds a run's settings, in any sheet:

```css
config {
  order {
    nodes: theme base;
  }
}
```

| Setting | Default                | Meaning                                                  |
| ------- | ---------------------- | -------------------------------------------------------- |
| `order` | `main base` per target | each target's default tier and level ([Order](order.md)) |

- The last one in import order wins, per target.
- An unknown setting is a build error, with a "did you mean" hint.

Besides settings, `config` holds the sheets' own values, as CSS custom
properties: a name starting with `--`, set to a literal or a comma-separated
list of them, and read in any expression with `var()`
([expressions](expressions.md)):

```css
config {
  --base-namespace: "Baked.Playground";
  --command-names: "Execute", "Process" !default;
}

annotations {
  type { add: namespace { value: var(--base-namespace); } }
  method#(var(--command-names)) { add: command; }
}
```

- Any `--` name is allowed; the last one set in import order wins.
- `!default` sets a value only if no sheet has set it yet, as in Sass. A
  package's sheet marks its defaults so, and an app's `config` then overrides
  them wherever it stands, above the imports or below them.
- `var()` of a name no `config` sets is a build error.

## Export

`export` says what a run writes, and where. Only the entry sheet exports:

```css
export {
  model: "obj/model.baked.json";
  pages: "pages/{name;}.page.json";
  locale: "obj/locale.json";
}
```

| Export   | Writes                                                                     |
| -------- | -------------------------------------------------------------------------- |
| `model`  | the model after `annotations` and `relations`: as read, defaults filled in |
| `pages`  | one file per page `slots` and `nodes` built; `{name}` is the page's name   |
| `locale` | a sorted JSON array of every key `l(...)` hit in the run                   |

- Paths are relative to the entry sheet. The last one per export wins.
- `export` in an imported sheet is a build error; so is an unknown export, with
  a "did you mean" hint.
- A run without `export` writes nothing.
- A page's name is the kebab-case id of the member it renders (`orders`).
