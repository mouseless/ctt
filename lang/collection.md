# Collection

> [!WARNING]
>
> Not built yet: lists of relations, and a key call giving several texts.

A collection holds several items in one [attribute](attribute.md): values,
marks, child nodes or references, its kind written after the attribute's type,
a list keeping them in order and a hash keying each:

```text
<collection> =
──┬─ * ─┬──▶
  ╰─ # ─╯
```

```css
@source schema {
  locale {
    aliases: string*;           /* a list of values */
    texts: string#;             /* a hash of values */
  }

  class {
    keywords: mark(string)*;    /* a list of marks */
    labels: mark(string)#;      /* a hash of marks */
    tags: tag*;                 /* a list of child nodes */
    badges: tag#;               /* a hash of child nodes */
    interfaces: ref(class)*;    /* a list of references */
    parts: rel(class, part)*;   /* a list of relations */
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
        "texts": { "type": "object", "additionalProperties": { "type": "string" } }
      }
    },
    "Class": {
      "properties": {
        "keywords": { "type": "array", "items": { "$ref": "#/$defs/$Mark", "type": "string" } },
        "labels": {
          "type": "object",
          "additionalProperties": { "$ref": "#/$defs/$Mark", "type": "string" }
        },
        "tags": { "type": "array", "items": { "$ref": "#/$defs/Tag" } },
        "badges": { "type": "object", "additionalProperties": { "$ref": "#/$defs/Tag" } },
        "interfaces": { "type": "array", "items": { "$ref": "#/$defs/$Ref", "$type": "Class" } },
        "parts": {
          "type": "array",
          "items": { "$ref": "#/$defs/$Rel", "$type": "Class", "$role": "part" }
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

`*` makes a list, none or more.

A list of values' last write wins, as a single value's does ([Layer](layer.md)):
a rule's values replace it, in the order written, a value given twice kept
twice, as a list is a list, not a set. [`append()`](function.md#append) adds
values at the end instead, [`remove()`](function.md#remove) takes every match
out, and `empty` empties the list.

A list of [child nodes](#child-nodes) or [references](#references) is a map
instead, keyed by ID: a rule's write adds to it, never replacing it.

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

A schema file requiring a list starts it with its `default`, else `[]`, and
`auto` gives the same. A block's list is optional, so only `auto` gives its
[default](attribute.md#values), `aliases: "en", "en-GB";`. A list of child
nodes is written by its entries instead, as [below](#child-nodes).

A schema file's `default` inside `items` fills nothing, as a list holds no
empty item, an entry's inside `additionalProperties` neither; a `$Mark` item
takes only its type from it, as a single [`$Mark`](extension.md#marks) does.

### Hash

`#` makes a hash, none or more entries, each a key and its value. The tree holds
it as a JSON object, not an array, its keys as written, in the order they came,
a `/` among them too:

```json
{ "id": "fr", "texts": { "Order Line": "Ligne de commande", "eu/tr": "Satir" } }
```

A schema file declares a hash as an object, its `additionalProperties` the
entries' type, and one requiring it starts it with its `default`, else `{}`.
`auto` gives the same, `empty` gives `{}`, and `none` removes it. A block's
[default](attribute.md#values) is entries, `texts: "hi" "Hello";`, which only
`auto` gives.

A rule writes a hash by its [entries](declaration.md), each a key, then its
value, commas between them. An entry adds its key, or renews it where it
stands, and the hash keeps every other: a rule never replaces it whole.

```css
@source {
  locale { texts: "Order Line" "Ligne"; }               /* adds Order Line */
  locale { texts: "Invoice" "Facture"; }                /* adds Invoice, keeps Order Line */
  locale { texts: "Order Line" "Ligne de commande"; }   /* renews Order Line where it stands */
  locale#en { texts: empty; }                           /* empties it */
}
```

A text alone is no entry: a hash takes entries, and any other attribute
[refuses](errors.md#type-mismatch) one. A key a call gives must be text, or the
call [fails](errors.md#call-failed), none included.

A selector reaches an entry by its key, `::texts > #greeting`
([Selector](selector.md#pseudo-nodes)), and [`keys()`](function.md#keys) gives a
hash's keys.

A hash, read by [`attr()`](function.md#attr), [`var()`](function.md#var) or a
[`select()`](function.md#select) ending on its entries, reads as itself where a
hash goes, and as its values, in order, where a list goes, in
[`append()`](function.md#append) and [`remove()`](function.md#remove) too. Where
one value goes, it's a [type mismatch](errors.md#type-mismatch), even with one
entry:

```css
join(attr(texts), ", ")                         /* "Ligne, Facture" */
class { names: var(--texts); }                  /* the hash's values, as names: string* */
class { names: remove(select(::texts > *)); }   /* takes its values out */
class { title: attr(texts); }                   /* type-mismatch: title: string? */
```

A hash entry reads as itself where a hash entry goes, and as its value where a
value goes; [`key()`](function.md#key) and [`value()`](function.md#value) give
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

## Marks

A rule gives marks in the [build phase](declaration.md#phases), in a collection
too, so a configure in the same tier already selects by them, where a list or
hash of values comes too late:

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

### Hash

A hash of marks takes entries as its default, `mark("menu" "sale")`, so `mark#`
and `mark(false)#` are a [type mismatch](errors.md#type-mismatch), as `3#` is. A
rule writes it by entries, as a hash of values, in the build phase:

```css
class#order { labels: "menu" "sale"; }   /* adds menu, keeps the others */
class.labels { title: "On sale"; }       /* a configure, same tier: sees it */
```

## Child nodes

### List

A list of [child nodes](extension.md#child-nodes) is an ordered map, as
JavaScript's `Map` is: each entry keyed by its node's ID, in the order entries
came, and still a JSON array in the tree. An entry's key comes first, text or a
call giving text, then its node type's name, which a `node` or family list
needs, then its block, each optional but one:

```css
class#order { tags: "new" { text: "New"; }; }         /* adds new, or renews it */
class#order { tags: "new"; }                          /* new, empty */
class#order { tags: { text: "Sale"; }, tag; }         /* adds two, their IDs generated */
page { actions: "save" button { label: "Save"; }; }   /* a node list: the key, then the type */
```

A key call giving several texts makes an entry for each, in order, as a list of
values takes a call's values, and one giving none makes none:

```css
class#order { tags: split("new.sale", "."); }   /* adds new and sale */
```

A rule's write adds entries to the list, never replacing it. A key the list
holds renews that entry, as a block [renews](declaration.md#a-single-child-node)
a single child node, one given twice in a declaration too. A key goes only to a
node type declaring an ID, [never](errors.md#generated-id) one whose IDs are all
generated, and an ID inside a block is an [error](errors.md#id-edited).

A node's children each have their own ID, across all its attributes, as an HTML
page's `id`s do, so a ref ID names one node: a key another attribute's child
node holds is a [duplicate](errors.md#duplicate-id), never a renewal:

```css
class#order { ui-data: "main"; tags: "main"; }   /* error: ui-data holds main */
```

A rule edits an entry by selecting it, and a source rule or a
[map rule](target.md#map-rules), whose lists hold source nodes as `select()`
gives them, [removes](function.md#remove) one; a target rule never removes one:

```css
class#order tag#new { text: "Newer"; }             /* edits one */
class#order { tags: remove(select(> tag#new)); }   /* takes it out */
```

### Hash

A hash of child nodes, `tag#`, changes only the export: rules write, key and
select it as a list of them, while its JSON is an object keyed by each node's
ID, given or generated, which the node leaves out:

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

A tree's hash, too, keys only a node type declaring an ID; on one declaring
none, its keys are [`generated-id`](errors.md#generated-id). An entry may hold
its key as its ID too, but another ID is an [error](errors.md#id-mismatch): the
key is the ID.

## References

### List

A list of [references](cross-link.md#references), `ref(class)*`, is an ordered
map keyed by the ref ID of the node each item names, each node once, a tree
naming one twice too: `->` crosses each, and a selector on it matches when one
item passes, as on any list ([Selector](selector.md#subtype-selectors)):

```css
class[interfaces#i-enumerable] { enumerable: auto; }   /* one of them is IEnumerable */
class#order { interfaces: select(class.entity); }      /* Entity, Auditable */
class#order { interfaces: select(class.base); }        /* Base joins: Entity, Auditable, Base */
```

A rule's write adds the nodes it names to the list, each once, never replacing
it, as `Base` joins above; `empty` clears it.

The run drops a ref naming no node, as if it were `none`; a list drops only the
item, and stays, empty if that was its last.

### Hash

There's no hash of references: `ref(class)#` is an
[error](errors.md#invalid-type), as a list of them is keyed by ref ID already.

## Relations

### List

A to-many [relation](cross-link.md#relations), `rel(...)*`, is an ordered map
keyed by the ref ID of each node it reaches, as a list of
[references](#references) is: each node once, a node given twice kept once.

### Hash

There's no hash of relations: `rel(...)#` is an [error](errors.md#invalid-type),
as one of references is.

---

**Related:**

- [Attribute](attribute.md)
- [Extension](extension.md)
- [Cross-link](cross-link.md)
- [Declaration](declaration.md)
- [Function](function.md)
- [Selector](selector.md)
- [Errors](errors.md)
