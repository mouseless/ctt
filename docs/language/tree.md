# Tree

> [!WARNING]
>
> Not built yet: the target tree, a node's [parent](#parent) attribute, a
> single child node merging key by key, `source-id` and `target-id`, `attr()`
> reading a generated ID, numbering items rules add, and exported refs to a
> generated ID.

A tree is JSON data shaped by a [schema](schema.md). A run reads the source tree
and builds the target tree from it; [rules](rule.md) transform both, and an
[export](export.md) writes them out:

```json
{
  "types": [
    {
      "id": "Order",
      "properties": [{ "id": "Total" }],
      "methods": [{ "id": "Cancel" }]
    }
  ]
}
```

The top object is the tree's `:root`, as CSS's `:root` is a document's top
element. It holds the attributes at its schema's top level, `types` above, and a
[selector](selector.md) names it `:root`.

A tree is written in place, as strict JSON:

```text
<tree> =
──┬─ @source ─┬── tree ── JSON-OBJECT ──▶
  ╰─ @target ─╯
```

```css
@source tree { "types": [{ "id": "Audit" }] }
@target tree { "pages": [{ "component": { "$type": "Text" } }] }
```

A tree can also be [imported](import.md) from files, found by
[path](sheet.md#paths) as sheets are:

```css
@import source tree "./source.json";
```

Without either, a tree is empty; a tree imported or written with no schema is a
build [error](errors.md#missing-schema). A tree is [exported](export.md) as the
run leaves it.

A tree loads through its schema. An attribute the schema doesn't declare is
never read into it, so no selector, rule or merge sees it, and no export writes
it; a value of a type its attribute doesn't take is a [build
error](errors.md#type-mismatch), and a `null` is missing:

```css
@source tree { "types": [{ "id": "Order", "extra": "dropped" }] }  /* type declares no extra */
@source tree { "types": [{ "id": "Order", "rank": "high" }] }      /* rank: number; an error */
@source tree { "types": [{ "id": "Order", "rank": null }] }        /* no rank */
```

## ID

Every node has an ID, an attribute, `id` unless [`@config`](config.md)'s
`source-id` or `target-id` names another.

Where a node's kind declares ID, the tree or the rule building the node gives
it; it must be a [string](errors.md#invalid-type), and it's
[read-only](errors.md#id-edited).

Any other node gets a generated ID: on a kind not declaring ID, or where a node
has none, even if the schema requires it or gives it a default:

```json
{ "id": "Order", "tags": [{ "text": "sale" }] }
```

```text
x23fd9a01c4e7b2d8  ◀── hash of  Order   the owner's ref ID
                                tags    the attribute holding it
                                0       its number in the list, if in one
```

The hash is the implementation's own, 16 lowercase hex digits after `x`, and the
same tree always gives the same ID.

A list numbers each item as it's loaded or added, from 0, and never reuses a
number until it's emptied, so a removal changes no other item's ID, while
`:first-child` and the like read where an item stands now:

```css
type#order { tags: { text: "a"; }, { text: "b"; }; }       /* a 0, b 1 */
type#order { tags: exclude(select(> tag:first-child)); }   /* a out; b keeps 1, now first */
type#order { tags: { text: "c"; }; }                       /* c 2 */
```

A generated ID is unique among its siblings, and the same tree gives the same
IDs. It's a shadow attribute, as the [parent](#parent) is: a filter tests it and
`attr()` reads it, while no rule gives it and the node's JSON never holds it.
Only an exported ref to such a node writes it, as its value, and as the node's
ID when the node is exported too:

```text
:root
└─ types
  └─ Order       ID: Order               type declares id, given
    └─ ui-route  ID: x23fd9a01c4e7b2d8   ui-route doesn't, generated
```

On a kind not declaring ID, an ID in the tree is [dropped](#tree), and one in a
rule is unknown:

```css
@source tree { "types": [{ "id": "Order", "ui-route": { "id": "main" } }] }   /* dropped */

@source {
  ui-route#main { path: "main"; }   /* matches nothing */
  ui-route { id: "main"; }          /* an unknown attribute */
}
```

A selector's `#cancel` finds a node by its ID, a given one matched as
[names](selector.md) are and a generated one by a prefix of 6 lowercase hex
digits at least, while `[id="Cancel"]` matches an ID's text exactly:

```css
method#cancel            /* Cancel, cancel */
method[id="Cancel"]      /* Cancel only */
ui-route#x23fd9a         /* x23fd9a01c4e7b2d8 */
ui-route[id^="x23fd9"]   /* the same, as text */
```

### Ref ID

A ref ID joins the IDs of a node's ancestors and its own with `.`:

```text
:root
└─ types
  └─ Order       ID: Order   Ref ID: Order
    └─ methods
      └─ Cancel  ID: Cancel  Ref ID: Order.Cancel
```

> [!NOTE]
>
> A `.` in an ID is escaped, `\.`, and a `\` too, `\\`: `Order\.Line.Cancel` is
> method `Cancel` of type `Order.Line`.

The language builds ref IDs for its own use: rules can't read or match one, and
one is never exported, except as the value of an exported ref or relation.
[`bake inspect`](../inspect.md)'s `--id` takes one, a generated ID shortened as
`#` takes it, e.g. `Order.x23fd9a`; a prefix two siblings share names both.

## Parent

Every node holds its parent in a shadow attribute named after the parent's
kind: a [filter](selector.md) tests it and `attr()` reads it, while the node's
JSON and its export never hold it:

```css
parameter[method#update]   /* a parameter of method update */
attr(id of attr(method))   /* on a parameter: its method's ID */
```

A kind whose schema declares an attribute by that name keeps its own, and its
nodes don't hold their parent.

## Target tree

[Map rules](target.md#map-rules) build the target tree from the source tree,
attaching each target node they build to its source node.

When the target node is a single item, not a list, it gets its parent's source
unless a map rule maps it to another; a list stays empty until a map rule fills
it.

Target rules select on these sources: their filters, `#x` included, and
`attr()` read the source, never the target node.

A sheet can also write target nodes in place or import them; those have no
source node attached, so a selector filtering on the source never matches them,
while map rules can still fill them
([Transformation](transformation.md#in-place-and-imported-nodes)).

## Merging

Several imports and in-place trees merge in require order, deeply, by ID:

```text
a.json
{
  "types": [
    {
      "id": "Order",
      "note": "a",
      "ui": { "title": "a" }
    }
  ]
}

b.json
{
  "types": [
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
  "types": [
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
given is added as new. A single child node merges key by key.

---

**Related:**

- [Schema](schema.md)
- [Attribute](attribute.md)
- [Rule](rule.md)
- [Import](import.md)
- [Export](export.md)
- [Config](config.md)
