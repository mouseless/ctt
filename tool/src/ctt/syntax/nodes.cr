module Ctt::Syntax
  alias Item = Target | Require | ConfigBlock | Export | LayerEntry | Source

  # `warnings` are what parsing skipped: blocks cttt doesn't build yet.
  record Sheet, items : Array(Item),
    warnings : Array(Diagnostics::Diagnostic) = [] of Diagnostics::Diagnostic
  record Target, kind : String, position : Position, order : OrderSpec?, rules : Array(Rule)

  # `@require "./base";`
  record Require, path : String, position : Position

  record ConfigBlock, settings : Array(Setting)
  record Setting, name : String, position : Position, value : SettingValue
  record SettingValue, text : String, position : Position, literal : Bool = false, number : Bool = false

  # `@export source tree "source.json";`
  record Export, tree : String, path : SettingValue

  # A source schema or tree: from a file (`src`), as JSON (`json`), or, for
  # a schema, written as a block.
  record Source, kind : String, position : Position, src : SettingValue?, json : SettingValue?,
    block : SchemaBlock? = nil, placement : Placement? = nil
  # A tree import's block, `<placement>`: where each file it reads goes.
  record Placement, places : Array(Place)
  # `texts: content();`, or `locales: match(1) { ... }`: an attribute, the
  # wildcard whose match keys its entry, and the block filling it, the file
  # itself without one.
  record Place, name : String, position : Position, match : Match? = nil, placement : Placement? = nil
  # `match(1)`: the nth wildcard's match, counting from 1.
  # `match(n)`: `index` is n when whole, 0 otherwise, a wildcard none has.
  record Match, text : String, index : Int32, position : Position
  record SchemaBlock, attributes : Array(SchemaAttribute), node_types : Array(SchemaNodeType)
  # `class { ... }`
  record SchemaNodeType, name : String, position : Position, block : SchemaBlock, exact : Bool = false, bare : Bool = false
  # `note: string?;`: `?` makes it optional, `*` a list,
  # `properties: property*`, and `#` a hash, `texts: string#`, `hash` where
  # its `#` is.
  # `exact`: a name in backticks, the tree's key as written.
  record SchemaAttribute, name : String, position : Position, type : AttributeType, optional : Bool, list : Bool,
    hash : Position? = nil, exact : Bool = false

  # Each kind a record of its own, so loading declares each by an overload of
  # its own.
  alias AttributeType = NamedType | LiteralType | MarkType | RefType
  # `string`, `property`: a primitive or a node type, which loading tells apart.
  record NamedType, name : String, position : Position
  # `"a"`, `true`, `3` alone: its default, typed as the literal.
  record LiteralType, primitive : String, default : JSON::Any, position : Position
  # `mark`, `mark(string)`, `mark(false)`: what it holds, `boolean` for
  # `mark` alone, and a literal's default, `true` for `mark` alone.
  record MarkType, held : String, default : JSON::Any?, position : Position
  # `ref(property)`
  record RefType, node_type : String, position : Position

  # `derived { index: after(main); }`, on the axis it's under.
  record LayerEntry, axis : String, name : String, position : Position, index : LayerIndex

  # Each kind a record of its own, so `Layers` places each by an overload of
  # its own; no index is `LastIndex`.
  alias LayerIndex = PlaceIndex | LastIndex | AfterIndex | BeforeIndex
  # `2`: its place among the entries placed so far, counting from 1; `first`
  # is 1.
  record PlaceIndex, place : Int32
  record LastIndex
  # `after(main)`
  record AfterIndex, target : String, position : Position
  record BeforeIndex, target : String, position : Position

  record OrderWord, text : String, position : Position
  record OrderSpec, global : Bool, words : Array(OrderWord), offset : Int32?, position : Position
end
