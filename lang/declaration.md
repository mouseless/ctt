# Declaration

> [!WARNING]
>
> Not built yet: `!default`, `content`, custom properties, JSON values, and
> every value but literals, `auto`, `none`, `empty`, commas, `remove()`, a
> ref's `select()` and `first()`, and a child node's `{ ... }`.

A declaration in a [rule](rule.md) gives an attribute a value, its type deciding
what the value can be ([Attribute](attribute.md)), or sets a custom property,
`--name`, for [`var()`](function.md#var). `!default` and an order go before the
`;`, or before a node's `{`.

Below, `NAME` is an attribute's [name](sheet.md#names), `CUSTOM-NAME` a custom
property's, `--` first, `TYPE` a node type's, and `WS` whitespace:

```text
<declaration> =
──┬─ NAME ────────┬── : ── WS ──┬─ <values> ─┬──┬────────────┬──┬───────────┬──╮
  ╰─ CUSTOM-NAME ─╯             ├─ <json> ───╯  ╰─ !default ─╯  ╰─ <order> ─╯  │
                                │  ╭───────────────────────────────────────────╯
                                │  ╰── ; ────┬──▶
                                ╰─ <nodes> ──╯

<json> =
──┬─ JSON-OBJECT ─┬──▶
  ╰─ JSON-ARRAY ──╯

<nodes> =
──┬── <node> ──┬──▶
  ▲            ▼
  ╰───── , ────╯

<node> =
──┬─┬───────────┬──┬──────────┬──┬────────────┬──┬───────────┬── <block> ─┬──▶
  │ ╰─ <key> ───╯  ╰─ TYPE ───╯  ╰─ !default ─╯  ╰─ <order> ─╯            │
  ╰─ <key> ── TYPE ───────────────────────────────────────────────────────╯

<key> =
──┬─ STRING ─┬──▶
  ╰─ <call> ─╯
```

| Nonterminal | Defined in               |
| ----------- | ------------------------ |
| `<values>`  | [Values](#values)        |
| `<order>`   | [Layer](layer.md#orders) |
| `<block>`   | [Rule](rule.md)          |
| `<call>`    | [Function](function.md)  |

```css
class {
  title: "Order";                       /* NAME, <values> */
  aliases: "Sale", "Deal";              /* <values>, a list */
  --page-name: attr(id);                /* CUSTOM-NAME */
  settings: { "rows": 10 };             /* <json> */
  label: "Order" !default !override;    /* !default, then <order> */
  tags: "new" { text: "New"; }, tag;    /* <nodes>: a key and a block, a TYPE */
  ui-data: { visible: false; }          /* <node> ending with }, no ; */
}
```

## Content

`content` gives what any place holds. On a rule selecting a node itself, it
gives the place that node sits in, so the node is built as what `content` names,
on the same source:

```css
page::path { content: "orders"; }                  /* page { path: "orders"; } */
page-title::actions(:method) { content: button; }  /* positions holding a method */
*:parameter { content: textarea; }                 /* wherever a parameter sits */
```

> [!TIP]
>
> A node type may still have a `content` attribute, as an imported schema might.
> `content:` always means the place, so a rule gives the attribute through it,
> `page::content { content: "Hi"; }`, while `attr(content)`, `.content` and
> `[content]` read it as any other.

## Values

```text
<values> =
──┬─ <value> ─────────────────────┬──▶
  ╰─ <item> ──┬─ , ── <item> ─┬───╯
              ▲               ▼
              ╰───────────────╯

<value> =
──┬─ <item> ───┬──▶
  ├─ auto ─────┤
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
quotes, `title: "orders";`, never [left bare](errors.md#unquoted-text), and
never joins side by side: `concat()` joins it.

A name is a node type, one of the reserved words `true`, `false`, `auto`,
`none`, removing an attribute, and `empty`, giving it its type's empty value
([below](#auto-none-and-empty)), or a built-in option's keyword, such as
[export](export.md)'s `dialect: plain`. A schema's enum takes strings
([Attribute](attribute.md#values)).

Commas make a list, with [no brackets](errors.md#bracket-list), as CSS writes
`font-family`, e.g. `page-sizes: 5, 10, 25;`. `auto`, `none`, `empty` and a call
stand alone, as CSS's `inherit` does, so one among a list's items is a [syntax
error](errors.md#syntax-error):

```css
class { aliases: "Sale", auto; }               /* error */
class { aliases: "Sale"; aliases: auto; }      /* two declarations */
```

## Applies to

A rule gives an attribute only to the nodes whose type has it. One whose
selector names a node type may give only that type's attributes, any other a
[build error](errors.md#unknown-attribute); one naming no type, `#order` or `*`,
skips the nodes whose type lacks it, as CSS ignores a property that doesn't
apply:

```css
class#order { color: "red"; }   /* an error: class has no color */
#order { dir: "rtl"; }          /* nodes without dir are skipped */
```

A value a rule naming no type gives must suit every node type that has the
attribute, or it's a [type mismatch](errors.md#type-mismatch), and `empty` gives
each node its own type's empty value.

## `auto`, `none` and `empty`

Each stands for a value its attribute's type works out: `auto` its default, or
the node building it gives, `none` no value, and `empty` its type's empty value:

| Attribute type    | `auto`                 | `none`     | `empty`          |
| ----------------- | ---------------------- | ---------- | ---------------- |
| primitive, `json` | its default, else asks | removes it | `0`, `""`, `{}`  |
|                   | for one                |            |                  |
| boolean, enum,    | its default, else asks | removes it | an error         |
| union             | for one                |            |                  |
| mark              | `true`, or its default | clears it  | as its primitive |
| child node        | builds it              | removes it | an empty node    |
| `any` child node  | asks for a type        | removes it | an error         |
| ref, relation     | asks for a node        | unsets it  | an error         |
| list, `*`         | `[]`                   | removes it | `[]`             |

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

Each type's page has the details: [Values](attribute.md#values),
[Lists](attribute.md#lists), [Marks](extension.md#marks), [Child
nodes](extension.md#child-nodes), [References](cross-link.md#references) and
[Relations](cross-link.md#relations).

## Lists

A list's last write wins, as a single value's does ([Layer](layer.md)): a rule's
values replace it, in the order written, a value given twice kept twice, as a
list is a list, not a set. [`append()`](function.md#append) adds values at the
end instead, [`remove()`](function.md#remove) takes every match out, and `empty`
empties the list.

```css
@source {
  locale { aliases: "en"; }                  /* replace */
  locale { aliases: "en-GB", "en", "en"; }   /* replace: the last write wins, en twice */
  locale { aliases: append("en-AU"); }       /* add at the end */
  locale { aliases: remove("en"); }          /* take out, every match */
  locale#en-us { aliases: empty; }           /* empty */
  locale#en-us { aliases: append("us"); }    /* then add */
}
```

A list of child nodes is written by its entries instead, as
[below](#a-list-of-child-nodes).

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

### A single child node

A `{ ... }` on a node that has the child node already, from the tree or an
earlier rule, renews it, dropping what the tree held for it, child nodes below
it included, but not what rules give it, as renewing comes first. Its ID stays,
generated or the tree's, unless a key gives one. A rule selecting the node edits
it instead, and `!default` builds it only while it's empty:

```css
class#order { ui-data: { title: "Order"; } }                             /* builds or renews it */
class#order { ui-data: "main" { title: "Order"; } }                      /* the same, its ID main */
class#order ui-data { title: "Order"; }                                  /* edits it */
dialog::content > * { data: context-data !default { key: "parent"; } }   /* only if empty */
```

### A list of child nodes

A list of child nodes is an ordered map, as JavaScript's `Map` is: each entry
keyed by its node's ID, in the order entries came, and still a JSON array in the
tree. An entry's key comes first, text or a call giving text, then its node
type's name, which an `any` list needs, then its block, each optional but one:

```css
class#order { tags: "new" { text: "New"; }; }         /* adds new, or renews it */
class#order { tags: "new"; }                          /* new, empty */
class#order { tags: { text: "Sale"; }, tag; }         /* adds two, their IDs generated */
page { actions: "save" button { label: "Save"; }; }   /* an any list: the key, then the type */
```

A key the list holds renews that entry, as a block renews a single child node,
one given twice in a declaration too. A key goes only to a node type declaring
an ID, [never](errors.md#generated-id) one whose IDs are all generated, and an
ID inside a block is an [error](errors.md#id-edited).

A node's children each have their own ID, across all its attributes, as an HTML
page's `id`s do, so a ref ID names one node: a key another attribute's child
node holds is a [duplicate](errors.md#duplicate-id), never a renewal:

```css
class#order { ui-data: "main"; tags: "main"; }   /* error: ui-data holds main */
```

A rule edits or [removes](function.md#remove) an entry by selecting it, a source
rule or a [map rule](target.md#map-rules), whose lists hold source nodes as
`select()` gives them; a target rule never does:

```css
class#order tag#new { text: "Newer"; }             /* edits one */
class#order { tags: remove(select(> tag#new)); }   /* takes it out */
```

### From JSON

A JSON object given to a node's place, literal or what a function gives, adds
the node in the build phase and sets its attributes from the JSON in the
configure phase, as the tree reads JSON, checked against its type, its type's
defaults filled in: JSON written in a sheet is a node's whole data, so it
needn't repeat them, while a `{ ... }` block gives only what it says.

A node, in turn, reads as its JSON, never holding its [parent](tree.md#parent),
wherever an object goes, a function's argument or a node's place:

```css
page { footer: { "text": "©" }; }                                               /* literal */
class#invoice { ui-data: attr(ui-data of first(select(:root class#order))); }   /* computed: order's ui-data, copied */
```

---

**Related:**

- [Rule](rule.md)
- [Attribute](attribute.md)
- [Function](function.md)
- [Layer](layer.md)
