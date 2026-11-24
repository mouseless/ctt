# Inspect

`cttt inspect` explains a run: what hit a node, what it overrode, and with
`--misses`, what didn't hit and why. It writes nothing.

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

```text
cttt inspect <pass> <selector> [--id] [--misses [<selector>]] [--limit <n>]
             │      └ a selector, a ref ID with --id, '*', or a rule's file:line:col
             └ source, map or target, always given (map and target aren't built yet)
```

`::x` names one attribute, even on nodes lacking it:
`'method#cancel::dangerous'`; a child node's attribute is the child node's,
`'class#order ui-route::path'`, and a hash's entry its own,
`'class#order::l > #page-title'`. Quote `'*'`, or the shell expands it; it heads
every node with its type, so it also shows a tree's node types. It takes one
selector, not a comma list: run it once per selector.

## Reading an answer

```text
$ cttt inspect source Order/Cancel --id
method Order/Cancel                     ← the node: type, ref ID
+ command                               ← an attribute: + it has it, - it doesn't
    M±B+0000 +++ class.entity method#cancel -> rules/domain.ctts:9:3
                 i state changes on entities are commands
- dangerous
    M±O+0000 --- class#order method#cancel -> rules/overrides.ctts:3:3
                 i can be reopened
  X M±B+0000 +++ class.entity method#cancel -> rules/domain.ctts:14:3 X
  │              i can't be undone
  └ struck: overridden by the line above it
```

Lines are newest first; the top one won. Each reads:

```text
M±O+0000 --- class#order method#cancel -> rules/overrides.ctts:3:3
│        │   │                            └ where the rule is
│        │   └ its selector
│        └ +++ built or mapped  --- none or removed  ~~~ configured  ... missed
└ when it ran: its order (below)
             i can be reopened           ← the rule's reason: the comment above it
             ! nothing changed           ← what went wrong
```

Under its line, a rule says why it exists after an `i`, and what went wrong
after a `!`. On a terminal only the marks have colour, `i` cyan and `!` yellow;
their text is gray italics, values bold, so the rule's line stays the brightest.
In a heading's ref ID, a generated ID and its dot are gray too, so a given one
stands out.

A build is `auto`, a node or a link, and a configure shows the value it gave. A
value the sheet writes as a word shows as written:

| Sheet         | Line              | Does                    |
| ------------- | ----------------- | ----------------------- |
| `none`        | `--- none`        | removes the attribute   |
| `empty`       | `~~~ empty`       | empties it              |
| `remove("d")` | `--- remove("d")` | takes items out, a call |
| `append("d")` | `+++ append("d")` | adds items, a call      |

One attribute's history ends with what the tree had:

```text
$ cttt inspect source 'class#order ui-route::path'
ui-route Order/xd70be5
+ path
    M~O+0000 ~~~ "orders" class#order ui-route -> rules/overrides.ctts:3:3
  X M~B+0000 ~~~ "order" class.entity ui-route -> rules/domain.ctts:8:3 X
  X ··INIT·· ~~~ "ord" X                ← what the tree had
```

The root, `inspect source ':root'`, heads its answer `:root`.

| Line or note                         | Means                                 |
| ------------------------------------ | ------------------------------------- |
| `(nothing matches)`                  | the selector matched no node          |
| `(no rules hit; --misses shows why)` | no lines yet                          |
| `(no rules hit or missed)`           | with `--misses`: no rule tries this   |
|                                      | node                                  |
| `(no rule gives 'dangerous')`        | with `--misses`: it lacks it, no rule |
|                                      | tries                                 |
| `(node has no 'label')`              | `::label` on a node whose type        |
|                                      | doesn't declare it                    |
| `(reaches no node: ...)`             | a rule's location with `--misses`:    |
|                                      | the tree has no node of its type, or, |
|                                      | naming no type, none with its         |
|                                      | attribute; other causes may apply     |
| `! nothing changed`                  | it hit, but changed nothing: often a  |
|                                      | `none` ordered too early              |

A note names as a message does, an attribute quoted and a node type bare, each
bold on a terminal.

## Custom attributes

A node's answer lists a [custom attribute](../lang/function.md#var) only where a
rule sets it on that node, as it lists an attribute, with the rules' lines.

Asked for by name, an inherited one says where it comes from, as a browser's
DevTools do: `inherited from` the ancestor, then that ancestor's lines, or
`inherited from @config`, then its line:

```text
$ cttt inspect source 'method#cancel::--page-name'
method Order/Cancel
+ --page-name
    inherited from class Order
    M·B+0000 ~~~ "Order" class -> rules/pages.ctts:1:1
```

An `@config` value is set before every rule, as the tree's are, so its line
takes the `··INIT··` slot, `@config` standing for a selector:

```text
$ cttt inspect source 'method#cancel::--base'
method Order/Cancel
+ --base
    inherited from @config
    ··INIT·· ~~~ "Baked" @config -> main.ctts:2:3
```

## Misses

A miss says what the rule expected, in selector syntax:

```text
$ cttt inspect source 'class#order-line::entity' --misses
class OrderLine
- entity
    M±B+0000 ... class#order-lines -> rules/base.ctts:8:3
                 i everything persisted is an entity
                 ! expected ID to be #order-lines but it is #order-line
```

A rule naming no type skips a node whose type lacks the attribute, and the
miss says which types have it:

```text
$ cttt inspect source '#cancel' --misses
method Order/Cancel
- entity
    M±B+0000 ... #cancel -> rules/base.ctts:12:3
                 ! entity is on class, not method
```

A miss is judged as the node was when its rule ran, not as it ends up. Inspect
answers a run whose only errors come at its end, a rule hitting no node or a
required attribute left without a value, so it can show why.

A hash's entry, `'class#order::l > #page-title'`, misses as its hash does, but
only by the rules naming its key or giving the hash whole, `empty`, `none` or
`auto`: a rule naming other keys never touches it.

A rule's location with `--misses` explains that rule against every node it could
reach, each with why it missed: every node of its type, or, for a rule naming no
type, every node whose type has an attribute it gives. They come in the order
the rule ran and tested them, nothing ranked. A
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

An answer to a ref ID given as a selector hints at the selector it means, and
at `--id`:

```text
$ cttt inspect source 'Customer > child'
(nothing matches)
hint: cttt inspect source 'parent#customer > child'
```

A location where no rule starts is an error, `no rule starts here`, and so is a
rule whose block holds only nested rules, which aren't a rule of their own:
`no rule starts here; its block holds only nested rules`.

A selector after `--misses` narrows where misses are explained, as `:is()`
would, while hits still follow the first argument: `'*' --misses 'class#order'`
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

Compared left to right: a later tier always wins, then configure over build over
set, then the later level, then the higher offset; equal orders go by sheet,
then line. A global order reads `G`, its end, `AN` absolutemin, `MN` min, `MX`
max, `AX` absolutemax, and its shift.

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
    M±B+0000 +++ class#order -> ...       ← a list of child nodes: every add since
    M±B+0000 +++ class.entity -> ...        it was last emptied stands

tag Order.sale                          ← an item with its ID given
+ label

tag Order/x8c01e4                       ← one with a generated ID, shortened to the
+ label                                   shortest prefix unique among its
                                          siblings, 6 digits at least
(stopped at 1000 lines; narrow the selector or raise --limit)
```

`--format json` and `yaml` keep generated IDs whole, and give each line its
`action`, as its mark: `add` for `+++`, `remove` for `---`, `edit` for `~~~`, a
miss's what the rule meant to do.

The limit counts a rule's lines, not the messages under them. Each selector of a
comma list gets its own miss line and warning; the rule's order, location and
reason show once, on the first. Plain output shows only the selector a line is
about. With `--misses`, names that only missed follow the rest.

## The target

> [!WARNING]
>
> Not built yet.

A target node's heading is its path from the root, as a selector, and a map
answer's attribute after it; its attached source node follows in parentheses.
Each `#x` is a source node's ID, as in any target selector: the path names only
given ones, and its last step always names its own source's, a generated one
shortened as in [More](#more), 6 hex digits at least, e.g. `data-table#x5e7a01`:

```text
$ cttt inspect target 'page#orders data-table:method'
page#orders::component > data-panel::content > data-table#list
  (method Orders/List)
+ rows
    D~B+0000 ~~~ 20 data-table -> rules/derived.ctts:4:3
  X M~B+0000 ~~~ 10 data-table:method -> rules/ui.ctts:20:3 X

$ cttt inspect map 'page#orders data-table:method::columns'
page#orders::component > data-panel::content > data-table#list::columns
  (method Orders/List)
+ property Order/Name
    M±B+0000 +++ data-table:method::columns -> rules/map.ctts:3:3
- property Order/Notes
    M±B+0000 --- page#orders data-table -> rules/map.ctts:9:3
  X M±B+0000 +++ data-table:method::columns -> rules/map.ctts:3:3 X
```

A path past 80 columns keeps its first step and its last two, `...` between
them:

```text
page#orders::component > ... > tab::content > data-table#list
  (method Orders/List)
```
