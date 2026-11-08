# Inspect

`bake inspect <target> <selector> [<property>]` explains a run: what hit each
member, and with `--misses`, what didn't and why. Under an agent it prints YAML
by itself ([cli.md](cli.md)).

- `<target>`: `annotations` (the only one built).
- `<selector>`: a sheet selector (`'method#cancel'`), `'*'` for every member, or
  with `--id` a [ref ID](../language/tree.md#ref-id), `Order.Cancel`. A
  pseudo-element picks one annotation, even on a member lacking it:
  `'method#cancel::dangerous'`. A rule's location instead of target and
  selector, `bake inspect rules/base.bake:8:3`, answers for what that rule
  touched.
- `<property>`: one property of that annotation: `'type#order::ui-route' path`.

## Answer

```yaml
# bake inspect annotations 'Customer.Delete::dangerous' --id --misses
answers:
- target: annotations
  selector: Customer.Delete::dangerous
  id: true
  property: null
  misses: true
  members:
  - member: Customer.Delete
    kind: method
    names:
    - name: dangerous
      has: true
      rules: 2
      history:
      - standing: true
        action: add
        result: applied
        value: null
        paths: [0]
        rule:
          file: main.bake
          line: 11
          column: 3
          order: M±B+0000
          selectors: [type.entity method#delete]
          reason: deleting an entity can't be undone
      - standing: false
        action: add
        result: missed
        expected: "expected name to be #remove but it is #delete"
        paths: [0]
        rule:
          file: main.bake
          line: 14
          column: 3
          order: M±B+0000
          selectors: [type.entity method#remove]
          reason: null
  hint: null
```

- `member`: the ref ID, for `--id`. `name`: an annotation, a property
  (`ui-route.path`, per instance `tag[0].label`) or a field. `has`: whether the
  member has it after the run.
- `history`: newest first. The first `standing: true` entry won; an entry it
  overrode, and every miss, has `standing: false`.
- `action`: `add`, `remove`, `edit` (with `value`), or `init` for what the model
  had (no `rule`).
- `result`: `applied`, `unchanged` (hit, changed nothing: often a removal
  ordered too early) or `missed`, with `expected` judged as the member was when
  the rule ran, in selector syntax.
- `rules` (with `--misses`): how many rules add or edit the name; `0` means none
  tries. Absent on a name cut short by the limit.
- `paths`: indexes into `selectors`, the ones that matched or the one a miss is
  about; a comma list gives one miss per selector.
- `reason`: the comment above the rule, or null.
- `hint`: a next step when nothing matched, such as adding `--id`.
- Empty `members`: nothing matched. `truncated: true`: the answer stopped at
  `--limit` lines (1000 by default).

## Order

`order` is when the rule ran; the later one wins. `M±B+0000` is the tier's
first letter (`M` main, `T` theme), the phase (`±` build, `~` configure), the
level's first letter (`B` base, `O` override) and a signed position (`min` is
`-4990`, `max` `+4989`). `???+0005` is `!global +5`. Equal orders: the later
sheet in import order, then the later line ([layer](../language/layer.md)).
