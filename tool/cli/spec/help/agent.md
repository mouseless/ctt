# Sample

A link in parentheses gives its command after a comma (Schema,
'cttt help schema'); one in a sentence, as Sheet ('cttt help sheet') is, gives
it in parentheses. A link whose text names a file is the command alone: see
tool.md, and 'cttt help <topic>'. Any other keeps its text: cttl.ebnf.md, a
section and a site.

A reference link takes its target from below, as Rule ('cttt help rule') does,
and so does a shortcut one: 'cttt help export'.

## Tables

| Concept                 | What it is |
| ----------------------- | ---------- |
| tree ('cttt help tree') | JSON data  |
| plain                   | `no link`  |

## Code and `snippets`

Inline code, `@source`, keeps its backticks.

<details>
<summary>The same, collapsed: <code>sample.ctts</code></summary>

```cttl
@source { type { entity: auto; } }
```

</details>

<details>
<summary>And again: <code>other.ctts</code></summary>

```cttl
@source { method { dangerous: auto; } }
```

</details>

```cttl
@source {
  type { entity: auto; }

  method { dangerous: auto; }
}
```

- A list item whose link, Schema ('cttt help schema'), takes it past the line's
  end once it is a command.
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
> An important point, whose link to Schema ('cttt help schema') takes it past
> the line's end once it is a command.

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

- Rule ('cttt help rule')
- Functions ('cttt help function select')
