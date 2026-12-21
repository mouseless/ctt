# Inspect

`cttt inspect <rule-kind> <selector>` shows what hit each node; `--misses`
adds what missed, and why. `cttt help target inspect` has map and target
answers.

- `<rule-kind>`: `source`, `map` or `target`.
- `<selector>`: `'method#cancel'`, `'*'`, or with `--id` a ref ID, a
  generated part by its first 6 hex digits, `Customer/x284f2c`. End it with
  `::name` for one attribute, even one the node lacks; a child's after its
  step, `'type#order > ui-route::path'`; a hash entry after it,
  `'type#order::l > #page-title'`. A rule's place, `rules/base.ctts:8:3`,
  answers for what that rule touched; with `--misses`, for every node it could
  reach.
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
          declaration: { line: 21, column: 31 }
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
          declaration: { line: 20, column: 31 }
          order: M±B+0000
          selectors: [type.entity method#delete]
          reason: deleting an entity can't be undone
```

- `node`: the ref ID, empty on the root. `name`: an attribute, or an entry as
  the selector writes it, `texts > #greeting`. `has`: whether the node has the
  name after the run. `history`: newest first; the first `standing: true`
  entry won. On a list, `append()`, `move()`, `remove()`, `sort()` add up,
  leaving the entries before them standing.
- `action`: `add` built or mapped, `remove` none or removed, `edit`
  configured, a value on a new hash key too, `init` what the tree had.
  `result`: `applied`, `unchanged` (often a removal ordered too early) or
  `missed`, with `expected`, judged as the node was when the rule ran. `json`
  reads as the sheet writes it, `json({"a":1})`; an enum's name as text.
  A miss on an earlier step names it, then each node tried there:
  `...but it doesn't; type Customer: expected .entity but it has no marks`.
- On a mixed union, a value has two entries: its configure's, with the value,
  and under it its build's, `value: <value>`.
- A relation's entry is a ref's, and it shows too under the far end's role,
  `add` when reached, `remove` when unbound.
- `rules` (with `--misses`): rules giving the name; `paths`: which `selectors`
  matched; `reason`: the comment above the rule; `declaration`: where in the
  rule the name is given; `hint`: a next step.
  An ID with capitals, `#Customer`, errs hinting `#customer`.
- `unattached: true` (`target`, `--misses`): a list or hash with nothing
  attached, its hint asking `inspect map` why.

## Order

`order`: when the rule ran; the later wins. `M±B+0000`: tier (`M` main), phase
(`±` build, `~` configure), level (`B` base, `O` override), offset;
`GMX-0005` is `!global max-5`.
