# Tree

A tree is JSON data shaped by a [schema](schema.md). A run reads the source tree
and builds the target tree from it. [Rules](rule.md) transform both, and an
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
element. It holds the attributes at its schema's top level, such as `classes`
above. A [selector](selector.md) names it `:root`. Its node type is `cttl`, in
either tree.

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
[error](errors.md#missing-schema). It's reported once, where the tree first
comes. A tree is [exported](export.md) as the run leaves it.

A tree loads through its schema. The source tree loads through the source
schema, and the target tree through the target's.

> [!NOTE]
>
> Without either, or with an import whose glob matches no file, a tree holds
> only its root. Rules fill and check it like any other node.

An attribute the schema doesn't declare is never read in. So no selector, rule
or merge sees it, and no export writes it. A value of a type its attribute
doesn't take is a [build error](errors.md#type-mismatch). A `null` attribute is
missing, while a `null` item in a list or entry in a hash is an error:

```css
@source tree { "classes": [{ "id": "Order", "extra": "dropped" }] }  /* class declares no extra */
@source tree { "classes": [{ "id": "Order", "rank": "high" }] }      /* rank: number; an error */
@target tree { "pages": [{ "id": "Orders", "rank": null }] }         /* no rank */
@target tree { "pages": [{ "id": "Orders" }, null] }                 /* an error */
```

On a `json` attribute, a tree's `null` is `json(null)`. It's held and exported,
as `settings: json(null);` gives it. A key left out is what `settings: none;`
gives.

So `json?` makes the key optional and `json` requires it, its value any JSON,
`null` included. A `null` item in a `json` list or entry in a `json` hash is
held too. On a `json` or `any` [plus list](collection.md#plus-list), a tree's
`null` is its one item, `json(null)`, as the export writes it.

A held `null` is a value, so [`!default`](declaration.md#default) skips it:

```css
@source tree { "badges": [{ "id": "a", "settings": null }] }   /* settings: json(null) */
@source tree { "badges": [{ "id": "a" }] }                     /* no settings */
@source tree { "badges": [{ "id": "a", "plugins": [null] }] }  /* plugins: json*, held */
```

`json` among the types decides. On a [union](data-types/union.md) holding it,
and on [`any`](data-types/any.md), a `null` is `json(null)` as on `json`,
single, as an item and as an entry.

## ID

Every node has an ID. It's an attribute, `id` unless [`@config`](config.md)'s
`source-id` or `target-id` names another. A selector and `attr()` name it as any
attribute. Under `source-id: "name"`, the ID is `[name="Order"]` and
`attr(name)`, while `id` is just another attribute.

The setting names the attribute as a rule does (`display-name`), or as the tree
writes its key (`displayName`). A name that no node type of that tree declares
is an [unknown attribute](errors.md#unknown-attribute), and so is `""`. Only
`id` is fine, as a tree may leave every ID generated.

A node has a given ID or a generated one:

```text
{ "id": "Order", "tags": [{ "text": "sale" }] }
  │                       └ generated: worked out from its place, Order/tags/1
  └ given: the tree or a rule gives it
```

The root gets no generated ID. Unless its schema declares one, its ID is empty,
as its ref ID always is. So a read of its ID gives none.

```css
:root { title: attr(id, "untitled"); }   /* "untitled": the root has no ID */
```

### Given ID

Where a node's type declares ID, the tree or the rule that builds the node gives
it. It must be a [string](errors.md#type-mismatch), and the type must
[declare](errors.md#invalid-type) it so. It's [read-only](errors.md#id-edited).

### Generated ID

Any other node gets a generated ID. That's a node whose type doesn't declare ID,
or a node that has none. A generated ID fills it even where the schema requires
an ID or gives it a default:

```text
Order/tags/1 ─▶ FNV-1a, 64-bit ─▶ MurmurHash3's fmix64 ─▶ x013e01218075ad61
│     │    └ its number in the list or hash, if in one
│     └ the attribute holding it, its key as the tree writes it
└ the parent's ref ID, empty right under :root: /nodes/1
```

An empty ID (`""`) is none, so a generated one fills it and two never clash. The
export leaves it out, as it does any generated ID that no ref names. In a hash
of child nodes, the ID is the entry's key, so the export keys the entry by it.

The hash is fixed, so a rule may name a generated ID and count on it. The place,
its parts joined by `/`, is hashed with FNV-1a and finished by MurmurHash3's
`fmix64`. That gives 16 lowercase hex digits after `x`. The same tree always
gives the same IDs.

A list numbers each item from 1 as it's loaded or added, as every position
counts. It never reuses a number until it's emptied, so a removal changes no
other item's ID. `:first-child` and the like read where an item stands now:

```css
class#order { tags: { text: "a"; }, { text: "b"; }; }       /* a 1, b 2 */
class#order { tags: remove(select(> tag:first-child)); }    /* a out; b keeps 2, now first */
class#order { tags: { text: "c"; }; }                       /* c 3 */
```

A generated ID is unique among its siblings. One that a sibling's given ID
already holds is hashed again, with its place followed by `/1`, then `/2`, until
it's free.

It's a shadow attribute, as the [parent](#parent) is. A selector tests it and
`attr()` reads it, but no rule gives it. The node's JSON never holds it, even
where it fills a required ID. Only an exported ref to such a node writes it as
its value, and as the node's ID when the node is exported too:

```text
:root
└─ classes
  └─ Order       ID: Order               class declares id, given
    └─ ui-route  ID: xd70be58c5fea14dc   ui-route doesn't, generated
```

An export works each generated ID out again from the node's place in the file,
as an import of the file would. So the refs it writes find their nodes when it's
read back. After the removal above, `b` goes out with the ID `tags/1` gives. So
two exports may give one node two IDs.

On a node type that doesn't declare ID, an ID in the tree is [dropped](#tree).
A hash's key is an [error](errors.md#generated-id), and an ID in a rule is
unknown:

```css
@source tree { "classes": [{ "id": "Order", "uiRoute": { "id": "main" } }] }   /* dropped */

@source {
  ui-route#main { path: "main"; }   /* matches nothing */
  ui-route { id: "main"; }          /* an unknown attribute */
}
```

A selector's `#cancel` finds a node by its own ID. A given ID matches as
[names](selectors/id.md) match. A generated one matches only by a prefix of at
least 6 lowercase hex digits. `[id="Cancel"]` matches an ID's text exactly:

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

The language builds ref IDs for its own use. Rules can't read or match one. One
is never exported, except as the value of an exported ref or relation.

[`cttt inspect`](../docs/inspect.md)'s `--id` takes one. It takes a generated ID
by a prefix of at least 6 hex digits, as `#` does, and a prefix two siblings
share names both. `::x` after it names one attribute: `Order/Cancel::path`.

A message and an inspect answer name a node by its ref ID, shortened to the
shortest prefix its siblings don't share, at least 6 digits: `Order/xd70be5`. An
answer in JSON or YAML names it by the whole one.

#### Backticks

An ID that holds a `/` or a backtick goes in backticks, never escaped. A
backtick inside is doubled. Any other ID may take backticks too, as a
selector's name does:

```text
Order/Cancel            Cancel of Order
`Order`/Cancel          the same
Routes/`parents/[id]`   parents/[id] of Routes
Routes/parents/[id]     [id] of parents of Routes
`Tick``ed`              Tick`ed
```

## Parent

Every node holds its parent in a shadow attribute named after the parent's
type. A [selector](selector.md) tests it and crosses it as a ref, and `attr()`
reads it. The node's JSON and its export never hold it:

```css
parameter[method#update]                  /* a parameter of method update */
parameter.method                          /* any parameter: a parent is always there */
parameter::method -> method > parameter   /* its method's parameters, itself included */
attr(id of attr(method))                  /* on a parameter: its method's ID */
class.cttl                                /* a top-level class */
```

A space or `>` never walks it, as with a ref. So `child::parent child` matches
nothing.

A node under a [`node`](extension.md#child-nodes) holds its parent the same way.
So any node type may test it, as in `child[parent#a]`.

> [!NOTE]
>
> A node type that declares an attribute under its parent's name holds that
> attribute instead. Every selector and `attr()` reads the declared one, so the
> parent can't be reached by that name:
>
> ```css
> @source schema { child { parent: ref(parent)?; } }
>
> child[parent#q]          /* the parent the ref names, not the one holding it */
> attr(id of attr(parent)) /* on a child: the ref's ID, or none without one */
> ```

An [inline type](schema.md#inline-node-type)'s parent is named by its last
word, or whole in backticks, since `--` joins no attribute's words:

```css
data-table--column--cell[column]                  /* a cell of a column */
data-table--column--cell[`data-table--column`]    /* the same */
```

A node gets its parent when it's loaded or built, so a later rule in the build
phase already sees it. No rule gives or edits it. A declaration that names it is
an [unknown attribute](errors.md#unknown-attribute).

A node type whose schema declares an attribute by that name keeps its own, and
its nodes don't hold their parent.

## Target tree

[Map rules](target.md#map-rules) give the target tree attachments from the
source tree. Each is attached to its source: a node, a
[hash](target.md#hashes)'s entry or a [value](target.md#values).

Target rules build, and [`auto`](target.md#auto) builds where none does. Neither
builds without a source. A node built on an attachment is attached to its
source.

A single target node, not a list, gets its parent's source unless a map rule
maps it to another. It isn't built under a loaded node, which has no source. A
list stays missing until a map rule fills it, so the export leaves it out. One
with a schema default starts with it, as `inners: []`.

Target rules select on these sources. Their subtype selectors, `#x` included,
and `attr()` read the source, never the target node. A type selector names the
target node's own type, and so does [`*x`](selectors/family.md), a family's.

A sheet can also write target nodes in place or import them. Those have no
source node attached, so a selector that tests the source never matches them.
Map rules can still fill them
([Transformation](transformation.md#in-place-and-imported-nodes)).

## Merging

Several imports and in-place trees merge deeply, by ID. They merge in require
order, and within a sheet in the order they're written, a comma list's files
too:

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

List items merge by ID, and the later one wins per attribute. A node item with
no ID given is added as new. A single child node merges key by key. So does a
[hash](collection.md#hash), where the later wins per key. A hash of child nodes
merges each node as a list item.

A [plus list](collection.md#plus-list) given a single item, not an array, loads
it as a single-element list, so it merges as that list does.

A node of another type, an item of one ID or a single child, takes the earlier
one's place whole. A list of values, refs or relations is replaced whole, as a
value is:

```text
a.json     { "names": ["a", "b"], "holder": { "title": "a" } }
b.json     { "names": ["b", "c"], "holder": { "icon": "b" } }
merged     { "names": ["b", "c"], "holder": { "title": "a", "icon": "b" } }
```

Only separate trees merge. Within one tree, two items of a list with one ID are
a [`duplicate-id`](errors.md#duplicate-id).

---

**Related:**

- [Schema](schema.md)
- [Attribute](attribute.md)
- [Rule](rule.md)
- [Import](import.md)
- [Export](export.md)
- [Config](config.md)
