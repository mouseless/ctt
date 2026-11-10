# Tree

> [!WARNING]
>
> Not built yet: the target tree, a node's [parent](#parent) attribute, a list
> item without an ID, and a single child node merging key by key.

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

Without either, a tree is empty; a tree with no schema is a build
[error](errors.md#missing-schema). The
data isn't validated against the schema. A tree is [exported](export.md) as the
run leaves it.

## ID

A node's ID is its `id` attribute, unless [`@config`](config.md)'s `source-id`
or `target-id` names another, and it's [read-only](errors.md#id-edited). A
selector's `#cancel` finds a node by its ID, matched as [names](selector.md)
are, while `[id="Cancel"]` matches the text exactly, case and all.

> [!NOTE]
>
> A kind needn't have the ID attribute, nor a node a value for it; such a node
> has no ID, and the language generates one for its ref ID.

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

The language builds ref IDs for its own use: rules can't read or match one,
and one is never exported, except as the value of an exported ref or relation.
[`bake inspect`](../inspect.md)'s `--id` takes one.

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

List items merge by ID, the later one winning per attribute; an item without an
ID is added as new. A single child node merges key by key.

---

**Related:**

- [Schema](schema.md)
- [Attribute](attribute.md)
- [Rule](rule.md)
- [Import](import.md)
- [Export](export.md)
- [Config](config.md)
