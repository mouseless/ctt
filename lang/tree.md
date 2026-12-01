# Tree

> [!WARNING]
>
> Not built yet: a single child node merging key by key.

A tree is JSON data shaped by a [schema](schema.md). A run reads the source tree
and builds the target tree from it; [rules](rule.md) transform both, and an
[export](export.md) writes them out:

```json
{
  "classes": [
    {
      "id": "Order",
      "properties": [{ "id": "Total" }],
      "methods": [{ "id": "Cancel" }]
    }
  ]
}
```

The top object is the tree's `:root`, as CSS's `:root` is a document's top
element. It holds the attributes at its schema's top level, `classes` above, and
a [selector](selector.md) names it `:root`. Its node type is `cttl`, in either
tree.

A tree is written in place, as strict JSON:

```text
<tree> =
──┬─ @source ─┬── tree ── JSON-OBJECT ──▶
  ╰─ @target ─╯
```

```css
@source tree { "classes": [{ "id": "Audit" }] }
@target tree { "pages": [{ "component": { "$type": "Text" } }] }
```

A tree can also be [imported](import.md) from files, found by
[path](sheet.md#paths) as sheets are:

```css
@import source tree "./source.json";
@import target tree "./target.json";
```

A tree imported or written with no schema is a build
[error](errors.md#missing-schema), once, where the tree first comes. A tree is
[exported](export.md) as the run leaves it.

A tree loads through its schema, the source tree through the source schema and
the target tree through the target's.

> [!NOTE]
>
> Without either, or with an import whose glob matches no file, a tree holds
> only its root, which rules fill and check like any other node.

An attribute the schema doesn't declare is never read into it, so no selector,
rule or merge sees it, and no export writes it; a value of a type its attribute
doesn't take is a [build error](errors.md#type-mismatch), and a `null` attribute
is missing, while a `null` item in a list, or entry in a hash, is an error:

```css
@source tree { "classes": [{ "id": "Order", "extra": "dropped" }] }  /* class declares no extra */
@source tree { "classes": [{ "id": "Order", "rank": "high" }] }      /* rank: number; an error */
@target tree { "pages": [{ "id": "Orders", "rank": null }] }         /* no rank */
@target tree { "pages": [{ "id": "Orders" }, null] }                 /* an error */
```

## ID

Every node has an ID, an attribute, `id` unless [`@config`](config.md)'s
`source-id` or `target-id` names another. A selector and `attr()` name it as any
attribute: under `source-id: "name"`, the ID is `[name="Order"]` and
`attr(name)`, while `id` is any other attribute.

The setting names the attribute as a rule does, `display-name`, or as the tree
writes its key, `displayName`. A name no node type of that tree declares, `""`
too, is an [unknown attribute](errors.md#unknown-attribute), but for `id`, as a
tree may leave every ID generated.

A node has a given ID or a generated one:

```text
{ "id": "Order", "tags": [{ "text": "sale" }] }
  │                       └ generated: worked out from its place, Order/tags/1
  └ given: the tree or a rule gives it
```

The root gets no generated ID: unless its schema declares one, its ID is empty,
as its ref ID always is, so a read of its ID gives none.

```css
:root { title: attr(id, "untitled"); }   /* "untitled": the root has no ID */
```

### Given ID

Where a node's type declares ID, the tree or the rule building the node gives
it; it must be a [string](errors.md#type-mismatch), as the type must
[declare](errors.md#invalid-type) it, and it's [read-only](errors.md#id-edited).

### Generated ID

Any other node gets a generated ID: on a node type not declaring ID, or where a
node has none, even if the schema requires it, which a generated one fills, or
gives it a default:

```text
Order/tags/1 ─▶ FNV-1a, 64-bit ─▶ MurmurHash3's fmix64 ─▶ x013e01218075ad61
│     │    └ its number in the list, if in one
│     └ the attribute holding it, its key as the tree writes it
└ the parent's ref ID, empty right under :root: /nodes/1
```

An empty ID, `""`, is none: a generated one fills it, so two never clash, and
the export leaves it out, as it does any generated ID no ref names; in a hash of
child nodes, where the ID is the entry's key, the export keys the entry by it.

The hash is fixed, so a rule may name a generated ID and count on it: the place,
its parts joined by `/`, hashed with FNV-1a and finished by MurmurHash3's
`fmix64`, gives 16 lowercase hex digits after `x`. The same tree always gives
the same IDs.

A list numbers each item as it's loaded or added, from 1, as every position
counts, and never reuses a number until it's emptied, so a removal changes no
other item's ID, while `:first-child` and the like read where an item stands
now:

```css
class#order { tags: { text: "a"; }, { text: "b"; }; }       /* a 1, b 2 */
class#order { tags: remove(select(> tag:first-child)); }    /* a out; b keeps 2, now first */
class#order { tags: { text: "c"; }; }                       /* c 3 */
```

A generated ID is unique among its siblings: one a sibling's given ID already
holds is hashed again, its place followed by `/1`, then `/2`, until it's free.

It's a shadow attribute, as the [parent](#parent) is: a selector tests it and
`attr()` reads it, while no rule gives it and the node's JSON never holds it,
even where it fills a required ID. Only an exported ref to such a node writes
it, as its value, and as the node's ID when the node is exported too:

```text
:root
└─ classes
  └─ Order       ID: Order               class declares id, given
    └─ ui-route  ID: xd70be58c5fea14dc   ui-route doesn't, generated
```

An export works each generated ID out again from the node's place in the file,
as an import of the file would, so the refs it writes find their nodes when it's
read back. After the removal above, `b` goes out with the ID `tags/1` gives, and
two exports may give one node two IDs.

On a node type not declaring ID, an ID in the tree is [dropped](#tree), a hash's
key is an [error](errors.md#generated-id), and an ID in a rule is unknown:

```css
@source tree { "classes": [{ "id": "Order", "uiRoute": { "id": "main" } }] }   /* dropped */

@source {
  ui-route#main { path: "main"; }   /* matches nothing */
  ui-route { id: "main"; }          /* an unknown attribute */
}
```

A selector's `#cancel` finds a node by its own ID: a node with a given one as
[names](selector.md) match, and only a node with a generated one by a prefix of
6 lowercase hex digits at least, while `[id="Cancel"]` matches an ID's text
exactly:

```css
method#cancel            /* Cancel, cancel */
method[id="Cancel"]      /* Cancel only */
ui-route#xd70be5         /* xd70be58c5fea14dc */
ui-route[id^="xd70be"]   /* the same, as text */
ui-route#`xd70be5`       /* nothing: backticks match only the whole ID */
```

### Ref ID

A ref ID joins the IDs of a node's ancestors and its own with `/`:

```text
:root
└─ classes
  └─ Order       ID: Order   Ref ID: Order
    └─ methods
      └─ Cancel  ID: Cancel  Ref ID: Order/Cancel
```

The language builds ref IDs for its own use: rules can't read or match one, and
one is never exported, except as the value of an exported ref or relation.

[`cttt inspect`](../docs/inspect.md)'s `--id` takes one, a generated ID by a
prefix of 6 hex digits at least, as `#` takes it, and a prefix two siblings
share names both; `::x` after it names one attribute, `Order/Cancel::path`.

A message and an inspect answer name a node by its ref ID shortened to the
shortest prefix its siblings don't share, 6 digits at least, e.g.
`Order/xd70be5`, and an answer in JSON or YAML by the whole one.

#### Backticks

An ID holding a `/` or a backtick goes in backticks, never escaped, a backtick
in it doubled, and any other ID may take them, as a selector's name does:

```text
Order/Cancel            Cancel of Order
`Order`/Cancel          the same
Routes/`parents/[id]`   parents/[id] of Routes
Routes/parents/[id]     [id] of parents of Routes
`Tick``ed`              Tick`ed
```

## Parent

Every node holds its parent in a shadow attribute named after the parent's type:
a [selector](selector.md) tests it and crosses it as a ref, and `attr()` reads
it, while the node's JSON and its export never hold it:

```css
parameter[method#update]                  /* a parameter of method update */
parameter.method                          /* any parameter: a parent is always there */
parameter::method -> method > parameter   /* its method's parameters, itself included */
attr(id of attr(method))                  /* on a parameter: its method's ID */
class.cttl                                /* a top-level class */
```

A space or `>` never walks it, as with a ref, so `child::parent child` matches
nothing.

An [inline type](schema.md)'s parent is named by its last word, or whole in
backticks, as `--` joins no attribute's words:

```css
data-table--column--cell[column]                  /* a cell of a column */
data-table--column--cell[`data-table--column`]    /* the same */
```

A node gets its parent when it's loaded or built, so a later rule in the build
phase already sees it. No rule gives or edits it: a declaration naming it is an
[unknown attribute](errors.md#unknown-attribute).

A node type whose schema declares an attribute by that name keeps its own, and
its nodes don't hold their parent.

## Target tree

[Map rules](target.md#map-rules) give the target tree attachments from the
source tree, each attached to its source: a node, a [hash](target.md#hashes)'s
entry or a [value](target.md#values). Target rules build, and
[`auto`](target.md#auto) where none does, never without a source, and a node
built on an attachment is attached to its source.

When the target node is a single item, not a list, it gets its parent's source
unless a map rule maps it to another, and isn't built under a loaded node, which
has none; a list stays missing until a map rule fills it, so the export leaves
it out.

Target rules select on these sources: their subtype selectors, `#x` included,
and `attr()` read the source, never the target node, while a type selector names
the target node's own type.

A sheet can also write target nodes in place or import them; those have no
source node attached, so a selector testing the source never matches them, while
map rules can still fill them
([Transformation](transformation.md#in-place-and-imported-nodes)).

## Merging

Several imports and in-place trees merge deeply, by ID, in require order, and
within a sheet in the order they're written, a comma list's files too:

```text
a.json
{
  "classes": [
    {
      "id": "Order",
      "note": "a",
      "ui": { "title": "a" }
    }
  ]
}

b.json
{
  "classes": [
    {
      "id": "Order",
      "note": "b",
      "ui": { "icon": "b" }
    },
    { "id": "Audit" }
  ]
}

merged
{
  "classes": [
    {
      "id": "Order",
      "note": "b",
      "ui": {
        "title": "a",
        "icon": "b"
      }
    },
    { "id": "Audit" }
  ]
}
```

List items merge by ID, the later one winning per attribute; an item with no ID
given is added as new. A single child node merges key by key, and so does a
[hash](collection.md#hash), the later winning per key, a hash of child nodes
merging each node as a list item.

---

**Related:**

- [Schema](schema.md)
- [Attribute](attribute.md)
- [Rule](rule.md)
- [Import](import.md)
- [Export](export.md)
- [Config](config.md)
