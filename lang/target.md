# Target

Map rules give the target tree attachments, each attached to its
[anchor](#map-rules). Target rules build what each holds and transform it. The
[tree](tree.md#target-tree) attaches each target node to its source.

[Transformation](transformation.md#target-tree) shows how the two build the
target together.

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
does. Its value is source nodes, with an attachment for each:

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

A map rule places an attachment on a target attribute for each anchor. An
anchor is a source node, value or hash entry its value reaches.

A target rule, or [`auto`](#auto), fills it with a node or a value attached to
the same anchor. Its selectors and [`content()`](functions/content.md) read that
anchor.

Which attributes take attachments, and how each is built, is in
[Transformation](transformation.md#child-nodes).

[`select()`](functions/select.md)'s selectors are relative to the target node's
source. One that starts with `:root`, or one on a node with no source, searches
from the source's root.

Only a map rule fills an attribute with nodes that exist already. A target rule
builds its child nodes, and giving it found ones
[fails](errors.md#fill-outside-map).

A map rule writes nothing. It gives target rules what to loop over. So rules
that fill one attribute add their attachments, and a source reached twice gets
one. A single attribute takes one attachment, so a later rule's replaces an
earlier one's, as a later value does.

`page-title { actions: ... }` fills every attachment, and
`::actions(:method) { content: ... }` fills some.

Around `select()`, a map rule takes a function that keeps the found items as
they are:

- [`distinct()`](functions/distinct.md)
- [`first()`](functions/first.md) and [`last()`](functions/last.md)
- [`nth()`](functions/nth.md)
- [`to-sorted()`](functions/to-sorted.md)
- [`without()`](functions/without.md)

What it gives is added after what's attached. An item reached again keeps its
place.

[`sort(key)`](functions/sort.md) orders the whole list. A function that converts
the items is a [`conversion-in-map`](errors.md#conversion-in-map): a text
function, `concat()`, `join()` or `with()`.

```css
@map {
  data-table { columns: select(> property#id); }                               /* Id */
  data-table { columns: to-sorted(select(> property), attr(id of item())); }   /* Id, then Name and Total */
  data-table { columns: sort(attr(order of item(), 0)); }                      /* all three, by order */
}
```

A value given to attachments runs once on each, and its calls read that
attachment's source. So `cols: key(content()) col;` keys each col by its own
member, as `content()` gives each in turn.

A map rule also takes `auto`, `empty` and `none`, as a source rule does
([Declaration](declaration.md#auto-none-and-empty)). Its value is an attachment.

On a single attribute, `auto` asks for one. So an optional one waits for a map
rule to fill it, unless a later `none` cancels it. On a list or a hash, `auto`
gives its default, else empty, and asks nothing, as on the source. On a
[plus list](collection.md#plus-list), it does as on its single item.

`empty` drops every attachment, so a single attribute is left with none. `none`
removes the attribute. Any other literal [fails](errors.md#value-in-map).

With a filter, `none` drops the attachments it picks, and the rest stay:

```css
@map { page { rows: select(> row); } }
@map { page::rows(:first-child) { content: none; } }   /* the first row's attachment dropped */
```

> [!NOTE]
>
> Of values, a map rule fills only a list or a hash. While no map rule has
> attached any, a target rule gives it its items directly, as on the source.
>
> A map rule on a single value, a primitive or `json`, is a
> [build error](errors.md#value-in-map). A target rule fills it from its node's
> own source.

### Values

A map rule gives values too, as [`select()`](functions/select.md) that ends on a
pseudo-node does. It gives an attachment per value, attached to it as a target
node is to its source.

The attachment stays empty until a target rule fills it, with [`auto`](#auto) or
[`content`](declaration.md#content). The rule reads it through
[`content()`](functions/content.md).

A list or a hash keeps an item only for an attachment that gets a value. One
left empty is left out, as `content: none` leaves it.

The schema can't require an item, so `content: auto`, or `auto` on the
attribute, asks for each one it names. It gives its own value where its type
fits, else the first item of the schema's default. One it still can't fill is
an [error](errors.md#required-missing):

```css
@target schema { page { sizes: number*; ranks: 0*; } }
@map { page { sizes: select(> property::id); ranks: select(> property::id); } }
@target {
  page::ranks { content: auto; }                     /* strings: each its default, 0 */
  page::sizes(:first-child) { content: auto; }       /* a string, and no default: required-missing */
}
```

In a target hash, `auto` is implied. A value keys by itself, and an entry by its
key. Attachments that give one key merge, as a [hash](collection.md#hash)'s
entries do. A list keeps one item per attachment:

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

A hash given to a node list makes an attachment per entry, attached to it. There
[`auto`](#auto) builds a node whose ID is the entry's key.
[`content()`](functions/content.md) reads the entry's value. Given to a hash of
values, each entry keeps its key, and [`key()`](functions/key.md) reads it.

Nodes given to a hash make an attachment per node, attached to it. A target rule
gives each its key and value:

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

A hash that a map rule fills with no attachment is written `{}`, such as a
language with no text. In the same way, a list a map rule finds nothing for is
`[]`. A rule filling its attachments, as `locale::texts { content: ...; }`,
finds none to fill and leaves it so.

A list or a hash whose attachments all stay empty is written the same. A
[plus list](collection.md#plus-list) left with no item is missing instead, as a
single attribute is.

### `auto`

A target rule's [`auto`](declaration.md#auto-none-and-empty) on attachments
builds what each holds from its source. Where no target rule gives one, it's
implied on a list's or a hash's, not a [plus list](collection.md#plus-list)'s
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
([Tree](tree.md#id)). A node built from an entry leaves the entry's value
unplaced, as nothing says which attribute takes it.

A node built from a value takes a generated ID. In a hash, that ID is its key. A
node type that declares no ID takes no key, or it's an
[error](errors.md#generated-id).

A value of another type gets nothing, such as a number from a string, a name
the target's [enum](data-types/enum.md) doesn't list, or a hash from nodes. A
target rule fills its attachment. Otherwise it's left out of its list or hash,
as any value's attachment still empty is ([Values](#values)).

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
([Declaration](declaration.md#auto-none-and-empty)), each kind in its own way. A
single value takes its default:

```css
@target schema { page { size: 10; } }
@target { page { size: auto; } }   /* 10 */
```

A list of values that no map rule names takes its default, else stays empty:

```css
@target schema { page { sizes: 1, 2*; } }
@target { page { sizes: auto; } }   /* [1, 2] */
```

A single child node that no map rule names is built with its defaults, standing
on its parent's source. One that a map rule names but leaves with no attachment
has no source to stand on, as `footer: empty` does. Then `auto` builds nothing,
and the run reports [`nothing-built`](errors.md#nothing-built).

```css
@map { page { footer: empty; } }
@target { page { header: auto; footer: auto; } }   /* footer: nothing-built */
```

A union holding a node type is never given `auto` on its own. Written, `auto`
asks for one and builds nothing. A rule gives one of its node types, or a value
where it holds one ([Transformation](transformation.md#a-union)).

A list of child nodes gets an item per attachment, but for one `content: none`
drops. `content: auto` on one builds its node with the defaults, and gives a
node built already the defaults it lacks. So with none it stays empty:

```css
@target schema { page { rows: row*; } row; }
@target { page { rows: auto; } }   /* [] */
```

A target rule never adds, takes out or reorders the items of a list or a hash
of child nodes, mapped or loaded. It builds and fills each node.

On either, [`append()`](functions/append.md), [`insert()`](functions/insert.md),
[`remove()`](functions/remove.md), [`move()`](functions/move.md) and
[`sort()`](functions/sort.md)
[fail](errors.md#fill-outside-map).

`none` and `empty` clear a mapped list's or hash's nodes. `none` removes it, and
`empty` leaves it empty. The attachments stay, as they're the map rules'. A
loaded one takes neither: they fail there too, as the rule runs.

A union's list holding a node type is such a list on the target, mixed or not.
A list of values isn't. With nothing attached, a target rule changes it as on
the source ([Map rules](#map-rules)).

```css
@target schema { page { rows: row*; } row { id: string?; } }
@map { page { rows: select(> method); } }
@target { page { rows: move(#main, first); } }   /* fill-outside-map */
@target { page { rows: none; } }                 /* no rows; the attachments stay */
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
`page ::title` with a space is any `::title` below a page. A path that doesn't
start at `:root` matches anywhere.

A rule that reaches a node hits what's there however it got there, built in
place or by another rule, whenever it's built.

[`select()`](functions/select.md) says where a target rule's `select()` starts,
on a loaded node too.

In a target rule, a [call](function.md) reads the source. So the node types it
names are the source's, like `method` here:

```css
page { first: attr(id of first(select(> method))); }
```

[`cttt check`](../docs/tool.md) knows what `attr(x)` gives when every source
node type that declares `x` declares it alike. It knows what `content()` gives
by what [map rules](#map-rules) attach. Where the types differ, such as a node
on one and a value on another, the call is judged as the rule runs:

```css
@source schema { class { pick: method?; } method { pick: string?; } }
@target { page { title: attr(pick); } }   /* a method or a text: judged running */
```

An [enum](data-types/enum.md) on one source type and a text on another differ
so, and so do two enums whose lists differ. Given to a target enum, the run
judges each node's name against its list.

Such a call may give several types, as a [union](data-types/union.md)'s read
does. Where only some of them fit, it's a [mixed-type](errors.md#mixed-type)
warning as the rules compile. The run still judges each node.

Data and action types (`context`, `request`, ...) come from the component
dump, `components.ctts`, like any other. The language names none.

---

**Related:**

- [Rule](rule.md)
- [Tree](tree.md)
- [Transformation](transformation.md)
- [Export](export.md)
- [Layer](layer.md)
