# Sheets

Not built yet: the `pages` and `locale` exports, and custom properties in
`config`.

## Sheet structure

A run starts from one entry sheet, `main.bake` unless the command line names
another; sheets are its only input. A sheet holds these, in any order:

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

Each target holds rules, and each rule is a selector with declarations. There
are no `if`s: kinds and other member filters live in the selector.

| Phase   | Target        | Element in the selector | A pseudo-element (`::x`) | A space walks    |
| ------- | ------------- | ----------------------- | ------------------------ | ---------------- |
| enrich  | `annotations` | the member's kind       | an annotation            | member ownership |
| enrich  | `relations`   | the member's kind       | a relation's links       | member ownership |
| compose | `slots`       | a node                  | a slot                   | nodes            |
| compose | `nodes`       | a node                  | a slot                   | nodes            |

- The element is the node type of the tree the target walks: the input model's
  members in enrich (`type`, `method`), the output tree's nodes in compose
  (`data-table`). `*`, or no element, is any, as in CSS.
- A node inherits the id, fields, annotations and relations of the member it
  renders, so the same filters work in both phases ([Selectors](selectors.md)).
- A run applies whatever targets its sheets hold and writes what they export;
  it knows nothing of domain or UI. Compose rules see what enrich rules did when
  they sort later, in a later tier ([Order](order.md)).
- Every `define`, `config` and `export` block has the same body: settings
  (`name: value;`) and nested entries (`name { ... }`), the block's kind
  deciding which are allowed. Any `define` also takes `src:`, reading its
  entries from a JSON file (its shape is settled with the first dump that
  writes one); `define model` and `define metamodel` also take inline JSON
  ([Model](model.md)).

## Imports

```css
import "./base";          /* base.bake, next to this sheet */
import "./theme/*";       /* every sheet in theme/, in path order */
import "./theme/**";      /* every sheet below theme/, in path order */
import "@acme/theme/**";  /* from a search path */
```

An import applies right where it stands, depth first, as Crystal's `require`
does:

```text
main.bake
├─ import "./base"         base.bake applies here
│  └─ import "./common"      common.bake, then the rest of base.bake
├─ import "./theme/*"      theme/a.bake, then theme/b.bake
└─ import "./base"         nothing: a sheet is read once, at its first import
```

- A path starting with `./`, `../` or `/` is relative to the importing sheet,
  or absolute; any other is looked up in the search paths (`--lib`, then
  `BAKE_LIB`; see [cli.md](../cli.md)), in order. Every `src:` works the same
  way.
- `.bake` may be written, but needn't be.
- Read once means import cycles end by themselves.
- A path naming no file is a build error; a glob matching nothing imports
  nothing.
- Every sheet is read before any rule runs, so a `define` is visible from every
  sheet, wherever it stands.

## Config

```css
config {
  order { nodes: theme base; }                 /* a setting */
  --base-namespace: "Baked.Playground";        /* a custom property */
  --command-names: "Execute", "Process" !default;
}

annotations {
  type { add: namespace { value: var(--base-namespace); } }
  method#(var(--command-names)) { add: command; }
}
```

| Setting | Default                | Meaning                                                  |
| ------- | ---------------------- | -------------------------------------------------------- |
| `order` | `main base` per target | each target's default tier and level ([Order](order.md)) |

- A setting's last value in import order wins, per target. An unknown setting
  is a build error, with a "did you mean" hint.
- A custom property, as in CSS, is any name starting with `--`, set to a
  literal or a comma-separated list of them, read in any expression with
  `var()` ([expressions](expressions.md)). The last one set in import order
  wins.
- `!default` sets it only if no sheet has yet, as in Sass: a package's sheet
  marks its defaults so, and an app's `config` overrides them wherever it
  stands, above the imports or below them.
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

- Paths are relative to the entry sheet; the last one per export wins.
- `export` in an imported sheet is a build error; so is an unknown export, with
  a "did you mean" hint. Without `export`, a run writes nothing.
- A page's name is the kebab-case id of the member it renders (`orders`).
