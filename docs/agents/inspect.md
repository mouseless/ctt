# Inspect

`cttt inspect <rule-kind> <selector>` explains a run: what hit each node, and
with `--misses`, what didn't and why. Under an agent it prints YAML
([tool.md](tool.md)); `cttt help target` has map and target answers.

- `<rule-kind>`: `source`, `map` or `target`.
- `<selector>`: one selector, `'method#cancel'`, `'*'` for every node, or with
  `--id` a ref ID, `Order/Cancel`. A pseudo-node ending it picks one attribute,
  even on a node lacking it, `'method#cancel::dangerous'`, one on a child node
  after its step, `'type#order > ui-route::path'`, and a hash's entry after it
  one entry,
  `'type#order::l > #page-title'`. A rule's location, `cttt inspect source
  rules/base.ctts:8:3`, answers for what that rule touched; with `--misses`,
  for every node it could reach, each with why it missed.
- `--misses <selector>`: misses only on the nodes it matches:
  `cttt inspect source '*' --misses 'type#order'`.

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

- `node`: the ref ID, empty on the root; `type`: its node type. `name`: an
  attribute, or a hash's entry as the selector writes it, `texts > #greeting`;
  `has`: whether the node has it after the run.
- `history`: newest first. The first `standing: true` entry won; an entry it
  overrode, and every miss, has `standing: false`. On a list, edits add up:
  `append()`, `move()`, `remove()` and `sort()` leave the entries before them
  standing.
- `action`: `add`, `remove`, `edit` (with `value`), or `init` for what the tree
  had. A `json` value reads as the sheet writes it, `json({"a":1})`, so a held
  null is `json(null)`, never a removal. An enum's name reads as a text does,
  `high`. `result`: `applied`, `unchanged` (often a removal ordered too early)
  or `missed`, with `expected` judged as the node was when the rule ran.
- On a mixed union, a value gives two entries. Its configure's has the value.
  Its build's, under it, has `value: <value>`. A value that lost has its
  build's alone. A node there gives `type`, its node type. On `mark | string`,
  a call that may give either has its build's entry as for any value, unless
  the build gave `true`: then it has `value: true`, and a configure's entry
  above it only if that gave something else, the `true` `standing: false`.
- `rules` (with `--misses`): how many rules give the name; `paths`: which of the
  rule's `selectors` matched, or the one a miss is about; `reason`: the comment
  above the rule; `hint`: a next step.
- `unattached: true` (on `target`, with `--misses`): a list or hash with nothing
  attached to build on, the hint asking `inspect map` why.
- A relation's entry is a ref's, and its declaration is also an entry under the
  far end's role, `add` when reached and `remove` when unbound, under its way
  back, and under the old whole's list when a part moves; a miss on `..x` expects `[..label]`.

## Order

`order` is when the rule ran; the later one wins. `M±B+0000` is the tier's first
letter (`M` main), the phase (`±` build, `~` configure), the level's first
letter (`B` base, `O` override) and a signed offset; `GMX-0005` is `!global
max-5`.
