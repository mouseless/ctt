# Function

A [value](declaration.md#values) can call a function. Functions are the
language's own, and sheets never define them.

`cttt check` checks a call without the tree: its name, its argument count and
the argument types the schema shows. A value that only the tree gives
[fails](errors.md#call-failed) as the rule runs:

```text
<call> =
NAME ── ( ──┬──────────────────┬── ) ──▶
            ╰─┬── <value> ──┬──╯
              ▲             ▼
              ╰───── , ─────╯
```

| Nonterminal | Defined in                           |
| ----------- | ------------------------------------ |
| `<value>`   | [Declaration](declaration.md#values) |

Calls are prefix and nest:

```text
title(attr(id of first(select(property#name))))
│     │       │  │     └ source nodes, by selector
│     │       │  └ one of them, none when nothing matches
│     │       └ the node to read, the rule's node when left out
│     └ an attribute of a node
└ a function of the result
```

`append()`, `attr()`, `insert()`, `json()`, `move()`, `remove()`, `select()`,
`source-var()`, `var()` and `with()` take more than values. Each function's page shows its arguments.
Commas separate them, as in CSS, so `attr(name "x")` is a
[syntax error](errors.md#syntax-error).

A call that gives none gives what [`none`](declaration.md#auto-none-and-empty)
does: the attribute loses a value it had. So `title: attr(label);` drops a
tree's title where `label` is missing.

Each function has a page of its own with its syntax, parameters, return value,
errors and examples.

## Tree functions

| Function                                  | Gives                              |
| ----------------------------------------- | ---------------------------------- |
| [`append()`](functions/append.md)         | values added at the end of a list  |
| [`attr()`](functions/attr.md)             | a node's attribute                 |
| [`boolean()`](functions/boolean.md)       | a text as a boolean                |
| [`content()`](functions/content.md)       | what a rule reads from             |
| [`current()`](functions/current.md)       | the rule's node                    |
| [`enum()`](functions/enum.md)             | a text as an enum's name           |
| [`insert()`](functions/insert.md)         | values put at a position in a list |
| [`json()`](functions/json.md)             | a JSON value                       |
| [`key()`](functions/key.md)               | a hash entry's key, or a node's ID |
| [`move()`](functions/move.md)             | an item moved to a position        |
| [`number()`](functions/number.md)         | a text as a number                 |
| [`remove()`](functions/remove.md)         | items taken out of a list          |
| [`scope()`](functions/scope.md)           | the node at `:scope`               |
| [`select()`](functions/select.md)         | source nodes, by selector          |
| [`sort()`](functions/sort.md)             | a list or hash sorted in place     |
| [`source-var()`](functions/source-var.md) | a source's custom attribute        |
| [`string()`](functions/string.md)         | a number or a boolean as text      |
| [`value()`](functions/value.md)           | a hash entry's value, or a node    |
| [`var()`](functions/var.md)               | a custom attribute's value         |

## Text functions

A text function takes a text and gives one. Where a text goes, a call's
[enum](data-types/enum.md)'s name is given as text, as the tree spells it. That
holds wherever a text goes:

- a text attribute
- a text function's argument
- [`concat()`](functions/concat.md), and [`join()`](functions/join.md) with its
  separator
- a hash entry's key, and a child node's
- `#(...)`, and a computed operand against a text

A list converts item by item. A number never converts by itself, a literal's
nor a call's. [`string()`](functions/string.md) gives it as text:

```css
title: attr(severity);                      /* "high" */
title: concat("row-", string(attr(rank)));  /* "row-3" */
title: concat("row-", attr(rank));          /* type mismatch: a number */
```

So `title: 3;`, `[title=3]` and `concat("a", 3)` are a [type
mismatch](errors.md#type-mismatch). A tree's number on a text attribute is one
too. A boolean never converts by itself either, and `string()` gives it as text
too.

Nor does a text convert to a number, a boolean or an enum's name by itself:
[`number()`](functions/number.md), [`boolean()`](functions/boolean.md) and
[`enum()`](functions/enum.md) read it. JSON, a node and a hash are never
converted.

Given a list, a text function applies to each item. Lists never nest, so
`words()` and `split()` flatten, as JavaScript's `flatMap` does:

```css
kebab(words("GetUsers"))             /* "get", "users" */
words(select(method::id))            /* GetUsers, SetName: "Get", "Users", "Set", "Name" */
```

A `json` value is no text, even a JSON string, so a text function
[refuses](errors.md#type-mismatch) one as the rules are checked. A text function
given none gives none, so the attribute it fills loses its value:

```css
camel(attr(default-value))   /* none on a node with no default-value */
```

A text all in capitals is constant case, so its words read lowercase. In any
other text, a capital run is a word, an acronym, kept as written wherever the
case keeps a capital:

```css
title("API")                  /* "Api": constant case */
title("MyAPI")                /* "My API" */
sentence("getHTTPResponse")   /* "Get HTTP response" */
camel("UIData")               /* "uiData": the first word is lowercase */
```

| Function                                        | Gives                                |
| ----------------------------------------------- | ------------------------------------ |
| [`article()`](functions/article.md)             | a text with `a` or `an` before it    |
| [`camel()`](functions/camel.md)                 | a text in camel case                 |
| [`constant()`](functions/constant.md)           | a text in constant case              |
| [`kebab()`](functions/kebab.md)                 | a text in kebab case                 |
| [`lower()`](functions/lower.md)                 | a text with every letter lowercase   |
| [`pascal()`](functions/pascal.md)               | a text in Pascal case                |
| [`plural()`](functions/plural.md)               | a text with its last word plural     |
| [`replace()`](functions/replace.md)             | a text with its first match replaced |
| [`replace-all()`](functions/replace-all.md)     | a text with every match replaced     |
| [`sentence()`](functions/sentence.md)           | a text in sentence case              |
| [`singular()`](functions/singular.md)           | a text with its last word singular   |
| [`snake()`](functions/snake.md)                 | a text in snake case                 |
| [`split()`](functions/split.md)                 | the parts between each separator     |
| [`title()`](functions/title.md)                 | a text in title case                 |
| [`upper()`](functions/upper.md)                 | a text with every letter uppercase   |
| [`without-words()`](functions/without-words.md) | a text without some of its words     |
| [`words()`](functions/words.md)                 | a text's words                       |

## List functions

A list function takes a list whole, never item by item:

```css
concat("row.", split("a.b", "."))    /* "row.", "a", "b" */
```

A single `json` value is no list, even a JSON array. So a list function
[refuses](errors.md#call-failed) one as the rules are checked. A list of `json`
is a list.

A position counts from 1, as everywhere in CSS. So `nth(list, 1)` is the first
item, as [`:nth-child(1)`](selectors/nth-child.md) is the first position.

| Function                                | Gives                             |
| --------------------------------------- | --------------------------------- |
| [`concat()`](functions/concat.md)       | texts or lists in a row           |
| [`distinct()`](functions/distinct.md)   | a list with each value once       |
| [`first()`](functions/first.md)         | a list's first item               |
| [`item()`](functions/item.md)           | the current item of a list        |
| [`join()`](functions/join.md)           | one text of a list                |
| [`keys()`](functions/keys.md)           | a hash's keys, or each node's ID  |
| [`last()`](functions/last.md)           | a list's last item                |
| [`nth()`](functions/nth.md)             | a list's nth item                 |
| [`range()`](functions/range.md)         | the whole numbers in a span       |
| [`to-sorted()`](functions/to-sorted.md) | a list in its keys' order         |
| [`with()`](functions/with.md)           | a list with an item at a position |
| [`without()`](functions/without.md)     | the rest of a list                |

---

**Related:**

- [Declaration](declaration.md)
- [Selector](selector.md)
- [Rule](rule.md)
