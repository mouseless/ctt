# Inspect

`bake inspect` explains a run: what hit a member, what it overrode, and with
`--misses`, what didn't hit and why. It writes nothing.

```sh
bake inspect annotations 'method#cancel'                       # every annotation of cancel methods
bake inspect annotations Order.Cancel --id                     # one member, by full id
bake inspect annotations 'method#approve::dangerous' --misses  # why approve isn't dangerous
bake inspect annotations 'type#order::ui-route' path           # one property's history
bake inspect annotations '*' --misses > all.log                # everything, for every member
bake inspect rules/base.bake:8:3                               # what one rule touched
```

```text
bake inspect <target> <selector> [<property>] [--id] [--misses] [--limit <n>]
             │        │           └ one property of the ::annotation
             │        └ a selector, a full id with --id, '*', or a rule's file:line:col
             └ annotations (relations, slots and nodes aren't built yet)
```

A pseudo-element names one annotation, even on members lacking it:
`'method#cancel::dangerous'`. Quote `'*'`, or the shell expands it.

## Reading an answer

```text
$ bake inspect annotations Order.Cancel --id
method Order.Cancel                     ← the member: kind, full id
+ command                               ← a name: + it has it, - it doesn't
    M±B+0000 +++ type.entity method#cancel -> "state changes on entities are commands" -> rules/domain.bake:9:3
- dangerous
    M±O+0000 --- type#order method#cancel -> "can be reopened" -> rules/overrides.bake:3:3
  X M±B+0000 +++ type.entity method#cancel -> "can't be undone" -> rules/domain.bake:14:3 X
  └ struck: overridden by the line above it
```

Lines are newest first; the top one won. Each reads:

```text
M±O+0000 --- type#order method#cancel -> "can be reopened" -> rules/overrides.bake:3:3
│        │   │                           │                    └ where the rule is
│        │   │                           └ its reason: the comment above it
│        │   └ its selector
│        └ +++ added  --- removed  ~~~ edited  ... missed
└ when it ran: its order (below)
```

An edit shows the value it gave, a miss what the rule expected, in selector
syntax:

```text
$ bake inspect annotations 'type#order::ui-route' path
type Order
+ ui-route.path
    M~O+0000 ~~~ "orders" type#order::ui-route -> rules/overrides.bake:3:3
  X M~B+0000 ~~~ "order" type.entity::ui-route -> rules/domain.bake:8:3 X
  X ##INIT## ~~~ "ord" X                ← what the model had

$ bake inspect annotations 'method#approve::dangerous' --misses
method Order.Approve
- dangerous
    M±B+0000 ... type.entity method#delete -> expected name to be #delete but it is #approve -> rules/domain.bake:14:3
```

A miss is judged as the member was when its rule ran, not as it ends up.

| Note                                 | Means                                                          |
| ------------------------------------ | -------------------------------------------------------------- |
| `(nothing matches)`                  | the selector matched no member                                 |
| `(no rules hit; --misses shows why)` | no lines yet                                                   |
| `(no rules hit or missed)`           | with `--misses`: no rule tries this member                     |
| `(no rule adds dangerous)`           | with `--misses`: it lacks it, no rule tries                    |
| `(no rule edits ui-route.path)`      | the same, for a property                                       |
| `… (nothing changed)`, ending a line | it hit, but changed nothing: often a removal ordered too early |

## Reading an order

```text
M ± B +0000
│ │ │ └─ position: from -4990 (min) to +4989 (max)
│ │ └─── level's first letter: B base, O override
│ └───── phase: ± build (add, remove), ~ configure (edit)
└─────── tier's first letter: M main, T theme
```

Compared left to right: a later tier always wins, then configure over build,
then the later level, then the higher position; equal orders go by sheet, then
line.

| Order      | Written as            |
| ---------- | --------------------- |
| `M±B+0000` | nothing, an `add:`    |
| `M~B+0000` | nothing, a value      |
| `M±O+0000` | `!override`           |
| `M~B+0010` | `!+10`                |
| `T~O-4990` | `!theme override min` |
| `???+0005` | `!global +5`          |

[Order](language/order.md) has the rules behind it.

## More

```text
+ note                                  ← a member's own field, edited like a property
+ tag
    M±B+0000 +++ type#order -> …        ← a multiple annotation: every add since
    M±B+0000 +++ type.entity -> …         its last removal stands
+ tag[0].label                          ← its properties, per instance, from 0
+ tag[1].label
(stopped at 1000 lines; narrow the selector or raise --limit)
```

- Each selector of a comma list gets its own miss line; plain output shows only
  the one a line is about.
- With `--misses`, names that only missed follow the rest.

## Nodes and slots

Not built yet. A node's heading will be its path from the page root, then the
member it renders:

```text
$ bake inspect nodes 'page#orders data-table:method'
page#orders::content > data-panel::content > data-table, method Orders.List
+ rows
    T~B+0000 ~~~ 20 data-table -> rules/theme.bake:4:3
  X M~B+0000 ~~~ 10 data-table:method -> rules/ui.bake:20:3 X

$ bake inspect slots 'page#orders data-table:method::columns'
page#orders::content > data-panel::content > data-table::columns, method Orders.List
+ property Order.Name
    M±B+0000 +++ data-table:method::columns -> rules/slots.bake:3:3
- property Order.Notes
    M±B+0000 --- page#orders data-table:method::columns(#notes) -> rules/slots.bake:9:3
  X M±B+0000 +++ data-table:method::columns -> rules/slots.bake:3:3 X
```
