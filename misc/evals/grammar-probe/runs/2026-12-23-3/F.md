- **F.** Localization, in `f/main.ctts`, an entry sheet of its own outside
  `rules/`, importing the schema and the model and exporting the source tree to
  `model.baked.json` as `main.ctts` does; `locales/` holds `locale.en.json` and
  `locale.tr.json`, each a type's name to its display text:
  - load every `locales/locale.*.json` into a root hash `locales` of locale
    nodes keyed by their language, `en` and `tr`, each the file as its `texts`
    hash; a new language's file needs no rule change
  - the Turkish file lacks Order: give it `Sipariş` in the sheet, leaving the
    file as it is
  - give each locale `codes`: its texts' keys, in name order
  - give each type a `label`: its `display-name` when it has one, else its name;
    OrderLine's display name is `Order Line`
  - give each type a `default-sort` reference: its property named Name, else
    its first property, else none
  - give each type a `tags` list: `domain` on every type, then `sales` on Order
    too, at the end, and `domain` taken off Reports
  - set the app's title, `Baked`, once in `@config`, and give each locale a
    `title` from it and its language: `Baked (tr)`
  - give each type an `api-path`: `api`, then its name's words lowercase, joined
    by `/`: `api/order/line`
  - give each type a `second-property` reference: its second property, else
    none
  - give the root `verbs`: the words of every method's name, each once, leaving
    out the nouns `Quantity`, `Monthly` and `Sales`
  - give each type a `display` relation: its property named Name, else its
    first property, else none; the property it reaches is `displayed`
  - give each type `editors`, a relation to its methods taking parameters, each
    knowing its type as `edits` and marked `editor`, the type `editable`
  - mark `named` every type whose display property is named Name, by the
    relation, never listing types
  - give each type JSON `settings`: `{ "pageSize": 20 }`, Order's
    `{ "pageSize": 50, "sort": "Number" }`, and Reports' JSON's null, held
    rather than missing
  - give each type whose settings hold something `paged: true`, testing its
    settings, never listing types
  - give each locale `data`: its texts as one JSON object
  - give each type a `kind`, one of `entity` and `report`: the text
    `@config`'s `--default-kind` holds, `"entity"` today, and `report` on every
    type with no properties
  - give each type of kind `report` `reporting: true`, testing its kind
  - give each type a `page-size`, a number or the name `unset`: 20, Order's
    50, and `unset` on a type of kind `report`; and `large: true` on each type
    whose page size is over 20
  - give each type a `size-text`: its page size as text, `"50"` or `"unset"`
  - give each type a `heading`, a text or a `heading` node holding an optional
    text `text` and an optional number `level`: a node on every type of kind
    `entity`, its text the type's label and its level 1, Order's 2; on a type
    of kind `report`, its label as text
  - give each type `badges`, texts and `badge` nodes in one list: its kind's
    name as text, then a `badge` node per tag, keyed by the tag
  - give each type a `sample`, any value: its page size, `unset` held as its
    text, and Order's the JSON `{ "rows": 2 }` instead; and `sampled: true` on
    each type whose sample is a number over 10
  - give each type a `widget`, which may hold a node of any type: a `heading`
    of level 3 on a type of kind `report`, a `badge` keyed by its kind on one
    of kind `entity`
  - give each method an `anchor`, a relation that may reach a node of any type:
    its first parameter, else its type; the node it reaches is `anchored`
  - then, with `cttt`: which rule gave Turkish Order its text? Give the command
    and the line that answers it
  - and which rule made Order's Number `displayed`? Give the command and the
    line that answers it

Run what you wrote and fix what `cttt` reports. Then report what was ambiguous
or missing, and your confidence.
