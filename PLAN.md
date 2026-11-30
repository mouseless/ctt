# Plan

This week's items, in order: the target tree, before the rest of
[ROADMAP.md](ROADMAP.md); the first is next, the rest planned when they start.

**Pick up here:** ctt: Map and Target Cases, to plan, as the last item was.

## ctt: Map and Target Cases

The corpus groups ctt: Target Schemas left out, `07-rule` to `10-function`,
`13-export`, `14-layer` and `16-config`, get their target, map and target-rule
versions, melted into their cases as `00-sheet`'s to `02-schema`'s were;
`03-attribute` to `06-collection` have no target twin yet but 05/907, each
gaining its own with its ctt: Map Rules task, their rule versions held by ctt:
Map Rules and ctt: Target Rules:

- cases on a schema or a tree: a target twin
- a case with an `inspect source` entry: an `inspect map` and an `inspect
  target` one beside it
- cases on what all rules share, not on the source alone: an `@map` and an
  `@target` version
- a syntax-only error: no version per rule kind, it rolls across `@source`,
  `@map` and `@target`, while one parser reads it for all
- cases on what the source alone holds, marks, refs and relations: no
  counterpart, but for what a map or target rule reads of them
- export cases and CLI specs: a target version
- `07-rule`: nesting, selector lists and written order roll, the parser
  resolving them for every rule kind; `!optional`, `no-hit`, an empty block and
  a rule not seeing its own writes are twinned, as the target's run goes node by
  node
- `08-selector`: its syntax errors roll; matching is twinned thinly, one twin
  per kind of selector (`#x`, `.x`, `[x]`, a combinator), as only the node a
  selector reads differs on the target; the matcher details (`^=`, `$=`, `~=`)
  run the same code on either node, so they get no twin, said in a NOTE line;
  its On a target section, `:source-type()`, `:target-is()` and positions, waits
  for ctt: Selectors in [ROADMAP.md](ROADMAP.md), mostly unbuilt on the source
  too
- `09-declaration`: its syntax errors roll; `auto`, `none`, `empty`, phases and
  building child nodes are twinned on `@target`, where the build order differs,
  `content` above all; map rules have almost nothing there, taking only what
  `select()` gives
- `10-function`: its syntax errors and `902-argument-counts` roll, the registry
  checking counts for every rule kind; functions that only compute from values,
  `first()`, `keys()`, the text and list functions, run the same code whoever
  calls them, so no twin, said in a NOTE line; the ones reading the tree are
  twinned, as they read something else on the target: `attr()` the node's
  source, `select()` starting from it, `content()`, `key()` and `value()` the
  attachment's source, `var()` walking the target node's own ancestors; the list
  writers, `remove(select(...))` and `move()`, are twinned on `@map`, where the
  list holds source nodes, a target rule taking neither (ctt: Target Rules
  settles its error), 98-output/006-multiple holding the map removal's layout
  already; `make run`'s map show rolls onto it
- `13-export`: the target's export cases; `14-layer`: orders on map and target
  rules; `16-config`: custom attributes set and read in map and target rules,
  built with ctt: Target Rules' 10-function task, `target-id` done with ctt:
  Target Schemas; `12-import` has nothing left, no rules and its target twins
  done
- what ctt: Target Rules left of `00-sheet` to `06-collection`, a target line or
  twin where a case has only its map one, rolled where one checker reads every
  rule kind: 00-sheet/202, 01-tree/002, 03-attribute's 001, 003, 004, 007, 902,
  903 and 905, 04-extension's 002, 102, 103, 106 and 913, 05-cross-link's reads
  of refs, 06-collection's 021, 901 and 902; `15-transformation`'s required and
  loaded nodes under target rules, and a tier and `!global` on them; a loaded
  node's `required-missing`, hinted by type and attribute, in its in-place case
- these groups are mainly coverage: the `00-sheet` to `06-collection` cases
  already force what a map rule can't run without, selecting by the source's ID,
  `!optional`, `select()` from a node's source, `first()`, `key(content())`
- the baked coverage check ([its README](misc/evals/baked-coverage/README.md)):
  whatever map rules, target rules and the target export left waiting, as each
  of those items makes its part live when it lands

### Closing

- [ ] **Baked coverage:** the coverage sheets' map and target lines go live
  where they now run, each `// waits for:` line narrowed to what still waits.
- [ ] **Agent docs gap:** what this item's cases make live on map and target
  rules in the agents' pages (`cttt help language`, `target`), and `unbuilt`
  narrowed, as the last two items did.
- [ ] **Gate probes:** the iteration's gate per
  [specific.md](.agents/specific.md)'s Parking, read-only agent probes, each on
  a few groups of pages in [lang/](lang/README.md) and their cases in
  `lang/specs/`, with bug probes beside them; findings checked first, fixes
  after, as specs, then code.
- [ ] **Grammar probe:** a run per [its
  README](misc/evals/grammar-probe/README.md), on Opus, Sonnet and Haiku; its
  gaps proposed for this item, its answer key brought up to date.
- [ ] **Profiling:** where each slowdown against A-2026-11-28 on A went, by
  timers wrapped around the steps by `previous_def` in a copy, as Target
  profiling did:
  - compile: `change_bench.cr`'s prepare of 10,000 rules, 173 to 176 ms on
    A-2026-11-30-2 against 153 to 156
  - keyed: the keyed child built on 20,000 items, 30 to 31 ms against 17 to 28
  - load: loading the list of 20,000 items, 26 to 63 ms against 7 to 25
  - target rules: the target's shapes with target rules, nodes built on every
    action the worst, 229 to 276 ms on 10,000 types against 193 for values
    given; `build_on_attachments` unprofiled
- [ ] **Bench run:** `make bench`, every bench, its row and a note in
  [speed.md](docs/speed.md) against A-2026-11-30-2.

---

milestone: target tree

---

## ctt: Defaults

`!default` on a declaration, editing only if still empty
([declaration.md](lang/declaration.md)).

- the parser already reads it (`TokenNonterminals#read_suffix`) and raises "not
  supported"; the run skips a value, a mark or a child node that's already
  there, in the places `auto` does, the history showing `unchanged`
- settle "still empty" first: missing only, as `auto` reads it, so a tree's `""`
  stays (the lean), or `""`, `0` and `[]` too
- a misplaced `!default` on an at-rule or a rule points at the rule's start
  (`14-layer/906-order-syntax-errors`), while every other error points at its
  token: point it at the `!default` then
- `!default` on a custom attribute waits for custom attributes, from ctt: Calls
  in [PLAN.md](PLAN.md)

## ctt: Declared Errors

`@error "message";` in a rule's block ([rule.md](lang/rule.md#error)): every
node the rule matches fails the build with the message, code `declared-error`,
once every rule of its pass has run; for baked's build-time checks, such as a
GET action with a body.

## ctt: Locations in JSON

A value's error inside a schema or tree file points at its line and column, and
one inside a tree written in place at its `{` ([errors.md](lang/errors.md));
invalid JSON points at where it breaks, in a file or in place.

## ctt: Unions and Enums

Unions of types (`size: number | "auto";`,
[attribute.md](lang/attribute.md#values)) and enums written as CSS writes
keywords, `severity: enum(low, high);`, a rule giving the value bare,
`severity: high;`, checked against the list, so a typo still fails; a schema
file's `anyOf` and `enum`. `"low" | "high"` is no enum, the TypeScript way.
Every enum error a sheet holds is found by `cttt check`, as the rules compile
(stage 4), never at run: a name outside the list, a quoted `"high"`, `empty`,
an `enum()` naming one twice; its cases are error cases a check run reports.

---

milestone: language implementation

---
