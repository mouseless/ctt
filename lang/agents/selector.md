# Selector

Selectors, in short; `cttt help language` has the rest. `cttt help selector
<name>` prints one section. Anything after a value is `selector-on-value`:
`.entity([rank#order])`.

## `type`, `#id` and `.mark`

| Selector                     | Matches                                 |
| ---------------------------- | --------------------------------------- |
| `type`, `*`, `:root`         | a node type, any node, the top node     |
| `#order`, `.entity`          | an ID; a truthy mark or a present child |
| `#(attr(plural))`            | the ID a call gives, matched exactly    |
| `.ui-route([path="orders"])` | a child node passing the inside         |

- In `#(...)`, `attr()` and `var()` read the node being tested. `current()`
  reads the rule's node. `scope()` reads the top node, and in `select()` the
  rule's node.

## `[attribute]`

| Selector                           | Matches                                  |
| ---------------------------------- | ---------------------------------------- |
| `[name="Order"]`, `^=`, `$=`, `*=` | equals, starts, ends, contains           |
| `[aliases~="Sale"]`                | a list holding the value                 |
| `[rank]`, `[rank=3]`               | truthy, not `[]`; numbers, booleans bare |
| `[rank>=2][rank<5]`                | a range of numbers                       |
| `[label=attr(id)]`                 | an operand a call gives                  |
| `[label=none]`, `[aliases=empty]`  | missing or null; the type's empty value  |

- An operand reads as `#(...)` does. One reading the attribute it's compared
  with warns `self-comparing-operand`.

## Paths

| Selector                        | Matches                                    |
| ------------------------------- | ------------------------------------------ |
| `parameter[method[type#order]]` | across a child, a ref or the parent; nests |
| `a b`, `a > b`                  | any depth; one step to a child node        |
| `a ~ b`                         | a later item of the same list              |
| `::texts > #key`, `type > *`    | a hash's entry; `> *` reaches entries too  |
| `a::x -> b`                     | across a ref, or to the parent             |
| `a, b`, `& > x`                 | either; the parent rule's node, nested     |

- A top-level `&` is `:scope`.
- `~` reaches only the same list: `method#create ~ *` is the methods after
  create, never a property. `~` and `->` work on the source and in `select()`.
  In a map or target rule's own selector they're `source-only-selector`.
- `>` after `::x` or `::x(...)` reaches the items kept:
  `type::methods(:first-child) > method` is each type's first method.

## `:is()`, `:not()`, `:has()` and `:scope`

| Selector               | Matches                                 |
| ---------------------- | --------------------------------------- |
| `:is(a, b)`, `:not(a)` | any of them; none of them               |
| `:has(> a)`            | a match below it, ref walks included    |
| `:scope`               | the top node; in `select()`, the rule's |

- A `:has()` keeps `:scope`: it doesn't move to the node `:has()` tests.

## `:first-child`, `:last-child`, `:only-child` and `:nth-child()`

| Selector                      | Matches                              |
| ----------------------------- | ------------------------------------ |
| `:first-child`, `:last-child` | the first or last of its list        |
| `:only-child`                 | alone in its list                    |
| `:nth-child(2)`               | the second of its list               |
| `:nth-last-child(2)`          | the second from its list's end       |
| `:nth-child(1 of [kept])`     | the first of those matching `[kept]` |
| `::tags(:first-child)`        | the list's first item, a value too   |

- A position counts from 1 in the node's own list. An attribute that isn't a
  list is a list of one. `:nth-child(0)` is a `syntax-error`. `of S` on a list
  of values is `selector-on-value`.
- `:has(::tags(:nth-child(3)))` holds when `tags` has three items or more.

## `:some()` and `:every()`

| Selector                        | Matches                       |
| ------------------------------- | ----------------------------- |
| `:some(var(--a), #(item()))`    | some item of the list passes  |
| `:every(var(--a), [x~=item()])` | every item of the list passes |

- They take a list, then subtype selectors for the node itself. A type or a
  path goes inside `:is()`, else it's a `syntax-error`.
- `item()` reads the item, the innermost when they nest. `item()` anywhere else
  is `call-failed`.
- An empty list matches no node for `:some()` and every node for `:every()`.
