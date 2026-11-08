# Tree

> [!WARNING]
>
> Not built yet: the target tree, and the locale.

A tree is JSON data, its nodes ([Node](node.md)) shaped by a schema
([Schema](schema.md)). A run reads the source tree and builds the target tree
from it:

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

A tree comes from files ([Import](import.md)), found by path as sheets are
([Paths](sheet.md#paths)), or is written in place, as strict JSON:

```css
@import source tree "./model.json";
@source tree { "types": [{ "name": "Audit" }] }
@target tree { "pages": [{ "path": "home", "title": "Home" }] }
```

```text
──┬─ @source ─┬── tree ── { JSON } ──▶
  ╰─ @target ─╯
```

Without either, a tree is empty; a tree with no schema is a build error. The
data isn't validated against the schema. A target tree written or imported is
static: map rules add their nodes to it, by path, and target rules run over
both. A tree is written out as the run leaves it ([Export](export.md)).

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

## Locale

```text
locale ── { ──┬────────────────────────────────────┬── } ──▶
              ╰─┬─┬─ source ──┬── : ── name ── ; ──┤
                ▲ ├─ target ──┤                    ▼
                │ ╰─ default ─╯                    │
                ╰──────────────────────────────────╯
```

The locale is part of each tree: a root named by `@config`'s `locale` setting,
its languages right below it, each a key-value object. It's imported with the
source tree, and written out with the target one. A source tree with two keys:

```json
{
  "types": [ ... ],
  "locale": {
    "en": { "Order": "Order", "Customer": "Customer" },
    "fr": { "Order": "Commande", "Customer": "Client" }
  }
}
```

```css
@config {
  locale {
    source: locale;     /* the source tree's root holding it, locale by default */
    target: locale;     /* the target tree's, locale by default */
    default: en;        /* the language the target always has, en by default */
  }
}

@source schema {
  locale: locale?;
  locale { *: language; }
  language { *: string; }
}
```

`localize(key)`, a function ([Rule](rule.md#functions)), gives the key and adds
it, with each language's value, to the target's locale:

```css
@target {
  page { title: localize(attr(name)); }   /* attr(name): its source's name */
}
```

The target tree after the run holds `Order` only:

```json
{
  "pages": [{ "title": "Order" }],
  "locale": {
    "en": { "Order": "Order" },
    "fr": { "Order": "Commande" }
  }
}
```

`Customer` is left out: no rule localized it, and a declaration that lost adds
nothing either.

> [!WARNING]
>
> A key missing from the source is its own value in every language, and the run
> warns about it; a source with no locale at all gets one warning.

A language is a key-value entry, whose key reads as its name: `locale >
language` matches each one, and `attr(name)` gives `en`, as an export naming a
file per language does ([Export](export.md)).

---

**Related:**

- [Schema](schema.md)
- [Node](node.md)
- [Import](import.md)
- [Export](export.md)
- [Config](config.md)
- [Functions](rule.md#functions)
