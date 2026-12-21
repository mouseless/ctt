# Function

Wrong argument: `call-failed`. A list where one value goes: its item, none if
empty, more `too-many-values`.

```cttl
@import source { schema: "./source.schema.json"; tree: "./source.json"; }
@source schema { type { names: string*; slug: string?; } }
@source {
  type { names: select(> method::id); }
  type { names: remove(select(> method#delete::id)); }
  type#order { names: move("Cancel", first); }
  type { slug: kebab(attr(id)); }
}
```

## `select`

- Nodes in tree order from the rule's node; `:root` from the top, `:scope` the
  rule's node. Entries: a hash keeps keys, `texts: select(::texts > #a);`, a
  value takes values. A map's `select()` sees nodes as source rules left them.
- Found nodes into a child-node attribute: `fill-outside-map`.

## `attr` `var`

- `attr(x of n)`: node `n`'s `x` (ref, relation, parent, found); to-many: a
  list, `attr(name of first(select(> method)))`. Several nodes:
  `too-many-nodes`, `select(> method::name)` giving their names; a value:
  `call-failed`. On a `node`,
  `x` some type has; none if lacking.
- `attr()` reads as earlier rules left it; on a pseudo-node or entry, its
  holder's; in a child's `{ ... }`, the child's.
- `var(--x)`: custom attribute of the node, an ancestor or `@config`, a value
  or a list, `@config { --names: "Order", "Customer"; }`. In a target rule,
  the target's (`select()` too); `source-var(--x)` the source's, so
  `scope(source-var(--x))` is the rule's source's.

## `json`

- `json(...)`: strict JSON; a call, comment or trailing comma is `invalid-json`.
- `json(call)`: list array, hash object; node `type-mismatch`. As a
  `sort()`/`to-sorted()` key: `call-failed`.

## `boolean` `enum` `number` `string`

- No implicit conversion: `type-mismatch`, its tip naming the call.
  `string()` makes text, of a number its digits, `"20"`, of an enum its name,
  `unset`; `number()`,
  `boolean()` (`"true"`/`"false"`), `enum()` read text.
- Unreadable text at run: `type-mismatch`; two enum names in kebab-case:
  `ambiguous-name`; `enum()` with no enum there: `call-failed`.
- An enum name goes where text goes, uncalled. In a map rule:
  `conversion-in-map`.

## `first` `last` `keys` `key` `value`

- `first(list, default)`, `last()`: one item; default `none` or a call,
  `first(select(> property#name), first(select(> property)))`.
- `keys()`: hash or nodes, text `call-failed`; `key()`, `value()`: entry or
  node.

## `text`

- Converts text, each list item; none stays none. Number, boolean or node:
  `type-mismatch`, so `kebab(string(x))`.
- Any, `plural()` and the rest too, `concat()`, `join()`, `with()` in a map
  rule: `conversion-in-map`.

## `kebab` `snake` `camel` `pascal` `constant`

- `get-users`, `get_users`, `getUsers`, `GetUsers`, `GET_USERS`; splits at case
  change, `-`, `_`, space.

## `title` `sentence` `upper` `lower`

- `Get Users`, `Get users`; `upper()`, `lower()` split nothing.

## `plural` `singular` `article`

- Change the last word (English); `article()` adds `a`/`an` by sound: `an hour`.

## `split` `words` `without-words`

- `split(t, sep)`, `words(t)` flatten lists, keeping case: `Change`,
  `Quantity`. `without-words(t, w...)`: all gone `""`.

## `replace` `replace-all`

- `replace(t, a, b)`: first `a`; `replace-all()`: every one.

## `concat` `join`

- `concat(a, b...)`: text, a list if any argument is; none skipped.
  `join(list, sep)`: `","` default.

## `nth` `distinct` `without`

- `nth(list, n)` from 1, none past end. `without(list, "a", "b")` drops each
  item given. All take values or nodes, map rules too.

## `with`

- `with(list, position, item)`: `first`, `last`, `after(x)`, `before(x)`,
  number; else last. `x` naming no item warns `missing-item`; a call there
  gives several, after the last held, before the first,
  `after(var(--marks))`.

## `to-sorted` `sort` `item`

- `to-sorted(list, key)`; `sort(key)` in place, source or map rule. `item()`:
  each item. Equal keys keep order, none last; mixed numbers and texts:
  `call-failed`.

## `move`

- `move(item, position)` in place, source or map rule; positions as `with()`.
  Item: a text, `#id`/`#key` (where a text is `type-mismatch`), a call for
  several, moving together in the list's order: `move(select(>
  property.key), first)`, `move(#total, before(select(> property.audit)))`.
- All missing: the list stays, and the run warns `missing-item`, unless
  `!allow-missing-item` after a rule's selector, `type !allow-missing-item {
  ... }`, or an at-rule's name, `@source !allow-missing-item { ... }`; after a
  declaration: `syntax-error`.

