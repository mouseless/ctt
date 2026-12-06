# Declaration

> [!WARNING]
>
> Not built yet:
>
> - `content` giving a `node` its type on the target
> - JSON values
> - every other value: built are literals, `auto`, `none`, `empty`, commas, a
>   hash's entries, a child node's `{ ... }` or `auto { ... }`, key or type
>   name, and calls

A declaration in a [rule](rule.md) gives an attribute a value. The attribute's
type decides what the value can be ([Attribute](attribute.md)).

A declaration can also set a custom attribute such as `--name` for
[`var()`](functions/var.md). It holds a value, a list, entries or JSON, never a
node. Bare text is [`unquoted-text`](errors.md#unquoted-text), and `auto`, with
nothing to fill, is a [syntax error](errors.md#syntax-error).

[`!default`](#default) and an order go before the `;` or a node's `{`. After a
bare node, they go before its `,`.

A call that gives nodes to a custom attribute is a
[type mismatch](errors.md#type-mismatch) when the rules are checked. Such calls
are `attr(class)`, or a `select()` that doesn't end on `::x`. But
`attr(id of attr(class))` gives a value, so it's fine.

Below, these names stand for the following:

- `NAME`: an attribute's [name](sheet.md#names)
- `CUSTOM-NAME`: a custom attribute's name, which starts with `--`
- `TYPE`: a node type's name
- `WS`: whitespace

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
  │ ╰─ <key> ───╯  ├─ TYPE ───┤  ╰─ !default ─╯  ╰─ <order> ─╯            │
  │                ╰─ auto ───╯                                           │
  ├─ <key> ──┬──────────┬──┬────────────┬──┬───────────┬──────────────────┤
  │          ╰─ TYPE ───╯  ╰─ !default ─╯  ╰─ <order> ─╯                  │
  ╰─ TYPE ──┬────────────┬──┬───────────┬─────────────────────────────────╯
            ╰─ !default ─╯  ╰─ <order> ─╯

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
  ui-data: auto { visible: false; }     /* <node> built as auto builds it */
}
```

A `;` with nothing before it is an empty declaration, and a block skips it.
This happens in `};` after a node, or in `;;`. Outside a block, alone in
`@source`, it's a [syntax error](errors.md#syntax-error).

## Content

`content` gives what a [pseudo-node](selector.md#pseudo-nodes) holds. In a rule
that selects a node, it's that node's own `content` attribute, like any other:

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

On a pseudo-node:

- `empty` clears it, and an entry keeps its key
- `auto` keeps an entry as it is
- a node is added as any declaration adds one

A hash's entry given a new key is replaced by it. It takes the place of an entry
that already holds that key. Given no value, it's dropped, as `none` drops it.

[`content()`](functions/content.md) reads what the rule reads from. So only a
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
──┬─ <value> ─────────────────────────┬──▶
  ├─ auto ────────────────────────────┤
  ╰─ <listed> ──┬─ , ── <listed> ─┬───╯
                ▲                 ▼
                ╰─────────────────╯

<value> =
──┬─ <item> ───┬──▶
  ├─ none ─────┤
  ├─ empty ────┤
  ╰─ <call> ───╯

<listed> =
──┬─ <item> ───┬──▶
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
quotes, as in `title: "orders";`, and is never
[left bare](errors.md#unquoted-text). Two texts side by side are a
[hash](collection.md#hash) entry and are never joined. `concat()` joins them.

A name is one of these:

- a node type
- a reserved word: `true`, `false`, `auto`, `none` to remove an attribute, or
  `empty` to give its type's empty value ([below](#auto-none-and-empty))
- a built-in option's keyword, such as [export](export.md)'s `dialect: plain`
- an [enum](attribute.md#values)'s value, as in `severity: high;`

Commas make a list with [no brackets](errors.md#bracket-list), as CSS writes
`font-family`: `page-sizes: 5, 10, 25;`. A hash takes entries, never a list
([type mismatch](errors.md#type-mismatch)).

A call among a list's items gives its value in its place. A list spreads its
items there, and none adds nothing, as in [`concat()`](functions/concat.md):

```css
class { aliases: "Sale", upper(attr(name)); }        /* "Sale", "ORDER" */
class { aliases: attr(name), split(attr(note), ","); }
```

`auto`, `none` and `empty` stand alone, as CSS's `inherit` does. So do the calls
that change a list instead of giving one: [`append()`](functions/append.md),
[`move()`](functions/move.md), [`remove()`](functions/remove.md) and
[`sort()`](functions/sort.md). One of them among a list's items, or in a
call, is a [syntax error](errors.md#syntax-error):

```css
class { aliases: "Sale", auto; }               /* error */
class { aliases: "Sale", remove("X"); }        /* error */
class { title: join(append("X"), ", "); }      /* error */
class { aliases: "Sale"; aliases: auto; }      /* two declarations */
```

`auto` goes only to a declaration. A call takes `none` (nothing) and `empty`,
but `auto` means nothing there, so it's a
[syntax error](errors.md#syntax-error):

```css
class { title: first(empty); }           /* none, as an empty list has no first */
class { title: attr(name, none); }       /* as attr(name) */
class { title: first(auto); }            /* error */
```

## Applies to

A rule gives an attribute only to the nodes whose type has it. A rule whose
selector names a node type may give only that type's attributes. Any other is a
[build error](errors.md#unknown-attribute).

A rule that names no type, such as `#order` or `*`, skips the nodes whose type
lacks the attribute. CSS ignores a property that doesn't apply in the same way.
But at least one node it hits must have it, unless the rule is `!optional`:

```css
class#order { color: "red"; }   /* an error: class has no color */
#order { dir: "rtl"; }          /* nodes without dir are skipped */
#order { abstrct: true; }       /* an error: no node #order hits has abstrct */
```

When a rule names no type, its value must suit every node type that has the
attribute. Otherwise it's a [type mismatch](errors.md#type-mismatch). `empty`
gives each node its own type's empty value.

`cttt check` judges that against the schema's node types, without the tree. A
hash's entry is only in the tree. So a rule that reaches one judges its value as
it runs: `parent > #n { content: "n" "s"; }` fails there when `nums` holds
numbers.

## `auto`, `none` and `empty`

Each stands for a value that its attribute's type works out:

- `auto`: its default, or what the node that builds it gives
- `none`: no value
- `empty`: its type's empty value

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

`auto` gives a value only to a node that lacks one. A `none` after an `auto`
cancels what the `auto` asked for. Where there's no default, `auto` asks for
one. A required attribute still needs a rule's value, and an optional one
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

A mark works the same, and `mark` defaults to `true`. `empty` on a type with no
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

Each type's page has the details:

- [Values](attribute.md#values)
- [Collections](collection.md)
- [Marks](extension.md#marks)
- [Child nodes](extension.md#child-nodes)
- [References](cross-link.md#references)
- [Relations](cross-link.md#relations)

## `!default`

`!default` gives a value only where the attribute has none, as `auto` reads it.
An empty value is still a value, so it stays. That holds for a tree's `""`, `0`
or `[]`:

```css
@source tree {
  "classes": [
    { "id": "Order", "title": "" },
    { "id": "Invoice" }
  ]
}

@source {
  class { title: "Untitled" !default; }   /* Invoice only: Order keeps "" */
}
```

It's read as the declaration runs, in [run order](layer.md#run-flow). An
earlier declaration's value makes it skip, and a later plain one still wins
over it:

```css
class#order { title: "A"; }                 /* gives A */
class#order { title: "B" !default !+10; }   /* skipped: title has A */
class#order { title: "C" !+20; }            /* wins over both */
```

A list of values is given where the attribute has none. A list holding `[]`
or any item keeps it:

```css
locale { aliases: "en", "fr" !default; }   /* a locale with no aliases only */
```

A call that changes the list follows the same rule. It runs only where the list
is missing. So [`append()`](functions/append.md) makes the list there, and
[`remove()`](functions/remove.md) changes nothing:

```css
locale { aliases: append("en") !default; }   /* a locale with no aliases gets en */
locale { aliases: remove("en") !default; }   /* changes nothing */
```

A keyed write goes by key, as each adds to what's there. A hash's entry or a
list's node is given where the hash or list lacks that key. What else it holds
doesn't matter. Where it has the key, the write is skipped.

On entries, `!default` covers the whole declaration, and each entry is checked
by its own key. On nodes, each node carries its own `!default` before its `{`,
as its order does:

```css
class {
  texts: "Order" "Commande", "Invoice" "Facture" !default;   /* each by its key */
  tags: "new" !default { text: "New"; }, "hot" { text: "Hot"; };   /* new if missing */
}
```

A bare node takes it after its key and type, before its `,` or `;`, then its
order:

```css
class { tags: "new" !default !override; }   /* a key alone */
class { tags: "new" tag !default; }         /* a key and a type */
```

A node without a key has no key to check. It's given where the list has none,
as a list of values is. It's skipped where the list holds anything, even `[]`.
`!default` alone names no node, so it's a
[syntax error](errors.md#syntax-error):

```css
class { tags: !default { text: "Sale"; }; }       /* a class with no tags only */
class { tags: tag !default { text: "Sale"; }; }   /* the same, its type named */
class { tags: tag !default; }                     /* the same, an empty tag */
class { tags: !default; }                         /* syntax-error: no node */
```

A rule's custom attribute takes it where [`var()`](functions/var.md) gives none
on that node. A value from an ancestor or from [`@config`](config.md) counts:

```css
class#order { --page-name: "orders"; }
method { --page-name: "methods" !default; }   /* Order's methods keep orders */
```

In a [map rule](target.md#map-rules), it attaches only where nothing is attached
yet. In a target rule, it gives only where the target node has none. A block on
attachments builds only on an attachment that nothing has built on yet:

```css
@map {
  input { text: select(> #input) !default; }   /* nothing attached yet only */
}

@target {
  page { title: "Untitled" !default; }   /* a page with no title only */
}
```

`!default` twice is a [syntax error](errors.md#syntax-error), as a second order
is. `cttt inspect` shows a skipped one as `! nothing changed`, as it shows
`auto`'s skip.

## Phases

A declaration runs in one of two phases, picked by its attribute's type:

- a build decides what exists: it gives a mark, a child node, a ref or a
  relation
- a configure edits what exists: it gives a primitive its value

Builds run before configures, as [Layer](layer.md#phases) details:

```css
class#order {
  entity: auto;   /* a build: a mark */
  rank: 1;        /* a configure: a primitive */
}
```

## Building child nodes

On a node that doesn't have the child node yet, its `{ ... }` is short for two
rules, one per [phase](#phases). The first builds it empty, and the second gives
what the block says:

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

`auto` before the block builds the node as [`auto`](#auto-none-and-empty)
does, its defaults given. Then the block configures it:

```css
class#order {
  ui-data: auto { prop: "order"; }
}

/* says the same, while class#order has no ui-data */
class#order {
  ui-data: auto;                  /* build: its defaults, visible among them */
  > ui-data { prop: "order"; }    /* configure: its attributes */
}
```

A node that has the child node keeps it, as `auto` gives only what's missing.
So the block edits it and never renews it, unlike `{ ... }`.

A `node` or a family has no type for `auto` to build. There `auto` asks for
one, so `auto { ... }` is a [type mismatch](errors.md#type-mismatch). Write the
type, as in `data-table { ... }`.

Rules build child nodes and never take existing ones. On the source they enrich
the tree: they build, renew or empty a node, but never move one. Only a
[map rule](target.md#map-rules) fills an attribute with nodes found elsewhere.

A source or target rule that gives existing nodes to an attribute owning child
nodes [fails](errors.md#fill-outside-map). A [ref](cross-link.md#references)
points at them instead:

```css
class#invoice { methods: select(:root class#order > method); }     /* fill-outside-map */
class#invoice { approvals: select(:root class#order > method); }   /* a ref(method)*: fine */
```

### A single child node

A node may already have the child node, from the tree or an earlier rule. Then
its `{ ... }` renews the child in the build phase. That drops all the child
holds, the child nodes below it included. The block's attributes are given in
configure.

So blocks of one tier keep each other's configured values, as all renew before
any configures. They don't keep the marks and child nodes a block builds: a
later block drops them. A later tier's block drops all an earlier tier gave.

Its ID stays unless a key gives one. The tree's ID is kept. A generated one
comes out the same, as it's generated again from the same place.

A rule that selects the node edits it instead, even one a block built in the
same tier. [`!default`](#default) builds it only where there's none:

```css
class#order { ui-data: { title: "Order"; } }                         /* builds or renews it */
class#order { ui-data: "main" { title: "Order"; } }                  /* the same, its ID main */
class#order ui-data { title: "Order"; }                              /* edits it */
dialog::content > * { value: context !default { key: "parent"; } }   /* only if none */
```

### A list of child nodes

A list of child nodes is written by its entries, as
[Collection](collection.md#child-nodes) shows.

### From JSON

A JSON object can be given to a node's pseudo-node, written in place or given
by a function. It adds the node in the build phase. Then it sets the node's
attributes from the JSON in the configure phase, as the tree reads JSON. The
JSON is checked against the node's type, and the type's defaults are filled in.

JSON written in a sheet is a node's whole data, so it needn't repeat the
defaults. A `{ ... }` block, by contrast, gives only what it says.

A node, in turn, reads as its JSON wherever an object goes, such as a function's
argument or a node's pseudo-node. Its JSON never holds its
[parent](tree.md#parent):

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
