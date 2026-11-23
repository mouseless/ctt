# Language

What's built today, in short; `cttt help unbuilt` has the rest of the language,
for when a task needs it. It sums up the full spec, which wins on any conflict.

## A sheet

```cttl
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

- The entry sheet is `main.ctts`. At-rules come in any order, in any sheet;
  every sheet is read before any rule runs. An unknown at-rule is an error,
  `unknown-name`.
- `@require "./x";` reads `x.ctts` where it stands, depth first; `*` is a
  folder's sheets, `**` every sheet below, in path order. A sheet is read once.
  A path not starting with `./`, `../` or `/` is looked up in `--lib`, then
  `CTT_LIB`. A path naming no file is an error, `missing-file`; a glob matching
  nothing takes nothing, but for a schema import.
- The import reads the tree and its JSON Schema, several files comma-separated,
  or a single entry alone: `@import source tree "./a.json", "./b.json";`.
  `@source schema { ... }` adds to the schema, `@source tree { ... }` writes
  tree JSON in place. Trees merge by ID, hashes key by key. A tree import's
  block places each file instead, `@import source tree "./*.json" { texts:
  match(1) content(); }`: `content()` the file, `match(n)` the nth wildcard's
  match as a key. A block places into a child node, a hash of them too, keyed
  by ID, so its node type declares one: `locales: match(1) { texts: content();
  }`. Nothing else goes in it, a `syntax-error`, and a wildcard the pattern
  lacks is `missing-wildcard`.
- A comment right above a rule, `/* ... */` or `//` lines, is its reason in
  `inspect`; consecutive `//` lines join. One on a rule's line
  is just a comment. One above an at-rule is no rule's reason.
- A space follows a declaration's `:`, as `class:first-child` is a selector.
- A call's `(` follows its name with no space, as in CSS: `attr (name)`, and
  `mark (string)` or `after (main)`, is a `syntax-error`. Arguments take commas,
  `attr(name, "x")`; `attr(name "x")` is a `syntax-error`.

## Names

- Every name in a sheet is kebab-case, lowercase: an uppercase letter outside
  backticks is `unexpected-character`, `#Order` too. A name finds a tree name
  case-insensitively, dashes dropped: `#order-line` finds `OrderLine`.
- Keys a run writes are camelCase: `ui-route` is `uiRoute`.
- A bare word is a name the run checks (a node type, an attribute, `auto`),
  never a value: text is quoted, `path: "orders";` and `[name$="Description"]`;
  `path: orders;` and `[name$=Description]` are `unquoted-text`.
- `\` escapes a character in a name: `#order\.line` finds `Order.Line`;
  backticks match exactly: `` #`List<T>` ``.

## Schema and tree

A schema file's `$def`s are node types, kebab-cased (`Type` is `type`, `UIData`
is `ui-data`); its root properties are the tree's top attributes. An array of
`$ref`s to a node type holds child nodes; a `$ref` to `#/$defs/$Ref` with a
`$type` is a reference, one to `#/$defs/$Mark` a mark; `default` fills in a
required attribute.

### Attribute types

In a `@source schema` block, a node type lists its attributes, `?` optional, `*`
a list, `#` a hash, and a bare name, `paginator;`, is an empty one; an attribute
at the block's top level is the root's, as `types: type*;` would be:

| Attribute type       | Holds                  | A rule gives it              |
| -------------------- | ---------------------- | ---------------------------- |
| `string`, `number`,  | a value                | a literal, `auto`, `none`,   |
| `integer`, `boolean` |                        | `empty`                      |
| `"a"`, `1`, `true`   | a value, its literal   | as above; `auto` gives the   |
|                      | the default            | default                      |
| `mark`,              | a mark, selected as    | `auto`, `true`, `false`, a   |
| `mark(string)`,      | `.x`                   | value, `none`                |
| `mark("/")`          |                        |                              |
| a node type          | a child node           | `auto`, `{ ... }`, `empty`,  |
|                      |                        | `none`                       |
| `ref(type)`          | a reference to a node  | `first(select(...))`, `none` |
| any of these `*`     | values: a list, the    | items, `append(...)`,        |
|                      | last write winning;    | `remove(...)`, `empty`,      |
|                      | nodes: a map keyed by  | `none`                       |
|                      | ID                     |                              |
| values, marks or a   | a hash: a JSON object, | entries, `"key" "value"`,    |
| node type `#`        | keys as written; nodes | each adding or renewing its  |
|                      | keyed by their ID      | key; `auto` or `empty`:      |
|                      |                        | `{}`; `none`; nodes as on a  |
|                      |                        | list                         |

### Required, auto and empty

A required attribute needs a value by the end of the run, `required-missing`;
only a run checks it, as `cttt check` doesn't run rules. `auto` gives a missing
attribute its default, and on one with none asks a later rule for a value; a
later `none` cancels that. `auto` builds a child node with its defaults; a block
builds it with only what the block gives, its ID generated when it gives none.
Either way, a required attribute with no default must come from a later rule, as
`auto` asks one for it, or the run ends `required-missing`: `ui-route: auto;`
with a required `path` and no rule giving it. `empty` gives `""`, `0`, `[]`,
`{}` or an empty node; a boolean, a single ref, an enum and a union have none, a
`type-mismatch`. A list or hash of marks takes a type, never a literal: `mark*`,
`mark#` and `mark(false)*` are `invalid-type`, and so is a hash of refs,
`ref(type)#`.

### IDs and parents

A node's ID is its `id` (`@config { source-id: "name"; }` names another), a
string, read-only (`id-edited`). `[x]` and `attr(x)` read an attribute by its
name, so under `source-id: "name"` the ID is `[name="Order"]` and `attr(name)`,
and `id` is any other attribute. Its ref ID joins its ancestors' IDs with `/`,
an ID holding a `/` in backticks: `Order/Cancel`, `` Routes/`parents/[id]` ``. A
node without one gets a generated ID, `x` and 16 hex digits hashed from its
place, never reused within a list until it's emptied; a message shortens it,
e.g. `Order/xd70be5`. Every node holds its parent in a shadow attribute named
after the parent's type, which selectors test and cross with `->`, and `attr()`
reads, but no rule gives. Only `->` crosses that attribute, as a ref:
`parameter::method -> method` reaches the method, while
`parameter::method parameter` matches nothing; `method parameter` still finds a
method's parameters.

### Loading a tree

To see the node types a schema file holds, ask `cttt inspect source '*'`: each
node comes with its `type`.

A tree loads through its schema: an undeclared attribute is dropped, a `null` is
missing, a value of the wrong type is a `type-mismatch`, a root that isn't an
object too, a tree with no schema `missing-schema`. A ref naming no node is
dropped; two children of one node with one ID, in one list or across its
attributes, are `duplicate-id`.

## Selectors

### Subtype selectors

| Selector                          | Matches                                             |
| --------------------------------- | --------------------------------------------------- |
| `type`, `*`                       | a node type, any node; no type means `*`            |
| `#order`                          | an ID, by the name rule; a generated one by prefix  |
| `.entity`                         | a truthy mark, a child node or ref that's there     |
| `.ui-route([path="orders"])`      | a child node, or a list item, passing the inside    |
| `[name="Order"]`                  | equals, exact text, case and all                    |
| `[name^="Get"]`, `$=`, `*=`       | starts with, ends with, contains, case and all      |
| `[aliases~="Sale"]`               | a list holding it                                   |
| `[abstract=false]`, `[rank=3]`    | numbers and booleans bare                           |
| `[rank]`                          | truthy: not missing, null, false, 0, "" or []       |
| `:attr(name ^= "Get")`            | the long form of `[...]`, spaces allowed            |
| `[owner.entity]`, `[owner[rank]]` | across a ref, a child node or the parent            |
| `parameter[method#update]`        | its parent: a shadow attribute named after its type |
| `parameter[method[type#order]]`   | brackets nest at any depth: its method's parent     |

`.x` on a primitive is an error: write `[x]`. Subtype selectors after a value
are an error, `selector-on-value`, in brackets or parentheses alike: `[rank#x]`,
`.entity([rank#order])`. A missing attribute fails every matcher. A rule naming
no type warns where `.x` meets a value, skipping that node type.

### Combinators and lists

| Selector                     | Matches                                         |
| ---------------------------- | ----------------------------------------------- |
| `type.entity method#delete`  | a space: a node at any depth under another      |
| `type > ui-route`, `::x > *` | `>`: one step to a child node                   |
| `type::sort-by -> property`  | `->`: one step across a ref, or to the parent:  |
|                              | `property::type -> type`                        |
| `::texts > #key`, `> #key`   | a hash's entry, by its key, through its hash or |
|                              | from its node; declarations skip it; `#key`     |
|                              | matches as an ID does, a name or in backticks   |
| `a, b`                       | either; each selector its own path in `inspect` |
| `& > method`, `&.query`      | `&`: the parent rule's node, in a nested rule   |

## Declarations

### Values

| Declaration                            | Effect                                             |
| -------------------------------------- | -------------------------------------------------- |
| `entity: auto;`                        | a mark, or a value's default                       |
| `ui-route: { path: "o"; }`             | builds or renews the child node                    |
| `tags: { label: "a"; }, { ... };`      | adds an item per block                             |
| `path: "x";`, `rank: none;`            | gives or removes an attribute                      |
| `aliases: "a", "b";`                   | replaces a list; a value given twice is kept twice |
| `aliases: append("a");`                | adds at the end, keeping what's there              |
| `aliases: remove("a");`                | takes items out; `select(...)` for nodes           |
| `aliases: empty;`                      | the type's empty value                             |
| `texts: "key" "value";`                | a hash entry, adding or renewing its key           |
| `copy: attr(name, "none");`            | the node's attribute, or the fallback without one  |
| `label: attr(label, attr(name));`      | calls nest, a call an argument of another          |
| `sort-by: first(select(property#id));` | a ref to a node                                    |

### Rules and blocks

A rule naming no type gives an attribute only to node types that have it. A
nested rule selects relative to its parent; in a node's `{ ... }` block, it
selects from the node the block builds. A `{ ... }` on a node that has the child
node already renews it, dropping what the tree held, keeping what rules gave;
selecting the node edits it instead.

### Lists and wrong values

A list of child nodes is a map keyed by ID: `tags: "new" { ... };` adds or
renews `new`, the key first, then a `node` list's type (`"save" button`); `tag`
or `{}` adds one with a generated ID. An ID in a block is `id-edited`, a key on
a node type declaring no ID, a rule's or a tree hash's, `generated-id`. Commas
make a list, no brackets (`bracket-list`), never a hash's value: `texts: "a",
"b";` is `type-mismatch`, a hash taking entries; `auto`, `none`, `empty` and a
call stand alone. Strings take double quotes; two side by side are a hash entry,
never joined, and `type-mismatch` on anything but a hash: `concat()` joins them.
A `'`, or any character the language has no use for, is `unexpected-character`,
ending its sheet.

A declaration ends with `;`, the last in a block too, unless it ends with `}`:
`{ flag: true }` is a `syntax-error`, as is a dotted path, `ui-route.path:`:
write it in the child node's block.

Several values on a single attribute fail the run, `too-many-values`. A value of
a type its attribute doesn't take, from a rule or a tree, is `type-mismatch`:
`rank: "1";` on a number.

## Functions

`select(selectors)` gives the source nodes in tree order, relative to the rule's
node, in a ref or in `remove()`; `first()` of it gives one, none on no match.
`remove(...)` takes strings, numbers, names, `select()` and `var()` out of a
list; `append(...)` adds strings, numbers, names and `var()` at its end.
`attr(x)` reads the node's attribute as the rules that ran before it left it, a
generated ID too, `attr(x, fallback)` the fallback without one; a hash reads as
its values where a list goes, and `keys(attr(x))` gives its keys, in order. A
list where one value goes gives its one item, none when empty, and more fail,
`too-many-values`, as C#'s `SingleOrDefault()`. Too many or too few arguments,
or one of a type the schema shows, fail as the rules are checked; a value only
the tree gives, at the call; both `call-failed`.

## Export

`@export source tree "file.json";` writes the tree into `out-dir`, `./.ctt`
unless `@config` sets it; without an export, nothing is written. A path names a
file inside `out-dir`: no `.`, `..` or empty part, no leading or trailing `/`,
no glob (`invalid-export-path`).
Each `@export` is its own; two writing one file, the one read last wins. A file
the run can't write is `write-failed`.

## Order

Every declaration sorts by tier, then phase, then level, then offset, then
require order and line; the later one wins. Built in: tier `main`, level `base`.
A build of its own sheets needs no layers.

```cttl
@layer {
  tier { derived { index: after(main); } }
  level { override { index: last; } }
}

@source !derived {
  type > ui-route { path: "x"; }
  type#order !override { entity: none; }
  type#order > ui-route { rank: 1 !+10; }
}
```

- Phase is never written: marks, child nodes, refs and relations build, every
  other value configures. Builds run before configures within a tier.
- A build reading a configured value goes in a later tier, its selector's reads
  included, a child node's too: a mark on `type.entity([rank]) method` builds
  after the tier configuring `rank`. Else the run warns, `reads-later`.
- `!` goes before `{` on an at-rule, a rule or a node, or before a declaration's
  `;`; deeper orders take what they leave out. On a rule, it covers every
  selector of its list: `type#a, type#b !override { ... }`. Parts, each
  optional, in that order (`invalid-order` otherwise): a tier, a level, an
  offset: `min`, `max`, `absolutemin`, `absolutemax`, `+10`, or both
  (`max-5`), within ±5000 (`order-out-of-bounds`).
  Several go together, a tier and an offset in `rank: 2 !main max;`, and
  `!global +5` ignores tier, phase and level.
- `!optional` goes on an at-rule or a rule, after the selectors and before the
  order, `type#draft !optional !derived { ... }`, covering what an order covers:
  its rules may hit no node and fit none. A selector or a declaration meant to
  miss goes in a rule of its own.
- A name alone is a tier or a level by the axis it's defined on, the built-ins
  too: `!main` is the main tier, `!base` the base level, `!derived override`
  both.
- `index: first | last | after(x) | before(x) | 2;` places a layer, each index
  once, in require order, among the entries placed so far: of two `after(main)`,
  the later stands right after `main`. One naming no entry warns,
  `missing-index-entry`. `min`, `max`, `absolutemin`, `absolutemax`, `global`,
  `default` and `optional` are reserved; a name on both axes is
  `layer-on-both-axes`.
- On equal orders, the one read later wins: a required sheet where its
  `@require` stands, a glob's by file name.
- A rule reading what another writes later at the same order warns,
  `reads-later`: give one of them an order. A rule never sees its own writes.

## Config

`@config { ... }` holds settings, each a string, the last in require order
winning: `source-id` and `out-dir`. An unknown one is `unknown-name`.

## Errors

A run reports every error it finds, each at its file, line and column, with its
code and often "did you mean". The run stops after the first stage with an
error: the sheets, the schema, the tree, the rule checks, the run. Warnings fail
too with `--mode production`. `cttt check` is fast and runs no rules, so it
reports every error but the run's own, such as `required-missing`; when a rule
doesn't do what you expect, ask `cttt inspect`
([inspect.md](../../docs/agents/inspect.md)).

A rule must hit a node, else `no-hit`, its hint asking inspect why; a selector
of a list hitting none while its rule hits warns, `no-hit`. A rule naming no
type must fit a node it hits: one whose hit nodes all lack an attribute it gives
is `unknown-attribute`. `!optional` lifts all three. A rule with an empty block
warns, `empty-block`.
