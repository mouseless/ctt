# Declaration

> [!WARNING]
>
> Not built yet: `!default`, `content` giving a `node` its type on the target,
> JSON values, and every value but literals, `auto`, `none`, `empty`, commas, a
> hash's entries, a child node's `{ ... }`, key or type name, and the calls
> [Function](function.md) counts as built.

A declaration in a [rule](rule.md) gives an attribute a value, its type deciding
what the value can be ([Attribute](attribute.md)), or sets a custom attribute,
`--name`, for [`var()`](function.md#var): a value, a list, entries or JSON,
never a node. `!default` and an order go before the `;`, or before a node's `{`.

A call giving nodes to a custom attribute, `attr(class)` or a `select()` not
ending on `::x`, is a [type mismatch](errors.md#type-mismatch) as the rules are
checked; `attr(id of attr(class))` gives a value.

Below, `NAME` is an attribute's [name](sheet.md#names), `CUSTOM-NAME` a custom
property's, `--` first, `TYPE` a node type's, and `WS` whitespace:

```text
<declaration> =
──┬─ NAME ── : ── WS ──┬─ <values> ──┬──┬────────────┬──┬───────────┬── ; ──┬──▶
  │                    ├─ <entries> ─┤  ╰─ !default ─╯  ╰─ <order> ─╯       │
  │                    ├─ <json> ────╯                                      │
  │                    ╰─ <nodes> ──────────────────────────────────────────┤
  ╰─ <custom-attribute> ────────────────────────────────────────────────────╯

<custom-attribute> =
CUSTOM-NAME ── : ── WS ──┬─ <values> ──┬──┬────────────┬──┬───────────┬── ; ──▶
                         ├─ <entries> ─┤  ╰─ !default ─╯  ╰─ <order> ─╯
                         ╰─ <json> ────╯

<json> =
──┬─ JSON-OBJECT ─┬──▶
  ├─ JSON-ARRAY ──┤
  ├─ <literal> ───┤
  ╰─ null ────────╯

<nodes> =
──┬── <node> ──┬──▶
  ▲            ▼
  ╰───── , ────╯

<node> =
──┬─┬───────────┬──┬──────────┬──┬────────────┬──┬───────────┬── <block> ─┬──▶
  │ ╰─ <key> ───╯  ╰─ TYPE ───╯  ╰─ !default ─╯  ╰─ <order> ─╯            │
  ├─ <key> ──┬──────────┬─────────────────────────────────────────────────┤
  │          ╰─ TYPE ───╯                                                 │
  ╰─ TYPE ────────────────────────────────────────────────────────────────╯

<key> =
──┬─ STRING ─┬──▶
  ╰─ <call> ─╯

<entries> =
──┬── <entry> ──┬──▶
  ▲             ▼
  ╰────── , ────╯

<entry> =
<key> ──┬─ <item> ─┬──▶
        ╰─ <call> ─╯
```

| Nonterminal | Defined in                       |
| ----------- | -------------------------------- |
| `<values>`  | [Values](#values)                |
| `<item>`    | [Values](#values)                |
| `<literal>` | [Attribute](attribute.md#values) |
| `<order>`   | [Layer](layer.md#orders)         |
| `<block>`   | [Rule](rule.md)                  |
| `<call>`    | [Function](function.md)          |

```css
class {
  title: "Order";                       /* NAME, <values> */
  aliases: "Sale", "Deal";              /* <values>, a list */
  texts: "Order" "Commande";            /* <entries>: a key, then its value */
  --page-name: attr(id);                /* CUSTOM-NAME */
  settings: { "rows": 10 };             /* <json> */
  defaults: null;                       /* <json>: JSON's null */
  label: "Order" !default !override;    /* !default, then <order> */
  tags: "new" { text: "New"; }, tag;    /* <nodes>: a key and a block, a TYPE */
  ui-data: { visible: false; }          /* <node> ending with }, no ; */
}
```

A `;` with nothing before it is an empty declaration, and a block skips it, as
in `};` after a node or `;;`. Alone in `@source`, outside a block, it's a
[syntax error](errors.md#syntax-error).

## Content

`content` gives what a [pseudo-node](selector.md#pseudo-nodes) holds. On a rule
selecting a node, it's that node's own `content` attribute, as any other:

```css
page::path { content: "orders"; }                  /* page { path: "orders"; } */
page-title::actions(:method) { content: button; }  /* actions attached to a method */
input::content { content: textarea; }              /* input { content: textarea; } */
```

On either tree, `::x { content: ...; }` gives what `x: ...;` gives on the node
holding `x`:

```css
class::note { content: "sold"; }              /* class { note: "sold"; } */
class::methods { content: method { ... }; }   /* class { methods: method { ... }; } */
```

On a pseudo-node, `empty` clears it, an entry keeping its key, `auto` keeps an
entry as it is, and a node is added as any declaration adds one.

A hash's entry given a new key is replaced by it, taking the place of an entry
already holding that key, or dropped when given no value, as `none` drops it.
[`content()`](function.md#content) reads what the rule reads from, so only a
function of it changes anything:

```css
locale::texts > * { content: key(content()) title(content()); }   /* each text in title case */
locale::texts > * { content: content(); }                         /* changes nothing */
locale::texts > #hi { content: "hello" content(); }               /* hi replaced by hello */
locale::texts > #old { content: "old" attr(note); }               /* note unset: old dropped */
```

> [!IMPORTANT]
>
> On the source, `content()` reads the entry itself, so `content: content();`
> changes nothing. On the target, it reads the attachment's source, so the same
> rule gives the entry its source's value.

A selector list naming several pseudo-nodes gives each its own:

```css
class::note, class::title { content: "sold"; }   /* class { note: "sold"; title: "sold"; } */
```

## Values

```text
<values> =
──┬─ <value> ─────────────────────┬──▶
  ├─ auto ────────────────────────┤
  ╰─ <item> ──┬─ , ── <item> ─┬───╯
              ▲               ▼
              ╰───────────────╯

<value> =
──┬─ <item> ───┬──▶
  ├─ none ─────┤
  ├─ empty ────┤
  ╰─ <call> ───╯

<item> =
──┬─ STRING ──┬──▶
  ├─ NUMBER ──┤
  ╰─ NAME ────╯
```

| Nonterminal | Defined in              |
| ----------- | ----------------------- |
| `<call>`    | [Function](function.md) |

A value is a literal, a name or a [call](function.md). Text always takes double
quotes, `title: "orders";`, never [left bare](errors.md#unquoted-text), and two
texts side by side are a [hash](collection.md#hash) entry, never joined:
`concat()` joins them.

A name is a node type, one of the reserved words `true`, `false`, `auto`,
`none`, removing an attribute, and `empty`, giving it its type's empty value
([below](#auto-none-and-empty)), or a built-in option's keyword, such as
[export](export.md)'s `dialect: plain`, or an
[enum](attribute.md#values)'s value, `severity: high;`.

Commas make a list, with [no brackets](errors.md#bracket-list), as CSS writes
`font-family`, e.g. `page-sizes: 5, 10, 25;`; a hash takes entries, never a
list ([type mismatch](errors.md#type-mismatch)). `auto`, `none`, `empty` and a call
stand alone, as CSS's `inherit` does, so one among a list's items is a [syntax
error](errors.md#syntax-error):

```css
class { aliases: "Sale", auto; }               /* error */
class { aliases: "Sale"; aliases: auto; }      /* two declarations */
```

`auto` goes to a declaration alone: a call takes `none`, nothing, and `empty`,
but `auto` means nothing there, a [syntax error](errors.md#syntax-error):

```css
class { title: first(empty); }           /* none, as an empty list has no first */
class { title: attr(name, none); }       /* as attr(name) */
class { title: first(auto); }            /* error */
```

## Applies to

A rule gives an attribute only to the nodes whose type has it. One whose
selector names a node type may give only that type's attributes, any other a
[build error](errors.md#unknown-attribute).

One naming no type, `#order` or `*`, skips the nodes whose type lacks it, as CSS
ignores a property that doesn't apply, but at least one node it hits must have
it, unless the rule is `!optional`:

```css
class#order { color: "red"; }   /* an error: class has no color */
#order { dir: "rtl"; }          /* nodes without dir are skipped */
#order { abstrct: true; }       /* an error: no node #order hits has abstrct */
```

A value a rule naming no type gives must suit every node type that has the
attribute, or it's a [type mismatch](errors.md#type-mismatch), and `empty` gives
each node its own type's empty value.

`cttt check` judges that against the schema's node types, without the tree. A
hash's entry is only in the tree, so a rule reaching one judges its value as it
runs: `parent > #n { content: "n" "s"; }` fails there when `nums` holds numbers.

## `auto`, `none` and `empty`

Each stands for a value its attribute's type works out: `auto` its default, or
the node building it gives, `none` no value, and `empty` its type's empty value:

| Attribute type     | `auto`                 | `none`     | `empty`          |
| ------------------ | ---------------------- | ---------- | ---------------- |
| primitive, `json`  | its default, else asks | removes it | `0`, `""`, `{}`  |
|                    | for one                |            |                  |
| boolean, enum,     | its default, else asks | removes it | an error         |
| union              | for one                |            |                  |
| mark               | `true`, or its default | clears it  | as its primitive |
| child node         | builds it              | removes it | an empty node    |
| `node`, family     | asks for a type        | removes it | an error         |
| ref, relation      | asks for a node        | unsets it  | an error         |
| list, `*`          | its default, else `[]` | removes it | `[]`             |
| hash, `#`          | its default, else `{}` | removes it | `{}`             |

`auto` gives a value only to a node lacking one, and a `none` after an `auto`
cancels what the `auto` asked for. Where there's no default, `auto` asks for
one: a required attribute still needs a rule's value, and an optional one
becomes required:

| Declared      | On load | `auto` when missing | Missing at the end    |
| ------------- | ------- | ------------------- | --------------------- |
| `x: string;`  | missing | nothing             | an error              |
| `x: string?;` | missing | makes it required   | an error after `auto` |
| `x: "a";`     | `"a"`   | gives `"a"`         | an error              |
| `x: "a"?;`    | missing | gives `"a"`         | fine                  |

> [!NOTE]
>
> In a [map rule](target.md#map-rules), `auto` asks for an attachment, so an
> optional attribute waits for a map rule to fill it.

A mark works the same, `mark` defaulting to `true`. `empty` on a type with no
empty value is a [type mismatch](errors.md#type-mismatch).

```css
class#order {
  rank: auto;       /* its default, if it has one */
  entity: auto;     /* marked */
  ui-data: auto;    /* built */
  tags: empty;      /* [] */
  sort-by: none;    /* unset */
}
```

On the target, `auto` on attachments builds from each one's source, as
[Target](target.md#auto) shows.

Each type's page has the details: [Values](attribute.md#values),
[Collections](collection.md), [Marks](extension.md#marks), [Child
nodes](extension.md#child-nodes), [References](cross-link.md#references) and
[Relations](cross-link.md#relations).

## Phases

A declaration runs in one of two phases, by its attribute's type: a build
decides what exists, giving a mark, a child node, a ref or a relation, and a
configure edits what exists, giving a primitive its value. Builds run before
configures, as [Layer](layer.md#phases) details:

```css
class#order {
  entity: auto;   /* a build: a mark */
  rank: 1;        /* a configure: a primitive */
}
```

## Building child nodes

On a node that doesn't have the child node yet, its `{ ... }` is short for two
rules, one per [phase](#phases), building it empty, then giving what it says:

```css
class#order {
  ui-data: { visible: false; }
}

/* says the same, while class#order has no ui-data */
class#order {
  ui-data: {};                    /* build: an empty node, with its ID */
  > ui-data { visible: false; }   /* configure: its attributes */
}
```

Rules build child nodes, never take existing ones: on the source they enrich the
tree, building, renewing or emptying, never moving a node. Only a
[map rule](target.md#map-rules) fills an attribute with nodes found elsewhere.

A source or target rule giving existing nodes to an attribute that owns child
nodes [fails](errors.md#fill-outside-map); a [ref](cross-link.md#references)
points at them instead:

```css
class#invoice { methods: select(:root class#order > method); }     /* fill-outside-map */
class#invoice { approvals: select(:root class#order > method); }   /* a ref(method)*: fine */
```

### A single child node

A `{ ... }` on a node that has the child node already, from the tree or an
earlier rule, renews it in the build phase, dropping all it holds, child nodes
below it included, and gives the block's attributes in configure. So blocks of
one tier keep each other's configured values, as all renew before any
configures, but not the marks and child nodes a block builds, which a later one
drops; a later tier's block drops all an earlier tier gave.

Its ID stays unless a key gives one: the tree's is kept, and a generated one
comes out the same, generated again from the same place.

A rule selecting the node edits it instead, even one a block built in the same
tier, and `!default` builds it only while it's empty:

```css
class#order { ui-data: { title: "Order"; } }                         /* builds or renews it */
class#order { ui-data: "main" { title: "Order"; } }                  /* the same, its ID main */
class#order ui-data { title: "Order"; }                              /* edits it */
dialog::content > * { value: context !default { key: "parent"; } }   /* only if empty */
```

### A list of child nodes

A list of child nodes is written by its entries, as
[Collection](collection.md#child-nodes) shows.

### From JSON

A JSON object given to a node's pseudo-node, literal or what a function gives,
adds the node in the build phase and sets its attributes from the JSON in the
configure phase, as the tree reads JSON, checked against its type, its type's
defaults filled in: JSON written in a sheet is a node's whole data, so it
needn't repeat them, while a `{ ... }` block gives only what it says.

A node, in turn, reads as its JSON, never holding its [parent](tree.md#parent),
wherever an object goes, a function's argument or a node's pseudo-node:

```css
page { footer: { "text": "©" }; }                                               /* literal */
class#invoice { ui-data: attr(ui-data of first(select(:root class#order))); }   /* computed: order's ui-data, copied */
```

---

**Related:**

- [Rule](rule.md)
- [Attribute](attribute.md)
- [Collection](collection.md)
- [Function](function.md)
- [Layer](layer.md)
