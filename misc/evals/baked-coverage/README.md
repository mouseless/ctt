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

It is a case, run by `make test` as `baked-coverage`. A rule cttt runs today is
live and hits a member of [model.json](model.json); any other is commented out,
saying what it waits for.

- [main.ctts](main.ctts) reads like baked's `MonolithRecipe`: a sheet per baked
  feature, in baked's order and folders (`coding-style/rich-entity.ctts` is
  `CodingStyle/RichEntity`). A feature with nothing for a sheet is a comment
  where it would register. Each sheet requires what it uses, so `main.ctts`
  requires only the features.
- [model.ctts](model.ctts) imports baked's domain model as the .NET dump writes
  it, [layers.ctts](layers.ctts) declares the tiers and levels the features
  order rules by.
- [abstractions.ctts](abstractions.ctts) declares Baked.Abstractions' attributes
  in the source schema: one with no properties is a mark, one whose single
  property is a text it always holds a string mark, the rest a child node; and
  the groups a target drills under.
- [reflection.ctts](reflection.ctts) gives what baked reads by reflection and
  the dump lacks, as marks and values (`task`, `enumerable`, a namespace's full
  name), in a `reflection` tier before every feature's.
- [components.ctts](components.ctts) declares every component baked's generated
  UI uses, with every prop it sets, and requires [data.ctts](data.ctts) and
  [actions.ctts](actions.ctts), the data and action types they take, and
  [reactions.ctts](reactions.ctts), the triggers their reactions hold.
- [tree.yml](tree.yml) is what the live rules give, a subset match, so an extra
  attribute goes unnoticed.
- [locale/main.ctts](locale/main.ctts) is the locale run, as
  `lang/specs/80-locale` has it. It reads the UI the app exports to
  `locale/sources/`, beside the playground's `Locales/locale.*.restext` as JSON.
  [locale/tree.yml](locale/tree.yml) holds the texts of baked's `locale.*.json`
  whose keys the UI shows.

## Scope

- Anything using conventions is a candidate; .NET specifics (service
  registration, NHibernate, Swagger, parts of API generation) stay in baked.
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
  builds from its route parts ([binding/rest.ctts](binding/rest.ctts)).
- The playground's KDL exports in `.baked/` check REST and data access: baked
  will write them from cttt's JSON, so every value they show comes from an
  attribute. cttt covers them but for an action's parameters and actions that
  aren't members, which wait on the API target.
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

## The dump

The input is the .NET dump, assumed to exist: baked's domain model as
[reflection.schema.json](reflection.schema.json) describes it, each deviation
in a `$comment`. [model.json](model.json) is a slice of the playground
(`Parent`, `Parents`, `ScopedContext` and the types they reference), plus the
members live rules name from other types, and a sample modelled on a baked
feature where the playground has none (`ObjectWithListSample`), shown by a
method the playground lacks, `ReportPageSample.GetObjectWithList`.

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
  the routes' final paths ([theme/routes.ctts](theme/routes.ctts)).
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
