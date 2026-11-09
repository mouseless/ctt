# Declaration

> [!WARNING]
>
> Not built yet: `!default`, `content`, JSON values, and every value but
> literals.

A declaration in a [rule](rule.md) gives an attribute a value, its type
deciding what the value can be ([Attribute](attribute.md)), or sets a custom
property, `--name`, for [`var()`](function.md#var). `!default` and an order go
before the `;`, or before a node's `{`.

Below, `NAME` is an attribute's name, `CUSTOM-NAME` a custom property's, and
`KIND` a kind's:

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
  ╰─ KIND ───╯  ╰─ !default ─╯  ╰─ <order> ─╯
```

| Nonterminal | Defined in               |
| ----------- | ------------------------ |
| `<values>`  | [Values](#values)        |
| `<order>`   | [Layer](layer.md#orders) |
| `<block>`   | [Rule](rule.md)          |

```css
type { ui-route: { path: "orders"; } }       /* ; after every declaration, the last one too */
type { ui-route: { path: "orders" } }        /* error: missing ; */
type { ui-route: { path: "orders"; }; }      /* a ; after } is allowed and ignored */
```

Rules give attributes values and build nodes, as CSS sets properties, and take
JSON for one case only: an attribute typed `json`, whose value is literal JSON,
braces whose first token is a string, or brackets, standing alone, never in a
list. Otherwise inline JSON is only for a [tree](tree.md) or a
[schema](schema.md).

```css
inline-data { value: { "rows": 10, "frozen": true }; }   /* value: json */
inline-data { value: [1, 2, 3]; }
data-table { value: { "rows": 10 }; }                    /* error: value isn't json */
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
> A kind may still have a `content` attribute, as an imported schema might.
> `content:` always means the place, so a rule gives the attribute through it,
> `page::content { content: "Hi"; }`, while `attr(content)`, `.content` and
> `[content]` read it as any other.

## Values

```text
<values> =
──┬── <value> ──┬──▶
  ▲             ▼
  ╰───── , ─────╯

<value> =
──┬─ STRING ───┬──▶
  ├─ NUMBER ───┤
  ├─ NAME ─────┤
  ╰─ <call> ───╯
```

| Nonterminal | Defined in              |
| ----------- | ----------------------- |
| `<call>`    | [Function](function.md) |

A value is a literal, a name or a [call](function.md). Strings take double
quotes only, and never join side by side: `concat()` joins them.

A name is a kind, one of the reserved words `true`, `false`, `auto` and `none`,
the last clearing an attribute, or a built-in option's keyword, such as
[export](export.md)'s `dialect: plain`. A schema's enum takes strings
([Attribute](attribute.md#values)).

Commas make a list, with [no brackets](errors.md#bracket-list), as CSS writes
`font-family`, e.g. `page-sizes: 5, 10, 25;`.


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
  type[id^="Order"] { rank: 1; }
  /* rank is configured in main, so this builds after it */
  type[rank] method#delete !derived { dangerous: auto; }
}
```

### Build

A build gives a mark, a child node, a reference or a relation a value, `auto` or
`none`, and a built node its ID in its block. [Map rules](target.md#map-rules)
build too.

```css
type#order {
  entity: auto;              /* a mark */
  ui-data: { id: "main"; }   /* a child node, with its ID */
  ui-route: none;            /* a child node, cleared */
}
```

### Configure

A configure gives a primitive its value, in a built node's block too, all but
its ID.

```css
type#order {
  rank: 1;                         /* a primitive */
  ui-data: { visible: false; }     /* the block */
}
```

## Building child nodes

On a node that doesn't have the child node yet, its `{ ... }` is short for two
rules, one per [phase](#phases):

```css
type#order {
  ui-data: { visible: false; }
}

/* says the same, while type#order has no ui-data */
type#order {
  ui-data: auto;                /* build: the node, with its ID */
  ui-data { visible: false; }   /* configure: its attributes */
}
```

**A single child node.** A second `{ ... }` renews the node with a new ID,
dropping what the tree held for it. What rules give it stays, since the node is
renewed before any rule builds or configures its attributes. To edit the node
instead, a rule selects it, as above. `!default` builds it only if the attribute
is still empty, leaving a node the tree or another rule gave:

```css
dialog::content > * { data: context-data !default { key: "parent"; } }
```

**A list of child nodes.** Each `{ ... }` adds an item, e.g. to `tags: tag*`,
and commas add several at once: `tags: { ... }, { ... }`. An ID left out is
generated, so two alike items stay two, and one ID given twice is a [build
error](errors.md#duplicate-id). A rule edits an item by selecting it, as in
`type#order tag#new { text: "New"; }`, and [`exclude()`](function.md#exclude)
takes one out.

> [!NOTE]
>
> **Gap: Child nodes by ID.** On a list of child nodes, `auto` would be an
> error, a string would add an item with that ID, `methods: "NewMethod";`, and
> `exclude()` would take one out by its ID, `methods: exclude("NewMethod");`.
> An `any*` list has no kind for a string, so it would still need
> `badge { id: "x"; }`.

---

**Related:**

- [Rule](rule.md)
- [Attribute](attribute.md)
- [Function](function.md)
- [Layer](layer.md)
