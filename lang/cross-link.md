# Cross-link

> [!WARNING]
>
> Not built yet: `rel()`, `opposite()`, `ref(node)` and a ref to a family.

References and relations are [attributes](attribute.md) that link a node to
others across the tree. A reference points one way, at one node; a relation may
bind both of its ends, and mark the far end with a role. They decide what a
[selector](selector.md) can cross or match. Rules give them in the
[build phase](declaration.md#phases), before any configure:

```text
<cross-link> =
──┬─ <ref> ─┬──▶
  ╰─ <rel> ─╯
```

| Nonterminal | Defined in                |
| ----------- | ------------------------- |
| `<ref>`     | [References](#references) |
| `<rel>`     | [Relations](#relations)   |

> [!WARNING]
>
> Both belong to the source tree alone: a target schema declaring a reference or
> a relation is a build [error](errors.md#source-only-attribute).
>
> ```css
> @target schema {
>   page { owner: ref(page)?; }   /* an error: the source's alone */
> }
> ```

## References

`TYPE` is a node type's [name](sheet.md#names), a [family](schema.md#family)'s
for a node of any of its members, or `node` for a node of any type:

```text
<ref> =
ref ── ( ──┬─ TYPE ─┬── ) ──▶
           ╰─ node ─╯
```

```css
@source schema {
  class {
    sort-by: ref(property)?;
    shown-as: ref(component)?;   /* a member of the component family */
    owner: ref(node)?;           /* a node of any type */
  }
}
```

<details>
<summary>JSON Schema</summary>

```json
{
  "$defs": {
    "Class": {
      "properties": {
        "sortBy": { "$ref": "#/$defs/$Ref", "$type": "Property" },
        "shownAs": { "$ref": "#/$defs/$Ref", "$type": "Component" },
        "owner": { "$ref": "#/$defs/$Ref" }
      }
    }
  }
}
```

</details>

A reference links to a node, holding its [ref ID](tree.md#ref-id), and takes a
node, `first(select(...))`; [`attr()`](functions/attr.md) gives the node, not
its ref ID. `->` crosses it (`class::sort-by -> property`), and
a selector follows it, brackets nesting (`class[sort-by[id^="Created"]]`). A
space never walks it.

A [list](collection.md#references) of references, `ref(class)*`, holds each
node once.

A ref's value is a ref ID, `Order/Cancel`, an ID holding a `/` in backticks
([Tree](tree.md#ref-id)). A ref names one node, as a node's children each have
their own ID [across its attributes](errors.md#duplicate-id), so a `ref(node)`
holds a ref ID too, and its JSON Schema leaves out `$type`.

The run drops a ref naming no node, as if it were `none`, a tree's with a
[warning](errors.md#dangling-ref), and so a ref to a node a rule takes out of
the tree: a rule gives a ref only a node or `none`, which `first()` of no match
gives, so no ref points nowhere. One naming a node of another type, in the tree
or by a rule, is an [error](errors.md#wrong-node-type), never dropped.

> [!TIP]
>
> A node given a new key is the same node, so a ref to it follows: re-keying box
> `m` to `n` turns `Order/m` into `Order/n`.

### Example

```css
@source tree {
  "classes": [
    { "id": "Order", "properties": [{ "id": "Id" }] }
  ]
}

@source {
  class#order { sort-by: first(select(property#id)); }
}
```

The tree stores a reference as the node's ref ID, e.g. `"sortBy": "Order/Id"`.

## Relations

`TYPE` is as in [References](#references), a node type or a family, `NAME` an
attribute's [name](sheet.md#names), and `ROLE` a relation's far-end role:

```text
<rel> =
rel ── ( ──┬─ TYPE ─┬── <role> ── ) ──┬────────────────┬──▶
           ╰─ node ─╯                 ╰─ <opposite> ───╯

<opposite> =
opposite ── ( ── NAME ── <role> ── ) ──▶

<role> =
──┬────────────────┬──▶
  ╰─ , ── ROLE ────╯
```

A relation links a node to others, and its far end may get a role, an attribute
of its own marking it. `rel(node-type, role)` names the far end's type, a family
or `node`, and its role; `opposite(attribute, role)` names the attribute leading
back, on the far end, and this end's role. So `opposite(queried-by, query)`
marks the class holding `locates` `.query`:

```css
@source schema {
  class {
    label: rel(property, label)?;                                 /* one-way to-one */
    keys: rel(property, key)*;                                    /* one-way to-many */
    locates: rel(class, locatable) opposite(queried-by, query)?;  /* one-to-one */
    parts: rel(class, part) opposite(part-of, whole)*;            /* one-to-many */
  }
  parameter { property: rel(property) opposite(parameter)?; }     /* no roles */
  label { localized: true; }                                      /* a role with attributes */
}
```

> [!WARNING]
>
> A relation to a family or to `node` takes no `opposite()` yet: its way back
> would land on every member, or every node type, and a family holds no
> attributes. It's [not supported](errors.md#not-supported).

<details>
<summary>JSON Schema</summary>

The first three relations above:

```json
{
  "$defs": {
    "Class": {
      "properties": {
        "label": {
          "$ref": "#/$defs/$Rel",
          "$type": "Property",
          "$role": "label"
        },
        "keys": {
          "type": "array",
          "items": {
            "$ref": "#/$defs/$Rel",
            "$type": "Property",
            "$role": "key"
          }
        },
        "locates": {
          "$ref": "#/$defs/$Rel",
          "$type": "Class",
          "$role": "locatable",
          "$opposite": ["queriedBy", "query"]
        }
      }
    }
  }
}
```

A `rel(node, role)` leaves out `$type`, as a `ref(node)` does:

```json
"shows": { "$ref": "#/$defs/$Rel", "$role": "shown" }
```

</details>

A relation takes nodes, `select(...)`, or one, `first(select(...))`. The two
ends of an opposite bind: writing either gives the other, and changing or
removing one unbinds the old far end. One with a way back to a list is
one-to-many: a part has one whole, so adding it to another whole's list, or
writing its `part-of`, moves it.

A to-many relation, `rel(...)*`, is a [list](collection.md#relations) of the
nodes it reaches.

A to-one given several nodes is an [error](errors.md#too-many-nodes) at the
rule, naming them; write `first()` to pick one. A node of another type is an
[error](errors.md#wrong-node-type) too. `first()` of no match is none, and a
relation given none stays unset. A pair's writes sort as one list, by order,
then where they're written; the last wins and unbinds what earlier ones bound.

### Roles

The far end gets its role while the relation reaches it, or when a rule marks
it: a mark, or a child node when a node type named after the role exists, e.g.
`label { localized: true; }`.

A role is writable: a rule may mark one with no relation, and edit its
attributes as any node's; removing the relation leaves a mark a rule wrote. A
rule's `none` on a far end the relation reaches sorts with the relation's write
by order, the last winning.

```css
@source {
  property#code { label: auto; }               /* marked, with no relation */
  property.label label { localized: false; }   /* a role that's a node, edited */
}
```

A role exists only when named: `opposite(parameter)` gives the property no role,
so `property..parameter` is the way to tell it's bound. A role may share the
relation's name on another node type, as `label: rel(property, label)?` does,
but two cases are a build [error](errors.md#role-conflict):

```css
@source schema {
  class { base: rel(class, base)?; }          /* the role shares its relation's name, on class */
  class { label: rel(property, label)?; }
  property { label: string?; }                /* the far end already has a label of another type */
}
```

A far end declaring the role's name with the role's own type holds one
attribute, which both the relation and rules write:

```css
@source schema {
  class { label: rel(property, label)?; }
  property { label: mark?; }   /* the same type: one attribute, no conflict */
}
```

### Reading

`::x ->` crosses a relation, `..x` has one, `[x[...]]` tests its far end, as a
[reference's](#references) does, and `.role` on the far end is one; `.x` on the
relation's side is an [error](errors.md#extension-selector).
[`attr(x)`](functions/attr.md) gives the far end's node, or a to-many one's
list, as a reference's does:

```css
class::label -> property   /* the property a class's label points to */
class..label               /* a class that has a label */
class[label[id^="N"]]      /* a class whose label starts with N */
property.label             /* a property that is a label */
attr(id of attr(label))    /* on a class: its label's ID */
```

### Example

```css
@source tree {
  "classes": [
    {
      "id": "Order",
      "properties": [{ "id": "Id" }, { "id": "Name" }, { "id": "Code" }]
    },
    { "id": "Orders" }
  ]
}

@source {
  class#order { label: first(select(property#name)); }  /* give */
  class#order { label: first(select(property#code)); }  /* change */
  class#order { keys: select(property#id); }

  /* from the far end: this also gives Orders' locates */
  class#order { queried-by: first(select(:root class#orders)); }
}
```

The tree stores a relation as the far end's ref ID, e.g.
`"label": "Order/Code"`, or an array of them on a to-many. The far end stores
its role as `true`, or an object when the role is a node.

---

**Related:**

- [Attribute](attribute.md)
- [Extension](extension.md)
- [Collection](collection.md)
- [Tree](tree.md)
- [Rule](rule.md)
