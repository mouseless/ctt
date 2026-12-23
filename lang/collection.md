# Collection

A collection holds several items in one [attribute](attribute.md). They may be
values, marks, child nodes or references. Its kind is written after the
attribute's type.

A list keeps the items in order. A plus list is a list the export writes as its
item itself when it holds exactly one. A hash keys each item:

```text
<collection> =
──┬─ * ─┬──▶
  ├─ + ─┤
  ╰─ # ─╯
```

```css
@source schema {
  locale {
    aliases: string*;           /* a list of values */
    codes: string+;             /* a plus list of values */
    texts: string#;             /* a hash of values */
  }

  class {
    keywords: mark(string)*;    /* a list of marks */
    flags: mark+;               /* a plus list of marks */
    labels: mark(string)#;      /* a hash of marks */
    tags: tag*;                 /* a list of child nodes */
    notes: tag+;                /* a plus list of child nodes */
    badges: tag#;               /* a hash of child nodes */
    interfaces: ref(class)*;    /* a list of references */
    bases: ref(class)+;         /* a plus list of references */
    parts: rel(class, part)*;   /* a list of relations */
    pieces: rel(class, piece)+; /* a plus list of relations */
  }

  tag {
    id: string?;
    text: string?;
  }
}
```

<details>
<summary>JSON Schema</summary>

```json
{
  "$defs": {
    "Locale": {
      "properties": {
        "aliases": { "type": "array", "items": { "type": "string" } },
        "codes": {
          "anyOf": [{ "type": "string" }, { "type": "array", "items": { "type": "string" } }]
        },
        "texts": { "type": "object", "additionalProperties": { "type": "string" } }
      }
    },
    "Class": {
      "properties": {
        "keywords": { "type": "array", "items": { "$ref": "#/$defs/$Mark", "type": "string" } },
        "flags": {
          "anyOf": [
            { "$ref": "#/$defs/$Mark", "type": "boolean" },
            { "type": "array", "items": { "$ref": "#/$defs/$Mark", "type": "boolean" } }
          ],
          "default": [true]
        },
        "labels": {
          "type": "object",
          "additionalProperties": { "$ref": "#/$defs/$Mark", "type": "string" }
        },
        "tags": { "type": "array", "items": { "$ref": "#/$defs/Tag" } },
        "notes": {
          "anyOf": [
            { "$ref": "#/$defs/Tag" },
            { "type": "array", "items": { "$ref": "#/$defs/Tag" } }
          ]
        },
        "badges": { "type": "object", "additionalProperties": { "$ref": "#/$defs/Tag" } },
        "interfaces": { "type": "array", "items": { "$ref": "#/$defs/$Ref", "$type": "Class" } },
        "bases": {
          "anyOf": [
            { "$ref": "#/$defs/$Ref", "$type": "Class" },
            { "type": "array", "items": { "$ref": "#/$defs/$Ref", "$type": "Class" } }
          ]
        },
        "parts": {
          "type": "array",
          "items": { "$ref": "#/$defs/$Rel", "$type": "Class", "$role": "part" }
        },
        "pieces": {
          "anyOf": [
            { "$ref": "#/$defs/$Rel", "$type": "Class", "$role": "piece" },
            {
              "type": "array",
              "items": { "$ref": "#/$defs/$Rel", "$type": "Class", "$role": "piece" }
            }
          ]
        }
      }
    },
    "Tag": {
      "properties": {
        "id": { "type": "string" },
        "text": { "type": "string" }
      }
    }
  }
}
```

</details>

## Values

### List

`*` makes a list of none or more.

A list of values' last write wins, as a single value's does ([Layer](layer.md)).
A rule's values replace it in the order written. A value given twice is kept
twice, since a list isn't a set. Instead of replacing it:

- [`append()`](functions/append.md) adds values at the end
- [`insert()`](functions/insert.md) puts values at a position
- [`remove()`](functions/remove.md) takes every match out
- `empty` empties the list

A list of [child nodes](#child-nodes) or [references](#references) is a map
instead, keyed by ID. A rule's write adds to it and never replaces it.

```css
@source {
  locale { aliases: "en"; }                  /* replace */
  locale { aliases: "en-GB", "en", "en"; }   /* replace: the last write wins, en twice */
  locale { aliases: append("en-AU"); }       /* add at the end */
  locale { aliases: remove("en"); }          /* take out, every match */
  locale#en-us { aliases: empty; }           /* empty */
  locale#en-us { aliases: append("us"); }    /* then add */
}
```

A schema file requiring a list starts it with its `default`, or else `[]`.
`auto` gives the same. A block's list is optional, so only `auto` gives its
[default](data-types/literal.md), as in `aliases: "en", "en-GB";`. A list of
child nodes is written by its entries instead, as [below](#child-nodes).

A schema file's `default` inside `items` fills nothing, as a list holds no empty
item. An entry's `default` inside `additionalProperties` fills nothing either. A
`$Mark` item takes only its type from it, as a single
[`$Mark`](extension.md#marks) does.

### Plus list

`+` makes a plus list of none or more. Rules write, select and read it as a
[list](#list). Only the export, the import and the target's build differ. With
exactly one value, the export writes the value itself instead of a
single-element array:

```css
@source schema {
  locale {
    codes: string+;
  }
}

@source {
  locale { codes: "en"; }              /* "codes": "en" */
  locale { codes: append("en-GB"); }   /* "codes": ["en", "en-GB"] */
}
```

A tree loads a single value as a single-element list. `auto` gives its default,
else does as on an optional single attribute (`x?`), not giving the empty list.
`empty` after it satisfies what it asked for, as any value does.

On the target, it's built as an optional single attribute is: it waits for a
target rule, which gives its one item where none is attached
([Transformation](transformation.md#child-nodes)). A mapped one left with no
item is missing, where a list is `[]` ([Target](target.md#values)).

A schema file's `required` on it is ignored, so it stays optional. Its `default`
is read as a tree gives it, a single value or an array.

A single item that is an array, as a `json` or `any` item may be, stays in its
array, `[[1, 2]]`. Written alone it would load as two items.

A schema file declares it as `anyOf`, the value's type, then an array of it.

### Hash

`#` makes a hash of none or more entries. Each entry is a key and its value. The
tree holds a hash as a JSON object, not an array. It keeps the keys as written
and in the order they came. That holds for a key with a `/` too:

```json
{ "id": "fr", "texts": { "Order Line": "Ligne de commande", "eu/tr": "Satir" } }
```

A schema file declares a hash as an object. Its `additionalProperties` is the
entries' type. A file requiring a hash starts it with its `default`, or else
`{}`. `auto` gives the same, and `empty` gives `{}`. `none` removes it.

A block's [default](data-types/literal.md) is entries, as in
`texts: "hi" "Hello";`. Only `auto` gives it.

A rule writes a hash by its [entries](declaration.md). Each is a key, then its
value, with commas between entries. An entry adds its key, or renews it where it
stands. The hash keeps every other key, so a rule never replaces it whole.

```css
@source {
  locale { texts: "Order Line" "Ligne"; }               /* adds Order Line */
  locale { texts: "Invoice" "Facture"; }                /* adds Invoice, keeps Order Line */
  locale { texts: "Order Line" "Ligne de commande"; }   /* renews Order Line where it stands */
  locale#en { texts: empty; }                           /* empties it */
}
```

A text alone is no entry. A hash takes entries, and any other attribute
[refuses](errors.md#type-mismatch) one.

A key that a call gives is text. An enum's name is given as text
([Text functions](function.md#text-functions)), and a number by
[`string()`](functions/string.md).

Any other value is a [type mismatch](errors.md#type-mismatch), and none
[fails](errors.md#call-failed) the call. An entry's value is one value, so a
list there is a type mismatch.

A selector reaches an entry by its key, as in `::texts > #greeting`
([Selector](selector.md#pseudo-nodes)). [`keys()`](functions/keys.md) gives a
hash's keys.

A hash may be read by [`attr()`](functions/attr.md), [`var()`](functions/var.md)
or a [`select()`](functions/select.md) ending on its entries. It reads as itself
where a hash goes.

Where a list goes, it reads as its values in order. That holds in
[`append()`](functions/append.md) and [`remove()`](functions/remove.md) too.
Where one value goes, it's a [type mismatch](errors.md#type-mismatch), even with
one entry:

```css
join(attr(texts), ", ")                         /* "Ligne, Facture" */
class { names: var(--texts); }                  /* the hash's values, as names: string* */
class { names: remove(select(::texts > *)); }   /* takes its values out */
class { title: attr(texts); }                   /* type-mismatch: title: string? */
```

A hash entry reads as itself where a hash entry goes, and as its value where a
value goes. [`key()`](functions/key.md) and [`value()`](functions/value.md) give
either one:

```css
page::labels { content: content(); }                         /* the hash entry */
:root::names { content: key(content()) value(content()); }   /* "page-title" "Order Line" */
```

> [!TIP]
>
> Where a value goes, a hash entry already reads as its value, so `content()`
> alone is short for `value(content())`:
>
> ```css
> :root::names { content: key(content()) content(); }   /* "page-title" "Order Line" */
> ```

### JSON

A list or hash of `json` holds JSON items, each in
[`json()`](functions/json.md). Commas separate a list's items, so `json([1, 2])`
is one item, an array. A list a call gives isn't JSON, so it's a
[type mismatch](errors.md#type-mismatch). `json()` around it gives one array:

```css
@source schema {
  app {
    plugins: json*;
    options: json#;
  }
}

@source {
  app { plugins: json({ "name": "auth" }), json({ "name": "cache" }); }   /* two items */
  app { plugins: json([1, 2]); }                                          /* one item, an array */
  app { options: "auth" json({ "basePath": "./plugins/" }); }             /* an entry */
  app { plugins: attr(aliases); }                                         /* type-mismatch */
  app { plugins: json(attr(aliases)); }                                   /* one item, an array */
}
```

### Enums and unions

A list or hash of an [enum](data-types/enum.md) or a
[union](data-types/union.md) holds items written as its value is. A name is
bare.

[`append()`](functions/append.md), [`insert()`](functions/insert.md),
[`move()`](functions/move.md), [`remove()`](functions/remove.md) and
[`without()`](functions/without.md) take a name where the list holds an enum:

```css
@source schema {
  badge {
    levels: enum(low, high)*;
    sizes: number | enum(unset)#;
  }
}

@source {
  badge { levels: low, high; }         /* two names */
  badge { levels: remove(low); }       /* high */
  badge { sizes: "a" 1, "b" unset; }   /* an entry of each type */
}
```

A name outside the list is a [type mismatch](errors.md#type-mismatch) there
too.

> [!NOTE]
>
> `badge { sizes: "b" unset; }` reads as a keyed node of type `unset` too, as
> `"main" badge;` does. The attribute says which it is. A hash of values takes
> it as an entry.

## Marks

A rule gives marks in the [build phase](declaration.md#phases), in a collection
too. So a configure in the same tier already selects by them. A list or hash of
values comes too late for that:

```css
class#order { keywords: "sale"; }               /* a build */
class[keywords~="sale"] { title: "On sale"; }   /* a configure, same tier: sees it */
```

### List

A list of [marks](extension.md#marks) takes a default as a list of values does:

```css
@source schema {
  class {
    flags: mark*;              /* mark(boolean)*, its default [true] */
    unset: mark(false)*;       /* its default [false] */
    keywords: mark("a", "b");  /* mark(string)*, its default ["a", "b"] */
  }
}
```

### Plus list

A plus list of marks (`mark+`) differs from a list of them as a
[plus list of values](#plus-list) does. It takes a default as a list of marks
does, so `flags: mark+;` defaults to `[true]`, which the export writes as
`true`. A schema file declares it as `anyOf`, the mark, then an array of it.

### Hash

A hash of marks takes entries as its default, as in `mark("menu" "sale")`. So
`mark#` and `mark(false)#` are a [type mismatch](errors.md#type-mismatch), as
`3#` is. A rule writes it by entries in the build phase, as it writes a hash of
values:

```css
class#order { labels: "menu" "sale"; }   /* adds menu, keeps the others */
class.labels { title: "On sale"; }       /* a configure, same tier: sees it */
```

## Child nodes

### List

A list of [child nodes](extension.md#child-nodes) is an ordered map, as
JavaScript's `Map` is. Each entry is keyed by its node's ID, in the order
entries came. In the tree it's still a JSON array.

An entry has up to three parts, in this order. Each is optional, but an entry
needs at least one:

- its key: text, or a call giving text
- its node type's name, which a `node` or family list needs
- its block

```css
class#order { tags: "new" { text: "New"; }; }         /* adds new, or renews it */
class#order { tags: "new"; }                          /* new, empty */
class#order { tags: { text: "Sale"; }, tag; }         /* adds two, their IDs generated */
page { actions: "save" button { label: "Save"; }; }   /* a node list: the key, then the type */
```

A key call giving several texts makes an entry for each, in order. That's how a
list of values takes a call's values. A key call giving none makes none:

```css
class#order { tags: split("new.sale", "."); }   /* adds new and sale */
```

A rule's write adds entries to the list and never replaces it. A key the list
holds renews that entry, as a block [renews](declaration.md#a-single-child-node)
a single child node. So does a key given twice in one declaration.

A key goes only to a node type declaring an ID. It
[never](errors.md#generated-id) goes to one whose IDs are all generated. An ID
inside a block is an [error](errors.md#id-edited).

A node's children each have their own ID across all its attributes, as an HTML
page's `id`s do. So a ref ID names one node. A key that another attribute's
child node holds is a [duplicate](errors.md#duplicate-id), never a renewal:

```css
class#order { ui-data: "main"; tags: "main"; }   /* error: ui-data holds main */
```

A rule edits an entry by selecting it. A source rule or a [map
rule](target.md#map-rules) [removes](functions/remove.md) one. Their lists hold
source nodes as `select()` gives them. A target rule never removes one, though
`empty` clears its list:

```css
class#order tag#new { text: "Newer"; }             /* edits one */
class#order { tags: remove(select(> tag#new)); }   /* takes it out */
```

### Plus list

A plus list of child nodes (`tag+`) differs from a list of them as a
[plus list of values](#plus-list) does. With exactly one node, the export
writes the node itself, an object, and a tree loads an object as a
single-element list:

```css
class#order { notes: "new" { text: "New"; }; }   /* "notes": { "id": "new", "text": "New" } */
class#order { notes: "sale"; }                    /* "notes": [{ "id": "new", ... }, { "id": "sale" }] */
```

A schema file declares it as `anyOf`, the node type, then an array of it.

### Hash

A hash of child nodes (`tag#`) changes only the export. Rules write, key and
select it as a list of them. But its JSON is an object keyed by each node's ID,
given or generated. The node itself leaves that ID out:

```css
class#order {
  badges:
    "new" { text: "New"; },
    { text: "Sale"; }   /* no key: a generated one */
}
```

```json
{
  "id": "Order",
  "badges": {
    "new": { "text": "New" },
    "xb92a5545ba379d79": { "text": "Sale" }
  }
}
```

A tree's hash also keys only a node type declaring an ID. On one declaring none,
its keys are [`generated-id`](errors.md#generated-id). An entry may hold its key
as its ID too. But another ID is an [error](errors.md#id-mismatch), since the
key is the ID.

### A union

A list or a hash of a [union](data-types/union.md) holding a node type holds
values and nodes side by side. An item is a value, written as the value is, or
a node naming its type, with its key and block as above. On
`titles: string | label*;`:

```css
page { titles: "a", label { text: "x"; }, "main" label; }
```

`"main"` alone is a text, never a node's key. `{ ... }` and `"main" { ... }`
name no type, a [type mismatch](errors.md#type-mismatch). A call alone gives
values. One before a type gives a node per key, as in
`split("a.b", ".") label`.

A hash's entry is `"k" "v"`, a value, or `"k" label { ... }`, a node whose ID is
`k`. A node with no key takes a generated one. A value with no key is a
[type mismatch](errors.md#type-mismatch), as on any hash.

Its keys are one namespace, as its JSON is one object. A key written again takes
the place of what holds it, a value or a node:

```css
page { names: "k" "v", "m" label; }   /* names: string | label# */
```

```json
"names": { "k": "v", "m": { "$type": "Label" } }
```

A rule's write adds to the list and never replaces it, as on a list of child
nodes. So `titles: "a";` then `titles: "b";` gives `["a", "b"]`. A keyed node
renews the one of that key. A value or a node with no key is added each time.
`empty` clears it.

Each item takes its place in the build, in the order written. A node is built
there. A value is computed in the configure, in the place it took. A call
giving several values fills its one place with them, in order.

A union holding a [mark](extension.md#marks) places its items the same way, a
mark as a node. Its marks are given in the build, and its texts in the
configure. A call that may give either runs in both, per item, as on a single
one ([Union](data-types/union.md#mixed-union)):

```css
page { flags: true, "word"; }   /* flags: mark | string*; true in the build */
```

A call that changes the list runs by what it names:

- one naming nodes runs in the build, as on a list of child nodes:
  `remove(#main)` takes out the node of that ID, or the hash's entry of that
  key, and `move(#main, first)` moves it
- one naming values runs in the configure, once they're computed:
  `remove("a")`, `move("a", first)`, `append()` and `insert()`
- `sort()` runs in the configure, as its key reads the values

`append()` and `insert()` take values alone. A write adds nodes. An argument
that's a call goes by the type `cttt check` shows it gives, nodes or values.
`sort()` reads its key per item, a value or a node. Keys that aren't all texts
or all numbers [fail](errors.md#call-failed).

`page > label` reaches its nodes, and `[titles~="a"]` matches a value among its
items. A position, as in `::titles(:first-child)`, counts every item, a value or
a node.

A tree's list is one array of values and objects, and its hash one object. Each
object carries `"$type"` ([Union](data-types/union.md#in-a-tree)). The export
writes the same.

On the target, a map rule gives an attachment per source. A target rule fills
each with a node type, as `content: label;`, or a value, as
`content: content();`.

An implied `auto` fills only a value its type fits. An attachment no rule fills
is left out, as a value's is ([Values](target.md#values)), never an error.

So the target's list or hash holds only what map rules attach, beside what the
target tree loads. With no map rule, it stays as loaded, or missing.

A target rule writing items there, with nothing attached, is
[`nothing-built`](errors.md#nothing-built), as on a list of nodes. A
[plus list](#plus-list) takes its one item, as a single attribute does.

Nor does a target rule add, take out or reorder its items
([Target](target.md#auto)).

A written `auto`, on the attribute or as `page::titles { content: auto; }`,
asks for each attachment it names. So an item is required there, in a list and
in a hash. It fills a value its type fits.

On a node's attachment it only asks, and a rule names the type. One still
unfilled is the error at the end, as on a single union
([Transformation](transformation.md#a-union)).

A schema file declares a plus list of a union by the union's members, then an
array of the union ([Union](data-types/union.md#in-a-schema-file)).

## References

### List

A list of [references](cross-link.md#references) (`ref(class)*`) is an ordered
map. It's keyed by the ref ID of the node each item names. It holds each node
once, even when a tree names one twice.

`->` crosses each item. A selector on the list matches when one item passes, as
on any list ([`:attr()`](selectors/attr.md#extension-selector)):

```css
class[interfaces#i-enumerable] { enumerable: auto; }      /* one of them is IEnumerable */
class#order { interfaces: select(:root class.entity); }   /* Entity, Auditable */
class#order { interfaces: select(:root class.base); }     /* Base joins: Entity, Auditable, Base */
```

A rule's write adds the nodes it names to the list, each once. It never replaces
the list, as `Base` joins above. `empty` clears it.

The run drops a ref naming no node, as if it were `none`. A list drops only the
item. It stays, and is empty if that was its last.

### Plus list

A plus list of references (`ref(class)+`) differs from a list of them as a
[plus list of values](#plus-list) does. With exactly one ref, the
export writes the ref ID itself. A schema file declares it as `anyOf`, the ref,
then an array of it.

### Hash

There's no hash of references. `ref(class)#` is an
[error](errors.md#invalid-type), since a list of them is keyed by ref ID
already.

## Relations

### List

A to-many [relation](cross-link.md#relations) (`rel(...)*`) is an ordered map.
Like a list of [references](#references), it's keyed by the ref ID of each node
it reaches.

It holds each node once, and keeps a node given twice only once. A rule's write
adds to it, and `empty` clears it, as on a list of references. A list whose
last node moves to another stays, empty.

### Plus list

A plus list relation (`rel(class, part)+`) is a to-many one, as `rel(...)*` is,
and differs from it as a [plus list of values](#plus-list) does. With exactly
one node, the export writes its ref ID itself. A schema file declares it as
`anyOf`, the relation, then an array of it.

### Hash

There's no hash of relations. `rel(...)#` is an [error](errors.md#invalid-type),
as a hash of references is.

---

**Related:**

- [Attribute](attribute.md)
- [Extension](extension.md)
- [Cross-link](cross-link.md)
- [Declaration](declaration.md)
- [Function](function.md)
- [Selector](selector.md)
- [Errors](errors.md)
