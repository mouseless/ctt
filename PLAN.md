# Plan

This week's items, in order: finishing the source tree, then the target tree,
before the rest of [ROADMAP.md](ROADMAP.md); the first is in progress, the rest
planned when they start.

**Pick up here:** ctt: Calls, its first spec task not ticked.

## ctt: Calls

Let calls hand nodes to each other, not only values, so a rule reads across the
tree: a method reads its class's ID. The target builds on this.

### Gaps

All closed.


### Specs

A task per gap's decision, taken once every gap is closed: its pages, then its
line in [unbuilt.md](lang/agents/unbuilt.md), stopped for review.

- [x] **Unset custom property:** in [`var()`](lang/function.md#var) and
  [`unknown-name`](lang/errors.md#unknown-name), a name no sheet sets, in a rule
  or `@config`, is `unknown-name` at the check, "did you mean" the closest set
  one; one set, but not on the node or an ancestor, reads none, as `attr()` of a
  missing attribute. Written, with its line in
  [unbuilt.md](lang/agents/unbuilt.md); under review.
- [x] **A custom property's type:** in [`var()`](lang/function.md#var) and
  [`type-mismatch`](lang/errors.md#type-mismatch), an `@config` value not
  fitting the attribute `var()` gives it to fails at the check, as a literal
  does; a rule's, at the run, on each node holding it, as a call given a wrong
  tree value does.
- [x] **No node in a custom property:** in
  [declaration.md](lang/declaration.md) and
  [`type-mismatch`](lang/errors.md#type-mismatch), a custom property holds
  values only, never the nodes a call gives: `method { --owner: attr(class); }`
  and `class { --m: select(> method); }` are a `type-mismatch` at the check,
  `'--owner' takes values, not a class`; `select()` on `::x` or an entry, and
  `attr(id of attr(class))`, give values, so they're fine.
- [x] **Nodes where data goes:** `class { title: select(> method); }` is a
  [`type-mismatch`](lang/errors.md#type-mismatch) at the check, `'title' takes
  a string, not a method`, added to its list.
- [x] **`fill-outside-map`:** a new section in [errors.md](lang/errors.md),
  after `family-conflict`, and its rule where child nodes are built
  ([declaration.md](lang/declaration.md#building-child-nodes),
  [target.md](lang/target.md)): a source or target rule giving existing nodes,
  `select()`'s or `attr()`'s, to an attribute owning child nodes, at the check,
  `class { methods: select(> method); }` giving `'methods' builds its methods;
  select() gives existing ones [fill-outside-map]`. Only a map rule fills with
  existing nodes, as the target builds from what's attached; source rules only
  enrich, building or emptying, never moving a node. A ref takes existing nodes,
  as before.
- [x] **One node in `attr()`'s `of`:** in [`attr()`](lang/function.md#attr),
  `of` follows the one-value rule: a list gives its one item, none when empty,
  so the fallback, more [`too-many-nodes`](lang/errors.md#too-many-nodes) at the
  run, its section widened to `of`; values stay `too-many-values`. `select()` on
  `::x` reads a list's, a node lacking `x` giving nothing. Its list samples
  moved to `select()`, the text functions' "as `attr()` does" gone, and its line
  in [unbuilt.md](lang/agents/unbuilt.md) written; under review.
- [ ] **`attr()` on a relation:** in [cross-link.md](lang/cross-link.md#reading)
  and [`attr()`](lang/function.md#attr), a relation reads as a ref does:
  `attr(label)` gives the far node, or none, a to-many one its list, `of`
  following the one-value rule, `too-many-nodes` past one;
  `attr(id of attr(label))` gives `"Name"`. A far end's role is a mark.
- [ ] **Custom properties in inspect:** in [inspect.md](docs/inspect.md) and
  [its agent version](docs/agents/inspect.md), as DevTools show them: a node's
  answer lists a custom property only where a rule set it on that node, with an
  attribute's history lines; asked by name, `'method#cancel::--page-name'`, an
  inherited one gets a `from class Order` line, then that ancestor's history,
  `@config`'s `from @config` and its line:

  ```text
  $ cttt inspect source 'method#cancel::--page-name'
  method Order/Cancel
  + --page-name
      from class Order
      M~B+0000 ~~~ "Order" class -> rules/pages.ctts:1:1
  ```

### Tasks

Taken after the specs: each is its corpus, then code, each stopped for review.

- [ ] **Calls give nodes:** the base the other tasks need, as
  [`select()`](lang/function.md#select) and [`first()`](lang/function.md#first)
  have it: `select()` anywhere, on `::x` or an entry giving values, a node
  lacking `x` dropping out, the one-value rule:
  `names: select(> property::id);`.
  Cases in `10-function`; `add` leaves `Functions::DESIGNED`, as the spec
  dropped `add()`.
- [ ] **`attr()` with `of`:** read another node, through a ref, a child node or
  the [parent](lang/tree.md#parent), `of` none giving the fallback, as
  [`attr()`](lang/function.md#attr) has it: `attr(id of attr(class))`. Cases:
  `10-function/009-attr` grows.
- [ ] **`content`, `content()`, `key()` and `value()`:** give or read a place's
  own value, a hash entry's too; the target fills its values this way, so the
  source gets it first, as [declaration.md](lang/declaration.md#content) and
  [function.md](lang/function.md#content) have it:
  `class::note { content: "sold"; }`. Cases in `09-declaration` and
  `10-function`.
- [ ] **Custom properties:** pass a value down the tree, as
  [`var()`](lang/function.md#var), [config.md](lang/config.md) and
  [layer.md](lang/layer.md#phases) have it: `class { --page: attr(id); }`, read
  by its methods with `var(--page)`. Cases in `10-function`, `16-config` and
  `14-layer`, and in `98-output` if inspect shows them.

## ctt: Root Selector

`:root`, the tree's root, as [selector.md](lang/selector.md) has it: map and
target rules fill the target's root through it, as
[target.md](lang/target.md) and [transformation.md](lang/transformation.md)
write them.

## ctt: Target Schemas

The target's schema and tree, `target-id` included, as
[schema.md](lang/schema.md) and [tree.md](lang/tree.md#target-tree) have them;
no rules yet.

## ctt: Map Rules

Map rules and the depth-first target build, on ctt: Target Schemas, as
[target.md](lang/target.md#map-rules) and
[transformation.md](lang/transformation.md) have them.

- the build and configure phases apart per node: the source runs them as one
  list of steps sorted by tier, then phase (`Layers#value`); the target builds
  each node, its subtree, then configures it
  ([transformation.md](lang/transformation.md#target-tree)), so `Program` needs
  them apart
- built in the shape the speed work needs ([speed.md](docs/speed.md)): selectors
  matched top-down through one automaton, each node's context state and key
  known on entering it, even before a cache uses them
- done with their trace, as for relations, per rule and node, and `inspect map`
  reading it, headed as [inspect.md](docs/inspect.md#the-target) shows, the
  source line's parentheses gray on a terminal

## ctt: Target Rules

Target rules, `content` and `::x` ending a selector, as
[target.md](lang/target.md#target-rules) and
[declaration.md](lang/declaration.md#content) have them, on what ctt: Calls
built for the source.

- their trace, and `inspect target` reading it, as `inspect map` does
- settle then: the error a target rule's `remove(select(...))` gives, since only
  source and map rules take it

## ctt: Target Export

The target tree's export ([export.md](lang/export.md)), as the source's is
written; the UI sheet's real runs come later (ctt: UI Sheet Runs).

## ctt: Map and Target Cases

The corpus cases written for the source get their map and target versions, so
what's built for the source is checked on the target too:

- cases on the schema and tree that hold for any tree: a target version
- cases on what all rules share, not on the source alone: an `@map` and an
  `@target` version
- export cases and CLI specs: a target version

---

milestone: target tree

---

## ctt: Defaults

`!default` on a declaration, editing only if still empty
([declaration.md](lang/declaration.md)).

- the parser already reads it (`TokenNonterminals#read_suffix`) and raises "not
  supported"; the run skips a value, a mark or a child node that's already
  there, in the places `auto` does, the history showing `unchanged`
- settle "still empty" first: missing only, as `auto` reads it, so a tree's `""`
  stays (the lean), or `""`, `0` and `[]` too
- a misplaced `!default` on an at-rule or a rule points at the rule's start
  (`14-layer/906-order-syntax-errors`), while every other error points at its
  token: point it at the `!default` then
- `!default` on a custom property waits for custom properties, from ctt: Calls
  in [PLAN.md](PLAN.md)

## ctt: Declared Errors

`@error "message";` in a rule's block ([rule.md](lang/rule.md#error)): every
node the rule matches fails the build with the message, code `declared-error`,
once every rule of its pass has run; for baked's build-time checks, such as a
GET action with a body.

## ctt: Locations in JSON

A value's error inside a schema or tree file points at its line and column, and
one inside a tree written in place at its `{` ([errors.md](lang/errors.md));
invalid JSON points at where it breaks, in a file or in place.

## ctt: Unions and Enums

Unions of types and enums of strings (`size: number | "auto";`,
`severity: "low" | "high";`, [attribute.md](lang/attribute.md#values)),
an enum's value given as a string checked against the list, so a typo still
fails; a schema file's `anyOf` and `enum`.

---

milestone: language implementation

---
