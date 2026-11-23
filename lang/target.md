# Target

> [!WARNING]
>
> Not built yet: map and target rules, skipped with a warning.

Map rules fill the target tree with source nodes, and target rules transform
what they build, the [tree](tree.md#target-tree) attaching each target node to
its source. How the two build the target together is in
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
does; its value is source nodes:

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

[`select()`](function.md#select)'s selectors are relative to the target node's
source; one starting with `:root`, or on a node with no source, searches from
the source's root.

Only a map rule fills an attribute with nodes that exist already; a target rule
builds its child nodes, and giving it found ones
[fails](errors.md#fill-outside-map).

Rules filling one attribute merge as any [list](collection.md#values) does, a
source reached twice getting one position. `page-title { actions: ... }` fills
every position, and `::actions(:method) { content: ... }` fills some.

### Values

A map rule gives values too, as [`select()`](function.md#select) ending on a
pseudo-node does: a position per value, attached to it as a target node is to
its source, and empty until a target rule fills it with
[`content`](declaration.md#content), reading it through
[`content()`](function.md#content).

A position still empty when the run ends is an
[error](errors.md#required-missing). In a target hash, positions giving one key
merge, as a [hash](collection.md#hash)'s entries do; a list keeps one item per
position:

```css
@source {
  class#order { l: "menu" "Invoice"; }
  class#invoice { l: "page-title" "Invoice"; }
}

@target schema {
  locale { texts: string#; names: string*; }
}

@map {
  locale { texts: select(:root ::l); names: select(:root ::l); }   /* a position per text */
}

@target {
  locale::texts { content: content() lowercase(content()); }   /* { "Invoice": "invoice" } */
  locale::names { content: content(); }                        /* ["Invoice", "Invoice"] */
}
```

### Hashes

A map rule turns a [hash](collection.md#hash) into nodes, and nodes into a hash.
A hash given to a node list makes a node per entry, attached to it, its key the
node's ID and [`content()`](function.md#content) its value. Nodes given to a
hash make a position per node, attached to it, and a target rule gives each its
key and value:

```css
@target schema {
  page { rows: row*; labels: string#; }
  row { id: string; text: string?; }
}

@map {
  page {
    rows: select(:root locale#fr::texts);   /* a row per entry */
    labels: select(:root label);            /* a position per label */
  }
}

@target {
  row { text: content(); }                                 /* the entry's value */
  page::labels(:label) { content: attr(id) attr(text); }   /* its ID, then its text */
}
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

Data and action types (`context`, `request`, ...) come from the component
dump, `components.ctts`, like any other; the language names none.

---

**Related:**

- [Rule](rule.md)
- [Tree](tree.md)
- [Transformation](transformation.md)
- [Export](export.md)
- [Layer](layer.md)
