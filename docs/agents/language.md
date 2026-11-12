# Language

What bake runs today, in short. The full spec, unbuilt parts included, is
[docs/language/](../language/README.md); it wins on any conflict. Anything not
here fails with "not supported yet"; a whole `@map`, `@target`,
`@target schema`, `@target tree`, `@import target` or `@export target` warns and
is skipped.

## A sheet

```bake
@import source {
  schema: "./source.schema.json";
  tree: "./source.json";
}

@source schema {
  type {
    entity: mark?;
    ui-route: ui-route?;
  }
  method { dangerous: mark?; }
  ui-route {
    path: string;
    rank: number?;
  }
}

@source {
  /* everything persisted is an entity */
  type#order, type#customer { entity: auto; }

  type.entity method#delete { dangerous: auto; }
  type.entity { ui-route: { path: "records"; } }
  type#order > ui-route { path: "orders"; }
}

@export source tree "source.json";

@require "./rules/*";
```

- The entry sheet is `main.bake`. At-rules come in any order, in any sheet;
  every sheet is read before any rule runs.
- `@require "./x";` reads `x.bake` where it stands; `*` is a folder's sheets,
  `**` every sheet below, in path order. A sheet is read once. A path not
  starting with `./`, `../` or `/` is looked up in `--lib`, then `BAKE_LIB`.
- `@import source { schema: "..."; tree: "..."; }` reads the tree and its JSON
  Schema; `@source schema { ... }` adds to the schema, `@source tree { ... }`
  writes tree JSON in place. Several trees merge by ID.
- `@export source tree "file.json";` writes the tree into `out-dir`
  (`./.baked` unless `@config` sets it); without one, nothing is written.
- A comment right above a rule, `/* … */` or `//` lines, is its reason in
  diagnostics and `inspect`.
- Every declaration ends with `;`, the last one too; a `}` needs none after it.
  A space follows `:`.

## Names

- Every name in a sheet is kebab-case and finds a tree name
  case-insensitively, dashes dropped: `#order-line` finds `OrderLine`.
- Keys bake writes are camelCase: `ui-route` is `uiRoute`.
- A bare word is a name bake checks (a node type, an attribute, `auto`), never
  a value: text is quoted, `path: "orders";`, never `path: orders;`.
- `\` escapes a character in a name: `#order\.line` finds `Order.Line`;
  backticks match exactly: `` #`List<T>` ``.

## Schema and tree

A schema file's `$def`s are node types, kebab-cased (`Type` is `type`); its
root properties are the tree's top attributes. An array of `$ref`s to a node
type holds child nodes; `{ "$ref": "#/$defs/$Ref", "$type": "Type" }` is a
reference; `default` fills in a required attribute. A node's ID is its `id`
(`@config { source-id: "name"; }` names another); its ref ID joins its
ancestors' IDs with `.`: `Order.Cancel`. A node without an ID gets a generated
one, e.g. `Order.x23fd9a`.

In a `@source schema` block, a node type lists its attributes, `?` optional,
`*` a list:

| Attribute type                           | Holds                            | A rule gives it                          |
| ---------------------------------------- | -------------------------------- | ---------------------------------------- |
| `string`, `number`, `integer`, `boolean` | a value                          | a literal, `auto`, `none`, `empty`       |
| `"a"`, `1`, `true`                       | a value, its literal the default | as above; `auto` gives the default       |
| `mark`, `mark(string)`, `mark("/")`      | a mark, selected as `.x`         | `auto`, `true`, `false`, a value, `none` |
| a node type                              | a child node                     | `auto`, `{ ... }`, `empty`, `none`       |
| `ref(type)`                              | a reference to a node            | `first(select(...))`, `none`             |
| any of these `*`                         | a list; each rule adds to it     | items, `exclude(...)`, `empty`, `none`   |

A required attribute needs a value by the end of the run; only a run checks
it, as `bake check` doesn't run rules. `auto` builds a child node with its
defaults; a block builds it with only what the block gives.

## Selectors

| Selector                          | Matches                                             |
| --------------------------------- | --------------------------------------------------- |
| `type`, `*`                       | a node type, any node; no type means `*`            |
| `#order`                          | an ID, by the name rule; a generated one by prefix  |
| `.entity`                         | a truthy mark, a child node or ref that's there     |
| `.ui-route([path="orders"])`      | a child node, or a list item, passing the inside    |
| `[name="Order"]`                  | equals, exact text, case and all                    |
| `[name^="Get"]`, `$=`, `*=`       | starts with, ends with, contains (characters)       |
| `[aliases~="Sale"]`               | a list holding it                                   |
| `[abstract=false]`, `[rank=3]`    | numbers and booleans bare                           |
| `[rank]`                          | truthy: not missing, null, false, 0, "" or []       |
| `[owner.entity]`, `[owner[rank]]` | across a ref, a child node or the parent            |
| `parameter[method#update]`        | its parent: a shadow attribute named after its type |
| `type.entity method#delete`       | a space: a node at any depth under another          |
| `type > ui-route`, `::x > *`      | `>`: one step to a child node                       |
| `a, b`                            | either; each selector its own path in `inspect`     |

`.x` on a primitive is an error: write `[x]`. Subtype selectors after a value
(`[rank#x]`) are an error. Text is always quoted.

## Declarations

| Declaration                            | Effect                                           |
| -------------------------------------- | ------------------------------------------------ |
| `entity: auto;`                        | a mark, or a value's default                     |
| `ui-route: { path: "o"; }`             | builds or renews the child node                  |
| `tags: { label: "a"; }, { ... };`      | adds an item per block                           |
| `path: "x";`, `rank: none;`            | sets or removes an attribute                     |
| `aliases: "a", "b";`                   | adds to a list; a value given twice is kept once |
| `aliases: exclude("a");`               | takes items out; `select(...)` for nodes         |
| `aliases: empty;`                      | the type's empty value: `""`, `0`, `[]`, `{}`    |
| `sort-by: first(select(property#id));` | a ref to a node                                  |

A rule naming no type gives an attribute only to node types that have it. A
nested rule selects relative to its parent; in a node's `{ ... }` block, it
selects from the node the block builds.

## Order

Every declaration sorts by tier, then phase, then level, then offset, then
require order and line; the later one wins. Built in: tier `main`, level
`base`.

```bake
@layer {
  tier { theme { index: after(main); } }
  level { override { index: last; } }
}

@source !theme {
  type > ui-route { path: "x"; }
  type#order !override { entity: none; }
  type#order > ui-route { rank: 1 !+10; }
}
```

- Phase is never written: marks, child nodes and refs build, every other value
  configures. Builds run before configures within a tier, so a build reading a
  configured value goes in a later tier.
- `!` goes before `{` on an at-rule or rule, or before a declaration's `;`;
  deeper orders take what they leave out. Parts, each optional: a tier, a
  level, an offset: `min`, `max`, `absolutemin`, `absolutemax`, `+10`, or both
  (`max-5`). `!global +5` ignores tier, phase and level.
- `index: first | last | after(x) | before(x);` places a layer; `min`, `max`,
  `absolutemin`, `absolutemax`, `global` and `default` are reserved.
- A rule reading what another writes later at the same order warns: give one
  of them an order.

## Errors

Bake reports every error it finds, each at its file, line and column, with its
code and often "did you mean". Warnings fail too with `--mode production`. Run
`bake check` for a fast check without running rules; when a rule doesn't do
what you expect, ask `bake inspect` ([inspect.md](inspect.md)).
