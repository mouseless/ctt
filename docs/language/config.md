---
order: 15
---

# Config

> [!WARNING]
>
> Not built yet: custom properties.

`@config` holds a run's settings and its custom properties, in any sheet. Each
is explained where it belongs; this page gathers them all.

```css
@config {
  order {
    source: main base;
    map: theme base;
    target: theme base;
  }
  id {
    source: id;
    target: id;
  }
  locale {
    source: locale;
    target: locale;
    default: en;
  }
  custom {
    --initializer-names: "With" !default;
  }
}
```

| Entry    | Default                                        | Explained in                              |
| -------- | ---------------------------------------------- | ----------------------------------------- |
| `order`  | `main base` for `source`, `map` and `target`   | [Layer](layer.md#at-rules)                |
| `id`     | `id` for `source` and `target`                 | [Tree](tree.md#id)                        |
| `locale` | `source: locale; target: locale; default: en;` | [Function](function.md#locale)            |
| `custom` | none                                           | [Function](function.md#var)               |

A setting's last value in require order wins; an unknown one is a build error,
with a "did you mean" hint.
