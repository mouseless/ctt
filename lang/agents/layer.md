# Layer

## Order

Later wins: by tier, phase, level, offset, then sheet and line (`@require`
order, a glob's by name). Tier `main`, level `base` are built in; `@layer`
declares others.

```cttl
@import source { schema: "./source.schema.json"; tree: "./source.json"; }
@source schema {
  type { entity: mark?; ui-route: ui-route?; }
  ui-route { path: string; rank: number?; }
}
@layer {
  tier { derived { index: after(main); } }
  level { override { index: last; } }
}
@source { type { ui-route: { path: "records"; } } }
@source !derived {
  type > ui-route { path: "x"; }
  type#order !override { entity: none; }
  type#order > ui-route { rank: 1 !+10; }
}
```

An order before an item's block is the block's: in `tags: tag !+10 { text:
"x"; }, tag;` both tags are built at the rule's order, the first's text given
at +10, its offset replacing the rule's; with `!main max` after the list,
built at main max. After a value item, `"a" !+5, "b"`: `syntax-error`.

## Phase

- Marks, child nodes, refs build, as does a union holding a node type, even
  given a value; values configure after; custom attributes are set first, seeing
  no build or configure of their tier. A build reading a value its tier
  configures, `[rank]`, `attr(rank)`, needs a later tier; any other read of a
  rule's write needs a later order, `!+10`, or the same one written after it;
  else `reads-later`. The tree's own values need neither.

## Syntax

- `!tier level offset`, each optional, before `{` or the `;` after a value,
  `rank: 1 !derived min;`; two tiers: `invalid-order`. Offsets: `+10`, `min`,
  `max`, `max-5`. `!global max-5` needs the anchor, `!global +5`:
  `syntax-error`. Inside a `!global` rule an order is global too: a tier, level
  or offset alone, `copy: "x" !+5;`, is `invalid-order`.
- `index: first | last | after(x) | before(x) | 2;`.

## Default

- `!default` gives only where unset; a tree's `""`, `0`, `[]`, `false` stays.
  Any declaration takes it: `codes: remove("a") !default;` runs only where
  `codes` is missing; on a hash, `texts: "k" "v" !default;`, each entry listed
  where the hash lacks its key. Goes before the order or after a node's `}`;
  elsewhere: `syntax-error`. In `@config` a plain value wins; of two defaults,
  the first.

## Allow

- `!optional` lets a rule hit no node. `!allow-<code>` silences a code; on a
  declaration or after the order: `syntax-error`. The codes a rule allows:
  warnings (`empty-block`, `missing-item`, `mixed-type`, `no-hit`,
  `reads-later`, `self-comparing-operand`, a typeless `type-mismatch`, ...);
  errors `no-hit`, `unknown-attribute`, `nothing-built`, as `!optional` does.
  On an at-rule, `@source !allow-no-hit { ... }`, it covers its rules; on a
  rule, its nested ones.
