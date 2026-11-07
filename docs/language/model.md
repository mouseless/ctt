# Model

> [!WARNING]
>
> Not built yet: the target model, and the locale.

A model is JSON data, a tree of nodes ([Node](node.md)), shaped by a schema
([Schema](schema.md)). A run reads the source model and builds the target model.

```css
@import source model "./model.json", "./modules/*.json";
@source model { "types": [{ "name": "Audit" }] }
```

- A model comes from files ([Import](import.md)), or is written in place:
  `@source model { … }` and `@target model { … }` hold strict JSON.
- Without either, a model is empty, and a model with no schema is a build error.
  The data isn't validated against the schema.
- A target model imported or written in place is static target JSON, merged by
  path with what map rules build, each node at its place in the target tree,
  target rules running over both.
- A model is exported as the run leaves it ([Export](export.md)).

## Merging

Several imports and in-place models merge in require order, deeply, by id:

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

The locale is imported and exported like the model: one root in each model,
named by `@config`'s `locale` setting, its languages right below it, each a
key-value object (`"key": "value"`):

```css
@config {
  locale {
    source: locale;
    target: locale;
    default: en;
  }
}

@source schema {
  locale: locale?;
  locale { *: language; }
  language { *: string; }
}

@import source model "./model.json", "./locale.json";
```

- The target has the source's languages, and always the setting's `default` one
  (`en`).
- `localize(key)` gives the key and adds it, with each language's value, to the
  target ([Rule](rule.md#values)). So the target holds only keys a winning
  declaration hit; an overridden one adds nothing.
- A key missing from the source is its own value in every language, with a
  warning; a source with no locale at all gets one warning.
- A key-value entry's key reads as its name: `locale > language` matches each
  language, and `attr(name)` gives `en`.

> [!NOTE]
>
> **Gap: Locale setting.** What `locale` holds when `@config` leaves it out, or
> leaves out its `default`; the redesign gives `en` as the default language.
