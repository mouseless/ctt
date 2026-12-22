# Errors

Every error below fails the build and points at the rule. A warning uses the
same format. A development build (`--mode development`, the default) reports it
and goes on. A production build (`--mode production`) fails on it. A run that
stops on an error still reports the warnings found before it.

A build runs in stages, and stops after the first one with an error:

```text
┌───────────────────┐
│ 1 read the sheets ├── syntax, requires, at-rules
└─────────┬─────────┘
          ▼
┌─────────┴─────────┐
│ 2 load the schema ├── its files; a path naming no file fails here
└─────────┬─────────┘
          ▼
┌─────────┴─────────┐
│ 3 load the tree   ├── its files and the trees written in place; a path
│                   │   naming no file fails here
└─────────┬─────────┘
          ▼
┌─────────┴─────────┐
│ 4 compile rules   ├── settings, node types, attributes, values
└─────────┬─────────┘
          ▼
┌─────────┴─────────┐
│ 5 run them        ├── required attributes, a list given to a single value
└───────────────────┘
```

> [!NOTE]
>
> [`cttt check`](../docs/tool.md) skips stage 3 and stops after stage 4. It
> compiles the rules against the schema alone, so their errors come without the
> tree.

Each stage goes on past a mistake and reports every error at once. Each error
shows its code, then the line it points at, with a `^` under its column:

```text
$ cttt
main.ctts:4:15: error: class has no attribute 'entty'; did you mean 'entity'? [unknown-attribute]
4 |   class#ord { entty: auto; }
  |               ^
main.ctts:5:17: error: method has no attribute 'dangeros'; did you mean 'dangerous'? [unknown-attribute]
5 |   method#list { dangeros: auto; }
  |                 ^
```

In a schema or tree file, an error points at what it's about. A property's or a
def's points at its key, as a sheet's points at a declaration's name. A value's
points at the value, a tree's or a default's. In a tree written in place, it
points at the tree's `{`.

A node missing a [required](#required-missing) attribute is followed by a hint.
The hint is the [`cttt inspect`](../docs/inspect.md) command that shows the node
by its ref ID. A target node is shown by its source's:

```text
main.ctts:12:5: error: held 'Order/xa0d529' is missing 'path', but the schema requires it [required-missing]
12 |     path: string;
   |     ^
  hint: cttt inspect source 'Order/xa0d529::path' --id --misses
```

A hint runs as printed. A run given an entry sheet or `--lib`, as `cttt
./theme.ctts --lib ../shared`, names them in each hint: `cttt ./theme.ctts
inspect source ... --lib ../shared`.

The errors of a stage come in an order a run keeps. A schema or tree file's come
first, in the order the file lists what they're about. Then come the sheets', in
require order, and each sheet's by line. While reading, a sheet's missing
requires follow what reading it finds, and the sheets it requires follow it.

Each section below shows faulty code and the message it gets, without its line
and `^`. Then it shows the fix.

## `ambiguous-name`

A name in a rule that matches two keys of a node type, as they kebab-case
alike: `apiUrl` and `apiURL` are both `api-url`. The name may be in a
declaration, a selector, a `::x` step or an [`attr()`](functions/attr.md).

A name a rule gives an [enum](data-types/enum.md) fails the same way, when the
enum lists two names of its kebab case, as `Get` and `GET`. So does a text
[`enum()`](functions/enum.md) reads, as the rule runs, when it spells neither.

```json
{ "$defs": { "Class": { "properties": { "apiUrl": { "type": "string" }, "apiURL": { "type": "string" }, "method": { "enum": ["Get", "GET"] } } } } }
```

```css
class { api-url: "x"; }
class[api-url] { title: "x"; }
class { method: get; }
```

```text
main.ctts:1:9: error: 'api-url' names two keys of class; escape one in backticks: `apiUrl` or `apiURL` [ambiguous-name]
main.ctts:2:7: error: 'api-url' names two keys of class; escape one in backticks: `apiUrl` or `apiURL` [ambiguous-name]
main.ctts:3:17: error: 'get' names two names 'method' lists; escape one in backticks: `Get` or `GET` [ambiguous-name]
```

Write the key or the name in backticks, exactly as the tree does:

```css
class { `apiUrl`: "x"; }
class[`apiURL`] { title: "x"; }
class { method: `GET`; }
```

## `bracket-list`

A list in brackets, where lists take commas only. Brackets are this error on any
attribute, not `type-mismatch`.

```css
class { aliases: ["Sale", "Purchase"]; }
```

```text
main.ctts:1:18: error: a list takes no brackets; separate its values with commas [bracket-list]
```

Separate the values with commas. On a `json` attribute, write the array in
[`json()`](functions/json.md):

```css
class { aliases: "Sale", "Purchase"; }
class { settings: json(["Sale", "Purchase"]); }
```

## `call-failed`

A call that fails as the rules compile. It got too many or too few arguments,
or one of a wrong type the schema already shows. These fail that way:

- `append()`, `insert()` or `remove()` on an attribute that isn't a list
- `sort()` or `move()` on an attribute that holds a single value
- `item()` outside a `sort()` or `to-sorted()` key, `:some()` or `:every()`
- [`enum()`](functions/enum.md) where no enum goes

A call can also fail as it runs, given a value only the tree shows. A missing
[hash](collection.md#hash) entry's key fails that way. So does a target rule's
`select()` that doesn't start at `:root` on a loaded node, which has no source.
The message names the call and the value.

```css
class { codes: keys(attr(name)); }
class { note: remove("Sale"); }
class { note: append("Sale"); }
class { texts: attr(label) "x"; }
class { copy: attr(id of attr(label)); }
@target { page { title: attr(id of first(select(> method))); } }
class { note: item(); }
```

```text
main.ctts:1:21: error: 'keys()' takes a hash or nodes, not a string [call-failed]
main.ctts:2:15: error: 'remove()' takes items out of a list, and 'note' isn't one [call-failed]
main.ctts:3:15: error: 'append()' adds items to a list, and 'note' isn't one [call-failed]
main.ctts:4:16: error: 'attr(label)' gives no key on class 'Order', which has no 'label' [call-failed]
main.ctts:5:26: error: 'attr()' takes a node after 'of', not a string [call-failed]
main.ctts:6:42: error: 'select()' can't start on page 'Orders', a loaded node with no source; start it at :root [call-failed]
main.ctts:7:15: error: 'item()' reads the item of a sort() or to-sorted() key, :some() or :every(), and there's none here [call-failed]
```

Give the function what its [section](function.md) says it takes. Here that's:

- a hash and a list
- a key text
- a fallback where the attribute may be missing
- a node after `of`
- `:root` to start a loaded node's `select()`
- `item()` in a `sort()` or `to-sorted()` key

```css
class { codes: keys(attr(texts)); }
class { aliases: remove("Sale"); }
class { aliases: append("Sale"); }
class { texts: attr(label, attr(id)) "x"; }
class { copy: attr(id of first(select(> method))); }
@target { page { title: attr(id of first(select(:root class method))); } }
class { aliases: sort(item()); }
```

## `circular-rules`

Target rules that build without end, found as the target is built
([Transformation](transformation.md#circular-rules)). A node stands where an
ancestor stood, with the same type, source and rules. So it would build the same
again below.

The error points at the declaration that builds the node. That path builds no
further, and the run goes on.

```css
@target schema {
  boxes: box*;
  panels: panel*;
  box { inner: box?; }
  panel { table: table?; }
  table { panel: panel?; }
}

@map { :root { boxes: select(class); panels: select(class); } }

@target {
  box { inner: auto; }     /* a box in every box */
  panel { table: auto; }   /* a table in every panel, */
  table { panel: auto; }   /* a panel in every table */
}
```

```text
main.ctts:12:9: error: 'inner' builds a box as the one above it did, without end [circular-rules]
main.ctts:14:11: error: 'panel' builds a panel as the one above it did, without end [circular-rules]
```

End each build, as a rule deeper down that gives `none` does. Or drop the rule
that closes the loop:

```css
@target {
  box { inner: auto; }
  box box box { inner: none; }   /* three deep, then no more */
  panel { table: auto; }
}
```

## `conversion-in-map`

A [map rule](target.md#map-rules) that calls a function to convert what
`select()` finds. That's a text function, `concat()`, `join()` or `with()`.

Or it's a conversion: [`string()`](functions/string.md),
[`number()`](functions/number.md), [`boolean()`](functions/boolean.md) or
[`enum()`](functions/enum.md).

A map rule only picks and orders what it finds. A `sort()` or `to-sorted()` key
only orders, so it may convert:
`to-sorted(select(> property), lower(attr(id of item())))`.

```css
@map { page { names: kebab(select(class::aliases)); } }
```

```text
main.ctts:1:22: error: a map rule only picks and orders what select() finds, and kebab() converts it; convert it in a target rule [conversion-in-map]
```

Convert it in a target rule:

```css
@map { page { names: select(class::aliases); } }
@target { page::names { content: kebab(content()); } }
```

## `dangling-ref`

A warning, as the run drops the ref. A tree's ref or relation names no node in
the tree.
It's checked as the tree loads, before any rule runs.

```json
{ "classes": [{ "id": "Order", "label": "Order/nmae" }] }
```

```text
source.json:1:41: warning: 'label' names no node, 'Order/nmae', so it's dropped [dangling-ref]
```

Name a node the tree holds, or leave the ref out.

## `declared-error`

A rule's [`error`](rule.md#declared-error) matched a node. The message is the
rule's own, after the node it matched.

```css
@source {
  method.api-action([http-method="GET"]):has(> parameter.from-body) {
    error "a GET action can't take a body"
  }
}
```

```text
main.ctts:3:5: error: method 'Orders/Get': a GET action can't take a body [declared-error]
```

Change the tree or the rules so that no node matches, here by dropping the GET
action's body parameter.

## `double-ampersand`

`&` twice in a selector. It stands for the parent rule's node once
([Selector](selector.md#nesting)).

```css
class { & > & { rank: 1; } }
```

```text
main.ctts:1:13: error: '&' stands once in a selector [double-ampersand]
```

Keep one `&`:

```css
class { & > method { rank: 1; } }
```

## `duplicate-id`

Two child nodes of one node with one ID, in one list or across its attributes.
A ref ID would name both, so a ref couldn't point at one
([Collection](collection.md#child-nodes)). A tree may load them, as overloads
might be. Or a rule gives a key that another attribute's child node holds.

```json
{
  "classes": [
    {
      "id": "Order",
      "uiData": { "id": "main" },
      "tags": [{ "id": "main" }],
      "methods": [{ "id": "Cancel" }, { "id": "Cancel" }]
    }
  ]
}
```

```text
source.json:6:24: error: 'tags' can't hold 'main', which 'ui-data' holds [duplicate-id]
source.json:7:47: error: 'methods' already has an item 'Cancel' [duplicate-id]
```

Give each child node its own ID, such as an overload its index:

```json
{
  "classes": [
    {
      "id": "Order",
      "uiData": { "id": "main" },
      "tags": [{ "id": "sale" }],
      "methods": [{ "id": "Cancel" }, { "id": "Cancel1" }]
    }
  ]
}
```

## `empty-block`

A warning, as the rule does nothing when its block is empty. It never runs, so
it never fails for [hitting no node](#no-hit). A misspelled selector there
passes unnoticed:

```css
@source {
  class#ordr {}
}
```

```text
main.ctts:2:3: warning: 'class#ordr' has an empty block [empty-block]
```

Give the rule a declaration, or delete it:

```css
@source {
  class#order { entity: auto; }
}
```

## `empty-family`

A family with no members once every sheet merges.

```css
@target schema { component family; }
```

```text
main.ctts:1:18: error: family 'component' has no members [empty-family]
```

Give it a member, in this sheet or a later one:

```css
@target schema { component family { text; } }
```

## `export-file-clash`

Two nodes that one export writes to the same path, as its rules build it. Each
is a file of its own, so one would lose the other. The run fails before any
file is written ([Export](export.md#tree)). Two exports that write one file
aren't this: the one read last wins.

```css
@export target tree {
  page { file: concat(attr(dir), ".json"); }
}
```

```text
main.ctts:2:16: error: 'shop.json' is written by page 'Orders' and page 'Lines' [export-file-clash]
```

Give each node a path of its own:

```css
@export target tree {
  page { file: concat(attr(dir), "/", attr(id), ".json"); }
}
```

## `extension-selector`

An extension selector (`.x`) on primitive data, which `[x]` tests. Primitive
data is a primitive, a list or a hash of them, or `json`. The same holds on a
relation's side, which `..x` selects ([Cross-link](cross-link.md#reading)).

Its mirror is `..x` on what isn't a relation: a value, which `[x]` tests, or a
ref, which `[x]` selects.

In a compound selector that names no type, it's a warning on each node type
where `x` holds a value or is a relation's side, or for `..x`, isn't a relation.
A production build fails on it. The rule skips those types, as it skips one that
lacks `x`.

```css
class.rank { note: "ranked"; }
class.label { note: "labelled"; }
class..rank { note: "ranked"; }
class..owner { note: "owned"; }
.size { note: "sized"; }   /* size: a mark on class, a number on method */
```

```text
main.ctts:1:6: error: 'rank' is a number; '[rank]' tests its value [extension-selector]
main.ctts:2:6: error: 'label' is a relation; '..label' selects a class that has one [extension-selector]
main.ctts:3:6: error: 'rank' is a number; '[rank]' tests its value [extension-selector]
main.ctts:4:6: error: 'owner' is a ref; '[owner]' selects a class that has one [extension-selector]
main.ctts:5:1: warning: 'size' is a number on method; '[size]' tests its value [extension-selector]
```

Write `[x]` or `..x`, or name the type where `x` is an extension:

```css
class[rank] { note: "ranked"; }
class..label { note: "labelled"; }
class[rank] { note: "ranked"; }
class[owner] { note: "owned"; }
class.size { note: "sized"; }
```

## `family-conflict`

A name declared both as a family and as a node type. They share one
namespace.

```css
@target schema {
  panel family { data-panel; }
  panel { title: string; }
}
```

```text
main.ctts:3:3: error: 'panel' is a family, declared at main.ctts:2:3, so it can't be a node type too [family-conflict]
```

Rename one of them.

## `fill-outside-map`

A source or target rule that gives existing nodes to an attribute owning child
nodes. The nodes come from a `select()`, an `attr()` or a `content()`. A target
rule's `remove(select(...))` fails the same way. It's found as the rules are
checked.

A union holding a node type owns child nodes too. So this is its error, not a
type mismatch.

Rules build child nodes or remove them. Only a [map rule](target.md#map-rules)
fills an attribute with nodes found elsewhere.

A target rule fails the same way as it runs when it gives several values to a
list or hash whose items map rules attached. Reordering them with
[`move()`](functions/move.md) or [`sort()`](functions/sort.md) fails too. A
target rule fills each attachment, never the list or the hash.

On a list or a hash of child nodes, a target rule fails as the rules are
checked when it adds, takes out or reorders items, mapped or loaded
([Target](target.md#auto)). A union's list holding a node type is one.

On a loaded one, `none` and `empty` fail too, as the rule runs. The message
names the call or the keyword: `append()`, `insert()`, `remove()`, `move()`,
`sort()`, `none` or `empty`.

```css
class#invoice { methods: select(:root class#order > method); }
class::methods { content: content(); }
@target { page { sections: remove(select(> section)); } }
@target { page { sizes: 5, 10; } }                  /* sizes: number*, its items attached */
@target { page { labels: move("Name", first); } }   /* labels: string*, its items attached */
@target { page { sizes: sort(item()); } }
@target { page { names: remove(select(::id)); } }   /* names: string* */
@target { page { sections: move(#main, first); } }
@target { page { sections: none; } }                /* sections loaded */
```

```text
main.ctts:1:26: error: 'methods' builds its methods; select() gives existing ones [fill-outside-map]
main.ctts:2:27: error: 'methods' builds its methods; content() gives existing ones [fill-outside-map]
main.ctts:3:28: error: 'sections' builds its sections; remove() takes out existing ones [fill-outside-map]
main.ctts:4:25: error: 'sizes' holds what map rules attached; a target rule fills each, not the list [fill-outside-map]
main.ctts:5:26: error: 'labels' holds what map rules attached; a target rule fills each, not the list [fill-outside-map]
main.ctts:6:25: error: 'sizes' holds what map rules attached; a target rule fills each, not the list [fill-outside-map]
main.ctts:7:25: error: 'names' fills its values; remove() takes out found ones [fill-outside-map]
main.ctts:8:28: error: 'sections' holds child nodes; a target rule can't add, take out or reorder them, as move() does [fill-outside-map]
main.ctts:9:28: error: 'sections' holds child nodes; a target rule can't add, take out or reorder them, as none does [fill-outside-map]
```

The fixes:

- point at the nodes with a [ref](cross-link.md#references)
- drop a rule that gives a place its own nodes, which changes nothing
- drop a target removal, and fill each attachment
- move and sort in a map rule
- clear a mapped list of child nodes with `none` or `empty`, or drop one node
  with `content: none` on its attachment

```css
@source schema { class { approvals: ref(method)*; } }
@source { class#invoice { approvals: select(:root class#order > method); } }
@target { page::sizes { content: 5; } }
@map { page { labels: move("Name", first); sizes: sort(item()); } }
```

## `generated-id`

A key given to a node type that declares no ID, so its IDs are all
[generated](tree.md). A rule's key, or a tree's hash key, as in `badges: tag#;`,
with the error at the tree:

```css
@source schema {
  classes: class*;
  class { id: string; tags: tag*; badges: tag#; }
  tag { text: string?; }
}

@source tree { "classes": [{ "id": "Order", "badges": { "sale": {} } }] }

@source {
  class#order { tags: "new" { text: "New"; }; }  // reported only after the tree's error is fixed
}
```

```text
main.ctts:7:14: error: tag declares no ID, so it can't take the key 'sale' [generated-id]
main.ctts:10:23: error: tag declares no ID, so it can't take the key 'new' [generated-id]
```

Leave the rule's key out, or declare the ID as in
`tag { id: string; text: string?; }`, which a tree's hash takes too:

```css
@source {
  class#order { tags: { text: "New"; }; }
}
```

## `id-edited`

A declaration that gives a node's ID, in a rule or in a block. A node gets its
ID only from its key, when it's built ([Declaration](declaration.md#build)).

```css
class#order { id: "Purchase"; }
class#order { tags: { id: "new"; }; }
```

```text
main.ctts:1:15: error: 'id' is the node's ID and can't be given [id-edited]
main.ctts:2:23: error: 'id' is the node's ID and can't be given [id-edited]
```

Change the ID in the tree it comes from. Or give it as the key a rule builds the
node with:

```css
class#order { tags: "new"; }
```

## `id-mismatch`

A tree's hash entry that holds an ID other than its key. In a hash of child
nodes, the key is the node's ID ([Collection](collection.md#child-nodes)).

```css
@source tree { "locales": { "en": { "id": "tr" } } }
```

```text
main.ctts:1:14: error: 'locales' entry 'en' holds the ID 'tr'; its key is its ID [id-mismatch]
```

Leave the ID out of the entry, or give it the key:

```css
@source tree { "locales": { "en": {} } }
@source tree { "locales": { "en": { "id": "en" } } }
```

## `invalid-order`

An order whose names don't fit once the layers are known:

- two tiers or two levels
- a level before its tier
- a tier, a level or a shift inside a global order

The run reports it with [`unknown-name`](#unknown-name), as it compiles the
rules.

```css
class !main derived { entity: auto; }
class !override infra { entity: auto; }
class !override derived { entity: auto; }
class !global max { rank: 1 !+5; }
```

```text
main.ctts:1:13: error: one tier is enough; 'derived' is the second [invalid-order]
main.ctts:2:17: error: one level is enough; 'infra' is the second [invalid-order]
main.ctts:3:17: error: the tier goes before the level [invalid-order]
main.ctts:4:30: error: an order inside a global one is global too [invalid-order]
```

Write a tier, then a level: `!derived infra`. Inside a global order, write a
global one: `!global max+5`.

## `invalid-export-path`

An export path that names no file, or holds `.`, `..`, an empty part, a leading
`/` or a glob. Export paths name a file inside `@config`'s `out-dir`
([Export](export.md#paths)). A path a rule builds is checked on each node it
matches, as the run ends, and a `file` that gives none fails too.

```css
@export source tree "../pages.json";
@export source tree "/pages.json";
@export source tree "./pages.json";
@export source tree "*.json";
@export source tree "pages/";
@export source tree "pages//a.json";
@export source tree {
  class { file: concat("classes/", attr(module), "/", attr(id), ".json"); }
  method { file: attr(path); }
}
```

Each [stage](#errors) stops the run. So the rules' come in a later run than the
rest:

```text
main.ctts:1:21: error: '../pages.json' leaves out-dir [invalid-export-path]
main.ctts:2:21: error: '/pages.json' leaves out-dir [invalid-export-path]
main.ctts:3:21: error: './pages.json' starts with './'; out-dir is where every path starts [invalid-export-path]
main.ctts:4:21: error: '*.json' is a glob; an export writes one file [invalid-export-path]
main.ctts:5:21: error: 'pages/' names no file [invalid-export-path]
main.ctts:6:21: error: 'pages//a.json' has an empty part [invalid-export-path]
main.ctts:8:17: error: 'classes//Order.json' has an empty part, on class 'Order' [invalid-export-path]
main.ctts:9:18: error: 'file' gives no path on method 'List' [invalid-export-path]
```

Name the file inside `out-dir`, and build one on each node a rule matches. To
move every export, set `out-dir` ([Config](config.md)):

```css
@export source tree "pages.json";
@export source tree {
  class { file: concat("classes/", attr(id), ".json"); }
  method { file: concat("methods/", attr(id), ".json"); }
}
```

## `invalid-json`

A tree, in a file or written in place, or a [`json()`](functions/json.md)
call, that isn't valid JSON. It points at the line and column where the JSON
stops being valid, or at the call.

A number out of range is a [syntax error](#syntax-error) instead, in JSON as in
a sheet. It's reported as the tree loads, beside the others.

```json
{ "classes": [{ "id": "Order" },] }
```

```text
source.json:1:33: error: unexpected token ']' [invalid-json]
```

Correct the file. A trailing comma, as here, is the usual cause:

```json
{ "classes": [{ "id": "Order" }] }
```

## `invalid-type`

A type the language refuses, in a schema block or file:

- a hash of refs or relations, since a list is already keyed by ref ID
- `opposite()` on a relation to a family or to `node`, as it takes a relation
  to a node type only ([Cross-link](cross-link.md#relations))
- an ID declared as anything but a string
- a schema file's `$Mark` typed as an object or an array alone, as a mark holds
  a primitive or all of JSON; a block refuses that as a
  [syntax error](#syntax-error)
- a `$type` beside a schema file's `$Mark` other than `"$Any"`, or a `type`
  beside that one
- a schema file's root, definition or property that isn't an object
- a schema file's `$ref` into another file, as in `common.json#/$defs/Base`,
  since a file's `$ref` points into the file itself
- a schema file's `items` as a list of schemas, a tuple no list holds
- a [literal](data-types/literal.md) in a union, as a literal is a default and
  a union takes none
- a type twice in a [union](data-types/union.md), a node type as any other,
  `node` beside a node type or a family, which it holds already, a family
  beside its member or beside a family sharing a member, or a second `enum()`,
  whose names belong in the first
- a name in a union's `enum()` that is also one of its node types, as in
  `enum(label) | label`, since a rule's bare `label` would name both; beside
  `node`, any node type of the schema; beside a family, any of its members
- a ref or a relation in a [union](data-types/union.md), or `any` beside a
  value type, an enum or a mark, which it takes already
- a literal inside a union's mark member, as in `mark("a") | button`, as each
  mark member is typed
- two members of a union taking one type, as in `mark(string) | string` or
  `mark | boolean`, since a value goes to the member whose type takes it
- a schema file's union of `array` or `object` in a `type` list that isn't all
  six, or of `anyOf` inside `anyOf`, or an `anyOf` holding a `$ref` to `$Ref`
  or `$Rel`, or to `$Any` beside anything but node types and families, but a
  [plus list](collection.md#plus-list)'s array or its one `$Ref` or `$Rel`
- a schema file's array in `anyOf` that isn't a plus list's: the last member,
  its `items` the members before it
- a schema file's `enum` holding anything but strings, or a `const`, which
  `enum` says
- a schema file's `oneOf` anywhere but a top-level `$def` holding it alone,
  of `$ref`s alone, which is a [family](schema.md#json-schema). A property's
  says to write `anyOf`
- a name twice in an [enum](data-types/enum.md)
- a keyword bare in an enum: `auto`, `none`, `empty`, `true` or `false`, which
  a declaration reads as itself

```css
@source schema {
  class {
    links: ref(method)#;
    parts: rel(method)#;
    id: number;
    size: number | "unset";
    kind: string | string;
    severity: enum(low, low);
    width: enum(auto, full);
    level: enum(low) | enum(high);
    value: string | any;
    tone: enum(label) | label;
    pick: label | part?;
  }

  method {}
  label {}
  part family { label; }
}
```

```text
main.ctts:3:23: error: 'links' is a hash of refs, which only a list holds [invalid-type]
main.ctts:4:23: error: 'parts' is a hash of relations, which only a list holds [invalid-type]
main.ctts:5:9: error: class's ID 'id' must be a string [invalid-type]
main.ctts:6:20: error: 'size' holds "unset" beside a number; a literal is a default, and a union takes none; write enum(unset) [invalid-type]
main.ctts:7:20: error: 'kind' already covers 'string'; simplify the union [invalid-type]
main.ctts:8:25: error: 'severity' lists 'low' twice [invalid-type]
main.ctts:9:17: error: 'width' lists 'auto', which a rule reads as auto; write it in backticks [invalid-type]
main.ctts:10:24: error: 'level' holds a second enum(); its names go in the first [invalid-type]
main.ctts:11:21: error: 'value' holds any beside a string, which any takes already [invalid-type]
main.ctts:12:16: error: 'tone' lists 'label', also a node type it holds [invalid-type]
main.ctts:13:19: error: 'pick' already covers 'label', a member of 'part'; simplify the union [invalid-type]
```

Give the refs and relations a list, and the ID a string. Give a union an enum's
name in place of a literal, each type once, one `enum()`, and `any` beside node
types alone. Give an enum each name once, a keyword in backticks, and no name of
a node type beside it:

```css
@source schema {
  class {
    links: ref(method)*;
    parts: rel(method)*;
    id: string;
    size: number | enum(unset);
    kind: string;
    severity: enum(low, high);
    width: enum(`auto`, full);
    level: enum(low, high);
    value: any;
    tone: enum(caption) | label;
    pick: part?;
  }

  method {}
  label {}
  part family { label; }
}
```

In a schema file, define the type a `$ref` names in the same file, and give
`items` one schema.

## `layer-on-both-axes`

A name defined as both a tier and a level.

```css
@layer {
  tier { derived { index: last; } }
  level { derived { index: last; } }
}
```

```text
main.ctts:3:11: error: 'derived' is already a tier; a layer is a tier or a level, not both [layer-on-both-axes]
```

Rename one of them:

```css
@layer {
  tier { derived { index: last; } }
  level { styled { index: last; } }
}
```

## `max-depth-reached`

A target build that goes deeper than a limit, 1000 levels by default. It's a
circle that [`circular-rules`](#circular-rules) can't see
([Transformation](transformation.md#depth-limit)).

It points at the declaration that builds the node past the limit. The target's
build stops there, and every error found until then is still reported. The hint
raises the limit.

```css
@target {
  box { inner: auto; }
  box box box box box { inner: none; }   /* five deep */
}
```

```text
$ cttt --max-depth 3

main.ctts:2:9: error: the build goes deeper than 3 levels [max-depth-reached]
  hint: cttt --max-depth 6
```

End the build sooner, or raise the limit where a tree is that deep:

```css
@target {
  box { inner: auto; }
  box box box { inner: none; }   /* three deep */
}
```

## `missing-file`

A `@require`, or a path in `@import`, that names no file. A schema's glob that
matches none fails too. A path that starts with `./`, `../` or `/` is relative
to the sheet. Any other is looked up in each `--lib`, then `CTT_LIB`
([Sheet](sheet.md#paths)).

```css
@require "./theme.ctts";
@require "acme/theme";
```

```text
main.ctts:1:10: error: no file './theme.ctts' [missing-file]
main.ctts:2:10: error: no file 'acme/theme' in the search paths [missing-file]
  hint: add a search path with --lib or CTT_LIB
```

Correct the path, relative to the sheet. Or add the search path that holds it:

```css
@require "./theme/base.ctts";
```

## `missing-index-entry`

A warning: a layer's `index` names no entry placed so far in `after()` or
`before()`. An entry defined later counts as not placed. The entry goes last.

```css
@layer { tier { derived { index: after(mian); } } }
```

```text
main.ctts:1:40: warning: no tier 'mian', so 'derived' goes last; did you mean 'main'? [missing-index-entry]
```

Correct the name, or define the entry it names:

```css
@layer { tier { derived { index: after(main); } } }
```

## `missing-item`

A warning, as the rule still runs: [`move()`](functions/move.md) names an item
the list lacks, or `after()` or `before()` names one, in `move()`,
[`insert()`](functions/insert.md) or [`with()`](functions/with.md). The list
stays as it is, or the item goes last. It's checked on each node the rule hits.

```css
class { aliases: move("Sale", first); }
class#order { aliases: move("Deal", after("Sale")); }
class#order { title: join(with(attr(aliases), before("Sale"), "New"), " "); }
```

```text
main.ctts:1:23: warning: no item 'Sale' in 'aliases' on class 'Order', so nothing moves [missing-item]
main.ctts:2:43: warning: no item 'Sale' in 'aliases' on class 'Order', so 'Deal' goes last [missing-item]
main.ctts:3:56: warning: no item 'Sale' in the list on class 'Order', so 'New' goes last [missing-item]
```

Name an item the list holds, or only the nodes that hold it. A rule meant to
miss on some nodes takes [`!allow-missing-item`](rule.md#allowed-codes):

```css
class[aliases~="Sale"] { aliases: move("Sale", first); }
class#order !allow-missing-item { aliases: move("Deal", after("Sale")); }
class#order !allow-missing-item { title: join(with(attr(aliases), before("Sale"), "New"), " "); }
```

## `missing-node-type`

No target rule gives a node type to a `node` attribute
([Transformation](transformation.md#child-nodes)). That attribute is a required
`node`, an optional one given `auto`, or a list's item an `auto` asks for.

A [union](data-types/union.md) of node types alone, as `table | panel`, fails
the same way. A union a value fills too is
[`required-missing`](#required-missing) instead
([Transformation](transformation.md#a-union)).

```css
@target schema {
  page { component: node; }
}
```

```text
main.ctts:2:10: error: 'component' of page 'Order' has no node type [missing-node-type]
```

Give it one in a target rule:

```css
@target { page { component: query-page; } }
```

## `missing-schema`

A tree, imported or written in place, with no schema for it.

```css
@import source tree "./source.json";
```

```text
main.ctts:1:1: error: the source tree has no schema [missing-schema]
```

Import its schema, or write it in `@source schema` ([Schema](schema.md)):

```css
@import source schema "./source.schema.json";
@import source tree "./source.json";
```

## `missing-wildcard`

`match(n)` in a tree import's [placement](import.md#placing-files) names a
wildcard its pattern lacks:

```css
@import source tree "./locale.*.json" {
  locales: match(2) { texts: content(); }
}
```

```text
main.ctts:2:12: error: 'match(2)' names wildcard 2, but './locale.*.json' has 1 [missing-wildcard]
```

Count the pattern's wildcards (`*` and `**`) from 1:

```css
@import source tree "./locale.*.json" {
  locales: match(1) { texts: content(); }
}
```

## `mixed-type`

A warning, as the rules compile, where a call may give a type its attribute
takes and one it doesn't:

- a [union](data-types/union.md)'s read, where only some of its types fit
- a mixed union's read, wherever it goes, as it gives a value or a node. A node
  given to another mixed union is a [`fill-outside-map`](#fill-outside-map) as
  the rule runs, as a rule never takes an existing node
- an [enum](data-types/enum.md)'s read, given to an enum that lists only some
  of its names
- a target rule's `attr(x)`, where the source's node types declare `x`
  differently ([Target rules](target.md#target-rules))

The run still judges each node. A node holding a type that doesn't fit is a
[type mismatch](#type-mismatch). A mixed union's value given to `of` is a
[`call-failed`](#call-failed) instead. Where none of the types fits, it's that
error as the rules compile.

```css
@source {
  badge { width: attr(size); }
}
```

```text
main.ctts:2:23: warning: 'size' may hold unset, which 'width' doesn't take [mixed-type]
```

Where every node holds a type that fits, allow it on the rule
([Allowed codes](rule.md#allowed-codes)):

```css
@source {
  badge !allow-mixed-type { width: attr(size); }
}
```

## `no-hit`

Something that hits no node when it runs. So a misspelled `#name` never passes
unnoticed ([Rule](rule.md#optional-rules)):

| What hits no node                    | Is      | Points at    |
| ------------------------------------ | ------- | ------------ |
| a rule                               | error   | the rule     |
| a selector of a list, its rule       | warning | the selector |
| hitting, the other selectors hiding  |         |              |
| its typo                             |         |              |

Each is followed by a hint: the [`cttt inspect`](../docs/inspect.md) command
that shows why the rule missed each node it could reach:

```css
@source {
  class#ordr { entity: auto; }
  class#draft { entity: auto; }
  class#order, class#order-lines { title: "x"; }
}

@map {
  page#ordr { columns: select(> property); }
}
```

```text
main.ctts:2:3: error: 'class#ordr' hits no node [no-hit]
  hint: cttt inspect source main.ctts:2:3 --misses
main.ctts:3:3: error: 'class#draft' hits no node [no-hit]
  hint: cttt inspect source main.ctts:3:3 --misses
main.ctts:4:16: warning: 'class#order-lines' hits no node [no-hit]
  hint: cttt inspect source main.ctts:4:3 --misses
main.ctts:8:3: error: 'page#ordr' hits no node [no-hit]
  hint: cttt inspect map main.ctts:8:3 --misses
```

Fix the selector, or mark a rule meant to miss `!optional` or
[`!allow-no-hit`](rule.md#allowed-codes). A selector meant to miss goes in a rule
of its own:

```css
@source {
  class#order { entity: auto; }
  class#draft !optional { entity: auto; }   /* no draft in every tree */
  class#order, class#order-line { title: "x"; }
}

@map {
  page#order { columns: select(> property); }
}
```

## `not-supported`

A part of the language not built yet, as each page's warning lists. It points
at the start of that part. It's reported where it's read:

- a sheet's while [reading](#errors) (stage 1)
- a schema file's while loading it (stage 2)
- one only the schema tells apart, when compiling the rules (stage 4)

Leave the part out until it's built.

## `nothing-built`

A declaration that builds a child node, but builds none on any node its rule
hits. The target never builds a node without a source
([Transformation](transformation.md#child-nodes)).

A list's item takes its own source, from a map rule's attachment. So does a
value in a [union](data-types/union.md)'s list or hash
([Collection](collection.md#a-union)). A single child node takes its parent's,
which a loaded node lacks.

A block on a child that's already there renews it and builds nothing new, so it
needs no source. A required node left unbuilt this way is also
[`required-missing`](#required-missing) at the end.

```css
@target schema {
  outers: outer*;
  boxes: box*;
  outer { panel: panel?; }
  box { id: string; }
  panel;
}

@target tree { "outers": [{}] }

@target {
  :root { boxes: "new" {}; }   /* no map rule gave boxes an item */
  outer { panel: {}; }         /* the loaded outer has no source */
}
```

```text
main.ctts:12:11: error: 'boxes' builds nothing, as none of the nodes ':root' hits has a source for it [nothing-built]
main.ctts:13:11: error: 'panel' builds nothing, as none of the nodes 'outer' hits has a source for it [nothing-built]
```

Give the node a source, a map rule's attachment. Or mark a rule meant to build
nothing on some trees `!optional` or
[`!allow-nothing-built`](rule.md#allowed-codes), with the declaration in a rule
of its own:

```css
@map { :root { boxes: select(class); outers: select(class); } }
@target { outer !optional { panel: {}; } }
```

## `nothing-to-cross`

`->` after an attribute that holds nothing it can cross: a child node, a mark, a
primitive, a list or a hash of any of them, or `json`. It crosses a ref, a
relation or the parent ([Cross combinator](selectors/cross.md)).

In a compound selector that names no type, it's a warning on each node type
where `x` holds nothing to cross. A production build fails on it. The rule skips
those types, as it skips one that lacks `x`.

```css
class::ui-data -> ui-data { visible: false; }
class::rank -> class { note: "ranked"; }
*::size -> * { note: "sized"; }   /* size: a ref on class, a number on method */
```

```text
main.ctts:1:16: error: '->' crosses a ref, a relation or the parent; 'ui-data' is a child node [nothing-to-cross]
main.ctts:2:13: error: '->' crosses a ref, a relation or the parent; 'rank' is a number [nothing-to-cross]
main.ctts:3:9: warning: '->' crosses a ref, a relation or the parent; 'size' is a number on method [nothing-to-cross]
```

Step into a child node with `>`, or test a value with `[x]`. Or name the type
where `x` is a ref:

```css
class::ui-data > ui-data { visible: false; }
class[rank] { note: "ranked"; }
class::size -> * { note: "sized"; }
```

## `order-out-of-bounds`

An order past its level's bounds, -5000 to +5000. A global order fails past the
global range's bounds, which have the same width: past `absolutemax` or before
`absolutemin`.

```css
class { rank: 1 !max+11; }
class { rank: 1 !global max+11; }
class { rank: 1 !global min+20000; }
```

```text
main.ctts:1:18: error: 'max+11' is past the level's bounds, -5000 to +5000 [order-out-of-bounds]
main.ctts:2:25: error: 'max+11' goes past absolutemax, the last order of all [order-out-of-bounds]
main.ctts:3:25: error: 'min+20000' goes past absolutemax, the last order of all [order-out-of-bounds]
```

Stay inside the level, up to its bounds. To come after all of it, use a later
level or tier instead ([Layer](layer.md)):

```css
class { rank: 1 !absolutemax; }
class { rank: 1 !global absolutemax; }
class { rank: 1 !global min+20; }
```

## `reads-later`

A warning, as the rule never sees the value, when a rule reads:

- a mark, a child node, a ref or a relation that a rule at the same order
  builds later
- an attribute that one edits later
- a custom attribute that one sets later

A role a relation gives later counts as the mark or child node it is, at the
relation's declaration.

A build or a custom attribute warns too when it reads an attribute that a
configure in its tier edits, since configures run after the tier's builds. So
does a custom attribute that reads a mark or a child node its tier builds, since
it's set before them.

It points at the read: the selector, an [`attr()`](functions/attr.md)'s
attribute, a [`var()`](functions/var.md)'s name, or a custom attribute's value.
It names the rule that gives the value, a block's by its `{`.

A selector inside `:is()` or `:not()` reads as one written outside it, as
`parent:is(.a, .b)` is `parent.a, parent.b`. A [`select()`](functions/select.md)
never warns, on purpose. Nor does `:has()`, which searches as `select()` does.

```css
@source {
  method:is(class.entity *) { dangerous: auto; }
  class.entity method#delete { dangerous: auto; }
  class#order { entity: auto; }
  class#order { ui-route: { path: "orders"; } }
  class ui-route[path="orders"] { primary: auto; }
  class { title: attr(note); }
  class { note: "shipped"; }
  class { --kind: attr(note); }
  class { --title: var(--name); }
  class { --name: "Order"; }
  class { --is-entity: attr(entity); }
  property.label { note: "labelled"; }
  class#order { label: first(select(> property#name)); }
}
```

```text
main.ctts:2:18: warning: reads '.entity', which main.ctts:4:3 marks later at the same order; give one of them an order to say which runs first [reads-later]
main.ctts:3:8: warning: reads '.entity', which main.ctts:4:3 marks later at the same order; give one of them an order to say which runs first [reads-later]
main.ctts:6:17: warning: reads 'path', which main.ctts:5:27 edits after this build, in the configure phase; build it in a later tier [reads-later]
main.ctts:7:23: warning: reads 'note', which main.ctts:8:3 edits later at the same order; give one of them an order to say which runs first [reads-later]
main.ctts:9:24: warning: reads 'note', which main.ctts:8:3 edits after this custom attribute, in the configure phase; set it in a later tier [reads-later]
main.ctts:10:24: warning: reads '--name', which main.ctts:11:3 sets later at the same order; give one of them an order to say which runs first [reads-later]
main.ctts:12:29: warning: reads 'entity', which main.ctts:4:3 marks after this custom attribute, in the build phase; set it in a later tier [reads-later]
main.ctts:13:11: warning: reads '.label', which main.ctts:14:3 marks later at the same order; give one of them an order to say which runs first [reads-later]
```

Give the reading rule a later order to see the write, or an earlier one when
reading first is the intent. A build or a custom attribute that reads a
configure needs a later tier ([Layer](layer.md#run-flow)):

```css
@layer { tier { derived { index: after(main); } } }

@source {
  method:is(class.entity *) !+10 { dangerous: auto; }
  class.entity method#delete !+10 { dangerous: auto; }
  class#order { entity: auto; }
  class#order { ui-route: { path: "orders"; } }
  class ui-route[path="orders"] !derived { primary: auto; }
  class !+10 { title: attr(note); }
  class { note: "shipped"; }
  class !derived { --kind: attr(note); }
  class !+10 { --title: var(--name); }
  class { --name: "Order"; }
  class !derived { --is-entity: attr(entity); }
  property.label !+10 { note: "labelled"; }
  class#order { label: first(select(> property#name)); }
}
```

A rule that reads first on purpose can say so with
[`!allow-reads-later`](rule.md#allowed-codes) instead. Its run doesn't change: at
the same order, it reads what stands before the later write.

```css
@source {
  class !allow-reads-later { title: attr(note); }   /* the note as loaded */
  class { note: "shipped"; }
}
```

## `relation-conflict`

A tree's relation whose two ends disagree, or a part listed by two wholes. It's
checked as the trees load ([Cross-link](cross-link.md#relations)). Here class
holds `locates: rel(class, locatable) opposite(queried-by, query)?`:

```json
{
  "classes": [
    { "id": "Order", "locates": "Orders" },
    { "id": "Orders", "queriedBy": "Invoice" },
    { "id": "Invoice" }
  ]
}
```

```text
source.json:3:33: error: 'locates' of 'Order' reaches 'Orders', whose 'queried-by' names 'Invoice' [relation-conflict]
```

Write one end, and loading binds the other:

```json
{
  "classes": [
    { "id": "Order", "locates": "Orders" },
    { "id": "Orders" },
    { "id": "Invoice" }
  ]
}
```

## `required-missing`

An attribute still missing when the run ends. It's one of these:

- a required attribute, pointing at where it's declared
- an optional one an `auto` asked for, pointing at the declaration that gives
  the `auto`
- on the target, a required attribute no rule fills
- on the target, a value's [attachment](target.md#values) that a `content:
  auto` asks for and can't fill, pointing at that rule

An optional node's attachment that no target rule builds is skipped, with no
error ([Transformation](transformation.md#an-optional-node-type)).

The message names the node, or `cttl` for the tree's top. A mapped target node
with no ID of its own goes by its source's. The message also names what requires
the attribute: the schema or the rule.

A target node's hint names it by its source's ref ID. A loaded one has no
source, so it goes by its type: `cttt inspect target 'page::path' --misses`.

```css
@target schema {
  page { path: string; }
  title: string;
  sizes: number*;
}

@source {
  class#order { sort-by: auto; l: "menu" "Orders"; }
}

@map { :root { sizes: select(class::l > *); } }
@target { :root::sizes { content: auto; } }
```

```text
main.ctts:2:10: error: page 'Order' is missing 'path', but the schema requires it [required-missing]
  hint: cttt inspect target 'Order::path' --id --misses
main.ctts:3:3: error: cttl is missing 'title', but the schema requires it [required-missing]
  hint: cttt inspect target ':root::title' --misses
main.ctts:8:17: error: class 'Order' is missing 'sort-by', but this rule requires it [required-missing]
  hint: cttt inspect source 'Order::sort-by' --id --misses
main.ctts:12:26: error: cttl is missing a value at 'sizes' 1, but this rule requires it [required-missing]
  hint: cttt inspect target ':root::sizes' --misses
```

Give it in a rule: `auto` with a default in its schema, or the value itself:

```css
@target { :root { title: "Pages"; } }
@target { page { path: kebab(attr(id)); } }
@source { class#order { sort-by: first(select(property#id)); } }
@target { :root::sizes { content: 1; } }
```

## `reserved-layer-name`

A tier or a level named `min`, `max`, `absolutemin`, `absolutemax`, `global`,
`default` or `optional`. Orders use these words ([Layer](layer.md#orders)).

```css
@layer { tier { max { index: last; } } }
@layer { level { global {} } }
```

```text
main.ctts:1:17: error: 'max' is reserved for offsets [reserved-layer-name]
main.ctts:2:18: error: 'global' is reserved for orders [reserved-layer-name]
```

Rename it:

```css
@layer { tier { top { index: last; } } }
@layer { level { everywhere {} } }
```

## `role-conflict`

A role that shares its relation's name on the same node type. Or a far end's
attribute of another type than the schema's ([Cross-link](cross-link.md#roles)).
It holds for the way back too: a far end declaring `queried-by: string?` under
`opposite(queried-by, query)`.

```css
@source schema {
  class { base: rel(class, base)?; }
  class { label: rel(property, label)?; }
  property { label: string?; }
  class { locates: rel(class, locatable) opposite(queried-by, query)?; }
  class { queried-by: string?; }
  class { owner: rel(node, owner)?; }
}
```

```text
main.ctts:2:28: error: 'base' is both the relation and its role on class [role-conflict]
main.ctts:4:14: error: 'label' is a string on property, and the role 'label' of class gives it [role-conflict]
main.ctts:6:11: error: 'queried-by' is a string on class, and the way back 'queried-by' of class gives it [role-conflict]
main.ctts:7:28: error: 'owner' is both the relation and its role on class [role-conflict]
```

Give the role another name, and the far end's own attribute the role's type or
another name:

```css
@source schema {
  class { base: rel(class, base-type)?; }
  class { label: rel(property, label)?; }
  property { label: mark?; }
  class { locates: rel(class, locatable) opposite(queried-by, query)?; }
  class { query-text: string?; }
  class { owner: rel(node, owned)?; }
}
```

## `selector-on-value`

Subtype selectors after an attribute that holds a value, not a node. They may be
in `.x(...)`, `[x ...]` or a position's `of S` in `::x(...)`. The value is a
mark, a primitive, a list or a hash of either, or `json`
([`:attr()`](selectors/attr.md#selectors-on-the-node-it-holds)).

In a compound selector that names no type, it's a warning on each node type
where `x` holds a value. A production build fails on it. The rule skips those
types, as it skips one that lacks `x`.

```css
class.entity([id="x"]) { note: "entity"; }
class.keywords([id="x"]) { note: "tagged"; }
class[rank.ranked] { note: "ranked"; }
[ui-data[visible]] { note: "visible"; }   /* ui-data: a child node on property, a string on method */
```

```text
main.ctts:1:14: error: 'entity' is a mark, not a node; selectors after it test nothing [selector-on-value]
main.ctts:2:16: error: 'keywords' is a list of marks, not nodes; selectors after it test nothing [selector-on-value]
main.ctts:3:11: error: 'rank' is a number, not a node; selectors after it test nothing [selector-on-value]
main.ctts:4:9: warning: 'ui-data' is a string on method, not a node; selectors after it test nothing [selector-on-value]
```

Test the value itself, or name the type where `x` holds a node:

```css
class.entity { note: "entity"; }
class[keywords~="x"] { note: "tagged"; }
class[rank] { note: "ranked"; }
property[ui-data[visible]] { note: "visible"; }
```

## `self-comparing-operand`

A warning, as the selector matches always or never, when an operand reads the
attribute it's compared with. A bare [`attr()`](functions/attr.md) there reads
the node being tested ([ID selector](selectors/id.md)). So `[name=attr(name)]`
compares a name with itself.

```css
class:has(> method[name=attr(name)]) { note: "x"; }
property[label^=attr(label)] { note: "x"; }
```

```text
main.ctts:1:25: warning: '[name=attr(name)]' compares 'name' with itself [self-comparing-operand]
main.ctts:2:17: warning: '[label^=attr(label)]' compares 'label' with itself [self-comparing-operand]
```

Read the rule's node with [`current()`](functions/current.md), or read another
attribute:

```css
class:has(> method[name=current(attr(name))]) { note: "x"; }
property[label^=attr(name)] { note: "x"; }
```

## `source-only-attribute`

A mark, a reference or a relation declared in a target schema, written in place
or in a file. Each belongs to the source tree alone, as a selector on a target
reads its source. It's the only error the attribute gets. A hash of refs, or an
unknown type on it such as `"$type": "Nope"`, reports nothing more.

```css
@target schema {
  page {
    owner: ref(page)?;
    visible: mark?;
  }
}
```

```text
main.ctts:3:12: error: 'owner' is a reference, which only the source holds [source-only-attribute]
main.ctts:4:14: error: 'visible' is a mark, which only the source holds [source-only-attribute]
```

Leave the reference out of the target. Give a mark's value as a primitive:

```css
@target schema {
  page { visible: boolean?; }
}
```

## `source-only-selector`

`~`, `->` or [`:has()`](selectors/has.md) in a map or target rule's own
selector, an [`:is()`](selectors/is.md) or `:not()` path included, as each reads
the source only.

Inside its `select()`, or inside [`:source-is()`](selectors/source-is.md),
`:source-not()` or `:source-has()`, each reads the source and passes.

```css
@target { button ~ button { variant: "x"; } }
@map { cell::row -> row { items: select(> property); } }
@target { button:is(page::owner -> *) { variant: "x"; } }
@map { row:has(property) { items: select(> property); } }
```

```text
main.ctts:1:18: error: '~' reads the source only; it can't select a target node [source-only-selector]
main.ctts:2:18: error: '->' reads the source only; it can't select a target node [source-only-selector]
main.ctts:3:33: error: '->' reads the source only; it can't select a target node [source-only-selector]
main.ctts:4:10: error: ':has()' reads the source only; write ':source-has()' [source-only-selector]
```

Select on the source instead, such as by a mark a source rule gives. Or use
`:source-has()`, which reads the source:

```css
@target { button.updater { variant: "x"; } }
@map { row:source-has(property) { items: select(> property); } }
```

## `source-type-on-source`

A `:source-type()` pseudo-extension, or its short form such as `:method`, on a
source node, `select()` included. It matches a target node by its source's type.
So does `:*`, any source type, and `:source-family()`, or `:*part`, by its
source's [family](selectors/source-family.md).

```css
@source { :method { dangerous: auto; } }
@source { :*part { dangerous: auto; } }
@source { method:* { dangerous: auto; } }
```

```text
main.ctts:1:11: error: write the type as a type selector, 'method', not ':method' [source-type-on-source]
main.ctts:2:11: error: write the family as '*part', not ':*part' [source-type-on-source]
main.ctts:3:17: error: a source node's own type is read by its type selector; leave out ':*' [source-type-on-source]
```

Name the type with a type selector, and the family with `*`:

```css
@source { method { dangerous: auto; } }
@source { *part { dangerous: auto; } }
@source { method { dangerous: auto; } }
```

## `syntax-error`

A sheet that doesn't parse. The run skips to the next `;` or block and reads on.
With any syntax error, the run stops before checking what the sheets mean.

A mistake found once a statement is read whole skips nothing, though. Such
mistakes are a schema entry, a `@require` missing its `;`, or a misplaced
`!default`, `!optional` or `!allow-`.

An unclosed `{`, string, backtick or comment points where it opens:
`unclosed '{'`, `unclosed string`, ``unclosed '`'``, `unclosed comment`. A `{`
takes the rest of the sheet as its block, and each one left open is an error.

An unclosed string, backtick or comment ends its sheet. The errors before it
stand, and nothing it leaves open is one.

```css
@import source tree "./source.json" { flag: "fixed"; }
@map { class { error "x" } }
@export source tree { class { error "x" } }
@export target tree { page !allow-no-hit { file: "p.json"; } }
@export source tree { class !+10 { file: "c.json"; } }
@source {
  class { entity: auto }
  class { title: "order".title(); }
  class { title: attr (id); }
  class { aliases: "Sale", auto; }
  class { aliases: "Sale", remove("X"); }
  class { title: first(auto); }
  class { rank:3; }
  class { title: "Order" !derived !default; }
  class !derived !optional { entity: auto; }
  class { title: "Order" !optional; }
  class[ui-data.path="x"] { entity: auto; }
  .entity { &method { dangerous: auto; } }
  class { method& { dangerous: auto; } }
  entity: auto;
  class. entity { dangerous: auto; }
  class { ui-route.path: "x"; }
  class::methods.initializer { dangerous: auto; }
  class { title--text: "x"; }
  class::--page { content: "x"; }
  class { rank: 99999999999999999999; }
  class#order -> class { entity: auto; }
  method:is(class::methods) { dangerous: auto; }
  class !derived !allow-no-hit { entity: auto; }
  class { title: "Order" !allow-no-hit; }
  class !allow-entity { entity: auto; }
  class { settings: { "rows": 10 }; }
  class { error "x"; }
  class { error "x" entity: auto; }
  class { ui-data: { error "x" } }
  class {
}
```

```text
main.ctts:1:45: error: expected 'content()' or 'match()', found '"fixed"' [syntax-error]
main.ctts:2:16: error: 'error' goes in a rule of @source or @target, not @map [syntax-error]
main.ctts:3:31: error: 'error' goes in a rule of @source or @target, not @export [syntax-error]
main.ctts:4:28: error: '!allow-no-hit' goes in a rule of @source, @map or @target, not @export [syntax-error]
main.ctts:5:29: error: '!+10' goes in a rule of @source, @map or @target, not @export [syntax-error]
main.ctts:6:9: error: unclosed '{' [syntax-error]
main.ctts:7:24: error: expected ';' before '}' [syntax-error]
main.ctts:8:25: error: calls are prefix: write 'title(…)' [syntax-error]
main.ctts:9:23: error: expected '(' right after 'attr', found a space [syntax-error]
main.ctts:10:28: error: 'auto' stands alone, not in a list [syntax-error]
main.ctts:11:28: error: 'remove()' stands alone, not in a list [syntax-error]
main.ctts:12:24: error: 'auto' stands alone, not in a call [syntax-error]
main.ctts:13:15: error: expected whitespace after ':' [syntax-error]
main.ctts:14:35: error: '!default' goes before the order [syntax-error]
main.ctts:15:18: error: '!optional' goes before the order [syntax-error]
main.ctts:16:26: error: '!optional' goes on at-rules and rules [syntax-error]
main.ctts:17:21: error: expected ']', found '=' [syntax-error]
main.ctts:18:14: error: write the type before '&', 'method&', not '&method' [syntax-error]
main.ctts:19:11: error: 'class' names a node type already; 'method&' can't add one [syntax-error]
main.ctts:20:3: error: a declaration goes in a rule's block [syntax-error]
main.ctts:21:10: error: expected a name right after '.' [syntax-error]
main.ctts:22:19: error: expected ':', found '.' [syntax-error]
main.ctts:23:17: error: expected '{', found '.' [syntax-error]
main.ctts:24:11: error: an attribute name joins its words with one '-', not '--' [syntax-error]
main.ctts:25:10: error: expected an attribute's name after '::', found '--page' [syntax-error]
main.ctts:26:17: error: number '99999999999999999999' is out of range [syntax-error]
main.ctts:27:15: error: expected '::x' before '->', the attribute it crosses [syntax-error]
main.ctts:28:18: error: ':is()' takes paths ending at the node [syntax-error]
main.ctts:29:18: error: '!allow-no-hit' goes before the order [syntax-error]
main.ctts:30:26: error: '!allow-no-hit' goes on at-rules and rules [syntax-error]
main.ctts:31:9: error: a rule can't allow 'entity' [syntax-error]
main.ctts:32:21: error: expected a value, found '{'; JSON goes in json() [syntax-error]
main.ctts:33:20: error: expected '}', found ';' [syntax-error]
main.ctts:34:11: error: 'error' stands alone in its block [syntax-error]
main.ctts:35:22: error: 'error' goes in a rule's block, not a node's [syntax-error]
```

Write what the message expects where it points:

```css
@import source tree "./source.json" { flag: content(); }
@source { class { error "x" } }
@export source tree { class { file: "c.json"; } }
@export target tree { page { file: "p.json"; } }
@export source tree { class { file: "c.json"; } }
@source {
  class { entity: auto; }
  class { title: title("order"); }
  class { title: attr(id); }
  class { aliases: "Sale"; aliases: auto; }
  class { aliases: "Sale"; aliases: remove("X"); }
  class { title: first(attr(aliases)); }
  class { rank: 3; }
  class { title: "Order" !default !derived; }
  class !optional !derived { entity: auto; }
  class !optional { title: "Order"; }
  class[ui-data[path="x"]] { entity: auto; }
  .entity { method& { dangerous: auto; } }
  class { method { dangerous: auto; } }
  class { entity: auto; }
  class.entity { dangerous: auto; }
  class { ui-route: { path: "x"; } }
  class > method.initializer { dangerous: auto; }
  class { title-text: "x"; }
  class { --page: "x"; }
  class { rank: 1000; }
  class::base -> class { entity: auto; }
  method:is(class::methods > *) { dangerous: auto; }
  class !allow-no-hit !derived { entity: auto; }
  class !allow-no-hit { title: "Order"; }
  class !allow-no-hit { entity: auto; }
  class { settings: json({ "rows": 10 }); }
  class { error "x" }
  class { error "x" }
  class { error "x" }
  class {}
}
```

## `target-only-selector`

A `:source-is()`, `:source-not()` or `:source-has()` pseudo-extension on a
source node: a source rule's, inside `select()`, or inside another of the three,
which test a target node's source already. Each reads a target node's source,
and a source node is its own.

```css
@source { method:source-is(class.entity *) { dangerous: auto; } }
@target { button:source-not(:source-is(page *)) { variant: "x"; } }
```

```text
main.ctts:1:17: error: ':source-is()' reads a target's source; a source node is its own: write ':is()' [target-only-selector]
main.ctts:2:29: error: ':source-is()' reads a target's source; a source node is its own: write ':is()' [target-only-selector]
```

Write `:is()`, `:not()` or `:has()` there, which read the source node itself:

```css
@source { method:is(class.entity *) { dangerous: auto; } }
@target { button:source-not(:is(page *)) { variant: "x"; } }
```

## `too-many-nodes`

Several nodes given where one goes, at the rule, naming them. One goes in a
to-one ref or relation, a single target attribute a map rule fills, `attr()`'s
`of`, and `key()`.

```css
@source {
  class { label: select(property); }
  class { title: attr(id of select(property)); }
}

@map { page { footer: select(property); } }
```

```text
main.ctts:2:18: error: 'label' takes one property, not 3: 'Order/Id', 'Order/Name', 'Order/Code' [too-many-nodes]
main.ctts:3:29: error: 'of' takes one property, not 3: 'Order/Id', 'Order/Name', 'Order/Code' [too-many-nodes]
main.ctts:6:23: error: 'footer' takes one property, not 3: 'Order/Id', 'Order/Name', 'Order/Code' [too-many-nodes]
```

Pick one with `first()`:

```css
@source {
  class { label: first(select(property)); }
  class { title: attr(id of first(select(property))); }
}

@map { page { footer: first(select(property)); } }
```

## `too-many-values`

A list of more than one item where one value is expected. It points at the rule
and names the node.

```css
page { path: "orders", "sales"; }
class { note: attr(aliases); }   /* two aliases */
```

```text
main.ctts:1:14: error: 'path' takes one value, not 2, on page 'Order' [too-many-values]
main.ctts:2:15: error: 'note' takes one value, not 2, on class 'Order' [too-many-values]
```

Give one value. `first()` picks one of a list:

```css
page { path: "orders"; }
class { note: first(attr(aliases)); }
```

## `type-mismatch`

A value of a type its attribute doesn't take:

- given by a rule (`remove()`'s included) or a setting, or read from a tree
- a custom attribute's, given by `var()`. `@config`'s is checked as the rules
  compile, and a rule's as it runs, on each node that holds it
- nodes a call gives to an attribute that holds data, or to a custom
  attribute, which holds values only
- JSON given to an attribute not typed `json`, a child node, a mark and a ref
  among them, and [`json()`](functions/json.md) on a call that gives a node.
  A call reading a `json` attribute too, as in `title: attr(settings);`, even
  where the tree holds a text there
- a bare literal, or a call giving another type, given to an attribute typed
  `json`, which takes [`json()`](functions/json.md)
- a node's block given to an attribute holding data
- a node type's name that isn't the list's own, before a block or after a
  key
- a node of a type outside the family its attribute names
- a node of another type given to a ref or a relation, where the schema shows
  the type: `label: first(select(method));` on a property ref
- a hash entry's key the schema shows isn't text: `texts: attr(rank) "y";`. An
  enum's name is given as text
  ([Text functions](function.md#text-functions))
- a number or a boolean where a text goes, a call's too. A call's message
  names [`string()`](functions/string.md), which gives it as text. A literal's
  names none, since quoting it is the fix
- a text where a number goes, a call's too. A call's message names
  [`number()`](functions/number.md), which reads it as one. A text it reads
  that isn't a number fails as the rule runs
- a text where a boolean goes, a call's too. A call's message names
  [`boolean()`](functions/boolean.md), which reads it as one. A text it reads
  that isn't `"true"` or `"false"` fails as the rule runs
- a text where an [enum](data-types/enum.md) goes, a call's too, whatever it
  holds. A call's message names [`enum()`](functions/enum.md), which reads it
  as a name. A text it reads that's no name of the list fails as the rule runs
- on an [enum](data-types/enum.md), a name outside the list, or a quoted one.
  The message calls the enum "an enum". A quoted name's message names the bare
  one, as `write high`
- on an enum, an attempt at one of its names. The message lists them instead:
  - a bare name outside the list, a matcher's too, with a did-you-mean
  - a tree's text outside the list, a schema file's default too, with a
    did-you-mean
  - a name read as the rule runs
  - an enum that shares none of its names
  - a text `enum()` reads, with a did-you-mean
- on a [union](data-types/union.md), a value none of its types takes. The
  message lists its types, its enum as "an enum". An attempt at one of its
  enum's names lists them, as on an enum. A call fits when every type it may
  give is one of the union's: on `size: number | enum(unset)`, `attr(rank)`, a
  number, fits, and a text's `attr()` doesn't
- on a union holding a node type, a block that names no type, `{ ... }` or
  `auto { ... }`. The message names the type to write
- on a union holding a node type, a text where none of its types takes one. A
  text alone is a value, never a node's key. A tip names the first of its node
  types that declares an ID: `(tip: '"main" label' gives it as a label's key)`
- on a union, a node type it doesn't hold
- on a `node`, a block, a key or a text that names no type, `empty`, or the
  root's type. The message names the type to write, or the root
- `empty` given to a boolean, an enum, a union, a single ref or a to-one
  relation, which have no empty value, or compared with one
- a hash entry (two texts side by side) given to an attribute that isn't a
  hash
- a lone value or a list given to a hash, a schema block's
  [default](data-types/literal.md) too
- an object as a schema file's `default` on a union, unless the union holds
  `json`
- a tree whose root isn't an object, as `:root`
- a tree's object on a union holding a node type, with no `"$type"` or one
  naming a type the union doesn't hold, as the trees load, unless the union
  holds `json`. One naming a type the union holds, not PascalCased, as `"row"`,
  is named as written, with a tip on its spelling:
  `not "$type": "row" (tip: "$type": "Row" gives it as a row)`
- a tree's object on a `node` with no `"$type"`, or one naming no node type, as
  the trees load
- an attribute selector's matcher that can't match its attribute's type, or its
  operand's ([`:attr()`](selectors/attr.md#matchers)). `none` and `empty` take
  `=` and `~=` alone. On a union, only where none of its types can match. In a
  compound selector that names no type, it's a warning on each node type where
  the matcher can't match
- a list given to `#(...)`, a computed operand or a hash entry's value, which
  take one value.
  [`:some()`](selectors/some.md) tests a list's items instead

The message names a value by its type, and any number as a number, whether a
sheet or a tree gives it. An integer given a fraction names the fraction. A
tree's or a schema file's JSON object is named an object, as in `'name' takes a
string, not an object`.

```css
column { width: "wide"; }
page { page-size: 1.5; }
locale { aliases: remove(1); }
badge { visible: { text: "x"; } }
class#order { tags: badge {} }
class { title: "Order" "s"; }
locale { texts: "Ligne"; }
@config { --sizes: 5, 10; }
page { title: var(--sizes); }
method { --owner: attr(class); }
class { title: select(> method); }
locale { texts: attr(aliases); }
@source schema {
  locale { sizes: 3#; }
  class { labels: mark#; }
  locale { ranks: 1, "a"; }
}
class[rank="3"] { note: "x"; }
class[title<3] { note: "x"; }
class[title~="x"] { note: "x"; }
class#(attr(aliases)) { note: "x"; }
class[title=attr(aliases)] { note: "x"; }
class[title^=empty] { note: "x"; }
class[rank<none] { note: "x"; }
badge { settings: "compact"; }
class { title: attr(rank); }
badge { severity: hihg; }
badge { severity: "high"; }
badge { size: "wide"; }
badge[severity=hihg] { visible: false; }
badge[severity="high"] { visible: false; }
badge[severity^="h"] { visible: false; }
badge[size="unset"] { visible: false; }
badge[settings^=json("c")] { visible: false; }
card { title: { text: "x"; } }   /* title: string | label */
card { size: "main"; }           /* size: number | label */
card { title: badge; }
card { holder: { text: "x"; } }   /* holder: node */
card { holder: cttl; }
```

```text
main.ctts:1:17: error: 'width' takes a number, not a string [type-mismatch]
main.ctts:2:19: error: 'page-size' takes an integer, not 1.5 [type-mismatch]
main.ctts:3:26: error: 'aliases' takes a string, not a number [type-mismatch]
main.ctts:4:18: error: 'visible' takes a boolean, not a node [type-mismatch]
main.ctts:5:21: error: 'tags' takes a tag, not a badge [type-mismatch]
main.ctts:6:16: error: 'title' takes a string, not a hash entry [type-mismatch]
main.ctts:7:17: error: 'texts' takes hash entries, not a string [type-mismatch]
main.ctts:9:15: error: 'title' takes a string, not a list [type-mismatch]
main.ctts:10:19: error: '--owner' takes values, not a class [type-mismatch]
main.ctts:11:16: error: 'title' takes a string, not a method [type-mismatch]
main.ctts:12:17: error: 'texts' takes hash entries, not a list [type-mismatch]
main.ctts:14:19: error: 'sizes' takes hash entries, not a number [type-mismatch]
main.ctts:15:19: error: 'labels' takes hash entries, not a boolean [type-mismatch]
main.ctts:16:22: error: 'ranks' takes a number, not a string [type-mismatch]
main.ctts:18:12: error: 'rank' is a number, so '=' never matches a string [type-mismatch]
main.ctts:19:12: error: 'title' is a string, so '<' never matches it [type-mismatch]
main.ctts:20:12: error: 'title' is a string, so '~=' never matches it [type-mismatch]
main.ctts:21:8: error: '#(...)' takes a string, not a list [type-mismatch]
main.ctts:22:14: error: 'title' is a string, so '=' never matches a list [type-mismatch]
main.ctts:23:14: error: 'title' is a string, so '^=' always matches empty [type-mismatch]
main.ctts:24:12: error: 'rank' is a number, so '<' never matches none [type-mismatch]
main.ctts:25:19: error: 'settings' takes JSON, not a string (tip: json("compact") gives it as JSON) [type-mismatch]
main.ctts:26:16: error: 'title' takes a string, not a number (tip: string(attr(rank)) gives it as text) [type-mismatch]
main.ctts:27:19: error: 'severity' takes low or high, not hihg; did you mean 'high'? [type-mismatch]
main.ctts:28:19: error: 'severity' takes an enum, not a string; write high [type-mismatch]
main.ctts:29:15: error: 'size' takes a number or an enum, not a string [type-mismatch]
main.ctts:30:16: error: 'severity' is low or high, so '=' never matches hihg; did you mean 'high'? [type-mismatch]
main.ctts:31:16: error: 'severity' is an enum, so '=' never matches a string; write high [type-mismatch]
main.ctts:32:15: error: 'severity' is an enum, so '^=' never matches it [type-mismatch]
main.ctts:33:12: error: 'size' is a number or an enum, so '=' never matches a string; write unset [type-mismatch]
main.ctts:34:15: error: 'settings' is JSON, so '^=' never matches it [type-mismatch]
main.ctts:35:15: error: 'title' takes a string or a label, not a block; write label { ... } [type-mismatch]
main.ctts:36:14: error: 'size' takes a number or a label, not a string (tip: '"main" label' gives it as a label's key) [type-mismatch]
main.ctts:37:15: error: 'title' takes a string or a label, not a badge [type-mismatch]
main.ctts:38:16: error: 'holder' takes a node, not a block; write its type, as label { ... } [type-mismatch]
main.ctts:39:16: error: 'holder' takes a node, not the root [type-mismatch]
```

Give a value of the attribute's type ([Attribute](attribute.md)). Join texts
with `concat()`, give a number as text with `string()`, and test a list's items
with `:some()`:

```css
column { width: 120; }
page { page-size: 20; }
locale { aliases: remove("en"); }
badge { visible: false; }
class#order { tags: tag {} }
class { title: concat("Order", "s"); }
locale { texts: "Order Line" "Ligne"; }
@config { --sizes: 5, 10; }
page { page-sizes: var(--sizes); }
method { --owner: attr(id of attr(class)); }
class { title: first(select(> method::id)); }
locale { texts: attr(id) "Ligne"; }
@source schema {
  locale { sizes: "small" 3; }
  class { labels: mark(string)#; }
  locale { ranks: 1, 2; }
}
class[rank=3] { note: "x"; }
class[rank<3] { note: "x"; }
class[aliases~="x"] { note: "x"; }
class:some(attr(aliases), #(item())) { note: "x"; }
class:some(attr(aliases), [title=item()]) { note: "x"; }
class[title=empty] { note: "x"; }
class[rank=none] { note: "x"; }
badge { settings: json("compact"); }
class { title: string(attr(rank)); }
badge { severity: high; }
badge { severity: high; }
badge { size: 3; }
badge[severity=high] { visible: false; }
badge[severity=high] { visible: false; }
badge[severity=high] { visible: false; }
badge[size=unset] { visible: false; }
badge[settings=json("c")] { visible: false; }
card { title: label { text: "x"; } }
card { size: "main" label; }
card { title: label; }
card { holder: label { text: "x"; } }
card { holder: label; }
```

## `unexpected-character`

A character the language has no use for:

- `'`
- an uppercase letter in a name outside backticks
- a `-` that starts a name, as in `-flag`
- a digit that starts a word of one, as in `item-2`

It ends its sheet, as an unclosed string or comment does. The errors before it
stand, and nothing it leaves open is one.

```css
class { title: 'Order'; }
```

```text
main.ctts:1:16: error: unexpected character ''' [unexpected-character]
```

Text takes double quotes:

```css
class { title: "Order"; }
```

## `unknown-attribute`

A declaration, a selector, a `::x` step or an [`attr()`](functions/attr.md)
that names an attribute the selector's node type doesn't declare. A selector or
an `attr()` on a shadow attribute is fine: the [parent](tree.md#parent) or a
generated [ID](tree.md#id).

On a target, a selector or an `attr()` reads its source. So it fails only when
no source node type declares the attribute. A `source-id` or `target-id` that no
node type of its tree declares fails too, except `id`.

A rule ending on a pseudo-node, `::x`, has `content` only.

A selector that names no type, such as `#order` or `*`, skips the nodes that
lack the attribute instead. A step's attribute, or an `attr()`'s, must still be
some node type's.

A declaration in such a rule must still fit one of the nodes it hits, checked as
the rule runs, unless the rule is `!optional` or
[`!allow-unknown-attribute`](rule.md#allowed-codes).

A rule on a family, as `*part`, is checked on each of its
[members](selectors/family.md). A member lacking the attribute is a warning, and
the rule skips it. A production build fails on it. Where no member has the
attribute, it's an error.

```css
@source {
  class { entty: auto; }
  class::ui-rout > * { path: "orders"; }
  class { title: attr(nmae); }
  #order { abstrct: true; }
}

@map { page.entty { actions: select(> method); } }

@target {
  *::ui-rout > * { path: "orders"; }
  page::note { title: "x"; }
  page { title: attr(nmae); }
}

@config { source-id: "nmae"; }
@source schema { part family { class; method; } }
@source { *part { entity: auto; } }   /* entity: class's alone */
```

```text
main.ctts:2:11: error: class has no attribute 'entty'; did you mean 'entity'? [unknown-attribute]
main.ctts:3:8: error: class has no attribute 'ui-rout'; did you mean 'ui-route'? [unknown-attribute]
main.ctts:4:23: error: class has no attribute 'nmae'; did you mean 'name'? [unknown-attribute]
main.ctts:5:12: error: none of the nodes '#order' hits has 'abstrct' [unknown-attribute]
main.ctts:8:13: error: no source node type has an attribute 'entty'; did you mean 'entity'? [unknown-attribute]
main.ctts:11:4: error: no node type has an attribute 'ui-rout'; did you mean 'ui-route'? [unknown-attribute]
main.ctts:12:16: error: '::note' has no attribute 'title', only 'content' [unknown-attribute]
main.ctts:13:22: error: no source node type has an attribute 'nmae'; did you mean 'name'? [unknown-attribute]
main.ctts:16:22: error: no source node type has an attribute 'nmae'; did you mean 'name'? [unknown-attribute]
main.ctts:18:19: warning: method has no attribute 'entity' [unknown-attribute]
```

Correct the spelling, or declare the attribute in the node type's
[schema](attribute.md):

```css
@source {
  class { entity: auto; }
  class::ui-route > * { path: "orders"; }
  class { title: attr(name); }
  #order { abstract: true; }
}

@map { page.entity { actions: select(> method); } }

@target {
  *::ui-route > * { path: "orders"; }
  page::note { content: "x"; }
  page { title: attr(name); }
}

@config { source-id: "name"; }
@source schema { part family { class; method; } }
@source { *part !allow-unknown-attribute { entity: auto; } }
```

## `unknown-name`

A name that nothing defines, in a sheet or a schema file. It's an at-rule, a
node type, a family, a data type, a tier, a level, a function, a
pseudo-extension, a setting or an export rule's option. A custom attribute that
no sheet sets fails too.

A [family](schema.md#family)'s name goes in a selector only after `*` or `:*`.
Where a node type's goes, as a type selector or after `:`, its message names
the form to write, `*part` or `:*part`.

An [inline node type](schema.md#inline-node-type)'s own name, with no type
before it to hold it and no top-level type of that name, fails too. Its message
ends in a tip listing the forms to write, one for each type holding it.

A name after `*` or `:*` that no family has fails, a node type's among them. On
a target, `*x` names a target family and `:*x` a source one, so the other
tree's family fails the same.

The message names the closest known one, when one is close. For a node type it
also lists the schema's: its only one, all of a few, or the three closest of a
schema with more. It says how many the schema has.

A name is close within two edits: letters added, removed or changed. The
closest are the fewest edits away, and a tie keeps the schema's order. In a
schema of nine node types, two of them inline:

```css
@source schema {
  class { title: strng; }
  method {}
  card { title: string?; }
  grid { title: string?; }
  image {}
  list { row {} }
  table { row {} }
}

@sorce { class { title: "x"; } }
@source { clas { title: "x"; } }
@source { slider { title: "x"; } }
@source !derive { class { title: "x"; } }
@config { --title: "x"; }
@source { class { title: var(--titel); } }
@source schema { part family { card; grid; } }
@source { part { title: "x"; } }
@source { *prat { title: "x"; } }
@source { *class { title: "x"; } }
@source { row { } }
@export source tree { class { fiel: "c.json"; } }
```

Each [stage](#errors) stops the run. So these come over several runs, a stage
at a time:

```text
main.ctts:11:1: error: unknown at-rule '@sorce'; did you mean '@source'? [unknown-name]
main.ctts:2:18: error: unknown type 'strng'; did you mean 'string'? [unknown-name]
main.ctts:12:11: error: unknown node type 'clas'; did you mean 'class'? Closest of 9 node types: class, card and list [unknown-name]
main.ctts:13:11: error: unknown node type 'slider'; closest of 9 node types: grid, list and class [unknown-name]
main.ctts:14:10: error: unknown tier or level 'derive' [unknown-name]
main.ctts:16:30: error: unknown custom attribute '--titel'; did you mean '--title'? [unknown-name]
main.ctts:18:11: error: unknown node type 'part'; 'part' is a family: write '*part' [unknown-name]
main.ctts:19:11: error: unknown family 'prat'; did you mean 'part'? [unknown-name]
main.ctts:20:11: error: unknown family 'class'; 'class' is a node type: write 'class' [unknown-name]
main.ctts:21:11: error: unknown node type 'row'; closest of 9 node types: grid, card and list (tip: 'row' is an inline type; write 'list row' or 'table row') [unknown-name]
main.ctts:22:31: error: unknown option 'fiel'; did you mean 'file'? [unknown-name]
```

Correct the spelling, or define the name. A node type or a family goes in a
[schema](schema.md), and a tier or a level in [`@layer`](layer.md). A family
takes `*` before its name, and a node type none:

```css
@layer { tier { derived { index: after(main); } } }

@source schema {
  class { title: string; }
  slider { title: string?; }
  card { title: string?; }
  grid { title: string?; }
  table { row {} }
  part family { card; grid; }
}

@source { class { title: "x"; } }
@source { slider { title: "x"; } }
@source !derived { class { title: "x"; } }
@config { --title: "x"; }
@source { class { title: var(--title); } }
@source { *part { title: "x"; } }
@source { class { title: "x"; } }
@source { table row { } }
@export source tree { class { file: "c.json"; } }
```

## `unquoted-text`

Text without quotes, in an attribute selector or as a value, alone or in a list.
Text is always quoted. Where only a literal goes, as in an `@config` custom
attribute, the error comes as the sheets are read. Where a name parses, as in a
setting or an attribute selector, it comes as the rules compile.

A bare name is an [enum](data-types/enum.md)'s name where the attribute is an
enum, or a union holding one. Against any other attribute it's this error.

A bare `null` is unquoted text too. JSON's null is
[`json(null)`](functions/json.md):

```css
method[id^=get] { dangerous: auto; }
badge { settings: null; }
```

```text
main.ctts:1:12: error: expected a value, found 'get'; quote text, as in "get" [unquoted-text]
main.ctts:2:19: error: expected a value, found 'null'; JSON's null is json(null) [unquoted-text]
```

Quote it, or write JSON in `json()`:

```css
method[id^="Get"] { dangerous: auto; }
badge { settings: json(null); }
```

## `value-in-map`

A [map rule](target.md#map-rules) that does what only a target rule does:

- gives a literal, as it gives only what `select()` finds, `auto`, `empty` and
  `none`
- gives anything to a single value, a primitive or `json`, which only a target
  rule fills
- sets a custom attribute, as a map rule only maps

```css
@map { page { columns: "Name"; } }
@map { page { title: select(::id); } }
@map { page { --label: "Orders"; } }
@map { page { names: var(--labels); } }
```

```text
main.ctts:1:24: error: a map rule gives only what select() finds, auto, empty or none, not "Name"; give it in a target rule [value-in-map]
main.ctts:2:15: error: 'title' is a string, which a map rule never fills; give it in a target rule [value-in-map]
main.ctts:3:24: error: a map rule gives only what select() finds, auto, empty or none, not "Orders"; give it in a target rule [value-in-map]
main.ctts:4:22: error: a map rule gives only what select() finds, auto, empty or none, not var(--labels); give it in a target rule [value-in-map]
```

Give it in a target rule:

```css
@target { page { title: "Orders"; } }
@target { page { --label: "Orders"; } }
@target { page { names: var(--labels); } }
```

## `write-failed`

A file the run couldn't write, such as an export into a folder it may not write
to. The message gives the system's reason.

```css
@export source tree "pages.json";
```

```text
main.ctts:1:21: error: can't write '.ctt/pages.json': Permission denied [write-failed]
```

Make `out-dir` writable, or set it elsewhere ([Config](config.md)).

## `wrong-node-type`

A ref or a relation given a node of another type, or of a type outside the
family it names. A tree gives it, or a rule as it runs, where the schema can't
tell the type before. That's a `select()` that names no type, a family, a
parent of several types, or a `node`'s `attr()`. A `ref(node)` takes any.

Where the schema can tell, it's a [type mismatch](#type-mismatch) as the rules
compile.

```css
class { label: first(select(#cancel)); }
```

```text
main.ctts:1:16: error: 'label' takes a property, not method 'Order/Cancel' [wrong-node-type]
```

Select a node of the type its schema names:

```css
class { label: first(select(property#name)); }
```

---

**Related:**

- [Sheet](sheet.md)
- [Config](config.md)
- [Layer](layer.md)
- [Function](function.md)
