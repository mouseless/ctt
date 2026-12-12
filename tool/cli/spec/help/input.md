# Sample

A link in parentheses gives its command after a comma ([Schema](schema.md)); one
in a sentence, as [Sheet](sheet.md#paths) is, gives it in parentheses. A link
whose text names a file is the command alone: see [tool.md](../docs/tool.md),
and [lang/](README.md). Any other keeps its text: [cttl.ebnf.md](cttl.ebnf.md),
a [section](#tables) and a [site](https://example.com).

A reference link takes its target from below, as [Rule][rule] does, and so does
a shortcut one: [export.md].

## Tables

| Concept         | What it is |
| --------------- | ---------- |
| [tree](tree.md) | JSON data  |
| plain           | `no link`  |

## Code and `snippets`

Inline code, `@source`, keeps its backticks.

<details>
<summary>The same, collapsed: <code>sample.ctts</code></summary>

```css
@source { type { entity: auto; } }
```

</details>

<details>
<summary>And again: <code>other.ctts</code></summary>

```css
@source { method { dangerous: auto; } }
```

</details>

```css
@source {
  type { entity: auto; }

  method { dangerous: auto; }
}
```

- A list item whose link, [Schema](schema.md), takes it past the line's end once
  it is a command.
- A list item:

  ```json
  { "types": [] }
  ```

## Alerts

> [!NOTE]
>
> A note, its second line
> aligned past the mark.

> [!TIP]
>
> A tip, with `code`.

> [!IMPORTANT]
>
> An important point, whose link to [Schema](schema.md) takes it past the line's
> end once it is a command.

> [!WARNING]
>
> A warning.
>
> Its second paragraph.

> [!CAUTION]
>
> A caution.

---

**Related:**

- [Rule](rule.md)
- [Functions](function.md#select)

[rule]: rule.md
[export.md]: export.md
