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

- **U12 (8)** Routes: pages, `app.json` and the default layout's menus come from
  routes, not members.
- **U6 (7)** Grouping positions by a value: a tabbed page's tab per group name
  its GET actions carry; the sheets write a stand-in `group-by(nodes, key)`.
- **U17 (7)** Data in any attribute: a literal where `inline-data` stands, and a
  less verbose `computed-data`.
- **U5 (5)** A drilled position's selector, settled: the drill is a map rule,
  type-level rules filter the position and property-level ones the owner
  (Mapping's component resolution).
- **U2 (4)** Positions in an order, by an orderable key such as `ui-data`'s
  `order`.
- **U4 (3)** Data built from a list or an object's entries: a nav link's params,
  an enum's options.
- **U13 (2)** Reactions: reload and show, on an event or when a value changes.
- **U10 (2)** A named position: a form page title's back button, told from its
  other actions by its name, `back`.
- **U15 (2)** A component extending another: `PageSize` is a `Select`, `MyText`
  a `Text`.
- **U8 (1)** Node type name patterns: a data table goes in any `*-panel` or
  `*-container`, listed as `:is(data-panel, data-container)`.
- **U11 (1)** Excluding by an ancestor: buttons inside a form page skip their
  icon.
- **U16 (1)** Node type families: a named union a field can refer to.

## Layout

It is a case, run by `make test` as `baked-coverage`. A rule cttt runs today is
live and hits a member of [model.json](model.json); any other is commented out,
saying what it waits for.

- [main.ctts](main.ctts) reads like baked's `MonolithRecipe`: after
  [abstractions.ctts](abstractions.ctts) and [components.ctts](components.ctts),
  it imports a sheet per baked feature, in baked's order and folders
  (`coding-style/rich-entity.ctts` is `CodingStyle/RichEntity`). A feature with
  nothing for a sheet is a comment where it would register.
- [abstractions.ctts](abstractions.ctts) declares Baked.Abstractions' attributes
  in the source schema: one with no properties is a mark, one with properties a
  child node.
- [components.ctts](components.ctts) declares every component baked's generated
  UI uses, with every prop it sets.
- [tree.yml](tree.yml) is what the live rules give, a subset match, so an extra
  attribute goes unnoticed.

## Scope

- Anything using conventions is a candidate; .NET specifics (service
  registration, NHibernate, Swagger, parts of API generation) stay in baked.
- Sheets mimic baked as it is, quirks included: an HTTP method chosen by the
  action's name, or a footer clearing `UiData.Label` for every use. Simplifying
  comes when baked adopts cttt (2026-11-02).
- Relations and positions aren't in baked; sheets use them where they make a
  convention smaller. `label`, `id-property` and `initializer` are attributes in
  baked, but sheets reach the member playing that part as a relation, `::label
  ->`.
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

## The dump

The input is the .NET dump, assumed to exist: baked's domain model as
[model.schema.json](model.schema.json) describes it, each deviation in a
`$comment`. [model.json](model.json) is a slice of the playground (`Parent`,
`Parents`, `ScopedContext` and the types they reference), plus the members live
rules name from other types.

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
  `Order.At.Global.Min` is `!global min`.
- **Options.** A feature's name options are custom properties its sheet sets
  `!default` (`--command-names`), read with `#(var(...))`; an app's `@config`
  overrides them. Suffixes stay literals in selectors: an app changes one with a
  later rule, removing what the package's added.
- **Nullables.** The dump writes `underlyingType` on a nullable, a reference to
  the type it wraps. `SkipNullable()` is `:is([x], [underlying-type[x]])` in a
  selector and `attr(x of attr(underlying-type), attr(x))` in a value.
- **Attributes.** Attribute classes are attributes the source schema declares, a
  mark or a child node, and a pair pointing at each other
  (`Locatable.QueryType`, `Query.LocatableType`) is one relation: a `locatable`
  may stand alone, a `query` never. An attribute is named apart where baked's
  name would be the ID or a parent's attribute: `ApiAction`'s Name and Method
  are `action-name` and `http-method`, `ApiParameter`'s Name `parameter-name`.
  Rules turn the dump's `customAttributes`, what the source declares, into
  marks.
- **Assignability.** `IsAssignableTo` is an attribute selector on the dump's
  lists, `[base-types#task]` or `[interfaces#i-enumerable]`, and an attribute's
  arguments are its child node's attributes, so selectors need nothing more.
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
