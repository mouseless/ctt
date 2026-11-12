# Declaration

> [!WARNING]
>
> Not built yet: `!default`, `content`, `error:`, custom properties, JSON
> values, and every value but literals, `auto`, `none`, `empty`, commas,
> `exclude()`, a ref's `select()` and `first()`, and a child node's `{ ... }`.

A declaration in a [rule](rule.md) gives an attribute a value, its type deciding
what the value can be ([Attribute](attribute.md)), or sets a custom property,
`--name`, for [`var()`](function.md#var). `!default` and an order go before the
`;`, or before a node's `{`.

Whitespace follows the `:`, telling a declaration from a pseudo-extension:

```css
class { flag: true; }   /* a declaration */
class { flag:true; }    /* a syntax error, as class:first-child is a selector */
```

Below, `NAME` is an attribute's name, its own node's: a child node's attribute
goes in its block, a dotted path, `ui-route.path`, being a
[syntax error](errors.md#syntax-error). `CUSTOM-NAME` is a custom property's
name, and `TYPE` a node type's:

```text
<declaration> =
──┬─ NAME ────────┬── : ──┬─ <values> ─┬──┬────────────┬──┬───────────┬── ; ─┬──▶
  ╰─ CUSTOM-NAME ─╯       ├─ JSON ─────╯  ╰─ !default ─╯  ╰─ <order> ─╯      │
                          ╰─ <nodes> ────────────────────────────────────────╯

<nodes> =
──┬── <node> ──┬──▶
  ▲            ▼
  ╰───── , ────╯

<node> =
──┬──────────┬──┬────────────┬──┬───────────┬── <block> ──▶
  ╰─ TYPE ───╯  ╰─ !default ─╯  ╰─ <order> ─╯
```

| Nonterminal | Defined in               |
| ----------- | ------------------------ |
| `<values>`  | [Values](#values)        |
| `<order>`   | [Layer](layer.md#orders) |
| `<block>`   | [Rule](rule.md)          |

```css
class { ui-route: { path: "orders"; } }       /* ; after every declaration, the last one too */
class { ui-route: { path: "orders" } }        /* error: missing ; */
class { ui-route: { path: "orders"; }; }      /* a ; after } is allowed and ignored */
```

Rules give attributes values and build nodes, as CSS sets properties, and take
JSON in two cases: an attribute typed `json`, whose value is literal JSON,
braces whose first token is a string, or brackets, standing alone, never in a
list; and a node, [built from it](#from-json). Otherwise inline JSON is only for
a [tree](tree.md) or a [schema](schema.md).

```css
inline-data { value: { "rows": 10, "frozen": true }; }   /* value: json */
inline-data { value: [1, 2, 3]; }
data-table { rows: { "count": 10 }; }                    /* error: rows is a number */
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

## Error

`error` fails the build on every node its rule matches, with its text as the
[message](errors.md#declared-error), as a convention that throws does:

```css
method.api-action([method="GET"]):has(> parameter.from-body) {
  error: "a GET action can't take a body" !global max;
}
```

It checks at its [order](layer.md#orders), as any declaration runs, so
`!global max` checks the tree every other rule left. It gives no attribute, so a
node type's own `error` attribute is given through `content`, as with `content`
itself: `page::error { content: "x"; }`.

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

A value is a literal, a name or a [call](function.md). Strings take double
quotes only, and never join side by side: `concat()` joins them.

A name is a node type, one of the reserved words `true`, `false`, `auto`,
`none`, removing an attribute, and `empty`, giving it its type's
[empty value](attribute.md#values), or a built-in option's keyword, such as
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

## Phases

A declaration's phase is never written; its attribute's type decides it. Builds
decide what exists, and configures edit what exists. Each tier builds, then
configures, before the next tier starts:

```text
         tier main                        tier theme
┌─────────┐     ┌───────────┐     ┌─────────┐     ┌───────────┐
│  build  │ ──▶ │ configure │ ──▶ │  build  │ ──▶ │ configure │
└─────────┘     └───────────┘     └─────────┘     └───────────┘
```

So a later tier's builds see an earlier tier's values, and a build that reads a
configured value goes in a later tier:

```css
@layer { tier { derived { index: after(main); } } }

@source {
  class[id^="Order"] { rank: 1; }
  /* rank is configured in main, so this builds after it */
  class[rank] method#delete !derived { dangerous: auto; }
}
```

A [custom property](function.md#var) has no phase: it's set before its tier's
builds, read or not, so both phases see it, and one reading a value its tier
configures [warns](errors.md#reads-later):

```css
class { --label: attr(rank); }   /* warns: rank is configured in main, after it */
```

### Build

A build gives a mark, a list of marks too, `exclude()` on it included, a child
node, a reference or a relation a value, `auto` or `none`, and a built node its
ID in its block. [Map rules](target.md#map-rules) build too.

```css
class#order {
  entity: auto;              /* a mark */
  tags: { id: "new"; }       /* a list item, with its ID */
  ui-route: none;            /* a child node, cleared */
}
```

### Configure

A configure gives a primitive its value, in a built node's block too, all but
its ID.

```css
class#order {
  rank: 1;                         /* a primitive */
  ui-data: { visible: false; }     /* the block */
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
generated or the tree's, unless the block gives one. A rule selecting the node
edits it instead, and `!default` builds it only while it's empty:

```css
class#order { ui-data: { title: "Order"; } }                             /* builds or renews it */
class#order ui-data { title: "Order"; }                                  /* edits it */
dialog::content > * { data: context-data !default { key: "parent"; } }   /* only if empty */
```

### A list of child nodes

Each `{ ... }` adds an item, an ID left out generated, one given twice a [build
error](errors.md#duplicate-id). A rule edits or [excludes](function.md#exclude)
an item by selecting it; on a target, [map rules](target.md#map-rules) exclude
theirs the same way:

```css
class#order { tags: { id: "new"; }, { text: "Sale"; } }   /* adds two */
class#order tag#new { text: "New"; }                      /* edits one */
class#order { tags: exclude(select(> tag#new)); }         /* takes it out */
```

### From JSON

A JSON object given to a node's place, literal or what a function gives, adds
the node in the build phase and sets its attributes from the JSON in the
configure phase, as the tree reads JSON, checked against its type. A node, in
turn, reads as its JSON, never holding its [parent](tree.md#parent), wherever an
object goes, a function's argument or a node's place:

```css
page { footer: { "text": "©" }; }                                        /* literal */
locale::any { content: from-keys(var(--locale-keys), part(content)) !global max; }   /* computed */
```

---

**Related:**

- [Rule](rule.md)
- [Attribute](attribute.md)
- [Function](function.md)
- [Layer](layer.md)
