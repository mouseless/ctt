# Target

> [!WARNING]
>
> Not built yet: target rules giving a node type to a `node` or a family.

Map rules give the target tree attachments, each attached to its
[anchor](#map-rules), and target rules build what each holds and transform it,
the [tree](tree.md#target-tree) attaching each target node to its source. How
the two build the target together is in
[Transformation](transformation.md#target-tree).

From this source tree:

```json
{
  "classes": [
    { "id": "Order", "query": true },
    { "id": "Audit" }
  ]
}
```

these rules:

```css
@target tree {
  "pages": [{ "component": { "$type": "Text" } }]
}

@map {
  /* a page per query class: only `Order` in the sample */
  :root { pages: select(class.query); }
}

@target {
  /* pages of query classes become `query-page` */
  page.query { component: query-page; }

  /* title out of id: Order -> Orders */
  query-page { title: plural(attr(id)); }
}
```

build this target tree:

```json
{
  "pages": [
    { "component": { "$type": "Text" } },
    {
      "component": {
        "$type": "QueryPage",
        "title": "Orders"
      }
    }
  ]
}
```

## Map rules

A map rule names a target node and the attribute of it to fill, as a target rule
does; its value is source nodes, an attachment for each:

```css
@map {
  :root { pages: select(class.query); }

  page.query page-title {
    actions: select(::locates -> * method.initializer, method[is-public]);
  }

  /* no notes column: a later rule takes it out */
  page.query data-table {
    columns: remove(select(::locates -> * property#notes));
  }
}
```

An attachment is a slot a map rule gives a target attribute, one per anchor, the
source node, value or hash entry its value reaches, attached to it. A target
rule, or [`auto`](#auto), fills it with a node or a value attached to the same
anchor, which its selectors and [`content()`](functions/content.md) read.

Which attributes take attachments, and how each is built, is in
[Transformation](transformation.md#child-nodes).

[`select()`](functions/select.md)'s selectors are relative to the target node's
source; one starting with `:root`, or on a node with no source, searches from
the source's root.

Only a map rule fills an attribute with nodes that exist already; a target rule
builds its child nodes, and giving it found ones
[fails](errors.md#fill-outside-map).

A map rule writes nothing: it gives target rules what to loop over, so rules
filling one attribute add their attachments, a source reached twice getting one.
A single attribute takes one attachment: a later rule's replaces an earlier
one's, as a later value does. `page-title { actions: ... }` fills every
attachment, and `::actions(:method) { content: ... }` fills some.

Around `select()`, a map rule takes a function that keeps the found items as
they are: [`distinct()`](functions/distinct.md),
[`first()`](functions/first.md), [`last()`](functions/last.md),
[`nth()`](functions/nth.md), [`to-sorted()`](functions/to-sorted.md) and
[`without()`](functions/without.md). What it gives is added after what's
attached. An item reached again keeps its place.
[`sort(key)`](functions/sort.md) orders the whole list. A function converting
the items is a [`conversion-in-map`](errors.md#conversion-in-map): a text
function, `concat()`, `insert()` or `join()`.

```css
@map {
  data-table { columns: select(> property#id); }                               /* Id */
  data-table { columns: to-sorted(select(> property), attr(id of item())); }   /* Id, then Name and Total */
  data-table { columns: sort(attr(order of item(), 0)); }                      /* all three, by order */
}
```

A value given to attachments runs once on each, its calls reading that
attachment's source: `cols: key(content()) col;` keys each col by its own
member, as `content()` gives each in turn.

A map rule also takes `auto`, `empty` and `none`, as a source rule does
([Declaration](declaration.md#auto-none-and-empty)), its value an attachment.
On a single attribute, `auto` asks for one, so an optional one waits for a map
rule to fill it, unless a later `none` cancels it. On a list or a hash, it gives
its default, else empty, and asks nothing, as on the source.

`empty` drops every attachment, a single attribute left with none, and `none`
removes the attribute. Any other literal [fails](errors.md#value-in-map).

> [!NOTE]
>
> Of values, a map rule fills only a list or a hash; while no map rule attached
> any, a target rule gives it its items directly, as on the source. A map rule
> on a single value, a primitive or `json`, is a
> [build error](errors.md#value-in-map), as a target rule fills it from its
> node's own source.

### Values

A map rule gives values too, as [`select()`](functions/select.md) ending on a
pseudo-node does: an attachment per value, attached to it as a target node is to
its source, and empty until a target rule fills it, with [`auto`](#auto) or
[`content`](declaration.md#content), reading it through
[`content()`](functions/content.md).

A value's attachment still empty when the run ends is an
[error](errors.md#required-missing). In a target hash, a value keys by itself,
an entry by its key, `auto` implied, and attachments giving one key merge, as a
[hash](collection.md#hash)'s entries do; a list keeps one item per attachment:

```css
@source {
  class#order { l: "menu" "Invoice"; }
  class#invoice { l: "page-title" "Invoice"; }
}

@target schema {
  locale { texts: string#; names: string*; }
}

@map {
  locale { texts: select(:root ::l); names: select(:root ::l); }   /* an attachment per text */
}

@target {
  locale::texts { content: content() lower(content()); }   /* { "Invoice": "invoice" } */
  locale::names { content: content(); }                    /* ["Invoice", "Invoice"] */
}
```

### Hashes

A map rule turns a [hash](collection.md#hash) into nodes, and nodes into a hash.
A hash given to a node list makes an attachment per entry, attached to it, where
[`auto`](#auto) builds a node keyed by the entry's key, its ID, and
[`content()`](functions/content.md) reads its value. Nodes given to a hash make
an attachment per node, attached to it, and a target rule gives each its key and
value:

```css
@target schema {
  page { rows: row*; labels: string#; }
  row { id: string; text: string?; }
}

@map {
  page {
    rows: select(:root locale#fr::texts);   /* a row per entry */
    labels: select(:root label);            /* an attachment per label */
  }
}

@target {
  row { text: content(); }                                 /* the entry's value */
  page::labels(:label) { content: attr(id) attr(text); }   /* its ID, then its text */
}
```

A hash a map rule fills with no attachment, e.g. a language with no text, is
written `{}`, as a list a map rule finds nothing for is `[]`.

### `auto`

A target rule's [`auto`](declaration.md#auto-none-and-empty) on attachments
builds what each holds from its source, and is implied where no target rule
gives one, on a list's or a hash's attachments
([Transformation](transformation.md#child-nodes)):

| Attachment    | From       | `auto`                                       |
| ------------- | ---------- | -------------------------------------------- |
| a node type   | a node     | builds the node                              |
| a node type   | an entry   | builds the node, keyed by the entry's key,   |
|               |            | `key(content())`                             |
| a node type   | a value    | builds the node, the value unplaced          |
| a value       | a value of | `content()`, keyed by itself in a hash       |
|               | its type   |                                              |
| a value       | anything   | nothing                                      |
|               | else       |                                              |

A built node's ID is its key, else a generated one, as on the source
([Tree](tree.md#id)). Built from an entry, it leaves the entry's value unplaced,
as nothing says which attribute takes it, and a node type declaring no ID takes
no key, an [error](errors.md#generated-id).

A value of another type, a number from a string or a hash from nodes, gets
nothing: a target rule fills its attachment, else it's
[`required-missing`](errors.md#required-missing) at the end, as any value's
attachment still empty is.

```css
@target schema {
  page { rows: row*; names: string*; sizes: number*; }
  row { id: string; text: string?; }
}

@map {
  page {
    rows: select(:root locale#fr::texts);   /* a row per entry, keyed by it */
    names: select(:root class::id);          /* each class's ID, as it is */
    sizes: select(:root class::id);          /* nothing from a string */
  }
}

@target {
  page::sizes { content: 1; }                /* each size given */
}
```

Where an attribute has no attachments, `auto` works as on the source
([Declaration](declaration.md#auto-none-and-empty)), each kind its own way. A
single value takes its default:

```css
@target schema { page { size: 10; } }
@target { page { size: auto; } }   /* 10 */
```

A list of values no map rule names takes its default, else stays empty:

```css
@target schema { page { sizes: 1, 2*; } }
@target { page { sizes: auto; } }   /* [1, 2] */
```

A single child node no map rule names is built with its defaults, standing on
its parent's source. One a map rule names but leaves with no attachment, as
`footer: empty` does, has no source to stand on: `auto` builds nothing, and the
run reports [`nothing-built`](errors.md#nothing-built).

```css
@map { page { footer: empty; } }
@target { page { header: auto; footer: auto; } }   /* footer: nothing-built */
```

A list of child nodes gets an item per attachment, so with none it stays empty:

```css
@target schema { page { rows: row*; } row; }
@target { page { rows: auto; } }   /* [] */
```

## Target rules

```css
@target {
  page { path: kebab(attr(id)); }
  page.query {
    title: { text: title(attr(id)); }
    component: data-table { rows: 10; }
  }
  page.query::title page-title::actions(:method.initializer) {
    content: button { label: title(attr(id)); }
  }
  data-table::columns(.label) data-table--column { frozen: true; }
}
```

A path reads from the outside in. `page::title` is page's own attribute, while
`page ::title`, with a space, is any `::title` below a page; a path not starting
at `:root` matches anywhere.

A rule reaching a node hits what's there however it got there, built in place or
by another rule, whenever it's built.

Where a target rule's `select()` starts, a loaded node included, is
[`select()`](functions/select.md)'s.

In a target rule, a [call](function.md) reads the source, so the node types it
names are the source's, like `method` here:

```css
page { first: attr(id of first(select(> method))); }
```

[`cttt check`](../docs/tool.md) knows what `attr(x)` gives when every source
node type declaring `x` declares it alike, and what `content()` gives by what
[map rules](#map-rules) attach. One whose types differ, a node on one and a
value on another, is judged as the rule runs:

```css
@source schema { class { pick: method?; } method { pick: string?; } }
@target { page { title: attr(pick); } }   /* a method or a text: judged running */
```

Data and action types (`context`, `request`, ...) come from the component
dump, `components.ctts`, like any other; the language names none.

---

**Related:**

- [Rule](rule.md)
- [Tree](tree.md)
- [Transformation](transformation.md)
- [Export](export.md)
- [Layer](layer.md)
