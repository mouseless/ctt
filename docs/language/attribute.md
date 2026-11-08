---
order: 4
---

# Attribute

> [!WARNING]
>
> Not built yet: defaults (`visible: true;`), lists, `exclude()`, relations,
> `json`.

An attribute is a node's named value. Its type, from the schema
([Schema](schema.md)), decides what a rule may give it, and when: a mark, a
child node, a reference or a relation builds; a primitive only configures
([Layer](layer.md#phases)).

```css
@source schema {
  type {
    entity: mark;                    /* a mark */
    route: mark(string)?;            /* a value given at build */
    ui-route: ui-route?;             /* a child node */
    base: ref(type)?;                /* a reference */
    keys: rel(property, key)*;       /* a relation, to many */
    dir: string?;                    /* a primitive */
  }
  ui-route {
    path: string;
    visible: true;                   /* a default, typed as the literal */
  }
}

@source {
  type.entity {
    entity: auto;                    /* marked */
    ui-route: { path: "orders"; }    /* built, then configured */
    keys: select(property#id);       /* related to the id property */
    dir: "sales";                    /* configured, replacing */
  }
}
```

| Type                               | Takes                                              | Phase     |
| ---------------------------------- | -------------------------------------------------- | --------- |
| `mark`                             | `auto` or `true`, marked; `false`; `none`, cleared | build     |
| `mark(string)`, ...                | a value of its type; `none`                        | build     |
| a kind, a child node               | `auto`; `{ ... }`, built, then configured; `none`  | build     |
| `any`                              | `kind`, `kind { ... }`; `none`                     | build     |
| `ref(kind)`                        | a node: `first(select(...))`; `none`               | build     |
| `rel(kind, role)`                  | nodes: `first(select(...))`, `select(...)`; `none` | build     |
| primitive: `string`, `number`, ... | a value of its type; `none` where it's optional    | configure |

- A mark is for primitives only; `mark` alone is `mark(boolean)`.
- `auto` marks a mark or a reference present; a child node is built as its
  schema gives it, its defaults filled in. A reference left `auto` is an error.
- `{ ... }` builds a child node, then configures it: the block applies only to
  the node this declaration built.
- A kind-typed attribute is a child node and builds by itself: the tree's own
  children, `properties: property*`, included.
- A single value's last write wins ([Layer](layer.md)).
- A bare name is a name bake checks (a kind, `auto`, `none`), never text: quote
  text, an enum's member included. `path: orders;` fails with `expected a value, found
  'orders'; quote text, as in "orders"`.
- A node's ID is read-only.

> [!IMPORTANT]
>
> **Gap: Writable fields.** What stays read-only beside the ID, now that rules
> build the tree's own children too.

> [!NOTE]
>
> **Gap: Fields a kind lacks.** An annotation's `target:` limited an `add` to
> its kinds (`#order { add: ui-route; }` landed on types only), and an element
> naming none failed: whether giving an attribute to a node whose kind lacks it
> is skipped or an error.

## Child nodes

A rule selecting a child node edits it, on nodes that have it; a space walks
into it:

```css
@source {
  /* ids stay out of tables */
  type.entity property#id ui-data { visible: false; }
}
```

`type.entity property#id ui-data` and `type.entity property#id::ui-data >
ui-data` say the same.

## Lists

Every list merges: each rule adds, in order, a node given twice kept once.
`exclude()` takes nodes out, and `none` empties the list, so `none` then a value
replaces it.

```css
@source {
  type { keys: select(property#id); }                            /* add */
  type { keys: select(property#tenant-id); }                     /* add */
  type#audit-log { keys: exclude(select(property#tenant-id)); }  /* take out */
  type#money { keys: none; }                                     /* empty */
  type#money { keys: select(property#code); }                    /* then add */
}
```

> [!IMPORTANT]
>
> **Gap: Owned node lists.** For a list of child nodes (`tag: tag*`): whether
> each `{ ... }` adds an item, what counts as given twice, how a rule edits or
> removes some items, and whether a second `owner: { ... }` on a single node
> configures it or replaces it.

## References

A reference links to a node, holding its [ref ID](tree.md#ref-id): `->` crosses
it (`type::base -> type`), and a filter follows it, brackets nesting
(`type[base.entity]`). A space never walks it.

A ref's value is escaped as a ref ID is, so `Order\.Line.Cancel` can't clash
with `Order.Line.Cancel`. One naming two nodes, as overloads do, is a build
error where it's named; duplicates alone are fine. One naming no node leaves the
ref absent.

## Relations

A relation links a source node to others; its far end may get a role, an
attribute of its own marking it.

```css
@source schema {
  type {
    label: rel(property, label)?;                                /* one-way to-one */
    keys: rel(property, key)*;                                   /* one-way to-many */
    locates: rel(type, locatable) opposite(queried-by, query)?;  /* one-to-one */
    parts: rel(type, part) opposite(part-of, whole)*;            /* one-to-many */
  }
  parameter { property: rel(property) opposite(parameter)?; }    /* no roles */
  label { localized: true; }                                     /* a role with attributes */
}

@source {
  type { label: first(select(property[property-type#string])); }   /* set */
  type#audit-log { label: first(select(property#code)); }          /* change */
  type#money { label: none; }                                      /* remove */

  /* from the far end: setting queried-by also sets the query's locates */
  type.locatable {
    queried-by: first(select(:root type#(plural(attr(id)))));
  }
}
```

- `rel(kind, role)` names the far end's kind and its role; `rel(any, ...)`
  relates to any kind. `?` makes it optional, none required, `*` a list.
- `opposite(attribute, role)` names the attribute leading back, on the far end,
  and this end's role. The two bind: writing either sets the other, and changing
  or removing one unbinds the old far end. One with a way back to a list is
  one-to-many: a part has one whole, so adding it to another whole's list, or
  writing its `part-of`, moves it.
- A to-one given several nodes is an error at the rule, naming them; write
  `first()` to pick one. A node of another kind is an error too. `first()` of no
  match is none, and a relation given none stays unset.
- A pair's writes sort as one list, by order, then where they're written; the
  last wins and unbinds what earlier ones bound.

**Roles.** The far end gets its role while the relation reaches it, or when a
rule marks it: a mark, or a child node when a kind named after the role exists
(`label { localized: true; }`).

- A role is writable: a rule may mark one with no relation, and edit its
  attributes as any node's. Removing the relation leaves a mark a rule wrote.
- Roles only when named: `opposite(parameter)` gives the property no role, so
  `property..parameter` is the way to tell it's bound. A role may share the
  relation's name on another kind (`label: rel(property, label)?`), not on the
  same kind, a build error (`extends: rel(type, base)?`).

**Reading.** `::x ->` crosses a relation, `..x` has one, `.role` on the far end
is one: `type::label -> property`, `type..label`, `property.label`. `.x` on the
relation's side is an error.

## Values

- A value must match its attribute's type, and `none` is allowed only where the
  attribute is optional. A JSON Schema `type` limits it the same way, `none`
  only where it lists `null`.
- A rule may leave a required attribute to a later rule, but by the end of the
  run every node, the tree's own included, needs a value for each required
  attribute without a default. Otherwise the run fails, pointing to that
  attribute as the next thing to inspect; `bake check` doesn't run the rules, so
  only a run catches it.

## In the tree

Every attribute is a key of its node, in camelCase (`ui-route` is `uiRoute`);
one given `none` leaves no key:

| Type                | Stored as                                       |
| ------------------- | ----------------------------------------------- |
| `mark`              | `"entity": true`                                |
| `mark(string)`, ... | its value                                       |
| `json`              | its JSON, as written                            |
| child node          | its object; a list of them as an array          |
| `ref`               | the node's ref ID, `"base": "Order"`            |
| `rel`               | the far end's ref ID, or an array on a to-many  |
| role                | `"label": true`, or an object when it's a node  |

> [!IMPORTANT]
>
> **Gap: Storage.** Key casing, camelCase today.
