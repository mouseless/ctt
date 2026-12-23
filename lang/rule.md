# Rule

A rule transforms a tree, or maps the source into the target. Its
[selectors](selector.md) pick nodes as CSS picks elements, and its
[declarations](declaration.md) give their attributes values. There are no `if`s:
types and other tests live in the selector.

Values can call the language's [functions](function.md). Map and target rules
have a page of their own, [Target](target.md).

`@source`, `@map` and `@target` hold the rules. An [order](layer.md#orders)
after the at-rule covers every rule inside. A block holds declarations and
nested rules, or an [error](#declared-error) alone:

```text
<rules> =
──┬─ @source ─┬──┬───────────────┬──┬───────────┬── { ──┬──────────────┬── } ──▶
  ├─ @map ────┤  ╰─┬─ <allow> ─┬─╯  ╰─ <order> ─╯       ╰─┬── <rule> ──┤
  ╰─ @target ─╯    ▲           ▼                          ▲            ▼
                   ╰───────────╯                          ╰────────────╯

<rule> =
<selector-list> ──┬───────────────┬──┬───────────┬──┬── <block> ──┬──▶
                  ╰─┬─ <allow> ─┬─╯  ╰─ <order> ─╯  ╰── <error> ──╯
                    ▲           ▼
                    ╰───────────╯

<allow> =
──┬─ !optional ─────────┬──▶
  ╰─ !allow- ── CODE ───╯

<block> =
{ ──┬───────────────────────┬── } ──▶
    ╰─┬─┬─ <declaration> ─┬─┤
      ▲ ├─ <rule> ────────┤ ▼
      │ ╰─ ; ─────────────╯ │
      ╰─────────────────────╯
```

| Nonterminal       | Defined in                        |
| ----------------- | --------------------------------- |
| `<allow>`         | [Allowed codes](#allowed-codes)   |
| `<order>`         | [Layer](layer.md#orders)          |
| `<selector-list>` | [Selector](selector.md)           |
| `<declaration>`   | [Declaration](declaration.md)     |
| `<error>`         | [Declared error](#declared-error) |

```css
@source {
  class.entity {
    ui-data: { visible: true; }
    method#delete { dangerous: auto; }
  }
}
```

| At-rule   | Its rules                                | Walk       |
| --------- | ---------------------------------------- | ---------- |
| `@source` | transform the source tree                | the source |
| `@map`    | fill target attributes with source nodes | the target |
| `@target` | transform the target tree                | the target |

Map and target rules see the source tree once every source rule has run
([Transformation](transformation.md)). Their `#x`, `.x` and `[x]` selectors
read a target node's source.

A node written in place or imported has no source, so they never match it. Only
its type selects it
([Transformation](transformation.md#in-place-and-imported-nodes)).

## Nested rules

A nested rule only selects, and its selector is relative to its parent, as in
CSS nesting:

```css
class.entity {
  route: "/orders";
  ui-data { visible: false; }
}

/* without nesting */
class.entity { route: "/orders"; }
class.entity ui-data { visible: false; }
```

Selector lists pair each of the parent's selectors with each of the nested
rule's:

```css
class#order, class#line {
  method, property { visible: true; }   /* class#order method, class#order property, */
}                                       /* class#line method, class#line property */
```

Each nested rule is a rule of its own. Declarations and nested rules count in
the order they're written. So of two on an attribute in the same
[order](layer.md#run-flow), the later wins:

```css
class {
  & { rank: 1; }
  rank: 2;          /* wins: written after */
}
```

In a node's `{ ... }`, a nested rule selects from the node the block builds:
the one its attribute holds, at any depth. Its `&` is that node:

```css
class.entity {
  ui-route: {
    path: "/orders";
    > ui-data { visible: false; }   /* class.entity::ui-route > * > ui-data */
    &.public { exported: true; }    /* class.entity::ui-route > *.public */
  }
}
```

> [!WARNING]
>
> A nested rule is a rule of its own, so a skipped
> [`!default`](declaration.md#default) block skips only its own declarations. A
> rule nested in it still reaches the node found there:
>
> ```css
> /* a class holding ui-data: title skipped, its inner noted */
> class { ui-data: { title: "x"; > inner { note: "n"; } } !default }
> ```

## Optional rules

A rule must hit a node when it runs, or the build [fails](errors.md#no-hit). So
a misspelled `#name` never passes unnoticed. Each selector of its list must hit
too, or it [warns](errors.md#no-hit).

`!optional` after a rule's selectors marks a rule that may miss, with its
selectors. It covers what an [order](layer.md#defaults) does. On an at-rule it
covers every rule inside, so a package's sheet can opt out whole. On a rule it
covers its nested rules too:

```css
@source !optional {                       /* a package's: any rule may miss */
  class.entity { visible: true; }
}

@source {
  class#order !optional {                 /* and its nested rule */
    > method#legacy { visible: false; }
  }
}
```

It ends at the `{`, not at a comma. So a selector meant to miss goes in a rule
of its own:

```css
class#order { visible: true; }
class#draft !optional { visible: true; }  /* may miss, class#order not */
```

A rule with an empty block runs nothing, so it never fails for hitting no node.
It [warns](errors.md#empty-block) instead. Nor does an [error](#declared-error),
whose check passes when it hits no node.

### Allowed codes

`!allow-` and a code silence that one code for the rule. It covers what
`!optional` covers: an at-rule's rules, and a rule's nested rules. A rule may
allow several codes, each with its own `!allow-`.

These are the codes a rule allows: every warning a rule raises, and three
errors.

| Code                     | Raised as      | In `!optional` |
| ------------------------ | -------------- | -------------- |
| [empty-block]            | warning        |                |
| [extension-selector]     | warning        |                |
| [missing-item]           | warning        |                |
| [mixed-type]             | warning        |                |
| [no-hit]                 | error, warning | yes            |
| [nothing-built]          | error          | yes            |
| [nothing-to-cross]       | warning        |                |
| [reads-later]            | warning        |                |
| [selector-on-value]      | warning        |                |
| [self-comparing-operand] | warning        |                |
| [type-mismatch]          | warning        |                |
| [unknown-attribute]      | error, warning | yes            |

unknown-attribute is allowed for a rule that names no type and hits nodes, none
with the attribute, and for a rule on a family. A name that no node type has
stays an error.

A rule on a [family](selectors/family.md) warns on each member that lacks the
attribute. Allowing it skips those members in silence. A name no member has
stays an error.

[empty-block]: errors.md#empty-block
[extension-selector]: errors.md#extension-selector
[missing-item]: errors.md#missing-item
[mixed-type]: errors.md#mixed-type
[no-hit]: errors.md#no-hit
[nothing-built]: errors.md#nothing-built
[nothing-to-cross]: errors.md#nothing-to-cross
[reads-later]: errors.md#reads-later
[selector-on-value]: errors.md#selector-on-value
[self-comparing-operand]: errors.md#self-comparing-operand
[type-mismatch]: errors.md#type-mismatch
[unknown-attribute]: errors.md#unknown-attribute

> [!TIP]
>
> `!optional` is short for the three codes it marks. `outer !optional` is
> `outer !allow-no-hit !allow-unknown-attribute !allow-nothing-built`.

A warning that no rule raises can't be allowed:
[dangling-ref](errors.md#dangling-ref) comes from a tree, and
[missing-index-entry](errors.md#missing-index-entry) from an `@layer`.

```css
class#draft !allow-no-hit { entity: auto; }       /* may hit no node */
#order !allow-unknown-attribute { dir: "rtl"; }   /* may hit no node with dir */
*panel !allow-unknown-attribute { title: "x"; }   /* members without a title skipped */
outer !allow-no-hit !allow-nothing-built { panel: {}; }
outer !optional { panel: {}; }                    /* the same three at once */
api-action !allow-reads-later { route-parts: kebab(attr(route-parts)); }
```

Any other code after `!allow-` is a [syntax error](errors.md#syntax-error). Its
hint, `cttt help --search 'codes a rule allows'`, finds this list.

## Declared error

`error` and a string fail the build on every node the rule matches, with the
string as the [message](errors.md#declared-error). It stands alone in its
block, with no `;`:

```text
<error> =
{ ── error ── STRING ── } ──▶
```

```css
@source {
  method.api-action([http-method="GET"]):has(> parameter.from-body) {
    error "a GET action can't take a body"
  }
}
```

On a hash's entry, `::x > #key`, it fails if the entry is there, and names the
entry's parent, as `::x(#key)` does.

It checks the tree as its pass leaves it, once every rule of the pass has run.
So an [order](layer.md#orders) doesn't move it. It gives no attribute, so
`error` stays an attribute's name like any other.

A rule of `@source` or `@target` holds it, never one of `@map`. Nor does a
node's `{ ... }`, which builds the node.

---

**Related:**

- [Selector](selector.md)
- [Declaration](declaration.md)
- [Function](function.md)
- [Target](target.md)
- [Layer](layer.md)
