# Plan

This week's items, in order: the target tree, before the rest of
[ROADMAP.md](ROADMAP.md); the first is next, the rest planned when they start.

**Pick up here:** ctt: Source Rules Live: Sheets Live, After Defaults, Options
next.

## ctt: Source Rules Live

The coverage check's source rules run, in
[misc/evals/baked-coverage/](misc/evals/baked-coverage/README.md), but those
needing relations or a later item. Its map and target rules stay as they are:
`components.ctts` waits for families, unions and `json`.

Each Sheets Live task, before Defaults or after, goes the same way. A rule is
uncommented and run by `make test`'s `baked-coverage`. It hits a node of
`model.json`; a member a rule names that the slice lacks is added, as baked's
playground has it. `tree.yml` gains what the rule gives, checked by hand against
baked's exports in `../baked`. A `// waits for:` line left names only what still
waits. A gap met, a rule the pages don't back or a page a real rule shows wrong,
is settled in the page first, then in the rule or the code, its case pending and
reviewed before code.

### Sheets Live, After Defaults

What an option reaches: the REST sheet leaves initializers out, and the theme
reads its actions. In this order.

- [ ] **Options:** the three `@config` blocks live as written, `!default`
  kept, then the rules reading them:
  - `coding-style/initializable-via-method-name.ctts`: `initializer`,
    `transient`
  - `remaining-services-are-singleton.ctts`: `singleton`, after `transient`
  - `command-via-method-name.ctts`: `command` and `command-method`
  - `name-based-label.ctts`: `label`
- [ ] **REST actions:** `binding/rest.ctts`, every rule, in the sheet's order:
  controllers, actions, parameters, the HTTP methods, `from: "query"`, the
  route's clean-up, then `route` in the `api-route` tier. With it
  `rich-entity.ctts`'s initializer action and its POST. Against
  `.baked/rest-api/parents.kdl` and the slice's other types' files.
- [ ] **REST conventions:** the features' rules on what REST actions gave:
  - `add-remove-child-as-sub-resource.ctts`: the plural child route; the
    DELETE's route parameter still waits for the API target
  - `command-via-method-name.ctts`: no controller for an unbindable transient
    command, the class name as the action's, the root path as the group
  - `initializable-via-method-name.ctts`: the initializer's name off the route
  - `locate-via-id.ctts`: a locatable's actions routed below it
  - `resource-via-id-initializer.ctts`: the plural group; `resource` itself
    waits for `rel()`, and its two rules after it for `resource`
  - `suffix-based-client.ctts`: no controller for a client
  - `query-via-plural-name.ctts`: By actions GET; the rest waits for `rel()`
  - `uri-return-is-redirect.ctts`: a method returning `Task<Uri>` added to the
    slice
  - `use-nullable-types.ctts`: a required parameter required in the API, its
    rule written, the sheet holding only a comment today
  - `namespace-as-route.ctts`: the base route from `module`'s `value`
  - a wait naming "the REST API sheet" for values that aren't members becomes
    "the API target"
- [ ] **Theme's source rules:** `theme/default.ctts`: `ui-data` with its
  `prop` and `label`, hidden on an id property, `ui-action`, its `event`, the
  `l` texts, and a method's section groups by a key call. The `[id]` param
  waits for `rel()`, the body check for `@error`. With it the `@source` blocks
  of the `ux/` sheets that sit commented under a target rule's wait:
  `labels-are-frozen.ctts`, `description-property.ctts`, the tab groups of
  `actions-are-contents.ctts`, the `l` texts and `aliases` of the rest, and
  `data-table-defaults.ctts`'s event. `object-with-list-is-data-table.ctts`
  waits for `rel()`. The `l` texts against
  `ui/playground/.baked/locale.en.json`.
- [ ] **Menu routes:** `playground/theme/routes.ctts`'s tree of menu routes
  and its sections, then `theme/routes.ctts`'s rules on them: the path from
  the name, the route's `l` keys, `side-menu`, the section groups by
  `scope()`, and the specs' icon by `!default`.
- [ ] **Playground overrides:** each sheet's source rules, its members added
  to the slice:
  - `authentication-samples.ctts`, `documentation-samples.ctts`,
    `exception-samples.ctts`, `override-samples.ctts`: on an `api-action` or
    an `api-parameter`
  - the three `entity-with-*-id.ctts`: on an `id-property`, against
    `.baked/data-access/`
  - `child.ctts`, `form-sample.ctts`: on a `ui-data` or a `ui-action`
  - `report-page-sample.ctts`: the tab names by `:is()`
  - `playground/theme/routes.ctts`: the routes of CacheSamples,
    ReportPageSample and RouteParametersSample
  - `playground/theme/custom.ctts`: the export label's `l`

### Closing

- [ ] **What still waits:** every `// waits for:` line of a source rule, read
  once more: each names `rel()`, `opposite()`, JSON values, `@error` or
  the API target, nothing built. The coverage
  [README](misc/evals/baked-coverage/README.md) says what runs now.
- [ ] **Gate probes:** the iteration's gate
  ([specific.md](.agents/specific.md#parking)), with bug probes beside them, on
  what ctt: Selectors and ctt: Functions built too, as neither ran them.
  Findings reported first, fixes as specs, then code.
- [ ] **Agent docs cut:** the agents' `selector` and `function` cut down:
  their split from `language` raised the tokens an agent reads (grammar probe
  2026-12-04).
- [ ] **Grammar probe:** a run after the cut, B3 gaining items on `!default`,
  its gaps proposed here.
- [ ] **Bench run:** `make bench`, its row and a note in
  [speed.md](docs/speed.md), the first since those two items.
- [ ] **Slowdown:** B-2026-12-05 in [speed.md](docs/speed.md), against
  B-2026-12-02-2: `inspect source 'method'` 9 ms against 3, three times,
  past the run-to-run third; compiling 119 ms against 102 to 103, the target
  92 to 157 against 79 to 134, within it. Rerun first, then trace what grew,
  inspect first; ctt: Selectors and ctt: Functions came between.

---

milestone: language implementation

---
