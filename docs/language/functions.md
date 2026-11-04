# Functions

Not built yet. Rules call functions by name, `plural(c(type).name)`, or as a
filter, `:has-icon`. A name means a standard-library function (below) or one of
the run's plugin, decided before the run starts.

- Any call can be written on its first argument: `x.f(a, b)` is `f(x, a, b)`,
  for standard and plugin functions alike, so `c(type).name.plural()` is
  `plural(c(type).name)`. A chain reads left to right:
  `c(member).name.words().without("Get").join()`.
- Sheets never define functions or name a plugin; the command line does
  ([cli.md](../cli.md)). A run has at most one plugin, joined to bake as
  described in [plugins.md](../plugins.md).
- Function names come from the rules alone, so `bake check` resolves them
  without the model. A name that means nothing is a build error; so is a plugin
  function named like a built-in one, since nothing is overridden.
- Functions have no signatures: wrong arguments fail at the call, during the
  run, at the call's rule.
- A function used as a filter passes when its result is truthy, and gets the
  member first: `:has-icon` calls `has-icon(c(member))`, `:in-module("sales")`
  calls `in-module(c(member), "sales")`.
- Functions are deterministic: a result is cached by function and arguments for
  the run. One the plugin marks `no-cache` is called every time.

## Standard library

A fixed set, named as the language's other words are: CSS's where it has one,
otherwise JavaScript's, otherwise bake's own. Only `map` and `filter` take an
expression, run once per item; no function takes or gives a function, so every
value finishes. It stays general: what belongs to one framework or generator,
such as building a REST route, is a plugin function.

| On text         | Gives                   | Example                                |
| --------------- | ----------------------- | -------------------------------------- |
| `kebab()`, ...  | the text in that case   | `"GetUsers".kebab()`: `"get-users"`    |
| `plural()`      | its last word plural    | `"OrderLine".plural()`: `"OrderLines"` |
| `singular()`    | its last word singular  | `"People".singular()`: `"Person"`      |
| `words()`       | its words               | `"GetUsers".words()`: `"Get", "Users"` |
| `split(sep)`    | the parts between `sep` | `"A.B".split(".")`: `"A", "B"`         |
| `replace(a, b)` | the first `a` made `b`  | `"A.B.C".replace("A.", "")`: `"B.C"`   |
| `l()`           | a localization key      | `l(c(member).name)`                    |

| On lists        | Gives                   | Example, `parts` holding `"A", "B"`          |
| --------------- | ----------------------- | -------------------------------------------- |
| `join(sep)`     | one text, `sep` between | `parts.join("/")`: `"A/B"`                   |
| `concat(x...)`  | the lists in a row      | `parts.concat(parts)`: `"A", "B", "A", "B"`  |
| `first()`       | the first item          | `parts.first()`: `"A"`                       |
| `last()`        | the last item           | `parts.last()`: `"B"`                        |
| `nth(n)`        | the nth item, from 1    | `parts.nth(2)`: `"B"`                        |
| `get(name)`     | the item named so       | `c(types).get("Order")`                      |
| `without(x...)` | the rest, in order      | `parts.without("A")`: `"B"`                  |
| `map(expr)`     | each item through it    | `parts.map(c(item).lowercase())`: `"a", "b"` |
| `filter(expr)`  | the items it's true for | `c(type).methods.filter(c(item).is-public)`  |

| Comparing               | Gives               | Example                                |
| ----------------------- | ------------------- | -------------------------------------- |
| `eq(x)`                 | equal               | `a(ui-data).visible.eq(false)`         |
| `gt(x)`, `gte(x)`       | greater, or equal   | `c(item).value.gte(100)`               |
| `lt(x)`, `lte(x)`       | less, or equal      | `c(item).value.lt(200)`                |
| `not(x)`                | the opposite        | `not(a(initializer))`                  |
| `and(x...)`, `or(x...)` | all, or any, truthy | `or(c(type).underlying-type, c(type))` |

- The case conversions are `kebab`, `snake`, `camel`, `pascal`, `constant`,
  `title`, `sentence`, `uppercase` and `lowercase`. `l()` is in
  [expressions](expressions.md).
- A name's words are where its case changes, or a `-`, `_` or space comes; the
  case conversions, `words`, `plural` and `singular` all split this way. The
  English rules include irregular and uncountable words (`Person`, `People`;
  `Information`).
- `join`'s separator may be left out: `join()` puts the items side by side.
- `without` compares whole items, exactly, and keeps the rest in order,
  repeats included: `.without("")` drops empty texts.
- `first`, `last` and `nth` of an empty list, or `nth` past its end, give
  nothing, as a missing field does.
- `get` reads a list of members, such as `c(types)`, `c(type).methods` or
  `c(member).parameters`, as a dictionary by name, as JavaScript's `Map.get`
  finds a key: it finds the member whose `name` is the text, exactly. None gives
  nothing, and more than one is an error at the rule, naming them.
- A list's `.length` is its item count, read as a field.
- Inside `map` and `filter`, `c(item)` is the current item. With two arguments,
  the first names it: `c(type).methods.map(method, c(method).name)`. A nested
  `map` or `filter` has its own `c(item)`, so naming the outer item keeps it
  reachable:

  ```
  c(type).methods.map(method, c(method).parameters.map(c(method).name "." c(item).name))
  ```

- `or` returns its first truthy argument, else its last, and `and` its first
  falsy one, else its last, as JavaScript's `||` and `&&` do. So `or` is also a
  fallback: `or(c(type).underlying-type, c(type))` is the type a nullable wraps,
  or the type itself.
- `filter` keeps an item when the expression is truthy, as `[field]` is:
  `.filter(c(item))` drops empty texts. Comparisons give `true` or `false`, and
  read either way: `eq(a, b)` is `a.eq(b)`.
