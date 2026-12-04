# Function

Functions, in short; `cttt help language` has the rest. `cttt help function
<name>` prints one section; every text function, `kebab()` to `replace-all()`,
follows `cttt help function text`. A list where one value goes gives its one
item, none when empty, more `too-many-values`. A wrong argument is
`call-failed`.

```cttl
@import source {
  schema: "./source.schema.json";
  tree: "./source.json";
}

@source schema {
  type {
    labels: string#;
    label: string?;
    names: string*;
    first: ref(method)?;
    copy: string?;
    slug: string?;
    parts: string*;
  }
  method { owner: string?; }
}

@source {
  type { labels: "short" "S"; }
  type::labels > * { content: key(content()) value(content()); }   /* each entry rewritten */
  type { label: select(::labels > #short); }             /* an entry's value, "S" */
  type { names: select(> method::id); }                  /* values */
  type { names: remove(select(> method#delete::id)); }   /* taken out */
  type { names: sort(item()); }                          /* reordered where it stands */
  type { names: move("get", first); }                    /* one item moved */
  type { first: first(select(> method)); }               /* a node, for a ref */
  type { copy: attr(id of attr(first), "none"); }        /* another node's; the fallback on none */
  type { slug: kebab(attr(id)); }                        /* converted: GetUsers, get-users */
  type { parts: words(attr(names)); }                    /* each item's words, flattened */
  method { --owner: attr(id of attr(type)); }            /* a custom attribute, from the parent */
  method { owner: var(--owner); }                        /* own, an ancestor's, @config's */
}
```

## `select()`

- It gives nodes in tree order from the rule's node. On entries it gives
  entries: a hash keeps their keys, `texts: select(::texts > #a);`, a value
  takes their values.
- Found nodes to an attribute owning child nodes are `fill-outside-map`.

## `attr()` and `var()`

- `attr(x of n)` reads node `n`'s `x`: a ref, the parent, or a node found,
  `attr(name of first(select(> method)))`.
- `attr()` reads as earlier rules left it. In a rule on a pseudo-node or an
  entry, it reads the node holding it. In a child node's `{ ... }`, it reads
  that child node, its parent by `attr(x of attr(type))`.
- `var(--x)` reads a custom attribute: the node's own, an ancestor's, or
  `@config`'s, a value or a list, `@config { --names: "Order", "Customer"; }`.

## `first()`, `last()`, `keys()`, `key()` and `value()`

- `first(list, default)` and `last(...)` give one item, the default `none` too.
- `keys()` takes a hash or nodes. `key()` and `value()` take an entry or a
  node.

## Text functions

- Each, `kebab()` to `replace-all()`, converts a text. A list converts each
  item. None gives none.
- A number or a node is `type-mismatch`.
- A map rule calling one is `conversion-in-map`.

## `kebab()`, `snake()`, `camel()`, `pascal()` and `constant()`

- A text's words in a case: `get-users`, `get_users`, `getUsers`, `GetUsers`,
  `GET_USERS`.
- Words split where the case changes, or at a `-`, `_` or space.

## `title()`, `sentence()`, `upper()` and `lower()`

- `title()` gives `Get Users`, `sentence()` `Get users`.
- `upper()` and `lower()` change every letter and split nothing.

## `plural()`, `singular()` and `article()`

- `plural()` and `singular()` change the last word, by English rules.
- `article()` puts `a` or `an` before it, by how it sounds: `an hour`, `an XML`.

## `split()`, `words()` and `without-words()`

- `split(t, separator)` gives the parts, a list. `words(t)` gives the words.
  Both flatten a list.
- `without-words(t, words...)` takes those words out, the rest as written;
  every word gone gives `""`.

## `replace()` and `replace-all()`

- `replace(t, a, b)` makes the first `a` a `b`; `replace-all()` makes every
  one.

## `concat()` and `join()`

- `concat(a, b...)` gives one text, or a list when any argument is one. A none
  is skipped.
- `join(list, separator)` gives one text, `","` without a separator.
- A map rule calling either is `conversion-in-map`.

## `nth()`, `distinct()` and `without()`

- `nth(list, n)` counts from 1, none past the end.
- `distinct(list)` keeps each item once.
- `without(list, items...)` leaves items out.
- Each takes values or nodes, a map rule too.

## `insert()`

- `insert(list, position, item)` takes `first`, `last`, `after(x)`,
  `before(x)` or a number, else puts it last.
- A map rule calling it is `conversion-in-map`.

## `to-sorted()`, `sort()` and `item()`

- `to-sorted(list, key)` gives the list in its keys' order.
- `sort(key)` reorders the list or hash its attribute holds, in a source or map
  rule.
- `item()` is each item in the key. Numbers or texts, equal keys keep their
  order, a none key goes last.
- Mixing numbers and texts is `call-failed`.

## `move()`

- `move(item, position)` moves one item of the list or hash its attribute
  holds, in a source or map rule.
- A text names a value, an entry's key or a node's exact ID. `#name` names a
  node as a selector does.
- Positions as `insert()`'s. A list or hash lacking the item stays as it is.
