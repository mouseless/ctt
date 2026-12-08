# `enum()`

> [!WARNING]
>
> Not built yet: enums.

`enum()` lists names as CSS writes keywords. A rule gives one bare.

## Syntax

```text
<enum> =
enum ── ( ──┬─ NAME ─┬── ) ──▶
           ▲        ▼
           ╰── , ───╯
```

```css
@source schema {
  badge {
    severity: enum(low, high); /* an enum */
  }
}
```

<details>
<summary>JSON Schema</summary>

```json
"severity": { "enum": ["low", "high"] }
```

</details>

## Errors

- [type-mismatch](../errors.md#type-mismatch): a name outside the list, or a
  tree's value in another spelling.
- [unexpected-character](../errors.md#unexpected-character): an uppercase
  letter in a bare name.
- [ambiguous-name](../errors.md#ambiguous-name): a bare name that two of the
  list's names kebab-case to.
- [unquoted-text](../errors.md#unquoted-text): a bare name in a matcher against
  an attribute that isn't an enum.

## Description

A rule gives one bare, as in `severity: high;`. A name outside the list is a
[type mismatch](../errors.md#type-mismatch).

[`cttt check`](../../docs/tool.md) finds what a sheet writes: a name, a quoted
text, `empty`, and a call whose type the schema shows. Two reads wait for the
run, which judges them on each node:

- a rule's custom attribute, read by [`var()`](../functions/var.md)
- a target rule's `attr(x)`, where the source's node types declare `x`
  differently ([Target rules](../target.md#target-rules))

A text never gives a name by itself. [`enum()`](../functions/enum.md) reads one
as a name. A value holds a name apart from a text, as it holds JSON apart. So a
custom attribute set by `attr()` holds the name, and `var()` gives it where the
list has it. A text never passes for a name, as the rules run either.

`@config`'s custom attribute holds literals only, so its `var()` on an enum is
found as the rules compile. A custom attribute takes no bare name, having no
list. So `--level: high;` is [unquoted text](../errors.md#unquoted-text):

```css
page { --level: attr(severity); }        /* holds the name */
page badge { severity: var(--level); }   /* the name, where the list has it */
page { --level: "high"; }                /* a text: a type mismatch as it runs */
page { --level: high; }                  /* unquoted text: no list to name */
```

### Spelling

A rule's name finds the schema's by its kebab case, as
[`#order`](../selectors/id.md) finds `Order`. The tree holds the schema's
spelling. So a schema file's `"enum": ["InProgress", "GET"]` is given bare
names, and the tree reads and writes its own:

```css
task { state: in-progress; }   /* "InProgress" */
request { method: get; }       /* "GET" */
request { method: `GET`; }     /* "GET", matched exactly */
```

In a block, a bare name is spelled as written: `enum(low, high)` holds `"low"`.
Backticks write one exactly, as in ``enum(`GET`, `POST`)``. A bare name is
kebab-case wherever it's written, as an ID is. An uppercase letter outside
backticks is [unexpected](../errors.md#unexpected-character).

A tree's value in another spelling, as `"get"`, is a
[type mismatch](../errors.md#type-mismatch), since the list holds spellings.
Two names of one kebab case, as `"Get"` and `"GET"`, make a bare name
[ambiguous](../errors.md#ambiguous-name), as two keys do. Backticks pick one.

### Matchers

An enum attribute takes its name bare, as a declaration gives it. `=` compares
one name, and `~=` tests a list of them. A call that reads an enum is an operand
too. It fits as it fits a declaration.

A bare name finds the list's name by kebab case, as an ID selector does. So two
names of one kebab case both match it, as `#http-server` matches two IDs. A name
in backticks matches one ([Spelling](#spelling)).

A name outside the list, a quoted text and any other matcher are a
[type mismatch](../errors.md#type-mismatch) as the rules compile:

```css
badge[severity=high]     /* that name */
badge[levels~=high]      /* a list holding it */
badge[severity=hihg]     /* error: not a name it lists */
badge[severity="high"]   /* error: text, not a name */
badge[severity^=h]       /* error: ^= compares text */
```

A bare name against any other attribute is
[unquoted text](../errors.md#unquoted-text), as the rules compile. In a compound
selector that names no type, and in a target selector reading several source
types, it's a warning instead. It then skips each type whose attribute is no
enum or whose list lacks the name. It's unquoted text only when no type's
attribute is an enum ([`:attr()`](../selectors/attr.md#matchers)).

## Examples

```css
@source tree {
  "badges": [
    {
      "id": "New",
      "severity": "high"
    }
  ]
}
```

---

**Related:**

- [Attribute](../attribute.md#values)
- [Union](union.md)
- [`:attr()`](../selectors/attr.md#matchers)
