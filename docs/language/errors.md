# Errors

> [!WARNING]
>
> Not built yet: a line and column for a value's error inside a schema or tree
> file, so it points at the file, and inside a tree written in place, so it
> points at its `{`. Invalid JSON points at where it breaks, in a file or in
> place.

Every error below fails the build, pointing at the rule and, when it has one,
its reason. A warning uses the same format: a development build
(`--mode development`, the default) reports it and goes on, and a production
build (`--mode production`) fails on it.

A build runs in stages, and stops after the first one with an error:

```text
┌───────────────────┐
│ 1 read the sheets ├── syntax, requires, at-rules
└─────────┬─────────┘
          ▼
┌─────────┴─────────┐
│ 2 load the schema ├── its files, their paths checked then
└─────────┬─────────┘
          ▼
┌─────────┴─────────┐
│ 3 load the tree   ├── its files, their paths checked then
└─────────┬─────────┘
          ▼
┌─────────┴─────────┐
│ 4 check the rules ├── kinds, attributes, values
└─────────┬─────────┘
          ▼
┌─────────┴─────────┐
│ 5 run them        ├── required attributes, a list given to a single value
└───────────────────┘
```

Each stage goes on past a mistake and reports every error at once, each with
its code:

```text
$ bake
main.bake:4:15: error: type has no attribute 'entty'; did you mean 'entity'? [unknown-attribute]
main.bake:5:17: error: method has no attribute 'dangeros'; did you mean 'dangerous'? [unknown-attribute]
```

The errors of a stage come in an order a run keeps: a schema or tree file's
first, then the sheets' in require order, each sheet's by line. While reading, a
sheet's missing requires follow what reading it finds, and the sheets it
requires follow it.

Each section below shows faulty code, the message it gets, and the fix.

## `ambiguous-ref`

A ref naming two nodes, as overloads do, where it's named; duplicates alone are
fine ([Cross-link](cross-link.md#references)).

```json
{
  "types": [
    {
      "id": "Order",
      "methods": [{ "id": "Cancel" }, { "id": "Cancel" }],
      "primaryAction": "Order.Cancel"
    }
  ]
}
```

```text
source.json:6:24: error: 'Order.Cancel' names 2 methods, so 'primary-action' can't point at one [ambiguous-ref]
```

Give the nodes their own IDs, so the ref names one:

```json
{
  "types": [
    {
      "id": "Order",
      "methods": [{ "id": "Cancel" }, { "id": "CancelWithReason" }],
      "primaryAction": "Order.Cancel"
    }
  ]
}
```

## `bracket-list`

A list in brackets: lists take commas only. On a list attribute not typed
`json`, brackets are this error, not `type-mismatch`.

```css
type { aliases: ["Sale", "Purchase"]; }
```

```text
main.bake:1:17: error: a list takes no brackets; separate its values with commas [bracket-list]
```

Separate the values with commas:

```css
type { aliases: "Sale", "Purchase"; }
```

## `call-failed`

A call that fails, such as a function given a value it can't take, as it runs,
or `exclude()` on an attribute that isn't a list, as the rules are checked. The
message names the call and the value.

```css
type { title: title(attr(rank)); }
type { note: exclude("Sale"); }
```

```text
main.bake:1:15: error: 'title()' takes text, not the number 3 of 'rank' [call-failed]
main.bake:2:14: error: 'exclude()' takes items out of a list, and 'note' isn't one [call-failed]
```

Give the function what its [section](function.md) says it takes, here text and
a list:

```css
type { title: title(attr(id)); }
type { aliases: exclude("Sale"); }
```

## `declared-error`

A rule's [`error`](declaration.md#error) matched a node; the message is the
rule's own, after the node it matched.

```css
method.api-action([method="GET"]):has(> parameter.from-body) {
  error: "a GET action can't take a body" !global max;
}
```

```text
main.bake:2:3: error: method 'Orders.Get': a GET action can't take a body [declared-error]
```

Change the tree or the rules so that no node matches, here by dropping the GET
action's body parameter.

## `dot-filter`

`.x` on primitive data, a primitive, a list of them or `json`, which `[x]`
tests, `.x(filters)` on a list of marks, whose values `[x~=...]` tests, or `.x`
on a relation's side, which `..x` selects ([Cross-link](cross-link.md#reading)).

```css
type.rank { note: "ranked"; }
type.label { note: "labelled"; }
```

```text
main.bake:1:5: error: 'rank' is a number; '[rank]' tests its value [dot-filter]
main.bake:2:5: error: 'label' is a relation; '..label' selects a type that has one [dot-filter]
```

Write `[x]` or `..x`:

```css
type[rank] { note: "ranked"; }
type..label { note: "labelled"; }
```

## `double-ampersand`

`&` twice in a selector: it stands for the parent rule's node once
([Selector](selector.md#scope)).

```css
type { & > & { rank: 1; } }
```

```text
main.bake:1:12: error: '&' stands once in a selector [double-ampersand]
```

Keep one `&`:

```css
type { & > method { rank: 1; } }
```

## `duplicate-id`

A list item given an ID another item of the list already has.

```css
type#order { tags: { id: "new"; }, { id: "new"; }; }
```

```text
main.bake:1:36: error: 'tags' already has an item 'new' [duplicate-id]
```

Give each item its own ID, or leave it out to have one generated:

```css
type#order { tags: { id: "new"; }, { id: "sale"; }; }
```

## `external-ref`

A schema `$ref` pointing outside its own document.

```json
{
  "properties": {
    "types": { "type": "array", "items": { "$ref": "other.json#/$defs/Type" } }
  }
}
```

```text
source.schema.json:3:52: error: 'other.json#/$defs/Type' is outside this schema [external-ref]
```

Copy the definition into the document's `$defs`:

```json
{
  "properties": {
    "types": { "type": "array", "items": { "$ref": "#/$defs/Type" } }
  },
  "$defs": {
    "Type": { "properties": { "id": { "type": "string" } } }
  }
}
```

## `id-edited`

A declaration editing a node's ID. A node gets its ID only when it's built
([Declaration](declaration.md#build)).

```css
type#order { id: "Purchase"; }
```

```text
main.bake:1:14: error: 'id' is the node's ID and can't be given [id-edited]
```

Change the ID in the tree it comes from, or give it as a rule builds the node,
`tags: { id: "new"; }`.

## `invalid-export-path`

An export path with `.`, `..`, a leading `/` or a glob. Export paths are inside
`@config`'s `out-dir` ([Export](export.md#paths)).

```css
@export target tree "../pages.json";
@export target tree "./pages.json";
@export target tree "*.json";
```

```text
main.bake:1:21: error: '../pages.json' leaves out-dir [invalid-export-path]
main.bake:2:21: error: './pages.json' starts with './'; out-dir is where every path starts [invalid-export-path]
main.bake:3:21: error: '*.json' is a glob; an export writes one file [invalid-export-path]
```

Name the file inside `out-dir`, and set `out-dir` ([Config](config.md)) to move
every export:

```css
@export target tree "pages.json";
```

## `invalid-json`

A tree, in a file or written in place, that isn't valid JSON, at the line and
column where it stops being valid.

```json
{ "types": [{ "id": "Order" },] }
```

```text
source.json:1:31: error: unexpected token ']' [invalid-json]
```

Correct the file; a trailing comma, as here, is the usual cause:

```json
{ "types": [{ "id": "Order" }] }
```

## `invalid-type`

A type the language refuses, in a schema block or file: a list of marks with no
type, which could hold `true` alone, or with a literal, `mark(false)*`; a mark
of a kind, which holds a primitive; or an ID declared as anything but a string.

```css
@source schema {
  type {
    flags: mark*;
    owner: mark(method);
    id: number;
  }

  method {}
}
```

```text
main.bake:3:12: error: 'flags' is a list of marks and needs a type [invalid-type]
main.bake:4:17: error: 'owner' is a mark and takes a primitive or a literal, not a method [invalid-type]
main.bake:5:9: error: type's ID 'id' must be a string [invalid-type]
```

Give the marks a primitive, and the ID a string:

```css
@source schema {
  type {
    flags: mark(string)*;
    owner: mark(string);
    id: string;
  }

  method {}
}
```

## `kind-filter-on-source`

A kind filter, such as `:method`, on a source node, `select()` included. Kind
filters match a target node by its source's kind.

```css
@source { :method { dangerous: auto; } }
```

```text
main.bake:1:11: error: write the kind as the element, 'method', not ':method' [kind-filter-on-source]
```

Name the kind as an element:

```css
@source { method { dangerous: auto; } }
```

## `layer-on-both-axes`

A name defined as both a tier and a level.

```css
@layer {
  tier { theme { index: last; } }
  level { theme { index: last; } }
}
```

```text
main.bake:3:11: error: 'theme' is already a tier; a layer is a tier or a level, not both [layer-on-both-axes]
```

Rename one of them:

```css
@layer {
  tier { theme { index: last; } }
  level { styled { index: last; } }
}
```

## `missing-file`

A `@require`, or a path in `@import`, naming no file, or a schema's glob
matching none. A path starting with `./`, `../` or `/` is relative to the sheet;
any other is looked up in each `--lib`, then `BAKE_LIB`
([Sheet](sheet.md#paths)).

```css
@require "./theme.bake";
@require "acme/theme";
@import source schema "./schemas/*.json";
```

```text
main.bake:1:10: error: no file './theme.bake' [missing-file]
main.bake:2:10: error: no file 'acme/theme' in the search paths [missing-file]
main.bake:3:23: error: no file matches './schemas/*.json' [missing-file]
```

Correct the path, relative to the sheet, or add the search path holding it:

```css
@require "./theme/base.bake";
```

## `missing-index-entry`

A warning: a layer's `index` `after()` or `before()` naming no entry. The entry
goes last.

```css
@layer { tier { theme { index: after(mian); } } }
```

```text
main.bake:1:38: warning: no tier 'mian', so 'theme' goes last; did you mean 'main'? [missing-index-entry]
```

Correct the name, or define the entry it names:

```css
@layer { tier { theme { index: after(main); } } }
```

## `missing-kind`

A required `any`, an optional one given `auto`, or an item of a list of `any`,
no target rule gives a kind ([Transformation](transformation.md#child-nodes)).

```css
@target schema {
  page { component: any; }
}
```

```text
main.bake:2:10: error: 'component' of page 'Order' has no kind [missing-kind]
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
main.bake:1:1: error: the source tree has no schema [missing-schema]
```

Import its schema, or write it in `@source schema` ([Schema](schema.md)):

```css
@import source schema "./source.schema.json";
@import source tree "./source.json";
```

## `not-supported`

A part of the language not built yet, as each page's warning lists. A whole
`@map` or `@target`, a target schema or tree, `@import target` and
`@export target` are a warning instead: the run skips it whole, its paths
unchecked, and runs the rest.

```css
@source { type { title: plural(attr(id)); } }
@map { page::title { content: "Orders"; } }
```

```text
main.bake:1:25: error: 'plural()' is not supported yet [not-supported]
main.bake:2:1: warning: '@map' is not supported yet; skipped [not-supported]
```

Leave the part out until it's built; the page's warning says what isn't.

## `order-out-of-bounds`

An order past its level's bounds, -5000 to +5000.

```css
type { rank: 1 !max+11; }
```

```text
main.bake:1:17: error: 'max+11' is past the level's bounds, -5000 to +5000 [order-out-of-bounds]
```

Stay inside the level, up to its bounds; to come after all of it, use a later
level or tier instead ([Layer](layer.md)):

```css
type { rank: 1 !absolutemax; }
```

## `reads-later`

A warning: a rule reading a mark or a child node that a rule at the same order
builds later, an attribute that one edits later, or a custom property that an
[`add()`](function.md#add) changes later, as the rule never sees it. So is a
build reading an attribute that a configure in its tier edits, since configures
run after the tier's builds. It points at the filter, or at the `var()`, and
names the rule giving the value, a block's by its `{`.

```css
@source {
  type.entity method#delete { dangerous: auto; }
  type#order { entity: auto; }
  type#order { ui-route: { path: "orders"; } }
  type ui-route[path="orders"] { primary: auto; }
}
```

```text
main.bake:2:7: warning: reads '.entity', which main.bake:3:3 marks later at the same order [reads-later]
main.bake:5:16: warning: reads 'path', which main.bake:4:26 edits after this build, in the configure phase; build it in a later tier [reads-later]
```

Give the reading rule a later order, or, for a build, a later tier
([Layer](layer.md#run-flow)):

```css
@source {
  type.entity method#delete !+10 { dangerous: auto; }
  type#order { entity: auto; }
  type#order { ui-route: { path: "orders"; } }
  type ui-route[path="orders"] !theme { primary: auto; }
}
```

## `required-missing`

A required attribute still missing when the run ends, pointing at where it's
declared, or an optional one an `auto` asked for, pointing at the declaration
giving the `auto`; on the target, a required attribute no rule fills. The
message names the node, or `:root` for the tree's top, and what requires the
attribute, the schema or the rule.

```css
@target schema {
  page { path: string; }
  title: string;
}

@source {
  type#order { sort-by: auto; }
}
```

```text
main.bake:2:10: error: page 'Order' is missing 'path', but the schema requires it [required-missing]
main.bake:3:3: error: :root is missing 'title', but the schema requires it [required-missing]
main.bake:7:16: error: type 'Order' is missing 'sort-by', but this rule requires it [required-missing]
```

Give it in a rule, or a default in its schema:

```css
@target { page { path: kebab(attr(id)); } }
@source { type#order { sort-by: first(select(property#id)); } }
```

## `reserved-layer-name`

A tier or a level named `min`, `max`, `absolutemin`, `absolutemax`, `global` or
`default`, the words orders use ([Layer](layer.md#orders)).

```css
@layer { tier { max { index: last; } } }
@layer { level { global {} } }
```

```text
main.bake:1:17: error: 'max' is reserved for offsets [reserved-layer-name]
main.bake:2:18: error: 'global' is reserved for orders [reserved-layer-name]
```

Rename it:

```css
@layer { tier { top { index: last; } } }
@layer { level { everywhere {} } }
```

## `role-conflict`

A role sharing its relation's name on the same kind, or a far end's attribute of
another type than the schema's ([Cross-link](cross-link.md#roles)).

```css
@source schema {
  type { base: rel(type, base)?; }
}
```

```text
main.bake:2:26: error: 'base' is both the relation and its role on type [role-conflict]
```

Give the role another name:

```css
@source schema {
  type { base: rel(type, base-type)?; }
}
```

## `source-only-selector`

`~` on a target node; it reads the source only.

```css
@target { button ~ button { variant: "x"; } }
```

```text
main.bake:1:18: error: '~' reads the source only; it can't select a target node [source-only-selector]
```

Select on the source instead, such as a mark a source rule gives:

```css
@target { button.updater { variant: "x"; } }
```

## `syntax-error`

A sheet that doesn't parse. Bake skips to the next `;` or block and reads on,
but a mistake found once a statement is read whole (a schema entry, a `@require`
missing its `;`, a misplaced `!default`) skips nothing. With any syntax error,
bake stops before checking what the sheets mean.

An unclosed `{`, string or comment points where it opens: `unclosed '{'`,
`unclosed string`, `unclosed comment`. A `{` takes the rest of the sheet as its
block, each one left open an error. Only a string or comment ends its sheet: the
errors before it stand, and nothing it leaves open is one.

```css
@source {
  type { entity: auto }
  type { title: "Order" "s"; }
  type { title: "order".title(); }
  type { aliases: "Sale", auto; }
  type { aliases: "Sale", exclude("X"); }
  type { rank:3; }
  type { title: "Order" !theme !default; }
  type[ui-data.path="x"] { entity: auto; }
  .entity { &method { dangerous: auto; } }
  type { method& { dangerous: auto; } }
  entity: auto;
  type. entity { dangerous: auto; }
  type {
}
```

```text
main.bake:1:9: error: unclosed '{' [syntax-error]
main.bake:2:23: error: expected ';' before '}' [syntax-error]
main.bake:3:25: error: texts never join side by side; concat() joins them [syntax-error]
main.bake:4:24: error: calls are prefix: write 'title(…)' [syntax-error]
main.bake:5:27: error: 'auto' stands alone, not in a list [syntax-error]
main.bake:6:27: error: 'exclude()' stands alone, not in a list [syntax-error]
main.bake:7:14: error: expected whitespace after ':' [syntax-error]
main.bake:8:32: error: '!default' goes before the order [syntax-error]
main.bake:9:20: error: expected ']', found '=' [syntax-error]
main.bake:10:14: error: write the kind before '&', 'method&', not '&method' [syntax-error]
main.bake:11:10: error: 'type' names a kind already; 'method&' can't add one [syntax-error]
main.bake:12:3: error: a declaration goes in a rule's block [syntax-error]
main.bake:13:9: error: expected a name right after '.' [syntax-error]
```

Write what the message expects where it points:

```css
@source {
  type { entity: auto; }
  type { title: concat("Order", "s"); }
  type { title: title("order"); }
  type { aliases: "Sale"; aliases: auto; }
  type { aliases: "Sale"; aliases: exclude("X"); }
  type { rank: 3; }
  type { title: "Order" !default !theme; }
  type[ui-data[path="x"]] { entity: auto; }
  .entity { method& { dangerous: auto; } }
  type { method { dangerous: auto; } }
  type { entity: auto; }
  type.entity { dangerous: auto; }
  type {}
}
```

## `too-many-nodes`

A to-one ref or relation given several nodes, at the rule, naming them.

```css
type { label: select(property); }
```

```text
main.bake:1:15: error: 'label' takes one property, not 3: 'Order.Id', 'Order.Name', 'Order.Code' [too-many-nodes]
```

Pick one with `first()`:

```css
type { label: first(select(property)); }
```

## `too-many-values`

A list of more than one item where one value is expected, at the rule, naming
the node.

```css
page { path: "orders", "sales"; }
```

```text
main.bake:1:14: error: 'path' takes one value, not 2, on page 'Order' [too-many-values]
```

Give one value, `first()` picking one of a list:

```css
page { path: "orders"; }
```

## `type-mismatch`

A value of a type its attribute doesn't take, given by a rule, `exclude()`'s
included, or read from a tree, JSON given to a single-value attribute neither
typed `json` nor a node included, or `empty` given to a boolean, an enum, a
union or a single ref, which have no empty value. The message names a value by
its type, any number as a number, whether a sheet or a tree gives it; an integer
given a fraction names the fraction.

```css
type { rank: "high"; }
type { count: 1.5; }
type { aliases: exclude(1); }
type { severity: empty; }
```

```text
main.bake:1:14: error: 'rank' takes a number, not a string [type-mismatch]
main.bake:2:15: error: 'count' takes an integer, not 1.5 [type-mismatch]
main.bake:3:25: error: 'aliases' takes a string, not a number [type-mismatch]
main.bake:4:18: error: 'severity' is an enum and has no empty value [type-mismatch]
```

Give a value of the attribute's type ([Attribute](attribute.md)):

```css
type { rank: 3; }
type { count: 1; }
type { aliases: exclude("Sale"); }
type { severity: "low"; }
```

## `unknown-attribute`

A declaration, an attribute filter or a `::x` step naming an attribute the kind
its selector names doesn't declare, but for a filter on a shadow attribute, the
[parent](tree.md#parent) or a generated [ID](tree.md#id); on a target, a filter
is checked against its source's kind. A selector naming no kind, `#order` or
`*`, skips the nodes lacking it instead, though a step's attribute must be some
kind's.

```css
type { entty: auto; }
type::ui-rout > * { path: "orders"; }
```

```text
main.bake:1:8: error: type has no attribute 'entty'; did you mean 'entity'? [unknown-attribute]
main.bake:2:5: error: type has no attribute 'ui-rout'; did you mean 'ui-route'? [unknown-attribute]
```

Correct the spelling, or declare the attribute in the kind's
[schema](attribute.md):

```css
type { entity: auto; }
type::ui-route > * { path: "orders"; }
```

## `unknown-name`

An at-rule, a kind, a type, a tier, a level, a function or a setting that
nothing defines. The message names the closest known one, when one is close, and
for a kind also lists the schema's kinds: its only one, all of a few, or the
five closest of a schema with more, with how many it has in all. A name is
close within two edits, letters added, removed or changed; the closest are the
fewest edits away, a tie in the schema's order.

```css
@sorce { type { entity: auto; } }
```

```text
main.bake:1:1: error: unknown at-rule '@sorce'; did you mean '@source'? [unknown-name]
```

A kind, in a sheet that otherwise reads:

```css
@source { typ { entity: auto; } }
```

```text
main.bake:1:11: error: unknown kind 'typ'; did you mean 'type'? The schema's kinds are type and method [unknown-name]
```

With none close, in a schema of seven kinds:

```css
@source { slider { visible: true; } }
```

```text
main.bake:1:11: error: unknown kind 'slider'; the closest kinds are grid, list, card, image and table (7 in all) [unknown-name]
```

Correct the spelling, or define the name: a kind in a [schema](schema.md), a
tier or a level in [`@layer`](layer.md):

```css
@source { type { entity: auto; } }
```

## `unquoted-text`

Text without quotes, in a filter or as a value, alone or in a list: text is
always quoted.

```css
method[id^=get] { dangerous: auto; }
type { title: orders; }
```

```text
main.bake:1:12: error: expected a value, found 'get'; quote text, as in "get" [unquoted-text]
main.bake:2:15: error: expected a value, found 'orders'; quote text, as in "orders" [unquoted-text]
```

Quote it:

```css
method[id^="Get"] { dangerous: auto; }
type { title: "orders"; }
```

## `write-failed`

A file the run couldn't write, such as an export into a folder it may not write
to. The message gives the system's reason.

```css
@export target tree "pages.json";
```

```text
main.bake:1:21: error: can't write '.baked/pages.json': permission denied [write-failed]
```

Make `out-dir` writable, or set it elsewhere ([Config](config.md)).

## `wrong-kind`

A ref or a relation given a node of another kind.

```css
type { label: first(select(method)); }
```

```text
main.bake:1:15: error: 'label' takes a property, not method 'Order.Cancel' [wrong-kind]
```

Select a node of the kind its schema names:

```css
type { label: first(select(property#name)); }
```

---

**Related:**

- [Sheet](sheet.md)
- [Config](config.md)
- [Layer](layer.md)
- [Function](function.md)
