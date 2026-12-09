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
  type { names: sort(item()); }
  type#order { names: move("Cancel", first); }
  type { first: first(select(> method)); }               /* a node, for a ref */
  type { copy: attr(id of attr(first), "none"); }        /* another node's; the fallback on none */
  type { slug: kebab(attr(id)); }
  type { parts: words(attr(names)); }
  method { --owner: attr(id of attr(type)); }
  method { owner: var(--owner); }
}
```

## `select`

- Nodes in tree order from the rule's node; on entries, entries: a hash keeps
  their keys, `texts: select(::texts > #a);`, a value takes their values.
- Found nodes to an attribute owning child nodes are `fill-outside-map`.

## `attr` `var`

- `attr(x of n)` reads node `n`'s `x`: a ref, a relation, the parent, or a node
  found, `attr(name of first(select(> method)))`; a to-many gives the list. `of`
  takes one node: `attr(name of select(> method))` on several is
  `too-many-nodes`; `select(> method::name)` gives their names.
- `attr()` reads as earlier rules left it; in a rule on a pseudo-node or an
  entry, the node holding it; in a child node's `{ ... }`, that child node.
- `var(--x)` reads a custom attribute: the node's own, an ancestor's, or
  `@config`'s, a value or a list, `@config { --names: "Order", "Customer"; }`.
  In a target rule it's the target node's, inside `select()` too;
  `source-var(--x)` reads a source's there, as `var()` would in a source rule,
  so `scope(source-var(--x))` is the rule's source's.

## `json`

- `json(...)` gives JSON for a `json` attribute: `json({ "rows": 10 })`,
  `json([1, 2])`, `json("compact")`, `json(null)`; strict, so a call, a comment
  or a trailing comma inside is `invalid-json`.
- `json(call)` makes the call's value JSON: a text, a number or a boolean as
  itself, a list an array, a hash an object; a node is `type-mismatch`.
- JSON has no order: a `sort()` or `to-sorted()` key giving it is
  `call-failed`.

## `boolean` `enum` `number` `string`

- Nothing converts by itself: `string(attr(rank))` gives a number or a boolean
  as text; `number()`, `boolean()` and `enum()` read a text as a number, as
  `"true"` or `"false"`, as an enum's name. Without the call it's
  `type-mismatch`, its tip naming the call.
- The run judges the text on each node: one that doesn't read is
  `type-mismatch`, `enum()`'s spelling two names kebab-case to
  `ambiguous-name`. `enum()` where no enum goes is `call-failed`.
- An enum's name goes where a text goes, as text, with no call.
- A map rule calling one is `conversion-in-map`.

## `first` `last` `keys` `key` `value`

- `first(list, default)` and `last(...)` give one item, the default `none` too.
  The default may be a call, as a ref's fallback is one node:
  `first(select(> property#name), first(select(> property)))`.
- `keys()` takes a hash or nodes, a text being `call-failed`; `key()` and
  `value()` an entry or a node.

## `text`

- Each text function converts a text; a list converts each item; none gives
  none. A number or a boolean is `type-mismatch`, so `string()` goes first,
  `kebab(string(attr(rank)))`; a node is too.
- A map rule calling one, `concat()`, `join()` or `insert()` is
  `conversion-in-map`.

## `kebab` `snake` `camel` `pascal` `constant`

- A text's words in a case: `get-users`, `get_users`, `getUsers`, `GetUsers`,
  `GET_USERS`. Words split where the case changes, or at a `-`, `_` or space.

## `title` `sentence` `upper` `lower`

- `title()` gives `Get Users`, `sentence()` `Get users`; `upper()` and `lower()`
  change every letter and split nothing.

## `plural` `singular` `article`

- `plural()` and `singular()` change the last word, by English rules;
  `article()` puts `a` or `an` before it, by how it sounds: `an hour`, `an XML`.

## `split` `words` `without-words`

- `split(t, separator)` gives the parts, `words(t)` the words; both flatten a
  list.
- `without-words(t, words...)` takes those words out, the rest as written; every
  word gone gives `""`.

## `replace` `replace-all`

- `replace(t, a, b)` makes the first `a` a `b`; `replace-all()` every one.

## `concat` `join`

- `concat(a, b...)` gives one text, or a list when any argument is one; a none
  is skipped.
- `join(list, separator)` gives one text, `","` without a separator.

## `nth` `distinct` `without`

- `nth(list, n)` counts from 1, none past the end; `distinct(list)` keeps each
  item once; `without(list, items...)` leaves items out.
- Each takes values or nodes, a map rule too.

## `insert`

- `insert(list, position, item)` takes `first`, `last`, `after(x)`, `before(x)`
  or a number, else puts it last; an `after(x)` or `before(x)` naming no item
  warns `missing-item`. `x` is a value or a call, its values each: after the
  last held, before the first: `after(var(--marks))`.

## `to-sorted` `sort` `item`

- `to-sorted(list, key)` gives the list in its keys' order; `sort(key)` reorders
  the list or hash its attribute holds, in a source or map rule.
- `item()` is each item in the key. Numbers or texts, equal keys keep their
  order, a none key goes last; mixing numbers and texts is `call-failed`.

## `move`

- `move(item, position)` moves items of the list or hash its attribute holds,
  in a source or map rule; positions as `insert()`'s.
- The item, and `after()`'s or `before()`'s, is what `remove()` takes: a text
  names a list's value; `#name` names a node by its ID or an entry by its key,
  as a selector does, and a text there is `type-mismatch`; a call, `var()` or
  `select()`, gives several, moving together in the list's order:
  `move(select(> property.key), first)`,
  `move(#total, before(select(> property.audit)))`.
- A list or hash lacking every item stays as it is, and the run warns
  `missing-item`; `!allow-missing-item` on a rule meant to miss, after its
  selector, `type !allow-missing-item { ... }`, or on an at-rule, `@source
  !allow-missing-item { ... }`; after a declaration it's a `syntax-error`. A
  map's `select()` sees nodes in the order source rules left them.
