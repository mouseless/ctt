# Inspect

`cttt inspect <pass> <selector>` explains a run: what hit each node, and with
`--misses`, what didn't and why. Under an agent it prints YAML by itself
([cli.md](cli.md)).

- `<pass>`: `source` (the only one built).
- `<selector>`: one sheet selector, not a comma list (`'method#cancel'`), `'*'`
  for every node, each with its `type`, or with `--id` a [ref
  ID](../../lang/tree.md#ref-id), `Order/Cancel`. A pseudo-node ending it picks
  one attribute, even on a node lacking it: `'method#cancel::dangerous'`,
  `'type#order > ui-route::path'`, and a hash's entry after it, one entry:
  `'type#order::l > #page-title'`. A rule's location in place of the selector,
  `cttt inspect source rules/base.ctts:8:3`, answers for what that rule touched;
  the pass is always given. With `--misses`, it answers for every node the
  rule could reach, each with why it missed: each node of its type, or, for a
  rule naming no type, each whose type has an attribute it gives, in the order
  the rule ran and tested them.
- `--misses <selector>`: misses explained only on the nodes the selector
  matches, as `:is()` would; hits still follow `<selector>`:
  `cttt inspect source '*' --misses 'type#order'`. The answer echoes it as
  `misses-selector`, beside `misses: true`, only when given.

## Answer

```yaml
# cttt inspect source 'Customer/Delete::dangerous' --id --misses
answers:
- target: source
  selector: Customer/Delete::dangerous
  id: true
  misses: true
  nodes:
  - node: Customer/Delete
    type: method
    names:
    - name: dangerous
      has: true
      rules: 2
      history:
      - standing: false
        action: add
        result: missed
        expected: "expected ID to be #remove but it is #delete"
        paths: [0]
        rule:
          file: main.ctts
          line: 21
          column: 3
          order: M±B+0000
          selectors: [type.entity method#remove]
      - standing: true
        action: add
        result: applied
        value: true
        paths: [0]
        rule:
          file: main.ctts
          line: 20
          column: 3
          order: M±B+0000
          selectors: [type.entity method#delete]
          reason: deleting an entity can't be undone
```

- `node`: the ref ID, for `--id`; `type`: its node type. `name`: an attribute,
  one inside a child node (`ui-route.path`), or a hash's entry, as the selector
  writes it (`texts > #greeting`). `has`: whether the node has it after the run;
  `declared: false`: its node type doesn't have it at all.
- `history`: newest first. The first `standing: true` entry won; an entry it
  overrode, and every miss, has `standing: false`.
- `action`: `add`, `remove`, `edit` (with `value`), or `init` for what the tree
  had (no `rule`).
- `result`: `applied`, `unchanged` (hit, changed nothing: often a removal
  ordered too early) or `missed`, with `expected` judged as the node was when
  the rule ran, in selector syntax; a rule naming no type that skipped a node
  whose type lacks the attribute says which types have it,
  `entity is on class, not method`.
- `rules` (with `--misses`): how many rules give the name; `0` means none tries.
  Absent on a name cut short by the limit. On a hash's entry, the rules naming
  its key or giving the hash whole (`empty`, `none`, `auto`), its misses too.
- `paths`: indexes into `selectors`, the ones that matched or the one a miss is
  about; a comma list gives one miss per selector.
- `reason`: the comment above the rule, if any.
- `hint`: a next step when nothing matched: adding `--id` to a ref ID; for an
  `--id` text that's a ref ID then a selector, `'Customer > entity'`, the
  selector finding it, `'type#customer > entity'`; and for one naming a child
  node by its attribute, `'Customer/entity::rank'`, the selector stepping to it,
  `'type#customer::entity > *::rank'`.
- `unreached`: on a rule's location with `--misses` that could reach no node,
  why: `type: child`, no node of its type, or, for a rule naming no type,
  `attribute: flag`, no node with its attribute.
- No `nodes`: nothing matched. `truncated: true`: the answer stopped at
  `--limit` lines (1000 by default).

## Order

`order` is when the rule ran; the later one wins. `M±B+0000` is the tier's first
letter (`M` main, `D` derived), the phase (`±` build, `~` configure), the
level's first letter (`B` base, `O` override) and a signed position (`min` is
`-4990`, `max` `+4989`). `???+0005` is `!global +5`. Equal orders: the later
sheet in require order, then the later line ([layer](../../lang/layer.md)).
