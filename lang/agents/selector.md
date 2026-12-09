# Selector

Selectors, in short; `cttt help language` has the rest,
`cttt help selector <name>` one section, the names of one heading sharing it.

## `type` `id`

- `type`, `*`, `:root`: a node type, any node, the top node.
- `#order`: an ID, kebab-case; `#Order` is `unexpected-character`.
  `#(attr(plural))`: the ID a call gives, matched exactly.
- In `#(...)` and an operand, `attr()` and `var()` read the node being tested,
  `current()` the rule's node, `scope()` the node at `:scope`.

## `attr`

- `[name="Order"]`, `^=`, `$=`, `*=`: equals, starts, ends, contains; numbers
  and booleans bare.
- `[aliases~="Sale"]`: a list holding the value.
- `[severity=high]`, `[levels~=high]`: an enum's name bare, found by its kebab
  case, `` [method=`GET`] `` exactly. A name outside the list, a quoted one,
  `^=` or `<` is `type-mismatch`; a bare name against no enum `unquoted-text`.
- `[size=3]`, `[size=unset]`: a union takes what any of its types takes; a
  node held fails a matcher. On a union holding a node type, `[title]` and
  `.title` pass on a node or a truthy value, and `[title#x]` or
  `.title([text])` test the node, a value failing them. `page > label` reaches a union's nodes, its list's too.
- `[rank]`: truthy, not `[]`. `[rank>=2][rank<5]`: a range of numbers.
- `[label=attr(id)]`: an operand a call gives; one reading the attribute it's
  compared with warns `self-comparing-operand`.
- `[mate=current()]`, `[keys~=current()]`: a call giving a node, against a ref
  or a relation; none never matches.
- `[label=none]`, `[aliases=empty]`: missing; the type's empty value, `{}` on
  `json`. A held JSON null is `[settings=json(null)]`, which `=none` never
  matches.
- On `json`, an operand is `json()`, and `=` compares whole values; a bare
  operand, `^=` or `<` is `type-mismatch`, `.settings` `extension-selector`.
  `json(null)`, `false`, `0`, `""`, `[]` and `{}` are falsy for `[settings]`.
- `.entity`: a truthy mark or a present child node; on a relation it's
  `extension-selector`.
- `..display`, `:rel(display)`: the node holding relation `display`, set; the
  attribute is the relation's, never its role. `.displayed` on the far end is
  the role: `type..display`, `property.displayed`; `property:rel(display)` is
  `unknown-attribute`, the property holding no `display`. A test after it is the
  holder's: `type..display[name="Name"]` tests the type's name; the far end's is
  `type:has(::display -> [name="Name"])`.
  `.ui-route([path="orders"])`: a child node passing the inside.
- `parameter[method[type#order]]`: across a child node, a ref or the parent;
  nests.
- Anything after a value, `of S` on a list of values too, is
  `selector-on-value`: `.entity([rank#order])`.
- `selector-on-value`, `extension-selector`, and a bare name's
  `type-mismatch` or `unquoted-text`, are errors where the compound names its
  type; one naming none, `*` or `[x]`, warns and skips the types they'd fail
  on. A bare name where no type's attribute is an enum stays `unquoted-text`.

## `descendant` `child` `cross` `subsequent-sibling`

- `a b`: any depth. `a > b`: one step to a child node. `a::x -> *`: across a
  ref or a relation, or to the parent; the walk knows the type, so `*` or the
  subtypes alone, `::label -> .key`.
- `a ~ b`: a later item of the same list: `method#create ~ *` is the methods
  after create, never a property.
- `~` and `->` work on the source and in `select()`; in a map or target rule's
  own selector they're `source-only-selector`.
- `::texts > #key`: a hash's entry; `type > *` reaches entries too.
- `>` after `::x` or `::x(...)` reaches the items kept:
  `type::methods(:first-child) > method` is each type's first method.
- `a, b`: either. `& > x`: the parent rule's node, nested.

## `is` `not` `has` `scope`

- `:is(a, b)`, `:not(a)`: any of them; none of them.
- `:has(> a)`: a match below it, ref walks included.
- `:scope`, and a top-level `&`: the top node; in `select()`, the rule's. A
  `:has()` keeps it: it doesn't move to the node `:has()` tests.
- `select()` searches below the rule's node, so a selector it takes starts at
  the nodes there: `select(:has(> property) > method)` tests each node below,
  finding none on a type; `select(:scope:has(> property) > method)` tests the
  rule's own node.

## `first-child` `last-child` `only-child` `nth-child` `nth-last-child`

- `:first-child`, `:last-child`, `:only-child`: the first, the last, alone in
  its list.
- `:nth-child(2)`, `:nth-last-child(2)`: the second from the start, from the
  end.
- `:nth-child(1 of [kept])`: the first of those matching `[kept]`.
- `::tags(:first-child)`: the list's first item, a value too.
  `:has(::tags(:nth-child(3)))`: three items or more.
- A position counts from 1 in the node's own list; an attribute that isn't a
  list is a list of one; `:nth-child(0)` is a `syntax-error`.

## `some` `every`

- `:some(var(--a), #(item()))`, `:every(var(--a), [x~=item()])`: some, every
  item of the list passes.
- They take a list, then subtype selectors for the node itself; a type or a path
  goes inside `:is()`, else it's a `syntax-error`.
- `item()` reads the item, the innermost when they nest; anywhere else it's
  `call-failed`.
- An empty list matches no node for `:some()`, every node for `:every()`.
