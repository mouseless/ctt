# Tree

> [!WARNING]
>
> Not built yet: the target tree.

A tree is JSON data, its [nodes](node.md) shaped by a [schema](schema.md). A run
reads the source tree and builds the target tree from it:

```json
{
  "types": [
    {
      "name": "Order",
      "properties": [{ "name": "Total" }],
      "methods": [{ "name": "Cancel" }]
    }
  ]
}
```

A tree is written in place, as strict JSON:

```text
<tree> =
──┬─ @source ─┬── tree ── JSON-OBJECT ──▶
  ╰─ @target ─╯
```

```css
@source tree { "types": [{ "name": "Audit" }] }
@target tree { "pages": [{ "component": { "$type": "text" } }] }
```

A tree can also be [imported](import.md) from files, found by
[path](sheet.md#paths) as sheets are:

```css
@import source tree "./model.json";
```

Without either, a tree is empty; a tree with no schema is a build error. The
data isn't validated against the schema. A target tree written or imported is
static: map rules add their nodes to it, by path, and target rules run over
both. A tree is [exported](export.md) as the run leaves it.

## Merging

Several imports and in-place trees merge in require order, deeply, by id:

```text
a.json    { "types": [{ "name": "Order", "note": "a" }] }
b.json    { "types": [{ "name": "Order", "note": "b" }, { "name": "Audit" }] }
merged    { "types": [{ "name": "Order", "note": "b" }, { "name": "Audit" }] }
```

Nodes with the same id under the same owner merge, the later one winning per
attribute; child lists merge the same way, and new nodes are added.

> [!IMPORTANT]
>
> **Gap: Storage.** How child nodes and lists without ids merge.

---

**Related:**

- [Schema](schema.md)
- [Node](node.md)
- [Import](import.md)
- [Export](export.md)
- [Config](config.md)
- [Functions](rule.md#functions)
