# Cross-link

> [!WARNING]
>
> Not built yet: a ref or a relation to a family.

References and relations are [attributes](attribute.md) that link a node to
others across the tree. A reference points one way, at one node. A relation may
bind both of its ends, and mark the far end with a role.

They decide what a [selector](selector.md) can cross or match. Rules give them
in the [build phase](declaration.md#phases), before any configure:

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
> Both belong to the source tree alone. A target schema declaring a reference or
> a relation is a build [error](errors.md#source-only-attribute).
>
> ```css
> @target schema {
>   page { owner: ref(page)?; }   /* an error: the source's alone */
> }
> ```

## References

`TYPE` is one of these:

- a node type's [name](sheet.md#names)
- a [family](schema.md#family)'s name, for a node of any of its members
- `node`, for a node of any type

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

A reference links to a node and holds its [ref ID](tree.md#ref-id). It takes a
node, as in `first(select(...))`. [`attr()`](functions/attr.md) gives the node,
not its ref ID.

`->` crosses it, as in `class::sort-by -> property`. A selector follows it with
nested brackets, as in `class[sort-by[id^="Created"]]`. A space never walks it.

A [list](collection.md#references) of references (`ref(class)*`) holds each node
once.

A ref's value is a ref ID, as in `Order/Cancel`. An ID holding a `/` goes in
backticks ([Tree](tree.md#ref-id)). A ref names one node, since a node's
children each have their own ID [across its attributes](errors.md#duplicate-id).
So a `ref(node)` holds a ref ID too, and its JSON Schema leaves out `$type`.

No ref takes the root. Its ref ID is empty, so it would read back as none. A
`rel(node, role)`'s role lands on every node type, never on the root.

The root given to a ref is a [type mismatch](errors.md#type-mismatch) where the
schema shows it, and a [wrong node type](errors.md#wrong-node-type) where only
the run does: `'owner' takes a node, not the root`.

The run drops a ref naming no node, as if it were `none`. For a tree's ref, it
gives a [warning](errors.md#dangling-ref). The run also drops a ref to a node
that a rule takes out of the tree.

A rule gives a ref only a node or `none`, and `first()` of no match gives
`none`. So no ref points nowhere.

A ref naming a node of another type is never dropped. In the tree, or by a rule
whose `select()` names no type, it's an [error](errors.md#wrong-node-type).
Where the schema shows the type, it's a [type mismatch](errors.md#type-mismatch)
as the rules compile.

> [!TIP]
>
> A node given a new key is the same node, so a ref to it follows. Re-keying box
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

The tree stores a reference as the node's ref ID, as in `"sortBy": "Order/Id"`.

## Relations

In the syntax below:

- `TYPE` is a node type or a family, as in [References](#references)
- `NAME` is an attribute's [name](sheet.md#names)
- `ROLE` is a relation's far-end role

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

A relation links a node to others. Its far end may get a role: an attribute of
its own that marks it.

- `rel(node-type, role)` names the far end's type and its role. The type may
  also be a family or `node`.
- `opposite(attribute, role)` names the attribute on the far end that leads
  back. It also names this end's role.

So `opposite(queried-by, query)` marks the class holding `locates` with
`.query`:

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

`opposite()` takes a relation to a node type only. On a relation to a family or
to `node`, it's an [invalid type](errors.md#invalid-type).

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

A relation takes nodes, as in `select(...)`. Or it takes one, as in
`first(select(...))`.

The two ends of an opposite bind. Writing either gives the other. Changing or
removing one unbinds the old far end.

A relation with a way back to a list is one-to-many. A part has one whole. So
adding it to another whole's list moves it, and so does writing its `part-of`.

A to-many relation (`rel(...)*`) is a [list](collection.md#relations) of the
nodes it reaches.

A to-one given several nodes is an [error](errors.md#too-many-nodes) at the
rule, and the error names them. Write `first()` to pick one. A node of another
type is an error too, as for a [ref](#references). `first()` of no match is
none, and none unsets a relation, unbinding its far end.

A pair's writes sort as one list: by order, then by where they're written. The
last wins and unbinds what earlier ones bound.

### Roles

The far end gets its role while the relation reaches it, or when a rule marks
it. The role is a mark. It's a child node instead when a node type named after
the role exists, as in `label { localized: true; }`.

A role is writable. A rule may mark one with no relation, and edit its
attributes as any node's. Removing the relation leaves a mark that a rule wrote.

A rule's `none` on a far end that the relation reaches sorts with the relation's
write by order. The last one wins.

```css
@source {
  property#code { label: auto; }               /* marked, with no relation */
  property.label label { localized: false; }   /* a role that's a node, edited */
}
```

A role exists only when named. `opposite(parameter)` gives the property no role,
so `property..parameter` is the way to tell it's bound.

A role may share the relation's name on another node type, as
`label: rel(property, label)?` does. But two cases are a build
[error](errors.md#role-conflict):

```css
@source schema {
  class { base: rel(class, base)?; }          /* the role shares its relation's name, on class */
  class { label: rel(property, label)?; }
  property { label: string?; }                /* the far end already has a label of another type */
  class { locates: rel(class, locatable) opposite(queried-by, query)?; }
  class { queried-by: string?; }              /* the way back too */
}
```

The second holds for the way back too: a far end declaring `queried-by:
string?` under `opposite(queried-by, query)` is the same error.

A far end declaring the role's name with the role's own type holds one
attribute. Both the relation and rules write it:

```css
@source schema {
  class { label: rel(property, label)?; }
  property { label: mark?; }   /* the same type: one attribute, no conflict */
}
```

`rel(node, role)` declares its role on every node type of the source schema, a
later sheet's too. Each is judged as above, so a relation named as its role, as
`owner: rel(node, owner)?`, is always the conflict. `rel(node)` names no role
and declares none.

A relation to a [family](schema.md#family) declares its role on every member
alike, a member family's and a later sheet's included, and on no other type.
Each member is judged as above:

```css
@source schema {
  class { related: rel(piece, relative)*; }
  piece family { child; tag; }
  child { relative: string?; }   /* role-conflict: child already has a relative of another type */
}

@source {
  child.relative { }             /* a child the relation reaches */
  *piece.relative { }            /* any member it reaches */
}
```

### Reading

These read a relation `x`:

- `::x ->` crosses it
- `..x` has one
- `[x[...]]` tests its far end, as a [reference's](#references) does
- `.role` on the far end is one

`.x` on the relation's side is an [error](errors.md#extension-selector).
[`attr(x)`](functions/attr.md) gives the far end's node, as a reference's does.
On a to-many relation it gives the list:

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

The tree stores a relation as the far end's ref ID, as in
`"label": "Order/Code"`. On a to-many relation it stores an array of them. The
far end stores its role as `true`, or as an object when the role is a node.

A tree gives either end of a pair, or both when they agree, and loading binds
them as a rule's write does. It needn't store a role: the far end of a tree's
relation gets it.

Two ends that disagree are an [error](errors.md#relation-conflict) as the trees
load, and so is a part two wholes list.

A role the tree's relation reaches is the relation's, so a rule removing the
relation removes it. A `true` no relation reaches is a mark, as a rule's:

```css
@source tree {
  "classes": [
    { "id": "Order", "locates": "Orders" },   /* Orders gets queried-by and .locatable */
    { "id": "Orders" },
    { "id": "Invoice", "properties": [{ "id": "Code", "label": true }] }   /* a mark */
  ]
}
```

---

**Related:**

- [Attribute](attribute.md)
- [Extension](extension.md)
- [Collection](collection.md)
- [Tree](tree.md)
- [Rule](rule.md)
