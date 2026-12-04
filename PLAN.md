# Plan

This week's items, in order: the target tree, before the rest of
[ROADMAP.md](ROADMAP.md); the first is next, the rest planned when they start.

**Pick up here:** ctt: Source Rules Live, planned and its gaps settled with the
user on 2026-12-04. Sheets Live, Before Defaults first, Reflection marks its
first task. Then Defaults: its pages and a stop for review; its cases, pending,
and a stop; no code before. No grammar probe at this parking: only this plan
changed since 2026-12-04-2, and the agents' help gaps fixed after it wait for
Closing's run.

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

### Sheets Live, Before Defaults

What needs no option. In this order, a later task reading the marks an earlier
one gives.

- [ ] **Reflection marks:** `business/domain-assemblies.ctts`: `service`, by
  `:not()` and `:has()`, and both `external` rules. The namespace rule too:
  NamespaceAttribute is `module`, a child node holding `value`, named apart as
  `action-name` is, `namespace` being the type's parent (settled with the user
  on 2026-12-04). `abstractions.ctts` declares it.
- [ ] **Bindable types:** `coding-style/use-built-in-types.ctts`, its three
  rules, an array of `string` added to the slice; `use-nullable-types.ctts`,
  `bindable` on a nullable, `not-null` and `required`; `records-are-dtos.ctts`;
  `primitive-via-parsable.ctts`.
- [ ] **Parts of a type:** the parts no option names:
  - `coding-style/scoped-via-suffix.ctts`: `scoped`
  - `type-based-id.ctts`: `id-property` and its `route-name`
  - `status-enum-via-suffix.ctts`: the four severities by `>=` and `<`; then
    `status`, the dump's `underlyingType` added to `model.schema.json` and
    the slice's nullables
  - `rich-entity.ctts`: `entity` by a computed operand, then `bindable` and
    `locatable`
  - `orm/auto-map.ctts`: `column` and `foreign-key`, against
    `.baked/data-access/`
  - `query-via-plural-name.ctts`: the two `query-method` rules, on
    FormSample's
  - `authorization/claim-based.ctts`: `allow-anonymous`; `require-user`'s copy
    still waits for JSON values

### Defaults (8)

`!default`, brought from ROADMAP so the sheets' options run as written. Where it
stands, read on 2026-12-04:

- No page owns its rule. [declaration.md](lang/declaration.md) has its syntax
  and one line on a block; [layer.md](lang/layer.md)'s note has one phrase;
  [config.md](lang/config.md) and [var()](lang/functions/var.md) say
  `@config`'s.
- The parser reads it (`TokenNonterminals#read_suffix`) and refuses it in four
  places: a declaration, a node, a setting, a custom attribute.
- The run has a struct per kind: value, child node, ref, entry, map, custom
  attribute. `auto` on a child node already skips one that's there, recording
  `unchanged`. `Prepare#configured` keeps `@config`'s last custom attribute by
  name; `Config::Settings` applies settings in order.
- The sheets use four shapes: a list in `@config`; a value in a source rule; a
  value, a call's and a block's, in a target rule; a `select()` in a map rule.

Its gaps are settled with the user, in Its section. The pages first, on Opus,
and a stop; then the cases, pending, and a stop; no code before.

- [ ] **None, not empty:** settled with the user on 2026-12-04: `!default`
  gives only where the attribute has none, as `auto` reads it. A value that's
  empty, a tree's `""`, `0` or `[]`, stays. The pages say "still empty" or
  "only if empty" today: [declaration.md](lang/declaration.md),
  [layer.md](lang/layer.md) and [cttl.ebnf.md](lang/cttl.ebnf.md)'s comments
  say none.
- [ ] **Its section:** [declaration.md](lang/declaration.md) gains a
  `!default` section, the rule's owner, with a sample for a tree's `""`.
  [layer.md](lang/layer.md)'s note, [config.md](lang/config.md) and
  [var()](lang/functions/var.md) link to it, keeping only their own part. It
  says what the user settled on 2026-12-04:
  - it's read as the declaration runs, in run order: an earlier declaration's
    value makes it skip, a later plain one still wins over it. Sample: `title:
    "A";`, then `title: "B" !default;` at `!+10`, skipped, then `title: "C";`
    at `!+20`, which wins.
  - a list of values is given where the attribute has none: `aliases: "en",
    "fr" !default;` fills a locale with no `aliases`, and leaves one holding
    `[]` or `"tr"` as it is.
  - a keyed write is per key, as each adds to what's there: a hash entry,
    `texts: "Order" "Commande" !default;`, and a list's node, `tags: "new"
    !default { text: "New"; };`, are given where the hash or list lacks that
    key, whatever else it holds, and skipped where it has it. It stays where
    the syntax has it. On entries it covers the whole declaration, each entry
    checked by its own key: `texts: "Order" "Commande", "Invoice" "Facture"
    !default;` skips Order where it's there and gives Invoice where it isn't.
    On nodes each carries its own, before its `{`, as its order does.
  - a bare node takes it too, after its key and type, before its `,` or `;`,
    then its order: `tags: "new" !default !override;`, `tags: tag !default;`.
    The parser reads an order there today, `tags: "new" !override;`, which
    the railroad doesn't show: its `<node>` gains both on the two bare forms.
  - a node without a key has no key to check, so it's given where the list
    has none, as a list of values is, and skipped where it holds anything, a
    `[]` too: `tags: !default { text: "Sale"; };`, `tags: tag !default { ...
    };`, `tags: tag !default;`. The head reads key, type, `!default`, order,
    each optional; `tags: !default;` alone names no node, a syntax error.
  - a rule's custom attribute, `--x: "a" !default;`, is given where `var(--x)`
    gives none on that node; an ancestor's or `@config`'s counts as a value.
  - a map rule's, `text: select(> #input) !default;`, attaches where nothing
    is attached yet. A target rule's gives where the target node has none, a
    block on attachments per attachment not yet built on.
  - `!default` twice is a syntax error, as a second order is.
  - `inspect` shows a skipped one as `unchanged`, as `auto`'s skip.
- [ ] **Cases:** pending, then reviewed:
  - `09-declaration`: a value, a mark, a ref, a list, a child node's block,
    each on a node with none and on one with a value, a tree's `""` among
    them; skipped after an earlier declaration, overridden by a later one;
    its twin in `@map` and `@target`, the sheets' three shapes there
  - the keyed writes, per key, and `!default` twice; a bare
    node's `!default`, and its order, which runs today with no case; a
    keyless node's, with and without its type, on a list with none, with `[]`
    and with an item; `tags: !default;`
  - `16-config`: a custom attribute's and `out-dir`'s, the default before and
    after the plain one, across two sheets; a rule's custom attribute
  - `98-output`: `inspect` on a skipped one
- [ ] **Parse:** the four refusals go; `Syntax::Declaration`,
  `Syntax::CustomAttribute` and `Syntax::Setting` carry the mark.
- [ ] **On a declaration:** each kind's struct skips where its attribute has a
  value, recording `unchanged`: value, mark, ref, child node, entry, then map
  and target.
- [ ] **On a custom attribute and a setting:** `Prepare#configured` and
  `Config::Settings` keep a plain one over a default, wherever each stands; a
  rule's custom attribute as settled.
- [ ] **Misplaced:** a `!default` on an at-rule or a rule points at the
  `!default`, as every other error points at its token; today it points at
  the rule's start (`14-layer/906-order-syntax-errors`).
- [ ] **Read as built:** the warnings of [declaration.md](lang/declaration.md)
  and [config.md](lang/config.md) lose `!default`, and
  [unbuilt.md](lang/agents/unbuilt.md) its two mentions. The agents'
  `language` says it. `99-not-supported/090-declaration-read` loses its line,
  `160-config-read` its two.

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

---

milestone: language implementation

---
