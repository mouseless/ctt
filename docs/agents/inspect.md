# Inspect

`cttt inspect <rule-kind> <selector>` shows what hit each node; `--misses`
adds what missed, and why. `cttt help target` has map and target answers.

- `<rule-kind>`: `source`, `map` or `target`.
- `<selector>`: `'method#cancel'`, `'*'`, or with `--id` a ref ID. End it with
  `::name` for one attribute, even one the node lacks. A rule's place,
  `rules/base.ctts:8:3`, answers for what that rule touched.
- `--misses <selector>`: misses only on nodes it matches.
- Answers stop at 5 lines (`truncated: true`); `--limit` raises it. Name one
  attribute, `'Order/Cancel::dangerous' --id`, not a bare type.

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

- `has`: whether the node has the name after the run. `history`: newest first;
  the first `standing: true` entry won.
- `action`: `add`, `remove`, `edit` or `init` (what the tree had). `result`:
  `applied`, `unchanged` (often a removal ordered too early) or `missed`, with
  `expected`.
- `rules` (with `--misses`): rules giving the name; `paths`: which `selectors`
  matched; `reason`: the comment above the rule.

## Order

`order`: when the rule ran; the later wins. `M±B+0000`: tier (`M` main), phase
(`±` build, `~` configure), level (`B` base, `O` override), offset.
