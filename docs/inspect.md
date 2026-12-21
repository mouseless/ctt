# Inspect

`cttt inspect` explains a run. It shows what hit a node and what it overrode.
With `--misses`, it shows what didn't hit and why. It writes nothing.

```text
cttt inspect <rule-kind> <selector> [--id] [--misses [<selector>]] [--limit <n>]
             │           └ a selector, a ref ID with --id, '*', or a rule's file:line:col
             └ source, map or target, always given
```

The selector:

- `::x` names one attribute, even on nodes lacking it:
  `'method#cancel::dangerous'`.
- A child node's attribute is the child node's: `'class#order ui-route::path'`.
- A hash's entry is its own: `'class#order::l > #page-title'`.
- `'*'` heads every node with its type, so it also shows a tree's node types.
  Quote it, or the shell expands it.
- It's one selector, not a comma list. Run it once per selector.

## The source

```sh
cttt inspect source 'method#cancel'                       # every attribute of cancel methods
cttt inspect source Order/Cancel --id                     # one node, by ref ID
cttt inspect source 'method#approve::dangerous' --misses  # why approve isn't dangerous
cttt inspect source 'class#order ui-route::path'          # one attribute's history

cttt inspect source '*' --misses > all.log                # everything, for every node
cttt inspect source '*' --misses 'class#order'            # every hit, but misses only on order

cttt inspect source rules/base.ctts:8:3                   # what one rule touched
cttt inspect source rules/base.ctts:8:3 --misses          # why one rule hit nothing
```

A source answer, which [Reading an answer](#reading-an-answer) explains:

```text
$ cttt inspect source Order/Cancel --id
method Order/Cancel
+ command
    M±B+0000 +++ class.entity method#cancel -> rules/domain.ctts:9:3
                 i state changes on entities are commands
- dangerous
    M±O+0000 --- none - class#order method#cancel -> rules/overrides.ctts:3:3
                 i can be reopened
  X M±B+0000 +++ class.entity method#cancel -> rules/domain.ctts:14:3 X
                 i can't be undone
```

## The map

```sh
cttt inspect map ':root::pages'                             # what map rules attached to pages
cttt inspect map Orders/List --id                           # the target nodes on one source, by ref ID
cttt inspect map 'page#orders data-table:method::columns'   # one node's columns
cttt inspect map 'page#order-line::columns' --misses        # why it has no columns
cttt inspect map rules/map.ctts:3:3                         # what one map rule attached
cttt inspect map rules/map.ctts:5:3 --misses                # why one map rule attached nothing
```

With `--id`, the ref ID is a source node's, as `#x` on the target reads the
source's ID. The answer shows each target node attached to that node.

A map answer, which [Reading an answer](#reading-an-answer) explains:

```text
$ cttt inspect map 'page#orders data-table:method::columns'
::pages > page#orders::component > data-panel::content > data-table#list
 L.. method Orders/List
+ columns
    M±B+0000 --- "Notes" property - page#orders data-table -> rules/map.ctts:9:3
    M±B+0000 +++ "Name" property - data-table:method -> rules/map.ctts:3:3
  X          +++ "Notes" property X
```

## The target

```sh
cttt inspect target 'page#orders data-table:method'   # every attribute of a target node
cttt inspect target Orders/List --id                  # the target nodes on one source, by ref ID
cttt inspect target 'page#orders::path' --misses      # why it has no path
cttt inspect target rules/ui.ctts:20:3                # what one target rule touched
```

`--id` takes a source node's ref ID, as on the map. A loaded node has no source,
so ask for it by its type: `cttt inspect target 'menu'`.

A target answer, which [Reading an answer](#reading-an-answer) explains:

```text
$ cttt inspect target 'page#orders data-table:method'
::pages > page#orders::component > data-panel::content > data-table#list
 L.. method Orders/List
+ rows
    D~B+0000 ~~~ 20 - data-table -> rules/derived.ctts:4:3
  X M~B+0000 ~~~ 10 - data-table:method -> rules/ui.ctts:20:3 X
```

## Reading an answer

```text
$ cttt inspect source Order/Cancel --id
method Order/Cancel                     ← the node: type, ref ID
+ command                               ← an attribute: + it has it, - it doesn't
    M±B+0000 +++ class.entity method#cancel -> rules/domain.ctts:9:3
                 i state changes on entities are commands
- dangerous
    M±O+0000 --- none - class#order method#cancel -> rules/overrides.ctts:3:3
                 i can be reopened
  X M±B+0000 +++ class.entity method#cancel -> rules/domain.ctts:14:3 X
  │              i can't be undone
  └ struck: overridden by the line above it
```

Lines are newest first, and the top one won. Each reads:

```text
M±O+0000 --- none - class#order method#cancel -> rules/overrides.ctts:3:3
│        │   │      │                            └ where the rule is
│        │   │      └ its selector
│        │   └ its value, if it gave one
│        └ +++ built or mapped  --- none or removed  ~~~ configured  ... missed
└ when it ran: its order (below)
             i can be reopened           ← the rule's reason: the comment above it
             ! nothing changed           ← what went wrong
```

A rule that gives several items, child nodes or a list's values, gets a line
per item, in the order it gave them. Its order, selector, location and reason
show once, on the first. Each next line shows only its mark and item, as a
selector list's misses do:

```text
+ children
    M±B+0000 +++ "x34c24c" child - parent#built -> main.ctts:48:3
             +++ "x9a01f2" child
+ texts
    M~B+0000 ~~~ "greeting" "Hi" - parent#hashed -> main.ctts:24:3
             ~~~ "menu" "Menu"
```

Under its line, a rule says why it exists after an `i`, and what went wrong
after a `!`. On a terminal only the marks have colour: `i` cyan and `!` yellow.
Their text is gray italics, with values bold, so the rule's line stays the
brightest.

In a heading's ref ID, a generated ID and its dot are gray too, so a given one
stands out.

A build shows the child node it built by its own ID, quoted, then its node type.
It never shows the ref ID: `"x34c24c" child`. A configure shows the value it
gave. A list or a hash shows an item per line, and an entry its key and value.
A value the sheet writes as a word shows as written:

| Sheet              | Line                   | Does                    |
| ------------------ | ---------------------- | ----------------------- |
| `none`             | `--- none`             | removes the attribute   |
| `remove("d")`      | `--- remove("d")`      | takes items out, a call |
| `append("d")`      | `+++ append("d")`      | adds items, a call      |
| `empty`            | `~~~ empty`            | empties it              |
| `move("d", first)` | `~~~ move("d", first)` | reorders, a call        |
| `sort(item())`     | `~~~ sort(item())`     | reorders, a call        |
| `json({ "a": 1 })` | `~~~ json({"a":1})`    | gives JSON, compact     |
| `json(null)`       | `~~~ json(null)`       | gives JSON's null       |
| `high`             | `~~~ high`             | gives an enum's name    |

A `json` value longer than 60 characters is cut there and ends in `...`. So is
one in a miss.

On a [mixed union](../lang/data-types/union.md#mixed-union), a value shows
both its phases, two lines under one rule:

- its configure, `M~`, which gave the value
- under it, its build, `M±`, which took the slot. It shows `<value>` in place
  of the value, as the build gives none. On a terminal it's gray, as a
  generated ID is

A value that lost shows its build alone, struck under the winner, as it never
configures. A node shows as any build does, its ID then its type:

```text
+ title
    M~B+0000 ~~~ "Orders" - page.query -> main.ctts:4:3
    M±B+0000 +++ <value>
  X M±B+0000 +++ "x34c24c" label - page -> main.ctts:3:3 X
```

A list shows two groups, by phase. The configure's line lists the values, a
line each. The build's line lists every item in the order written, a value as
`<value>` in its place among the nodes. Here
`titles: "a", "main" label, "b";`:

```text
+ titles
    M~B+0000 ~~~ "a" - page -> main.ctts:6:3
             ~~~ "b"
    M±B+0000 +++ <value>
             +++ "main" label
             +++ <value>
```

On `mark | string`, a call that may give either shows its configure
above its build. A build that gave a text shows `<value>`, as above.

A build that gave `true` shows `true`, and its configure shows only if it gave
something else, the `true` then struck. Here `flag: attr(copied);` gave `true`,
then `"word"`:

```text
+ flag
    M~B+0000 ~~~ "word" - page -> main.ctts:4:3
  X M±B+0000 +++ true X
```

A relation's line is a ref's. The declaration giving or removing a relation is
also the line under what it set up on the far end: its role, `+++` when reached
and `---` when unbound, and its way back.

A part moving to another whole shows it too, as a `---` in the old whole's list.
Each shows that declaration's order, selector, location and reason.

Here one rule's relation gives the role, and a later rule changing the relation
strikes it:

```text
$ cttt inspect source Order/Name --id
property Order/Name
- label
    M±B+0000 --- class#order -> rules/domain.ctts:5:3
                 i labelled by its code instead
  X M±B+0000 +++ class#order -> rules/domain.ctts:4:3 X
```

In plain output, ` - ` parts a value from the selector after it. On a terminal,
yellow alone does that: `~~~ "orders" - class#order`.

One attribute's history ends with what the tree had:

```text
$ cttt inspect source 'class#order ui-route::path'
ui-route Order/xd70be5
+ path
    M~O+0000 ~~~ "orders" - class#order ui-route -> rules/overrides.ctts:3:3
  X M~B+0000 ~~~ "order" - class.entity ui-route -> rules/domain.ctts:8:3 X
  X ··INIT·· ~~~ "ord" X                ← what the tree had
```

The root heads its answer with `cttl`, its node type. That's the same in
`inspect source ':root'` and `inspect map ':root'`.

| Line or note                         | Means                                 |
| ------------------------------------ | ------------------------------------- |
| `(nothing matches)`                  | the selector matched no node          |
| `(no rules hit; --misses shows why)` | no lines yet                          |
| `(no rules hit or missed)`           | with `--misses`: no rule tries this   |
|                                      | node                                  |
| `(no rule touches 'dangerous')`      | with `--misses`: it lacks it, no rule |
|                                      | tries                                 |
| `(no target rule touches 'pages')`   | the same, on the target, where only   |
|                                      | `inspect map` shows what map rules    |
|                                      | attached                              |
| `(nothing attached to build on)`     | `inspect target --misses`: a list or  |
|                                      | hash no map rule attached to, the     |
|                                      | hint asking `inspect map` why         |
| `(node has no 'label')`              | `::label` on a node whose type        |
|                                      | doesn't declare it                    |
| `(reaches no node: ...)`             | a rule's location with `--misses`:    |
|                                      | the tree has no node of its type, or, |
|                                      | naming no type, none with its         |
|                                      | attribute; other causes may apply     |
| `! nothing changed`                  | it hit, but changed nothing: often a  |
|                                      | `none` ordered too early              |

A note names things as a message does: an attribute quoted, and a node type
bare. Each is bold on a terminal.

### Map and target answers

A map or target answer heads a target node instead, then lists its attributes
as a source one does. A map answer's line shows what its rule attached, in
yellow, where a source line shows its value:

```text
::pages > page#orders::content > data-table#list
│         │                      └ the node, #list its source's ID
│         └ a node, then the attribute holding the next
└ the root's attribute: every path starts at :root, left out
 L.. method Orders/List         ← its attached source: type, ref ID
+ columns                       ← an attribute: + it holds attachments, - none
    M±B+0000 +++ "Name" property - data-table:method -> rules/map.ctts:3:3
                 └ the attachment: its source node's ID, then node type
```

A rule that attaches several gets a line for each, in the order it attached
them. The lines are shortened as [Reading an answer](#reading-an-answer) shows:

```text
+ pages
    M±B+0000 +++ "Customer" type - :root -> rules/pages.ctts:10:3
                 i a page per entity
             +++ "Order" type
             +++ "OrderLine" type
```

An attachment to a hash's entry names the hash, then its key:

```text
    M±B+0000 +++ entry Orders::l > #menu - page -> rules/map.ctts:5:3
```

One to a value names the value, then the list it's in:

```text
    M±B+0000 +++ "Sale" in Orders::aliases - page -> rules/map.ctts:6:3
```

Its heading is the target node's path from the root, as a selector. The node's
attached source follows on a line of its own, after `L..` (a dotted corner on a
terminal). A loaded node has none. It's headed as a source node is, by its type
and ref ID.

Each `#x` is a source node's ID, as in any target selector. The path names only
given ones, but its last step always names its own source's ID. A generated one
is shortened to at least 6 hex digits, as in [More](#more):
`data-table#x5e7a01`.

A node built on a hash's entry goes by the entry's key: `row#greeting`. One
built on a value goes by its type alone: `spot`.

A path past 80 columns keeps the root's attribute and its node's `#id`, then
`...`, then the last attribute and its node:

```text
::pages > #orders > ... > ::content > data-table#list
 L.. method Orders/List
```

## Custom attributes

A node's answer lists a [custom attribute](../lang/functions/var.md) only where
a rule sets it on that node. It's listed as an attribute is, with the rules'
lines.

Asked for by name, an inherited one says where it comes from, as a browser's
DevTools do. It shows `inherited from` the ancestor, then that ancestor's lines.
Or it shows `inherited from @config`, then its line:

```text
$ cttt inspect target 'page#orders button:method::--page-name'
::pages > page#orders::actions > button#approve
 L.. method Orders/Approve
+ --page-name
    inherited from page#orders
    M·B+0000 ~~~ "orders" - page -> rules/pages.ctts:1:1
```

An `@config` value is set before every rule, as the tree's are. So its line
takes the `··INIT··` slot, with `@config` where a selector would stand:

```text
$ cttt inspect source 'method#cancel::--base'
method Order/Cancel
+ --base
    inherited from @config
    ··INIT·· ~~~ "Baked" - @config -> main.ctts:2:3
```

## Misses

A miss says what the rule expected, in selector syntax:

```text
$ cttt inspect target 'page#order-line::path' --misses
::pages > page#order-line
 L.. class OrderLine
- path
    M~B+0000 ... page#order-lines -> rules/pages.ctts:8:3
                 i every page has a path
                 ! expected ID to be #order-lines but it is #order-line
```

A map rule's miss reads the same, under the attribute it fills:

```text
$ cttt inspect map 'page#order-line::columns' --misses
::pages > page#order-line
 L.. class OrderLine
- columns
    M±B+0000 ... page#order-lines -> rules/map.ctts:5:3
                 ! expected ID to be #order-lines but it is #order-line
```

> [!NOTE]
>
> A node written in place or imported has no source, so a selector reading the
> source misses it: `expected ID to be #order-lines but it has no source`.

A miss on `..x` reads `expected [..label] but it has no label`. One on a `json`
matcher shows both values as a sheet writes them:
`expected [data=json(null)] but data is json({})`. One on an enum shows its
names bare: `expected [severity=high] but severity is low`.

A miss on an earlier step names the step, then each node it tried there with
that node's own miss: `expected its parent to match type.entity but it
doesn't; type Customer: expected .entity but it has no marks`.

A rule that names no type skips a node whose type lacks the attribute. The miss
says which types have it:

```text
$ cttt inspect source '#cancel' --misses
method Order/Cancel
- entity
    M±B+0000 ... #cancel -> rules/base.ctts:12:3
                 ! entity is on class, not method
```

A miss is judged as the node was when its rule ran, not as it ends up.

Inspect answers a run whose only errors come at its end, so it can show why.
Those errors are a rule that hits no node, or a required attribute left without
a value.

A hash's entry, `'class#order::l > #page-title'`, misses as its hash does. But
only the rules that name its key count, or that give the hash whole with
`empty`, `none` or `auto`. A rule that names other keys never touches it.

A rule's location with `--misses` explains that rule against every node it could
reach, each with why it missed. Those are every node of its type. For a rule
that names no type, they're every node whose type has an attribute it gives.

They come in the order the rule ran and tested them, nothing ranked. A
[`no-hit`](../lang/errors.md#no-hit) error hints at it:

```text
$ cttt inspect source rules/base.ctts:8:3 --misses
class Order
- entity
    M±B+0000 ... class#order-lines -> rules/base.ctts:8:3
                 i everything persisted is an entity
                 ! expected ID to be #order-lines but it is #order
class OrderLine
- entity
    M±B+0000 ... class#order-lines -> rules/base.ctts:8:3
                 i everything persisted is an entity
                 ! expected ID to be #order-lines but it is #order-line
```

When a ref ID is given as a selector, the answer hints at the selector it
means, and at `--id`:

```text
$ cttt inspect source 'Customer > child'
Customer > child
  (nothing matches)
  hint: cttt inspect source 'parent#customer > child'
```

An ID written with capitals, `parent#Customer`, is an error hinting at its
kebab form, `parent#customer`.

A location where no rule starts is an error: `no rule starts here`. So is a rule
whose block holds only nested rules, which aren't a rule of their own:
`no rule starts here; its block holds only nested rules`.

A selector after `--misses` narrows where misses are explained, as `:is()`
would. Hits still follow the first argument. So `'*' --misses 'class#order'`
shows every node's hits, and misses only on `class#order`.

## Reading an order

```text
M ± B +0000
│ │ │ └─ offset: from -5000 (absolutemin) to +5000 (absolutemax)
│ │ └─── level's first letter: B base, O override
│ └───── · set (custom attributes)
│        ± build (marks, nodes, relations)
│        ~ configure (values)
└─────── tier's first letter: M main, D derived
```

Orders compare left to right:

1. a later tier always wins
2. then configure over build over set
3. then the later level
4. then the higher offset
5. equal orders go by sheet, then line

A global order reads `G`, then its end, then its shift. The ends are `AN`
absolutemin, `MN` min, `MX` max and `AX` absolutemax.

| Order      | Written as              |
| ---------- | ----------------------- |
| `M±B+0000` | nothing, `auto`         |
| `M~B+0000` | nothing, a value        |
| `M±O+0000` | `!override`             |
| `M~B+0010` | `!+10`                  |
| `D~O-4990` | `!derived override min` |
| `GMX-0005` | `!global max-5`         |

[Layer](../lang/layer.md) has the rules behind it.

## More

```text
class Order
+ note                                  ← a plain attribute
+ tags
    M±B+0000 +++ "sale" tag - class#order -> ...       ← a list of child
    M±B+0000 +++ "x8c01e4" tag - class.entity -> ...     nodes: every add
                                                       since it was last
                                                       emptied stands

tag Order.sale                          ← an item with its ID given
+ label

tag Order/x8c01e4                       ← one with a generated ID, shortened to the
+ label                                   shortest prefix unique among its
                                          siblings, 6 digits at least
(stopped at 20 lines; narrow the selector or raise --limit)
```

`--format json` and `yaml` keep generated IDs and `json` values whole, and give
an enum's name as a text's value is given. They give each line its `action`, as
its mark: `add` for `+++`, `remove` for `---`, `edit` for `~~~`. A miss's action
is what the rule meant to do.

The limit counts a rule's lines, not the messages under them: 20 by default,
an agent's 5, and `--limit` raises it.

Each selector of a comma list gets its own miss line and warning. The rule's
order, location and reason show once, on the first. Plain output shows only the
selector a line is about. With `--misses`, names that only missed follow the
rest.
