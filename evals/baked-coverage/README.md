# Baked coverage

Can sheets replace baked's conventions? Every baked feature whose code uses
conventions, written as sheets with the language as
[specified](../../docs/language/README.md), against baked v1.10.1
(`../baked`). Each feature's C# and its tests are read, so a sheet matches what
the feature does, not its name. Once the corpus in `specs/` holds all of it,
this folder goes.

## Layout

It is a case, run by `make test` as `baked-coverage`:

- [main.bake](main.bake) imports a sheet per section:
  [domain-metadata.bake](domain-metadata.bake), [rest-api.bake](rest-api.bake)
  and [ui.bake](ui.bake), with the shared layers and annotations in
  [abstractions.bake](abstractions.bake).
- In each section, a rule bake runs today is live; any other is commented out
  with `//`, saying what it waits for (a gap or question below, or an unbuilt
  part of the spec). Features not written yet are listed at the end.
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
- The KDL exports in the playground's `.baked/` folder are the acceptance check
  for the REST and data-access attributes: baked will write them from bake's
  JSON output with its own export configuration, so every value a KDL shows
  must be computable from bake's annotations and the model.

## Baked's conventions

The features each section covers are listed at the end of its sheet.

| Kind            | Sheet                                        | Size                                                  | Bake target                              |
| --------------- | -------------------------------------------- | ----------------------------------------------------- | ---------------------------------------- |
| Domain metadata | [domain-metadata.bake](domain-metadata.bake) | about 70 `Set*`/`Add*Attribute` calls                 | `annotations`, `relations`               |
| REST API        | [rest-api.bake](rest-api.bake)               | about 60 `IDomainModelConvention<…>` classes          | an API vocabulary on the tree mechanism? |
| UI              | [ui.bake](ui.bake)                           | about 270 `Add*`/`Edit*Component` and `*Schema` calls | `slots`, `components`                    |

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
`Parents`, `ScopedContext` and the types they reference).

- A type's full id is baked's `CSharpFriendlyFullName`, valid C# as baked
  prints it into generated code: `Baked.Playground.Orm.Parent`, `List<T>` for
  a definition, `List<Baked.Playground.Orm.Parent>`, `string`, `int?`. A
  reference holds that text.
- So namespaces are a kind, one member per segment, nested, and a type's name
  is what follows its namespace: `#parent` finds it, and `[namespace#orm]` and
  `:namespace#orm :type` select by namespace. Types with no namespace in that
  form, keywords and their nullables, sit at the root.
- `MethodGroup` is baked's `MethodModel`, the methods of one name, and holds
  the method attributes; `Method` is one overload, with `isDefault` for the
  group's `DefaultOverload`. Both, and `Constructor`, are kinds, so spaces walk
  to parameters: baked's parameter conventions visit every overload's.
- An enum's values are members of an `EnumValue` kind, with their `value`:
  baked's `TypeModel` doesn't hold them, its conventions read them by
  reflection.
- A type outside the domain has no `constructors`, `properties` or
  `methodGroups`, not empty ones: `[method-groups]` is baked's
  `TryGetMembers`.

## Mapping

- **Order.** baked's order matrix is bake's layers, one to one, and both sort
  the same way: base (tier), then extension (phase), then level. `Business` is
  the built-in `main` tier and `Theme` a `theme` tier after it; `Infra`,
  `Defaults` and `Override` are the levels `infra`, `base` and `override`;
  `Add` and `Configure` are the build and configure phases, never written.
  `Order.At.Infra + 30` is `!infra +30`, `Order.At.Global.Min` is
  `!global min`.
- **Options.** A feature's options (suffixes, method and parameter names) are
  the literals in its selectors. An app changes one with its own rule at a
  later level, removing what the package's added.
- **Attributes.** Attribute classes are `define annotation`; a pair of
  attributes pointing at each other (`Locatable.QueryType`,
  `Query.LocatableType`) is one `define relation`. baked decides what may
  stand alone: a `locatable` without a query, never a `query` without its
  locatable.
- **Data shaped for a reader** stays on the members it describes, for the
  reader to gather: StatusEnumViaSuffix's `Severities` dictionary is a
  `severity` on each enum value, which the UI turns into its severities JSON.
- **Out of the model.** Which types enter it, build levels, binding flags and
  the default overload selector are the dump's options; the domain index is a
  speed-up bake doesn't need.

## Gaps

What the sheets need that the spec lacks; each waiting rule names its own.

- **G1** (bug) `[is-public]` doesn't find `isPublic`: field filters look up
  the sheet's spelling, against the naming rule.
- **G2** References in arrays (`interfaces`, `genericTypeArguments`): bake
  ignores an `x-ref` on array items and resolves a single value only, and a
  filter on an array field has no "any" meaning yet;
  `[interfaces#i-enumerable]` needs both.
- **G3** Assignability walks `baseType` transitively; bake has no transitive
  field filter. Not hit yet; `IsAssignableTo` is common in baked.
- **G4** Comparing a referenced member with the rule's own: an entity is a
  type whose constructor takes `IEntityContext<itself>`. What `$member` means
  inside `:has()` is unsaid.
- **G5** Filters into plain data, two hops: `[base-definition]` is an object,
  and `External` reads its `declaringType`'s annotation.
- **G6** Expressions inside JSON values: `route-parts: [plural($type.name)];`.
- **G7** Functions beyond case conversions: `plural`, removing a word from text
  and from each item of a list (`RemoveFromRouteConvention`), removing an item
  from a list (`RemoveInitializerNameFromRouteConvention`), a namespace relative
  to its assembly's base. Which are standard and which plugin.
- **G8** Numeric comparisons in filters: a status enum's value between 100
  and 199 is an info.
- **G9** A reference filter tests the referenced member's kind, id and
  annotations, never its fields, and brackets don't nest:
  `[property-type[is-enum]]`, the most common check in baked (`IsEnum`,
  `Is<string>()`, `SkipNullable()`), can't be written.
## Questions

- **Q3** `#` names a type such as `List<T>` or `int?` only with escapes
  (`#list\<t\>`). Enough, given packages select by annotations and fields?
- **Q4** Annotation property defaults (`Locatable.IsAsync = false`,
  `QueryMethod.AllParametersAreOptional = false`): written `boolean?` for now.
- **Q5** A namespace segment matches anywhere: `[namespace#orm]` hits both
  `Baked.Orm` and `Baked.Playground.Orm`. One namespace exactly needs the
  chain, `:namespace#baked > :namespace#playground > :namespace#orm`, so `>`.
- **Q6** A type's full id escapes the dots in its own name, so `inspect`
  prints `IEntityContext<Baked\.Playground\.Orm\.Parent>`; labels could print
  the path, unescaped, as references do (with the `inspect` work).
