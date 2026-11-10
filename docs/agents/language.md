# Language

What bake runs today, in short. The full spec, unbuilt parts included, is
[docs/language/](../language/README.md); it wins on any conflict. Anything not
here fails with "not supported yet"; a whole `relations`, `slots` or `nodes`
block, or a `define relation` or `define node`, warns and is skipped.

## A sheet

```bake
define metamodel { src: "./source.schema.json"; }
define model { src: "./source.json"; }
export { model: ".baked/model.baked.json"; }
import "./rules/*";

define annotation {
  entity { target: type; }
  dangerous { target: method; }
  ui-route {
    target: type;
    path: string;
    rank: number?;
  }
  tag {
    target: type, property;
    multiple;
    label: string;
  }
}

annotations {
  /* everything persisted is an entity */
  type#order, type#customer { add: entity; }

  type.entity method#delete { add: dangerous; }
  type.entity { add: ui-route { path: "records"; } }
  type#order::ui-route { path: "orders"; }
}
```

- The entry sheet is `main.bake`. Statements come in any order; every sheet is
  read before any rule runs.
- `import "./x"` reads `x.bake` where it stands; `*` is a folder's sheets, `**`
  every sheet below, in path order. A sheet is read once. A path not starting
  with `./`, `../` or `/` is looked up in `--lib`, then `BAKE_LIB`.
- `define metamodel` (last wins) and `define model` (several merge by ID) take
  `src:` (a file or glob) or inline JSON: `define model { "types": [...] }`.
- `export` (entry sheet only) names where the model goes; without it, nothing
  is written.
- A comment right above a rule, `/* … */` or `//` lines, is its reason in
  diagnostics and `inspect`.
- Every declaration ends with `;`, the last one too, except after a `}`.

## Names

- Every name in a sheet is kebab-case and finds a model name
  case-insensitively, dashes dropped: `#order-line` finds `OrderLine`.
- Keys bake writes are camelCase: `ui-route` is `uiRoute`, `route-parts` is
  `routeParts`.
- A bare word is a name bake checks (kind, annotation), never a value: text is
  quoted, `path: "orders";`, never `path: orders;`.
- `\` escapes a character in a name: `#order\.line` finds `Order.Line`.

## Model and metamodel

The metamodel is a JSON Schema. A `$def` with `"$annotations": { "$ref":
"bake:annotations" }` is a kind, named in kebab-case (`Type` is `type`); an
array of `$ref`s to kinds holds children; `x-ref` on a property makes it a
reference to a member of that kind; `default` fills in missing values; `type`
limits what a rule may set a field to, `none` only where it lists `null`.
Everything else is ignored. A member's ID is its `name`; its ref ID joins its
owners' IDs with `.`: `Order.Cancel.note`.

Annotations live in a member's `$annotations`, camelCase, `true` without
properties, a list for a multiple one:
`{ "entity": true, "uiRoute": { "path": "o" }, "tag": [{ "label": "a" }] }`.

## Defining annotations

- `target`: the kinds it can be on, comma-separated. `add` on a rule whose
  element names no such kind fails; `#order { add: ui-route; }` places it only
  where the kind fits.
- `multiple`: a member may hold several instances.
- A property is `name: string | number | boolean | array | object`, `?` for
  nullable. Every non-nullable property needs a value by the end of the run;
  only a run checks it, as `bake check` doesn't run rules.

## Selectors

| Selector                        | Matches                                         |
| ------------------------------- | ----------------------------------------------- |
| `type`, `*`                     | a kind, any member; no element means `*`        |
| `#order`                        | ID, by the name rule                            |
| `.entity`                       | has the annotation                              |
| `.tag([label="a"][team="b"])`   | has one instance passing every filter inside    |
| `:annotation(tag[label="a"])`   | the same, long form                             |
| `[name="Order"]`                | field equals, exact text, case and all          |
| `[name^="Get"]`, `$=`, `*=`     | starts with, ends with, contains (characters)   |
| `[abstract=false]`, `[rank=3]`  | numbers and booleans bare                       |
| `[rank]`                        | truthy: not missing, null, false, 0 or ""       |
| `:attr(name ^= "Get")`          | the same as brackets, spaces allowed            |
| `[base.entity]`, `[base[rank]]` | a reference or owner (`[type#order]`) filtered  |
| `type.entity method#delete`     | a space: a member under another                 |
| `a, b`                          | either; each selector its own path in `inspect` |
| `type::entity`                  | ends at the annotation, to edit it              |
| `method::tag([label="a"])`      | only the instances passing the filters          |

`[field]` is truthiness so a boolean reads as itself (`[abstract]`): the
metamodel's defaults fill every field in, so presence would match every member.
To count `0` as set, list it: `type.entity([rank]), type.entity([rank=0])`.

## Declarations

A rule ending at a member:

| Declaration                    | Effect                                                              |
| ------------------------------ | ------------------------------------------------------------------- |
| `add: entity;`                 | add; replaces a single one, appends to a multiple one               |
| `add: ui-route { path: "o"; }` | add, then edit exactly that instance                                |
| `remove: tag;`                 | remove every instance                                               |
| `note: "x";`, `note: none;`    | edit a field, or set it to null; not `name`, children or references |
| `&::entity { rank: 1; }`       | nested: edit an annotation of the same member                       |

A rule ending at `::annotation` edits it: `path: "orders";`, `rank: none;`
(nullable only), or `remove;` for the instances its parentheses pick. Values are
literals: `"text"`, `12`, `-1.5`, `true`, `false`, `none`; each must match its
property's type.

## Order

Every declaration sorts by tier, then phase, then level, then position, then
import order and line; the later one wins. Built in: tier `main`, level `base`.

```bake
define layer {
  tier { theme { after: main; } }
  level { override { at: last; } }
}

config { order { annotations: main base; } }

annotations !theme {
  type::ui-route { path: "x"; }
  type#order !override { remove: entity; }
  type#order::ui-route { rank: 1 !+10; }
}
```

- Phase is never written: `add` and `remove` build, everything else configures.
  Builds run before configures within a tier, so a build reading a configured
  value goes in a later tier.
- `!` goes before `{` on a target or rule, or at a declaration's end; deeper
  orders inherit what they leave out. Parts, each optional: a tier, a level, a
  position: `min`, `max`, `absolutemin`, `absolutemax`, an offset (`!+10`), or
  both (`!max-5`). `!global +5` ignores tier, phase and level.
- `entry { at: first | last; }`, `before: x;`, `after: x;` place a layer;
  `min`, `max`, `absolutemin`, `absolutemax`, `global` and `default` are
  reserved.
- A rule reading what another adds or edits later at the same order warns: give
  one of them an order.

## Errors

Bake reports every error it finds, each at its file, line and column, often
with "did you mean". Warnings fail too with `--mode production`. Run
`bake check` for a fast check without running rules; when a rule doesn't do
what you expect, ask `bake inspect` ([inspect.md](inspect.md)).
