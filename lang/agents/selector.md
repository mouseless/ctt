# Selector

Selectors in brief; more in `cttt help language`.

## `type` `id`

- `type`, `*`, `:root`. `#order`: a kebab-case ID, else
  `unexpected-character`; `#(attr(x))`: one a call gives, matched exactly as
  the tree writes it, `#("OrderLine")`. A generated ID: its first 6 hex
  digits, `#x284f2c`, or whole in backticks.
- `*panel` (`:family(panel)`): a node of any member of family `panel`; a
  family's name as a type, `panel`, is `unknown-name`. A rule on it setting an
  attribute some member lacks warns `unknown-attribute` and skips that member,
  `*panel !allow-unknown-attribute { ... }` quiet; one no member has errors.
- In `#(...)` and operands, `attr()`/`var()` read the tested node, `current()`
  the rule's, `scope()` the `:scope` node.

## `attr`

- `[name="Order"]`, `^=`, `$=`, `*=`, `[tags~="a"]`, `[rank>=2][rank<5]`;
  `[rank]` truthy, not `[]`; numbers, booleans bare. `>`, `<` test numbers; a
  text or an enum's name fails them, no warning.
- Enums: `[severity=high]` by kebab case, `` [method=`GET`] `` exact. An
  unlisted or quoted name, `^=` or `<` is `type-mismatch`; a bare name with no
  enum, `unquoted-text`.
- Unions match any member's value; a node fails a matcher. `[title]`,
  `.title` pass a node or truthy value; `[title#x]`, `.title([text])` test
  the node.
- `any`: `[a="x"]` text, `[a>3]` numbers, `[a]` truthy; `.a` is
  `extension-selector`.
- `[label=attr(id)]` reading the compared attribute warns
  `self-comparing-operand`. `[mate=current()]`: a node against a ref.
- `[x=none]` missing, `[x=empty]` empty; a held null is `[x=json(null)]`.
- `json` compares whole, `[x=json(...)]`; a bare operand, and `^=` or `<` even
  with `json()`, is `type-mismatch`, `.settings` `extension-selector`.
  `json(null)`, `0`, `""`, `[]`, `{}` falsy.
- `.entity`: a truthy mark or present child; on a relation,
  `extension-selector`.
- `..display`, `:rel(display)`: the relation's holder, a test after it the
  holder's, `type..display[name="Name"]`; the far end's is
  `type[display[name="Name"]]` or `type:has(::display -> [name="Name"])`.
  `.displayed` is the far end's role (`:rel()` there is `unknown-attribute`).
- `.route([path="x"])`, `a[b[c]]`: across a child, ref, relation or parent.
- Anything after a value is `selector-on-value`. These errors only warn where
  the compound names no type (`*`, `[x]`).

## `descendant` `child` `cross` `subsequent-sibling`

- `a b` any depth; `a > b` a child, a hash's entries too: `type > * { content:
  "k" "v"; }` gives the entries, skipping child nodes with no `content`;
  `a::x -> *` across a ref, relation or to the parent, which a space or `>`
  never walks, `*` there knowing the type, `::label -> .key`; `a ~ b` later in
  the same list, `method#create ~ *` the methods after create; `a, b` either;
  `& > x` nested.
- `~` and `->` outside the source and `select()` are `source-only-selector`.
- `::texts > #key` a hash entry; `::x(...) > b` the kept items,
  `type::methods(:first-child) > method` each type's first method.

## `is` `not` `has` `scope` `source-is` `source-not` `source-has`

- `:is(a, b)`, `:not(a)`; `:has(> a)` a match below, ref walks included;
  `:has(::tags(:nth-child(3)))` three items or more.
- On a target, `:is(page *)`, `:not(form-page *)`: its own built ancestors and
  type; `:source-is()`, `:source-not()`, `:source-has()` read its source whole;
  on a node with no source, `:source-not()` holds; more in the target page's
  `selector`.
- `:scope`, top-level `&`: the top node; in `select()`, the rule's, which
  `select()` searches below: `select(:has(> property) > method)` tests each
  node below, `select(:scope:has(> property) > method)` the rule's own.

## `first-child` `last-child` `only-child` `nth-child` `nth-last-child`

- `:first-child`, `:last-child`, `:only-child`, `:nth-child(2)`,
  `:nth-last-child(2)`, `:nth-child(1 of [kept])`: from 1; a non-list is a
  list of one; `:nth-child(0)` is a `syntax-error`. Under `:has()`, a count:
  `type:has(> property:nth-child(3))` three properties or more.
- `::tags(:first-child)`: a list's first item.

## `some` `every`

- `type:some(var(--names), #(item())) { ... }`, `:every(...)`: some, every item
  passes. A type or path needs `:is()`, else `syntax-error`. `item()` is the
  innermost item, elsewhere `call-failed`. Empty: `:some()` none, `:every()`
  all.
