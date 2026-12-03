# Function

> [!WARNING]
>
> Not built yet: `attr()` on a relation, `move()`, the text functions,
> `concat()`, `distinct()`, `insert()`, `join()`, `nth()`, `sort()` and
> `without()`.

A [value](declaration.md#values) can call a function. Functions are the
language's own, and sheets never define them.

`cttt check` checks a call's name, its argument count and the argument types the
schema shows, without the tree; a value only the tree gives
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

`append()`, `attr()`, `move()`, `remove()`, `select()` and `var()` take more
than values, and each function's diagram below shows its arguments,
comma-separated as CSS's are: `attr(name "x")` is a [syntax
error](errors.md#syntax-error).

## Tree functions

### `append()`

```text
<append> =
append ── ( ──┬──┬── <item> ──┬──┬── ) ──▶
              ▲  ╰── <var> ───╯  ▼
              ╰─────── , ────────╯
```

| Nonterminal | Defined in                           |
| ----------- | ------------------------------------ |
| `<item>`    | [Declaration](declaration.md#values) |

`append()` adds values at the end of a list of values, keeping what's there; a
node lacking the list gets one. Its values take the list's item type, or it's a
[type mismatch](errors.md#type-mismatch), and it runs in its attribute's phase,
the build for a list of marks.

Only strings, numbers, names and `var()` go in it; `auto`, `none`, `empty` and
any other call stand alone, a [syntax error](errors.md#syntax-error):

```css
@source {
  locale { aliases: append("en"); }
  locale#en-us { aliases: append("us", "en-US"); }
  locale { aliases: append(var(--extra-aliases)); }
}
```

### `attr()`

```text
<attr> =
attr ── ( ── NAME ──┬──────────────────┬──┬─────────────────┬── ) ──▶
                    ╰─ of ── <value> ──╯  ╰─ , ── <value> ──╯
```

`attr()` reads a node's attribute, or the fallback when it has none. `of` names
the node, the rule's node when left out, or in a selector the node being
[tested](selector.md#subtype-selectors):

```css
attr(id)                  /* the node's ID */
attr(id of attr(class))   /* its parent class's ID */
attr(label, attr(id))     /* its label, or its ID without one */
```

`of` takes one node, as anywhere one value goes, so more than one
[fails](errors.md#too-many-nodes) as the rule runs; [`select()`](#select)
ending on `::x` reads a list's:

```css
attr(id of select(> method#approve))             /* one node: Approve's ID */
attr(name of first(select(> label)), attr(id))   /* none: the fallback, its ID */
attr(name of first(select(> label)))             /* none, no fallback: none */
attr(id of attr(methods))                        /* two methods: too-many-nodes */
attr(id of first(attr(methods)))                 /* first() picks one */
select(> method::id)                             /* each method's ID */
```

On a target node, `attr()` reads its [source](tree.md#target-tree), which a
loaded node lacks. In a rule on a [pseudo-node](selector.md#pseudo-nodes) or a
hash entry, it reads the node holding it:

```css
class::note { content: attr(id); }                    /* the class's ID */
locale::texts > #old { content: "old" attr(note); }   /* the locale's note */
```

`attr(x)` reads the attribute named `x`, so `attr(id)` is the ID only while
[`source-id`](tree.md#id) is `id`, as by default: under `source-id: "name"`
it's `attr(name)`, and [`key()`](#key) gives the ID either way.

An attribute the node type lacks is an [error](errors.md#unknown-attribute), but
for a shadow one: the [parent](tree.md#parent), or a generated ID.

On a [ref](cross-link.md#references), a [relation](cross-link.md#relations) or
the parent, `attr()` gives the node it points at, or a to-many one's list; a
node where data goes is a [type mismatch](errors.md#type-mismatch):

```css
attr(id of attr(sort-by))   /* the ID of the property it points at */
attr(sort-by)               /* that property: a type-mismatch in a string */
```

> [!NOTE]
>
> `attr()` reads an attribute as the rules that ran before it left it, in
> [run order](layer.md#run-flow), never its own rule's write, so a rule giving
> the attribute it reads rewrites it in place, a list too:
>
> ```css
> @source {
>   locale { aliases: "en-GB", "en"; }
>   locale !+10 { aliases: lowercase(attr(aliases)); }   /* "en-gb", "en" */
> }
> ```

### `content()`

```text
<content> =
content ── ( ── ) ──▶
```

`content()` reads what a rule reads from. On the target, it's what a node's or
[attachment](target.md#map-rules)'s source holds, a value, a node or a
[hash](collection.md#hash) entry; on the source, the node or pseudo-node the
rule is on.

A rule builds from it what [`content`](declaration.md#content) gives a
pseudo-node, a hash entry reading as its value where a value goes. In an import
block, it's the file being [placed](import.md#placing-files).

```css
@map    { :root { names: select(class::aliases); } }     /* an attachment per alias */
@target { :root::names { content: kebab(content()); } }  /* "Sale Order" -> "sale-order" */
```

### `current()`

```text
<current> =
current ── ( ──┬─────────────┬── ) ──▶
               ╰── <value> ──╯
```

`current()` gives the rule's node, on a target its source, and `current(value)`
reads its value there, a custom attribute included. In a selector, where a bare
`attr()` or `var()` reads the node being
[tested](selector.md#subtype-selectors), it reads the node the rule applies to:

```css
class:has(> method#(attr(name of current())))   /* a method named as the class */
class:has(> method#(current(attr(name))))       /* the same */
```

Any other node is reached from either, as its [parent](tree.md#parent) is:

```css
type:has(> method#(attr(name of attr(type)))) > property   /* the method's type */
```

### `key()`

```text
<key> =
key ── ( ── <value> ── ) ──▶
```

`key(entry)` gives a hash entry's key, as [`keys()`](#keys) gives a whole
hash's, and `key(node)` a node's [ID](tree.md#id), whatever attribute
`source-id` names, as `#` tests either:

```css
:root::names { content: key(content()) content(); }   /* "page-title" "Order Line" */
row { text: key(content()); }                          /* its ID, even under source-id: "name" */
```

Given several nodes, it [fails](errors.md#too-many-nodes), as it gives one key.

### `move()`

```text
<move> =
move ── ( ── <id> ── , ──┬── first ────────────────────┬── ) ──▶
                         ├── last ─────────────────────┤
                         ├── after ── ( ── <id> ── ) ──┤
                         ├── before ── ( ── <id> ── ) ─┤
                         ╰── INDEX ────────────────────╯

<id> =
──┬── STRING ──────┬──▶
  ╰── # ── NAME ───╯
```

`move()` moves an item of the list or hash rules fill to a position. The
others keep their order. A list or hash lacking the item stays as it is. It
runs in its attribute's phase, and a target rule never takes it.

A string names an item by its value, a hash's entry by its key, or a node by its
ID, exactly; `#` names a node as a selector's `#` does, so `#get-drafts` finds
`GetDrafts`. A map rule's list holds source nodes, so its items go by their
source's ID:

```css
@source {
  locale { aliases: move("en", first); }           /* "en" first */
  locale { texts: move("Invoice", first); }        /* the Invoice entry first */
  class { properties: move(#name, after(#id)); }   /* Name right after Id */
}

@map {
  tab { contents: move(#get-drafts, before(#get-shipped)); }   /* drafts before shipped */
}
```

The position is [`insert()`](#insert)'s: `first`, `last`, `after()` or
`before()` another item, named the same way, or a number counting from 1, past
the end last. An `after()` or `before()` naming an item the list lacks puts it
last.

### `remove()`

```text
<remove> =
remove ── ( ──┬──┬── <item> ───┬──┬── ) ──▶
              ▲  ├── <select> ─┤  ▼
              │  ╰── <var> ────╯  │
              ╰──────── , ────────╯
```

| Nonterminal | Defined in                           |
| ----------- | ------------------------------------ |
| `<item>`    | [Declaration](declaration.md#values) |

`remove()` takes every match of each value it's given out of the list rules
fill, nodes or values alike; a node lacking the list keeps lacking it. It runs
in its attribute's phase, the build for a list of marks.

Its values take the list's item type, or it's a
[type mismatch](errors.md#type-mismatch), so a `select()` naming a type gives
the list's nodes. One naming no type takes out only the list's items among its
nodes, and one ending on `::x` or an entry takes out its values. A child node
it takes out leaves the tree, and every ref pointing at it goes with it.

A source or a map rule takes `remove(select(...))`, its list and `select()`'s
nodes both the source's; a target rule never does, a
[build error](errors.md#fill-outside-map) as the rules are checked. A target
rule's `remove("text")` takes values out of a list it gave its items, and fails
as giving it values does where map rules attached them.

Only strings, numbers, names, `select()` and `var()` go in it; `auto`, `none`,
`empty` and any other call stand alone, a
[syntax error](errors.md#syntax-error):

```css
@source {
  class#audit-log { keys: remove(select(property#tenant-id)); }   /* a node */
  class { aliases: remove("Sale"); }
  class { aliases: remove("Sale", "Purchase"); }
  class { aliases: remove(select(> method::code)); }               /* each method's code */
  class { aliases: remove(var(--legacy-aliases)); }
}
```

### `scope()`

```text
<scope> =
scope ── ( ──┬─────────────┬── ) ──▶
             ╰── <value> ──╯
```

`scope()` gives the node at [`:scope`](selector.md#scope), and `scope(value)`
reads its value there, where a bare
`attr()` or `var()` would read the node being
[tested](selector.md#subtype-selectors). Only `select()` narrows it: there,
it's the rule's node, on a target its source, inside a `:has()` too; anywhere
else, in a rule's selector or its block, it's the top node:

```css
type.locatable {
  --plural-name: plural(attr(name));
  query-type: first(select(::namespace > type#(scope(var(--plural-name)))));   /* Orders, for Order */
  queried-by: first(select(::namespace > type#(plural(attr(name of scope())))));  /* the same */
}
```

### `select()`

```text
<select> =
select ── ( ── <selector-list> ── ) ──▶
```

| Nonterminal       | Defined in              |
| ----------------- | ----------------------- |
| `<selector-list>` | [Selector](selector.md) |

`select()` gives source nodes in tree order, as `querySelectorAll` does, from
`:scope`; `:root` and `&` start elsewhere, and on a target node, `:scope` or `&`
starts from its [source](tree.md#target-tree): on a loaded one, which has none,
a map rule starts from the source's root, and a target rule only at `:root`, any
other start [failing](errors.md#call-failed) as the rule runs.

A list of refs is a map keyed by ref ID
([Cross-link](cross-link.md#references)), so it merges what each rule gives, a
node given twice kept once:

```css
@source {
  class { keys: select(property#id); }           /* add */
  class { keys: select(property#tenant-id); }    /* add */
  class#order { keys: select(property#id); }     /* kept once */
}
```

Ending on `::x`, it gives values instead, and on a [hash](collection.md#hash)'s
entry, entries, each its value where a value goes; an `x` holding nodes, a child
node, a ref or the [parent](tree.md#parent), gives those nodes:

```css
@source {
  class { codes: select(> method::code); }      /* each method's code; none for one without */
  class { codes: select(> method::aliases); }   /* every method's aliases, one flat list */
  class { codes: select(> method::aliases(:first-child)); }   /* each method's first alias */
  class { title: select(> #page-title); }       /* its page-title entry's value */
  class { labels: select(::texts > *); }        /* texts' entries, keys kept */
  class { keys: select(::properties); }         /* its properties, as nodes */
}
```

Nodes and values from one list of selectors are a
[type mismatch](errors.md#type-mismatch) wherever either can't go.

From a node, `> #key` reaches its entries in every hash and a child node with
that ID, so the tree decides what it gives, and `::x` names the hash to settle
it:

```css
@source {
  class { title: select(> #page-title); }           /* texts and labels hold it: too-many-values */
  class { title: select(> #total); }                /* a child node total: a type-mismatch */
  class { title: select(::texts > #page-title); }   /* only the texts hash's */
}
```

Both fail as the rule runs: [`too-many-values`](errors.md#too-many-values),
[`type-mismatch`](errors.md#type-mismatch).

It gives the nodes and values there when its rule runs, and a later rule
changing them never [warns](errors.md#reads-later), on purpose: acting on what's
there, then adding to it, is a sheet's intent as often as not:

```css
@source {
  class#order { properties: remove(select(> property#total)); }    /* the tree's total out */
  class#order { properties: "total"; }                             /* then a fresh one in */
}
```

### `value()`

```text
<value-of> =
value ── ( ── <value> ── ) ──▶
```

`value(entry)` gives a hash entry's value, what the hash entry reads as where a
value goes, so `content()` there is short for `value(content())`, and
`value(node)` the node itself, as `key(node)` gives its ID:

```css
:root::names { content: key(content()) value(content()); }   /* the long form */
row { self: value(content()); }                              /* the row itself, into a ref */
```

### `var()`

```text
<var> =
var ── ( ── CUSTOM-NAME ── ) ──▶
```

`var(--name)` reads a custom attribute, as in CSS: a name starting with `--`,
holding a value, a list or hash entries. A rule sets one on its nodes, e.g.
`--page-name: attr(id);`, and [`@config`](config.md) on every node.

Its descendants inherit it, as in CSS, unless they set their own; refs and
relations pass nothing on. It's never exported; on a target, where a node's own
attributes are never read, it passes values down to target rules alone, as a map
rule only maps: one setting or reading it is a [build
error](errors.md#value-in-map).

```css
@config {
  --base-namespace: "Shop.Api";
  --initializer-names: "With" !default;  /* unless a sheet set it already */
}
```

`!default` sets it only if no sheet has yet, as in Sass, so a package marks its
defaults and an app's `@config` overrides them, wherever it stands.

A name no sheet sets, in a rule or `@config`, is an [unknown
name](errors.md#unknown-name) as the rules compile, so a typo never reads as
nothing. One a sheet sets, but not on the node or an ancestor, or sets to
`none`, reads none, as `attr()` of a missing attribute does:

```css
class#order { --page-name: "orders"; }
method { title: var(--page-name); }   /* "orders" under Order, none elsewhere */
method { title: var(--page-nam); }    /* unknown-name: no sheet sets it */
```

The value `var()` gives must suit its attribute, or it's a
[type mismatch](errors.md#type-mismatch): `@config`'s as the rules compile, as a
literal's is, and a rule's as it runs, on each node holding it.

## Text functions

A text function takes a text and gives one. Given a list, it applies to each
item; lists never nest, so `words()` and `split()` flatten, as JavaScript's
`flatMap` does:

```css
kebab(words("GetUsers"))             /* "get", "users" */
words(select(method::id))            /* GetUsers, SetName: "Get", "Users", "Set", "Name" */
```

### Case conversions

```text
<case> =
──┬─ kebab ─────┬── ( ── <value> ── ) ──▶
  ├─ snake ─────┤
  ├─ camel ─────┤
  ├─ pascal ────┤
  ├─ constant ──┤
  ├─ title ─────┤
  ├─ sentence ──┤
  ├─ uppercase ─┤
  ╰─ lowercase ─╯
```

Each gives the text in its case. A name's words are where its case changes, or
a `-`, `_` or space comes:

```css
kebab("GetUsers")       /* "get-users" */
title("OrderLine")      /* "Order Line" */
constant("orderLine")   /* "ORDER_LINE" */
```

### `plural()`

```text
<plural> =
plural ── ( ── <value> ── ) ──▶
```

`plural()` gives the text with its last word plural, by English rules,
irregular and uncountable words included:

```css
plural("OrderLine")   /* "OrderLines" */
```

### `replace()`

```text
<replace> =
replace ── ( ── <value> ── , ── <value> ── , ── <value> ── ) ──▶
```

`replace(text, a, b)` makes the first `a` in the text `b`:

```css
replace("A.B.C", ".", "/")   /* "A/B.C" */
```

### `replace-all()`

```text
<replace-all> =
replace-all ── ( ── <value> ── , ── <value> ── , ── <value> ── ) ──▶
```

`replace-all(text, a, b)` makes every `a` in the text `b`, as JavaScript's
`replaceAll` does:

```css
replace-all("A.B.C", ".", "/")   /* "A/B/C" */
```

### `singular()`

```text
<singular> =
singular ── ( ── <value> ── ) ──▶
```

`singular()` gives the text with its last word singular, as `plural()` does the
opposite:

```css
singular("People")   /* "Person" */
```

### `split()`

```text
<split> =
split ── ( ── <value> ── , ── <value> ── ) ──▶
```

`split(text, separator)` gives the parts between each separator:

```css
split("A.B", ".")   /* "A", "B" */
```

### `without-words()`

```text
<without-words> =
without-words ── ( ── <value> ──┬── , ── <value> ──┬── ) ──▶
                                ▲                  ▼
                                ╰──────────────────╯
```

`without-words(text, words...)` gives the text without those of its
[words](#words), the rest as written, where `replace-all()` takes out any match:
`GetSettings` less `Get` and `Set` is `Settings`, not `tings`, as `Set` isn't
one of its words. Every word gone gives `""`:

```css
without-words("GetSettings", "Get", "Set")   /* "Settings" */
without-words("Get", "Get")                  /* "" */
```

### `words()`

```text
<words> =
words ── ( ── <value> ── ) ──▶
```

`words()` gives the text's words, split as the case conversions split them:

```css
words("GetUsers")   /* "Get", "Users" */
```

## List functions

A list function takes a list whole, never item by item:

```css
concat("row.", split("a.b", "."))    /* "row.", "a", "b" */
```

A position counts from 1, as everywhere in CSS, so `nth(list, 1)` is the first
item, as [`:nth-child(1)`](selector.md#nth-child) is the first position.

### `concat()`

```text
<concat> =
concat ── ( ──┬── <value> ──┬── ) ──▶
              ▲             ▼
              ╰───── , ─────╯
```

`concat()` puts texts or lists in a row, as JavaScript's `String.concat` and
`Array.concat` do. Texts never join side by side without it:

```css
concat("row.", attr(id))         /* "row.Name" */
concat(split("A.B", "."), "C")   /* "A", "B", "C" */
```

### `distinct()`

```text
<distinct> =
distinct ── ( ── <value> ── ) ──▶
```

`distinct(list)` keeps each value once, where it first stands, as JavaScript's
`new Set()` does:

```css
distinct(split("A.B.A", "."))   /* "A", "B" */
```

### `first()`

```text
<first> =
first ── ( ── <value> ──┬─────────────────┬── ) ──▶
                        ╰─ , ── <value> ──╯
```

`first(list, default)` gives a list's first item, or, when it's empty, the
default, none without one. Where one value is expected, a list gives its one
item, none when empty, and more [fail](errors.md#too-many-values), as C#'s
`SingleOrDefault()` does; `first()` takes one of many:

```css
first(split("A.B", "."))            /* "A" */
first(attr(aliases), attr(id))      /* its first alias, or its ID without any */
first(select(> property#name),
      first(select(> property)))    /* the default a call too */
```

### `insert()`

```text
<insert> =
insert ── ( ── <value> ── , ── <position> ── , ── <value> ── ) ──▶
```

| Nonterminal  | Defined in        |
| ------------ | ----------------- |
| `<position>` | [Layer](layer.md) |

`insert(list, position, item)` gives the list with the item at the position. The
position is the one an entry's [index](layer.md) takes: `first`, `last`,
`before()` or `after()` an item, or a number counting from 1, as `nth()` does:

```css
insert(split("a/c", "/"), 2, "b")            /* "a", "b", "c" */
insert(split("a/c", "/"), after("a"), "b")   /* the same */
insert(split("a", "/"), 5, "b")              /* past the end: last, "a", "b" */
insert(split("a", "/"), after("z"), "b")     /* an item the list lacks: last */
```

### `item()`

```text
<item-of> =
item ── ( ── ) ──▶
```

`item()` gives the current item of a list. The item is a node or a value.

- In a [`sort()`](#sort) key, it's the item the key reads.
- In [`:some()` and `:every()`](selector.md#pseudo-extensions), it's the item
  they test. When they nest, it's the innermost one's item.

Other reads don't change. In a key, a bare `attr(x)` reads the rule's
`content()`. In the selectors, it reads the node being tested.

Anywhere else, `item()` [fails](errors.md#call-failed) when the rules compile:

```css
sort(split("b.a", "."), item())                                       /* "a", "b" */
sort(select(> property), attr(order of attr(ui-data of item()), 0))   /* by each one's order */
method:some(var(--command-names), #(item()))                          /* named one of them */
```

### `join()`

```text
<join> =
join ── ( ── <value> ──┬─────────────────┬── ) ──▶
                       ╰─ , ── <value> ──╯
```

`join(list, separator)` makes one text of a list, the separator between its
items, or none when left out:

```css
join(split("A.B", "."), "/")   /* "A/B" */
join(words("GetUsers"))        /* "GetUsers" */
```

### `keys()`

```text
<keys> =
keys ── ( ── <value> ── ) ──▶
```

`keys(hash)` gives a [hash](collection.md#hash)'s keys, in order, as
JavaScript's `Object.keys` does, and `keys(nodes)` each node's ID, as
[`key()`](#key) gives it; given anything else, it
[fails](errors.md#call-failed):

```css
keys(attr(texts))        /* "Order Line", "Invoice" */
keys(select(> method))   /* "Approve", "Cancel" */
```

### `last()`

```text
<last> =
last ── ( ── <value> ──┬─────────────────┬── ) ──▶
                       ╰─ , ── <value> ──╯
```

`last(list, default)` gives a list's last item, or, when it's empty, the
default, none without one:

```css
last(split("A.B", "."))         /* "B" */
last(attr(aliases), "none")     /* "none" when there's no alias */
```

### `sort()`

```text
<sort> =
sort ── ( ── <value> ── , ── <value> ── ) ──▶
```

`sort(list, key)` gives the list in its keys' order, ascending, as JavaScript's
`toSorted()` does. The key is read once per item, [`item()`](#item) giving it.
Numbers compare as numbers and texts by character, and a list mixing them
[fails](errors.md#call-failed).

Items with equal keys keep their order, and an item whose key is none goes last:

```css
sort(split("b.c.a", "."), item())                                     /* "a", "b", "c" */
sort(select(> property), attr(order of attr(ui-data of item()), 0))   /* -10 first, the rest as they stand */
sort(select(> property), attr(order of attr(ui-data of item())))      /* those without an order last */
```

### `nth()`

```text
<nth> =
nth ── ( ── <value> ── , ── <value> ── ) ──▶
```

`nth(list, n)` gives a list's nth item, counting from 1, none past its end:

```css
nth(split("A.B.C", "."), 2)   /* "B" */
```

### `without()`

```text
<without> =
without ── ( ── <value> ──┬── , ── <value> ──┬── ) ──▶
                          ▲                  ▼
                          ╰──────────────────╯
```

`without(list, items...)` gives the rest of a list, in order:

```css
without(split("A.B", "."), "A")   /* "B" */
```

---

**Related:**

- [Declaration](declaration.md)
- [Selector](selector.md)
- [Rule](rule.md)
