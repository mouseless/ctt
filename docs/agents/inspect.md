# Inspect

`cttt inspect <rule-kind> <selector>` explains a run: what hit each node, and
with `--misses`, what didn't and why. Under an agent it prints YAML by itself
([tool.md](tool.md)).

- `<rule-kind>`: `source`, or `map` for what map rules attached (`target`
  isn't built).
- `<selector>`: one sheet selector, not a comma list (`'method#cancel'`), `'*'`
  for every node, or with `--id` a ref ID, `Order/Cancel`, on `map` a source
  node's, answered by the target nodes attached to it. A pseudo-node ending it
  picks one attribute, even on a node lacking it:
  `'method#cancel::dangerous'`, `'type#order > ui-route::path'`, and a hash's
  entry after it, one entry:
  `'type#order::l > #page-title'`. A rule's location in place of the selector,
  `cttt inspect source rules/base.ctts:8:3`, answers for what that rule touched;
  the rule kind is always given. With `--misses`, it answers for every node the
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
- rule-kind: source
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

- `node`: the ref ID, for `--id`, empty on the root; `type`: its node type,
  `cttl` on the root. `name`: an attribute, one inside a child node
  (`ui-route.path`), or a hash's entry, as the selector writes it
  (`texts > #greeting`). `has`: whether the node has it after the run;
  `declared: false`: its node type doesn't have it at all.
- A custom attribute, `--page-name`, is a name where a rule sets it on the
  node. Asked by name, `'method#cancel::--page-name'`, an inherited one has
  `inherited-from`, the ancestor's `node` and `type`, or `config`, and the
  `history` there. A `config` entry's `rule` is the `@config` setting:
  `order: "··INIT··"`, `selectors: ["@config"]` and `setting: true`, a field a
  real rule leaves out.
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
- `paths`: indexes into `selectors`, the ones that matched or the one a miss is
  about; a comma list gives one miss per selector.
- `reason`: the comment above the rule, if any.
- `hint`: a next step when nothing matched.
- `unreached`: why a rule's location with `--misses` reached no node.
  A location starting no rule, or a block of only nested rules, is an error,
  `no rule starts here`.
- No `nodes`: nothing matched. `truncated: true`: the answer stopped at
  `--limit` lines (1000 by default).

## Map

`inspect map` asks about target nodes, a selector as a target rule writes it,
`::x` naming the attribute map rules fill:

```yaml
# cttt inspect map ':root::outers'
answers:
- rule-kind: map
  selector: ":root::outers"
  nodes:
  - node: ""
    type: cttl
    attachment:
      node: ""
    names:
    - name: outers
      history:
      - standing: true
        action: add
        result: applied
        attachment:
          node: SetByBase
        rule:
          file: base.ctts
          line: 26
          column: 3
          order: M±B+0000
          selectors: [":root"]
      - standing: true
        action: add
        result: applied
        attachment:
          node: Untouched
        rule:
          ...
```

- `node`, `type`: the target node, as in a source answer; `attachment`: what
  it stands on, absent on a loaded node, which stands on nothing.
- `history`: as a source answer's, a line per source node, entry or value a map
  rule attached, its `attachment` where a source line has `value`; a rule
  attaching several gives a line each, in the order it attached them. With
  `--misses`, a map rule's miss is a line of its own, as on the source: `result:
  missed` and `expected`, no `attachment`; on a loaded node, `expected` ends
  `but it has no source`.
- `attachment` holds one key, its kind: `node`, a source node's ref ID;
  `entry`, the `node` holding the hash, its `attribute` and `key`; `value`, the
  `node` holding the list, its `attribute` and the `value`:

```yaml
attachment:
  entry:
    node: Order
    attribute: l
    key: menu

attachment:
  value:
    node: Order
    attribute: aliases
    value: Sale
```

## Order

`order` is when the rule ran; the later one wins. `M±B+0000` is the tier's first
letter (`M` main, `D` derived), the phase (`·` set, `±` build, `~` configure),
the level's first letter (`B` base, `O` override) and a signed position (`min`
is `-4990`, `max` `+4990`). `GMX-0005` is `!global max-5` (`GAN` absolutemin,
`GMN` min, `GMX` max, `GAX` absolutemax). Equal orders: the later sheet in
require order, then the later line.
