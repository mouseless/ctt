# Inspect

`bake inspect` explains a run: what hit a node, what it overrode, and with
`--misses`, what didn't hit and why. It writes nothing.

> [!WARNING]
>
> **Gap: Inspect.** Its `<property>` argument, its words and its marks (`+++`
> added, `---` removed, `~~~` edited) now that rules give attributes `auto`,
> `none` or a value; the answers here keep today's form until it's settled.

```sh
bake inspect source 'method#cancel'                       # every mark and node of cancel methods
bake inspect source Order.Cancel --id                     # one node, by full id
bake inspect source 'method#approve::dangerous' --misses  # why approve isn't dangerous
bake inspect source 'type#order::ui-route' path           # one attribute's history
bake inspect source '*' --misses > all.log                # everything, for every node
bake inspect rules/base.bake:8:3                          # what one rule touched
```

```text
bake inspect <target> <selector> [<property>] [--id] [--misses] [--limit <n>]
             │        │           └ one attribute of the ::attribute
             │        └ a selector, a full id with --id, '*', or a rule's file:line:col
             └ source, map or target (map and target aren't built yet)
```

`::x` names one attribute, even on nodes lacking it:
`'method#cancel::dangerous'`. Quote `'*'`, or the shell expands it.

## Reading an answer

```text
$ bake inspect source Order.Cancel --id
method Order.Cancel                     ← the node: kind, full id
+ command                               ← a name: + it has it, - it doesn't
    M±B+0000 +++ type.entity method#cancel -> rules/domain.bake:9:3
                 i state changes on entities are commands
- dangerous
    M±O+0000 --- type#order method#cancel -> rules/overrides.bake:3:3
                 i can be reopened
  X M±B+0000 +++ type.entity method#cancel -> rules/domain.bake:14:3 X
  │              i can't be undone
  └ struck: overridden by the line above it
```

Lines are newest first; the top one won. Each reads:

```text
M±O+0000 --- type#order method#cancel -> rules/overrides.bake:3:3
│        │   │                           └ where the rule is
│        │   └ its selector
│        └ +++ added  --- removed  ~~~ edited  ... missed
└ when it ran: its order (below)
             i can be reopened           ← the rule's reason: the comment above it
             ! nothing changed           ← what went wrong
```

Under its line, a rule says why it exists after an `i`, and what went wrong
after a `!`. On a terminal only the marks have colour, `i` cyan and `!` yellow;
their text is gray italics, values bold, so the rule's line stays the brightest.
An edit shows the value it gave; a miss says what the rule expected, in selector
syntax:

```text
$ bake inspect source 'type#order::ui-route' path
type Order
+ ui-route.path
    M~O+0000 ~~~ "orders" type#order ui-route -> rules/overrides.bake:3:3
  X M~B+0000 ~~~ "order" type.entity ui-route -> rules/domain.bake:8:3 X
  X ##INIT## ~~~ "ord" X                ← what the model had

$ bake inspect source 'type#order-line::entity' --misses
type OrderLine
- entity
    M±B+0000 ... type#order-lines -> rules/base.bake:8:3
                 i everything persisted is an entity
                 ! expected name to be #order-lines but it is #order-line
```

A miss is judged as the node was when its rule ran, not as it ends up.

| Line or note                         | Means                                                          |
| ------------------------------------ | -------------------------------------------------------------- |
| `(nothing matches)`                  | the selector matched no node                                   |
| `(no rules hit; --misses shows why)` | no lines yet                                                   |
| `(no rules hit or missed)`           | with `--misses`: no rule tries this node                       |
| `(no rule adds dangerous)`           | with `--misses`: it lacks it, no rule tries                    |
| `(no rule edits ui-route.path)`      | the same, for a node's attribute                               |
| `! nothing changed`                  | it hit, but changed nothing: often a removal ordered too early |

## Reading an order

```text
M ± B +0000
│ │ │ └─ position: from -4990 (min) to +4989 (max)
│ │ └─── level's first letter: B base, O override
│ └───── phase: ± build (marks, nodes, relations), ~ configure (values)
└─────── tier's first letter: M main, T theme
```

Compared left to right: a later tier always wins, then configure over build,
then the later level, then the higher position; equal orders go by sheet, then
line.

| Order      | Written as            |
| ---------- | --------------------- |
| `M±B+0000` | nothing, `auto`       |
| `M~B+0000` | nothing, a value      |
| `M±O+0000` | `!override`           |
| `M~B+0010` | `!+10`                |
| `T~O-4990` | `!theme override min` |
| `???+0005` | `!global +5`          |

[Layer](language/layer.md) has the rules behind it.

## More

```text
+ note                                  ← a plain attribute
+ tag
    M±B+0000 +++ type#order -> ...        ← a list of child nodes: every add since
    M±B+0000 +++ type.entity -> ...         it was last emptied stands
+ tag[0].label                          ← their attributes, per item, from 0
+ tag[1].label
(stopped at 1000 lines; narrow the selector or raise --limit)
```

> [!IMPORTANT]
>
> **Gap: Owned node lists.** How a list of child nodes adds, dedupes and drops
> items, which these lines show.

The limit counts a rule's lines, not the messages under them.

- Each selector of a comma list gets its own miss line and warning; the rule's
  order, location and reason show once, on the first. Plain output shows only
  the selector a line is about.
- With `--misses`, names that only missed follow the rest.

## The target

> [!WARNING]
>
> Not built yet.

A target node's heading will be its path from the root, then its source:

```text
$ bake inspect target 'page:source(#orders) data-table:source(method)'
page::component > data-panel::content > data-table, method Orders.List
+ rows
    T~B+0000 ~~~ 20 data-table -> rules/theme.bake:4:3
  X M~B+0000 ~~~ 10 data-table:source(method) -> rules/ui.bake:20:3 X

$ bake inspect map 'page:source(#orders) data-table:source(method)::columns'
page::component > data-panel::content > data-table::columns, method Orders.List
+ property Order.Name
    M±B+0000 +++ data-table:source(method)::columns -> rules/map.bake:3:3
- property Order.Notes
    M±B+0000 --- page:source(#orders) data-table { columns: exclude(...) } -> rules/map.bake:9:3
  X M±B+0000 +++ data-table:source(method)::columns -> rules/map.bake:3:3 X
```
