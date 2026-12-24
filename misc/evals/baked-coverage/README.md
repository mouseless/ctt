# Baked coverage

Can sheets replace baked's conventions? Every baked feature whose code uses
conventions, written as sheets with the language as
[specified](../../../lang/README.md), against baked v1.10.1 (`../baked`). Each
feature's C# and tests are read, so a sheet matches what the feature does, not
its name. The folder goes once the corpus in `lang/specs/` holds all of it.

## UI questions

What the UI sheets wait for from map and target rules; a commented-out rule
names the question it waits for. Each question's number counts the places in the
sheets that wait for its answer, most first.

- **U5 (5)** A drilled position's selector, settled: the drill is a map rule,
  type-level rules filter the position and property-level ones the owner
  (Mapping's component resolution).

## Layout

Three runs, each reading what the one before wrote, and `make run` runs them in
order. `make test` runs each as a case of its own (`baked-coverage/api`), on the
files kept here, so a change to one run's output needs `make run` before the
next one's case sees it.

| Run    | Entry              | Reads             | Writes               |
| ------ | ------------------ | ----------------- | -------------------- |
| api    | `api/main.ctts`    | `api/model.json`  | `ui/sources/`,       |
|        |                    |                   | `api/.ctt/`          |
| ui     | `ui/main.ctts`     | `ui/sources/`     | `locale/sources/ui/` |
| locale | `locale/main.ctts` | `locale/sources/` | `locale/.ctt/`       |

- **api** holds the marks and the API rules. What both runs read, as `label` or
  `client-cache`, is given here. It exports its source tree and schema for ui,
  and a target for baked:
  - `rest-api.json`, the API model, from
    [api/binding/rest.ctts](api/binding/rest.ctts)
  - `data-access.json`, the entities, from
    [api/orm/auto-map.ctts](api/orm/auto-map.ctts)
  - `services/*.json`, a list per lifetime, from
    [api/lifetimes.ctts](api/lifetimes.ctts)
- **ui** imports them ([ui/model.ctts](ui/model.ctts)) with every mark, ref and
  relation in place, and exports the UI. It sets the api run's `source-id` too:
  without it the refs, which hold names, find no node and are dropped. A custom
  attribute doesn't cross, so a value ui needs is an attribute.
- **ui**'s files are the ones in baked's `ui/playground/.baked/`: a file per
  page and layout, named by its path, `app.json` and `severities.json`. Their
  schema is beside the folder, `locale/sources/ui.schema.json`.
- The playground's overrides are two folders, each required whole:
  `api/playground/override/domain/` and `ui/playground/override/`. One with
  rules for both, as `entity`, has a sheet in each.
- Where a UI source rule would have to run before an api one, an api sheet
  prepares what it reads. None needs it yet.

A rule cttt runs today is live and hits a member of
[model.json](api/model.json); any other is commented out, saying what it waits
for.

- [api/main.ctts](api/main.ctts) and [ui/main.ctts](ui/main.ctts) read like
  baked's `MonolithRecipe`: a sheet per baked feature, in baked's order and
  folders (`coding-style/rich-entity.ctts` is `CodingStyle/RichEntity`). A
  feature with nothing for a sheet is a comment where it would register. Only an
  entry requires: first what every sheet uses, then the features.
- [api/model.ctts](api/model.ctts) imports baked's domain model as the .NET dump
  writes it, [api/layers.ctts](api/layers.ctts) declares the tiers and levels
  the features order rules by, [ui/layers.ctts](ui/layers.ctts) adding the UI's
  tiers.
- [api/abstractions.ctts](api/abstractions.ctts) declares Baked.Abstractions'
  attributes in the source schema: one with no properties is a mark, one whose
  single property is a text it always holds a string mark, the rest a child
  node. [ui/abstractions.ctts](ui/abstractions.ctts) adds the UI's own, and the
  groups a target drills under.
- [api/reflection.ctts](api/reflection.ctts) gives what baked reads by
  reflection and the dump lacks, as marks and values (`task`, `enumerable`, a
  type's plural name, a namespace's full name), in a `reflection` tier before
  every feature's.
- [ui/components.ctts](ui/components.ctts) declares every component baked's
  generated UI uses, with every prop it sets; [ui/data.ctts](ui/data.ctts) and
  [ui/actions.ctts](ui/actions.ctts) the data and action types they take, and
  [ui/reactions.ctts](ui/reactions.ctts) the triggers their reactions hold.
- [api/tree.yml](api/tree.yml) and [ui/tree.yml](ui/tree.yml) are what the live
  rules give, a subset match, so an extra attribute goes unnoticed.
- [locale/main.ctts](locale/main.ctts) is the locale run, as
  `lang/specs/80-locale` has it. It reads every file the ui run exports to
  `locale/sources/ui/`, beside the playground's `Locales/locale.*.restext` as
  JSON, and writes a file per locale.
  [locale/tree.yml](locale/tree.yml) holds the texts of baked's `locale.*.json`
  whose keys the UI shows.

## Scope

- Anything using conventions is a candidate; .NET specifics (NHibernate,
  Swagger, the generated C#) stay in baked.
- The api run's target is what baked would generate its C# from. The API model
  has what the KDL shows, no return or parameter type yet.
- The services target is a proof of concept: which types have which lifetime.
  Interfaces, factories and forwarding stay in baked (2026-12-24).
- Sheets mimic baked as it is, quirks included: an HTTP method chosen by the
  action's name, or a footer clearing `UiData.Label` for every use. Simplifying
  comes when baked adopts cttt (2026-11-02).
- Relations and positions aren't in baked; sheets use them where they make a
  convention smaller. `label`, `id-property` and `initializer` are attributes in
  baked, marked on the member as there, but a type reaches the member playing
  that part as a relation, `::initializer -> *`, given beside the mark at the
  order baked's readers see it: `labels` after every override, as only the
  generated code reads them.
- REST computations come from the language's functions, as cttt has no plugins
  (2026-11-15): an action's `route` is an attribute a tier after the conventions
  builds from its route parts ([api/binding/rest.ctts](api/binding/rest.ctts)).
- The playground's KDL exports in `.baked/` check REST and data access: baked
  will write them from cttt's JSON, so every value they show comes from an
  attribute. The api run's target holds every value of both, and what the REST
  ones leave out: `Locate` as an action, and the ID a locatable's action takes.
- baked's generated UI in `ui/playground/.baked/` checks the UI: every value in
  its pages, `locale.*.json`, layouts and `app.json` comes from a rule. Content,
  not shape: baked's PBIs reshape the pages.
- A text is an `lstring`, said by the rule that builds its component and read
  by a second run, as `lang/specs/80-locale` shows (2026-12-14); each text is
  on its rule, commented or live. `localize-title`, `localize-text` and
  `localize-message` say nothing an `lstring` doesn't.
- A tag joins its `Type.Value` keys as it runs, so they reach a locale file
  only where the enum's data is built; `use-localization` holds a key too, so
  a locale run reads both until one stands for the other (2026-12-14).
- Four of baked's locale keys are missing, `Optional`, `Parameter`, `Sort` and
  `Take`: none of its pages shows them. Four more differ by a space, `Column1`
  to `Column3` and `Int32`: baked's `Titleize()` parts a number from its word
  (`Int 32`), and `title()` doesn't. Beyond [our own samples'](#the-dump), ours
  adds the 503 error's two texts, which baked's `app.json` shows and its locale
  files lack.
- An enum's severities stand under `values` in `severities.json`, as a hash
  can't hold a hash. So baked's `useSeverities` would return
  `severities.default[name].values`.

## The dump

The input is the .NET dump: baked's domain model as
[reflection.schema.json](api/reflection.schema.json) describes it, each
deviation in a `$comment`. [model.json](api/model.json) is the whole playground,
read by reflection from its v1.10.1 sources, with every type its members refer
to. Left out are the documentation, property accessors, what a record or
`object` brings, and a framework type's interfaces but for the enumerable and
parsable ones. Added is a sample modelled on a baked feature where the
playground has none (`ObjectWithListSample`), shown by a method the playground
lacks, `ReportPageSample.GetObjectWithList`.

Other cases the playground lacks are ours too: `ReportPageSample.GetChosen`, a
required select with no default and a flags enum of four, `ManyFlags`;
`FormSample.GetParentsPage`, a query with a skip and no take; the
`specs/disabled` route; the `more` menu, its child `more/about` in no section;
and `GetParents`' data container's action, `NewParent`.

- A member's ID is its `name` (`source-id: "name"`), and a type's ref ID is
  baked's `CSharpFriendlyFullName`: `Baked.Playground.Orm.Parent`, `List<T>`,
  `int?`. A reference escapes a dot in a type's own name:
  `System.Collections.Generic.List<Baked\.Playground\.Orm\.Parent>`.
- Namespaces are nested nodes, one per segment, so `#parent` finds a type and
  `namespace#orm type` selects by namespace.
- A method is its default overload too: `method > parameter` reaches its
  parameters. The other overloads' parameters get no attributes, where baked's
  conventions visit every overload's.

## Mapping

- **Order.** baked's order matrix is the language's layers: DomainAssemblies'
  Business base is the built-in `main` tier, its Defaults level the built-in
  `base` level, with `infra` before it and `override` last; Default theme adds
  the `theme` tier, which map and target rules take. Both sort by base (tier),
  extension (phase), then level. `Add` and `Configure` are the build and
  configure phases, never written. `Order.At.Infra + 30` is `!infra +30`,
  `Order.At.Global.Min` is `!global min`. Reflection, which baked reads before
  any convention, is the `reflection` tier, before `main`. The `navigation`
  tier, after `theme`, has no baked order: baked's router says root, child or
  dynamic as it makes a route, while the side menu and the section groups read
  the routes' final paths ([ui/theme/routes.ctts](ui/theme/routes.ctts)).
- **Same order.** Conventions at one order run in the order baked adds them,
  as rules at one order run in sheet order. A rule keeps baked's order even
  when it reads what a later one writes: it takes `!allow-reads-later`, and
  its comment says why the later write doesn't matter. An offset baked lacks
  goes only where the result needs it, its comment saying why.
- **Options.** A feature's name options are custom attributes its sheet sets
  `!default` (`--command-names`), read with `#(var(...))`; an app's `@config`
  overrides them. Suffixes stay literals in selectors: an app changes one with a
  later rule, removing what the package's added.
- **Nullables.** The dump writes `underlyingType` on a nullable, a reference to
  the type it wraps. `SkipNullable()` is `:is([x], [underlying-type[x]])` in a
  selector and `attr(x of attr(underlying-type), attr(x))` in a value; a
  reflection rule gives a value type, `string` and `uri` a `skip-nullable` to
  walk through.
- **Defaults.** A parameter's `defaultValue` is a constant, so the schema types
  it a number, a text, a boolean or null; an enum's is its underlying number,
  as reflection gives it.
- **Attributes.** Attribute classes are attributes the source schema declares, a
  mark or a child node, and a pair pointing at each other
  (`Locatable.QueryType`, `Query.LocatableType`) is one relation: a `locatable`
  may stand alone, a `query` never. An attribute is named apart where baked's
  name would be the ID or a parent's attribute: `ApiAction`'s Name and Method
  are `action-name` and `http-method`, `ApiParameter`'s Name `parameter-name`,
  and `NamespaceAttribute` is `module`. Rules turn the dump's
  `customAttributes`, what the source declares, into marks. Each argument is a
  list, its `values` or its `types`, as an attribute's may be an array.
- **Assignability.** `IsAssignableTo` is a mark a rule gives from the dump's
  lists, `.task` from `[base-types#task]` and `.enumerable` from
  `[interfaces#i-enumerable]`, and an attribute's arguments are its child
  node's attributes, or a string mark's value, so selectors need nothing more.
- **Data shaped for a reader** stays on the members it describes:
  StatusEnumViaSuffix's `Severities` is a `severity` on each enum value.
- **Component resolution.** baked tries a property's component, then its type's.
  A map rule drills a column's or input's content to the property's type;
  type-level rules select that position (`column::content(:type.ui-route)`),
  property-level ones the owner (`column:property.label::content`), sorting
  later so they win (U5).
- **Out of the model.** Which types enter it, build levels, binding flags and
  the default overload selector are the dump's options; the domain index is a
  speed-up cttt doesn't need.
