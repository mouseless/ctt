# Baked coverage

Can sheets replace baked's conventions? Every baked feature whose code uses
conventions, written as sheets with the language as
[specified](../../docs/language/README.md), against baked v1.10.1
(`../baked`). Each feature's C# and its tests are read, so a sheet matches what
the feature does, not its name. Once the corpus in `specs/` holds all of it,
this folder goes.

## Layout

It is a case, run by `make test` as `baked-coverage`:

- [main.bake](main.bake) reads like baked's `MonolithRecipe`: after
  [abstractions.bake](abstractions.bake) (Baked.Abstractions' attributes) and
  [components.bake](components.bake) (what the Vue dump writes), it imports a
  sheet per baked feature in the order baked registers them, in folders as
  baked's (`coding-style/rich-entity.bake` is `CodingStyle/RichEntity`).
  Features with nothing for a sheet, or not written yet, are comments where
  they would register.
- In a feature's sheet, a rule bake runs today is live, and every live rule
  hits at least one member of [model.json](model.json). Any other is commented
  out with `//`, saying what it waits for: a gap or question below, an unbuilt
  part of the spec, an annotation only a waiting rule places, or a member the
  slice lacks.
- [export.yml](export.yml) is what the live rules give: every member's
  annotations, as baked's conventions would place them. It is a subset match,
  so a member expecting some annotations doesn't catch an extra one.
- As bake grows, uncomment what now runs and extend `export.yml`.

## Scope

- Anything using conventions is a candidate: the aim is to replace baked's
  conventions with bake as far as it goes. .NET specifics (service
  registration, NHibernate, Swagger, parts of API generation) stay in baked.
- Relations and slots aren't in baked; sheets use them where they make a
  convention smaller.
- Sheets mimic baked as it is, quirks included: an HTTP method chosen by the
  action's name, which commands overwrite with their class name, or a footer
  clearing `UiData.Label` for every use. Simplifying comes when baked adopts
  bake (2026-11-02).
- `label`, `id-property` and `initializer` are annotations in baked, but the
  sheets reach "the member playing that part" as a relation, `c(type).r(label)`,
  rather than filtering a type's members for it.
- REST-specific computations are baked's plugin functions, which sheets call by
  name: an action's `route`, and `replace-item` on route parts
  ([functions](../../docs/language/rule.md#functions): what belongs to one framework
  is a plugin function). The rest uses the standard library.
- The KDL exports in the playground's `.baked/` folder are the acceptance check
  for the REST and data-access attributes: baked will write them from bake's
  JSON output with its own export configuration, so every value a KDL shows
  must be computable from bake's annotations and the model.
- The UI's acceptance check is baked's generated UI in
  `ui/playground/.baked/`: its `*.page.json` and `locale.*.json` are to come
  straight out of bake's `pages` and `locale` exports, so every value in them
  must come from a rule. Content, not shape: baked's PBIs reshape the pages
  (no schema and component distinction, real slots, literal inline data). The
  layouts and `app.json` are checked the same way.

## Baked's conventions

| Kind            | Folders                                                | Size                                                  | Bake target                              |
| --------------- | ------------------------------------------------------ | ----------------------------------------------------- | ---------------------------------------- |
| Domain metadata | `business/`, `coding-style/`, `orm/`, `authorization/` | about 70 `Set*`/`Add*Attribute` calls                 | `annotations`, `relations`               |
| REST API        | `binding/`, and the coding styles' API rules           | about 60 `IDomainModelConvention<…>` classes          | an API vocabulary on the tree mechanism? |
| UI              | `ux/`, `theme/`, `caching/`                            | about 270 `Add*`/`Edit*Component` and `*Schema` calls | `slots`, `components`                    |

What the conventions' predicates read, most used first: attributes
(`Has`/`TryGet`/`Get`, 300+), name suffixes and prefixes (`EndsWith`,
`StartsWith`, `Contains`), a method's default overload, its parameters and
return type, `IsAssignableTo` (the type hierarchy), `IsEnum`, nullability,
generic type arguments, `IsPublic`/`IsStatic`/`IsAbstract`, default values. So
the check also settles whether selectors need more than `[...]` filters
(assignability, attribute arguments).

## The dump

The input is the .NET dump, assumed to exist: baked's domain model as
[model.schema.json](model.schema.json) describes it, each deviation marked with
`$comment`. [model.json](model.json) is a slice of the playground (`Parent`,
`Parents`, `ScopedContext` and the types they reference), plus the members live
rules name from `Entity`, `Child`, `FormSample`, `Class`, `ILocatable` and
`IGitHubClient`, those types holding only these.

- A type's full id is baked's `CSharpFriendlyFullName`, valid C# as baked
  prints it into generated code: `Baked.Playground.Orm.Parent`, `List<T>` for
  a definition, `List<Baked.Playground.Orm.Parent>`, `string`, `int?`. A
  reference holds that text.
- So namespaces are a kind, one member per segment, nested, and a type's name is
  what follows its namespace: `#parent` finds it, and `[namespace#orm]` and
  `namespace#orm type` select by namespace. Types with no namespace in that
  form, keywords and their nullables, sit at the root.
- `Method` is baked's `MethodModel` and its default overload in one member: the
  group's name, annotations and documentation, the default overload's fields and
  parameters, so `method.initializer[is-public]` and `method > parameter` read
  as they say. The other overloads are plain data (`overloads`), not members:
  nothing reads them, and their parameters get no annotations, where baked's
  parameter conventions visit every overload's.
- An enum's values are members of an `EnumValue` kind, with their `value`:
  baked's `TypeModel` doesn't hold them, its conventions read them by
  reflection.
- Parameters and properties carry `isNullable`: a `Nullable<T>`, or a
  reference type the source marks nullable. Baked reads it by reflection
  (`NullabilityInfoContext`).
- A type outside the domain has no `constructors`, `properties` or `methods`,
  not empty ones: `[methods]` is baked's `TryGetMembers`.

## Mapping

- **Order.** baked's order matrix is bake's layers, by baked's names and
  defined where baked adds them: DomainAssemblies the `business` tier, the
  `infra`, `defaults` and `override` levels and `business defaults` as the
  fallback; Default theme the `theme` tier; Theme `theme defaults` as the
  components' fallback. Both sort the same way: base (tier), then extension
  (phase), then level. `Add` and `Configure` are the build and configure
  phases, never written. `Order.At.Infra + 30` is `!infra +30`,
  `Order.At.Global.Min` is `!global min`.
- **Options.** A feature's name options are custom properties its sheet sets
  `!default` (`--command-names`), read with `#(var(…))`; an app's `config`
  overrides them. Suffixes stay literals in its selectors, since a field
  filter's value isn't an expression: an app changes one with its own rule at a
  later level, removing what the package's added.
- **Nullables.** As .NET's `Nullable.GetUnderlyingType`, the dump writes
  `underlyingType` on a nullable, a reference to the type it wraps, and nothing
  on other types. `SkipNullable()` is `:is([x], [underlying-type[x]])` in a
  selector and `or(c(type).underlying-type, c(type))` in an expression.
- **Attributes.** Attribute classes are `define annotation`; a pair of
  attributes pointing at each other (`Locatable.QueryType`,
  `Query.LocatableType`) is one `define relation`. baked decides what may
  stand alone: a `locatable` without a query, never a `query` without its
  locatable.
- **Data shaped for a reader** stays on the members it describes, for the
  reader to gather: StatusEnumViaSuffix's `Severities` dictionary is a
  `severity` on each enum value, which the UI turns into its severities JSON.
- **Component resolution.** baked tries a property's component, then its
  type's. In a sheet, a `slots` rule drills a column's or input's content to
  the property's type; type-level rules filter that position
  (`column::content(:type.ui-route)`), property-level ones the owner
  (`column:property.label::content`), sorting later so they win.
- **Out of the model.** Which types enter it, build levels, binding flags and
  the default overload selector are the dump's options; the domain index is a
  speed-up bake doesn't need.

## The KDL check

Each value the playground's KDL exports show, and what in bake's output it
comes from:

| KDL                                  | From                                                                    |
| ------------------------------------ | ----------------------------------------------------------------------- |
| `@api-controller`                    | `api-controller`; the file is its `group-name`                          |
| `locate-route`                       | a Locate action an app adds per type: not a member (G11)                |
| `@api-action route`                  | `api-action`'s method and route parts, with each route parameter       |
|                                      | at its position; the id of a locatable's action isn't a member (G11)    |
| `@api-action required-claims`        | `require-user`'s claims on the method group, and baked's base claims    |
| `@api-parameter required, in, name`  | `api-parameter` on the parameter                                        |
| `@entity`, `@column`, `@foreign-key` | `entity`, `column`, `foreign-key`                                       |
| `@unique`                            | `unique`                                                                |
| `@id type, generator`                | `id-property`'s user type and generator, which an app sets per entity   |

So bake's output covers the KDLs but for what G11 holds: an action's
parameters and actions that aren't members.

## The pages check

baked's generated UI (`ui/playground/.baked/`), against the sheets:

- **Components.** The pages, layouts and `app.json` use 50 component types;
  [components.bake](components.bake) declares every one, with every prop they
  set. Besides type and schema, a descriptor carries `data` (22), `action`
  (5) and `reactions` (3): data and actions as the sheets bind them, and
  reactions (U13).
- **Locale.** `locale.en.json` and `locale.tr.json` hold the same 251 keys:
  142 route titles and descriptions (U12), 30 enum values (`Type.Value`,
  U14), and 79 the sheets' `l(...)` calls hit: method names, titles,
  sections, fixed texts, export file names and footer labels.
- **Pages.** Each page is a route's (U12); within one, what a value comes
  from is the feature that writes it, as `parents/[id].page.json` shows: the
  title's actions (Update, Delete, with RemoveChild dropped and AddChild
  moved by the playground), its fields, GetChildren as a data panel, and
  AddChild as a side content.

## Gaps

What the sheets need that the spec lacks; each waiting rule names its own.
Ordered by how many waiting rules each holds back across the sheets, shown in
brackets; a rule waiting on several counts under each, and the numbers stay as
the sheets cite them.

- **G10** [11] Counting: CommandViaMethodName needs a type with exactly one
  potential action, and its group-name convention one with a single action.
  `:has()` says at least one.
- **G2** [9] References in arrays (`interfaces`, `genericTypeArguments`): bake
  ignores an `x-ref` on array items and resolves a single value only, and a
  filter on an array field has no "any" meaning yet; `[interfaces#i-enumerable]`
  needs both. Like `baseType`, such a list is then read-only to rules (since
  2026-11-05 a reference can't be set); until then a rule can still overwrite
  it.
- **G11** [8] API values that aren't members: an action's parameters are a
  dictionary, and LocateViaId edits entries that match no method parameter
  (`target`, the id, `throwNotFound`, locator services), by computed keys
  (`childId`). The API vocabulary of the roadmap's "One Tree" is their likely
  home.
- **G4** [6] Comparing members: an entity is a type whose constructor takes
  `IEntityContext<itself>`; a resource's initializer takes one parameter named
  and typed like its id property. What `c(member)` and `c(type)` mean inside
  `:has()` is unsaid.
- **G6** [2] Expressions inside JSON objects: an error page's `error-infos`,
  each a JSON object of localized texts. Lists take expressions, written as CSS
  writes lists.
- **G5** [4] Filters into plain data, two hops: `[base-definition]` is an
  object, and `External` reads its `declaringType`'s annotation.
- **G15** [3] Assertions: a rule failing the build, as baked's conventions
  throw: a GET, DELETE or TRACE action with a body, a dialog with neither form
  nor content, an entity without a context.
- **G13** [2] Copying an annotation from another member: a locatable extension's
  properties take its locatable's `IdProperty`, whatever its properties.
- **G3** [1] Assignability walks `baseType` transitively; bake has no transitive
  field filter. Not hit yet; `IsAssignableTo` is common in baked.
- **G14** [1] Source attributes apart from placed ones: baked's
  `CustomAttributes` holds only what the source declares, and some conventions
  read only those; in bake both are one `annotations` list.
- **G16** [1] Member paths in `:is()`: an app names a member through its owners
  (`ReportPageSample.With`'s parameters); `input:is(:type#x :method#with
  :parameter)` is CSS's `:is(.a .b)`, unsaid.
- **G17** [0] Kind families: `any` can't be narrowed, and a kind can't carry a
  mark or an interface, so nothing groups kinds (a page's component, every
  panel; U8, U15). Needed: a named union a field can refer to, of kinds and
  simple types alike, `inline-data: string | json | boolean | number;` and
  `data: inline-data | remote-data | computed-data | composite-data;`. Decided
  2026-11-08: unions, not inheritance; a schema file writes one as `anyOf` of
  `$ref`s. In a schema block, `|` is a union, TypeScript's way, an enum being a
  union of string literals, so `data-table | text` is a union of kinds (settled
  2026-11-08). (2026-11-08, from the redesign)

## Questions

- **Q3** Settled: a type such as `List<T>` or `int?` is named as the model
  writes it, `#("List<T>")`, exact text, instead of escapes (`#list\<t\>`).
- **Q5** A namespace segment matches anywhere: `[namespace#orm]` hits both
  `Baked.Orm` and `Baked.Playground.Orm`. One namespace exactly needs the chain,
  `namespace#baked > namespace#playground > namespace#orm`, so `>`.
- **Q6** A type's full id escapes the dots in its own name, so `inspect`
  prints `IEntityContext<Baked\.Playground\.Orm\.Parent>`; labels could print
  the path, unescaped, as references do (with the `inspect` work).

## UI questions

What the UI sheet needs from the spec of slots and components (the roadmap's
"Slot and Node Gaps").

- **U1** An element-less edit of a prop not every component declares:
  FormInputsAreIftaLabel sets `label` on whatever component renders an input.
  Skipped where the prop is missing?
- **U2** Positions in an order: columns and inputs sort by an orderable key,
  such as `ui-data`'s `order`; a slot fills in the order `add` gives.
- **U3** A component's values are never read: a data table's `data-key` is its
  first frozen column's key. Written from the members instead.
- **U4** Data built from a list or an object's entries: a nav link's params,
  one parent data per `ui-route` param; an enum's options, one label and value
  per enum value.
- **U5** A single slot's position filter, after a `slots` rule drilled it to
  another member: the spec hints to move it to the owner, but
  `column::content(:type.ui-route)` filters the drilled type, not the
  column's property.
- **U6** Grouping positions by a value: a tabbed page has a tab per group
  name its GET actions carry (`Group`'s Tab), each holding those actions. The
  real case `group-by` in slots was left out for.
- **U7** Counting a member's children in a filter: an enum with up to three
  values is a select button, more a select (written `:count()`, see G10).
- **U8** Element name patterns: ListIsDataTable places its data table in any
  `*-panel` or `*-container`; segments never match partially, so the sheet
  lists them, `:is(data-panel, data-container)`.
- **U9** Data kinds the spec doesn't name: page, model and response context
  data, computed data (`use-localization`), and composite data, baked's `+=`
  adding to what a prop already holds. Inline data needs none: baked will
  inline it as the literal itself.
- **U10** A named position: a form page's title gets a back button for the
  page's own method, told from its other actions by its name, `back`.
- **U11** Excluding by an ancestor: ActionsAsButtons' icons skip buttons
  inside a form page; `:not()` filters members, not where a component sits.
- **U12** Routes: baked's pages come from routes, its theme's option, not from
  members. A route has a path (`/parents/[id]`, the page file's path), a title,
  description and icon, a section, a parent, side menu and header entries, and a
  page builder: a menu listing other routes, or a type or method with its page
  component. Bake names a page after its member and has no routes. Routes also
  build the app (`app.json`: an error page with safe links, an inline error) and
  the default layout's side menu and header, so bake needs an `app` root besides
  `page` and `layout`, and routes to select (`c(routes)` in theme/default.bake).
- **U13** Reactions: a fieldset reloads when `update` is published, a data
  table on its action column's events, a paginator when the page context
  changes; baked has reload and show, on an event or when a value changes.
- **U14** Locale keys for a runtime lookup: a tag localizes an enum's text in
  the browser by a prefix (`EntityStatus.Active`), so its keys reach the
  locale files only because baked builds the enum's data anyway. Bake's
  `locale` export holds the keys rules hit.
- **U15** A component extending another: `PageSize` is a `Select` and `MyText` a
  `Text`, each rendered by its own Vue component with the base's props and some
  of its own; `define node` has no form for it.

### Open spec questions

From the slots and nodes work, beside the UI questions above:

- `group-by` in slots is left out until a real case appears: the coverage check
  found one, a tabbed page's tabs (U6 above).
- Scoped slot props: Vue slots hand data to their content (`#body="{ data }"`).
  Could slot props replace the parent context data's `prop: "row."` and `prop:
  "data."` strings, and how would a sheet name them?
- Composites: with list slots (the action column's items slot is `slots;`),
  several components share a slot directly, as the data-table actions column
  does with its buttons. Is a composite still needed anywhere, or was it only a
  workaround for single slots?
- Typed slots aren't a Vue thing, nor any UI framework's: a component's own
  sub-parts are configured through it, what PrimeVue calls pass-through (PT).
  baked agrees: a data table's columns, a form's inputs, a page's tabs and
  contents are records inside their owner's schema, holding a real component
  only in their content. So is a typed slot (`data-table::columns`,
  `dialog::open`) really a part, a PT-like nested definition configured through
  its owner, with only untyped slots being slots? (2026-11-02; baked's PT PBI
  says yes)
- A required slot with a default component, next to the missing-component
  placeholder.
- The coverage check drills a column's, field's and input's content to its
  member's type with a `slots` rule, for baked's property-then-type component
  lookup; should that drill be automatic, as baked's will be?
