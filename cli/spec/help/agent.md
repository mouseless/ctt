# Sample

A link in parentheses gives its command after a comma (Layer,
'bake help layer'); one in a sentence, as Sheet ('bake help sheet') is, gives it
in parentheses. A link whose text names a file is the command alone: see cli.md,
and 'bake help <topic>'. Any other keeps its text: bake.ebnf.md, a section and a
site.

## Tables

| Concept                 | What it is |
| ----------------------- | ---------- |
| tree ('bake help tree') | JSON data  |
| plain                   | `no link`  |

## Code and `snippets`

Inline code, `@source`, keeps its backticks.

<details>
<summary>The same, collapsed: <code>sample.bake</code></summary>

```bake
@source { type { entity: auto; } }
```

</details>

<details>
<summary>And again: <code>other.bake</code></summary>

```bake
@source { method { dangerous: auto; } }
```

</details>

```bake
@source {
  type { entity: auto; }

  method { dangerous: auto; }
}
```

- A list item whose link, Layer ('bake help layer'), takes it past the line's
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
> An important point, whose link to Layer ('bake help layer') takes it past the
> line's end once it is a command.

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

- Rule ('bake help rule')
- Functions ('bake help function')
