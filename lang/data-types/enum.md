# `enum()`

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

- [invalid-type](../errors.md#invalid-type): a name twice, a keyword bare in
  the list, or an ID typed as an enum. In a schema file, an `enum` holding
  anything but strings, or a `const`.
- [syntax-error](../errors.md#syntax-error): `enum()` with no name.
- [type-mismatch](../errors.md#type-mismatch): a name outside the list, a
  tree's value in another spelling, or a matcher it doesn't take
  ([Matchers](#matchers)).
- [unexpected-character](../errors.md#unexpected-character): an uppercase
  letter in a bare name.
- [mixed-type](../errors.md#mixed-type): a read given to an enum that lists
  only some of its names.
- [ambiguous-name](../errors.md#ambiguous-name): a bare name that two of the
  list's names kebab-case to.
- [unquoted-text](../errors.md#unquoted-text): a bare name in a matcher against
  an attribute that isn't an enum.

## Description

A rule gives one bare, as in `severity: high;`. A name outside the list is a
[type mismatch](../errors.md#type-mismatch).

A name spelled as a keyword, as `auto`, takes backticks, in the list and in a
rule ([Names](../sheet.md#names)): ``size: enum(`auto`, fill);`` is given
``size: `auto`;``. A schema file's `"enum": ["auto", "fill"]` holds it as any
name, and a rule still gives it in backticks.

An enum starts missing, as a block declares no default for it. A block's
defaults are [literals](literal.md). A schema file's `default` gives one.

[`cttt check`](../../docs/tool.md) finds what a sheet writes: a name, a quoted
text, `empty`, and a call whose type the schema shows. Two reads wait for the
run, which judges them on each node:

- a rule's custom attribute, read by [`var()`](../functions/var.md)
- a target rule's `attr(x)`, where the source's node types declare `x`
  differently ([Target rules](../target.md#target-rules)), a
  [mixed-type](../errors.md#mixed-type) warning where only some of them fit

A call that reads an enum fits an enum that lists every name of it. Where the
list has only some, it's a [mixed-type](../errors.md#mixed-type) warning, and
the run judges each node's name:

```css
/* level: enum(low, mid, high); severity: enum(low, high); */
badge { severity: attr(level); }   /* mixed-type: severity lists no mid */
```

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

### In an `any`

An [`any`](any.md) is no enum, so it holds no names. A name read into it is held
as the text it is. A bare name there is
[unquoted text](../errors.md#unquoted-text), and
[`enum()`](../functions/enum.md) [fails](../errors.md#call-failed):

```css
/* level: enum(low, high); value: any?; */
inline { value: attr(level); }      /* the text "high" */
inline[value="high"] { }            /* matches it */
inline { value: high; }             /* unquoted text */
inline { value: enum("HIGH"); }     /* call-failed: no enum goes there */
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

### In a schema file

An `enum` of strings is an enum, with `"type": "string"` or without. Its names
are spelled as the file has them ([Spelling](#spelling)). A fixed value is an
enum of one name, never a `const`:

```json
"severity": { "type": "string", "enum": ["low", "high"] },
"mode": { "enum": ["unset"] }
```

### Matchers

An enum attribute takes its name bare, as a declaration gives it. `=` compares
one name, and `~=` tests a list of them:

```css
badge[severity=high]   /* that name */
badge[levels~=high]    /* a list holding it */
```

A call that reads an enum is an operand too. It fits as it fits a declaration.

A bare name finds the list's name by kebab case, as an ID selector does. So two
names of one kebab case both match it, as `#http-server` matches two IDs. A name
in backticks matches one ([Spelling](#spelling)).

A bare name against any other attribute is
[unquoted text](../errors.md#unquoted-text), as the rules compile.

In a compound selector that names no type, and in a target selector reading
several source types, it's a warning instead. It then skips each type whose
attribute is no enum or whose list lacks the name. It's unquoted text only when
no type's attribute is an enum ([`:attr()`](../selectors/attr.md#matchers)).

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
