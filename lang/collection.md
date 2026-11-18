# Collection

> [!WARNING]
>
> Not built yet: `append()` and lists of relations.

A collection holds several items in one [attribute](attribute.md): values,
marks, child nodes or references, its kind written after the attribute's type:

```text
<collection> =
* ──▶
```

```css
@source schema {
  locale {
    aliases: string*;           /* values */
  }

  class {
    keywords: mark(string)*;    /* marks */
    tags: tag*;                 /* child nodes */
    interfaces: ref(class)*;    /* references */
    parts: rel(class, part)*;   /* relations */
  }

  tag { text: string?; }
}
```

<details>
<summary>JSON Schema</summary>

```json
{
  "$defs": {
    "Locale": {
      "properties": {
        "aliases": { "type": "array", "items": { "type": "string" } }
      }
    },
    "Class": {
      "properties": {
        "keywords": { "type": "array", "items": { "$ref": "#/$defs/$Mark", "type": "string" } },
        "tags": { "type": "array", "items": { "$ref": "#/$defs/Tag" } },
        "interfaces": { "type": "array", "items": { "$ref": "#/$defs/$Ref", "$type": "Class" } },
        "parts": {
          "type": "array",
          "items": { "$ref": "#/$defs/$Rel", "$type": "Class", "$role": "part" }
        }
      }
    },
    "Tag": {
      "properties": { "text": { "type": "string" } }
    }
  }
}
```

</details>

## Lists

`*` makes a list, none or more.

A list's last write wins, as a single value's does ([Layer](layer.md)): a rule's
values replace it, in the order written, a value given twice kept twice, as a
list is a list, not a set. [`append()`](function.md#append) adds values at the
end instead, [`remove()`](function.md#remove) takes every match out, and `empty`
empties the list.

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

A list of child nodes is written by its entries instead, as
[below](#child-nodes).

### Marks

A list of [marks](extension.md#marks) takes a type, never a literal: `mark*`,
which would hold `true` alone, and `mark(false)*` are
[errors](errors.md#invalid-type).

A rule gives it in the [build phase](declaration.md#phases), as any mark, so a
configure in the same tier already selects by it, where a list of values comes
too late:

```css
class#order { keywords: "sale"; }               /* a build */
class[keywords~="sale"] { title: "On sale"; }   /* a configure, same tier: sees it */
```

### Child nodes

A list of [child nodes](extension.md#child-nodes) is an ordered map, as
JavaScript's `Map` is: each entry keyed by its node's ID, in the order entries
came, and still a JSON array in the tree. An entry's key comes first, text or a
call giving text, then its node type's name, which an `any` list needs, then its
block, each optional but one:

```css
class#order { tags: "new" { text: "New"; }; }         /* adds new, or renews it */
class#order { tags: "new"; }                          /* new, empty */
class#order { tags: { text: "Sale"; }, tag; }         /* adds two, their IDs generated */
page { actions: "save" button { label: "Save"; }; }   /* an any list: the key, then the type */
```

A key the list holds renews that entry, as a block
[renews](declaration.md#a-single-child-node) a single child node, one given
twice in a declaration too. A key goes only to a node type declaring an ID,
[never](errors.md#generated-id) one whose IDs are all generated, and an ID
inside a block is an [error](errors.md#id-edited).

A node's children each have their own ID, across all its attributes, as an HTML
page's `id`s do, so a ref ID names one node: a key another attribute's child
node holds is a [duplicate](errors.md#duplicate-id), never a renewal:

```css
class#order { ui-data: "main"; tags: "main"; }   /* error: ui-data holds main */
```

A rule edits or [removes](function.md#remove) an entry by selecting it, a source
rule or a [map rule](target.md#map-rules), whose lists hold source nodes as
`select()` gives them; a target rule never does:

```css
class#order tag#new { text: "Newer"; }             /* edits one */
class#order { tags: remove(select(> tag#new)); }   /* takes it out */
```

### References

A list of [references](cross-link.md#references), `ref(class)*`, is an ordered
map keyed by the ref ID of the node each item names, each node once, a tree
naming one twice too: `->` crosses each, and a selector on it matches when one
item passes, as on any list ([Selector](selector.md#subtype-selectors)):

```css
class[interfaces#i-enumerable] { enumerable: auto; }   /* one of them is IEnumerable */
```

The run drops a ref naming no node, as if it were `none`; a list drops only the
item, and stays, empty if that was its last.

### Relations

A to-many [relation](cross-link.md#relations), `rel(...)*`, is an ordered map
keyed by the ref ID of each node it reaches, as a list of
[references](#references) is: each node once, a node given twice kept once.

---

**Related:**

- [Attribute](attribute.md)
- [Extension](extension.md)
- [Cross-link](cross-link.md)
- [Declaration](declaration.md)
- [Function](function.md)
- [Selector](selector.md)
- [Errors](errors.md)
