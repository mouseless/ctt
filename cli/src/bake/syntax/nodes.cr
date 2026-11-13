module Bake::Syntax
  # `warnings` are what parsing skipped: blocks bake doesn't build yet.
  alias Item = Target | Require | ConfigBlock | Export | LayerEntry | Source

  record Sheet, items : Array(Item),
    warnings : Array(Diagnostics::Diagnostic) = [] of Diagnostics::Diagnostic
  record Target, kind : String, position : Position, order : OrderSpec?, rules : Array(Rule)

  # `@require "./base";`
  record Require, path : String, position : Position

  record ConfigBlock, settings : Array(Setting)
  record Setting, name : String, position : Position, values : Array(SettingValue), settings : Array(Setting),
    optional : Bool = false
  record SettingValue, text : String, position : Position, optional : Bool = false, literal : Bool = false,
    number : Bool = false

  # `@export source tree "source.json";`
  record Export, tree : String, path : SettingValue

  # A source schema or tree: from a file (`src`), as JSON (`json`), or, for
  # a schema, written as a block.
  record Source, kind : String, position : Position, src : SettingValue?, json : SettingValue?,
    block : SchemaBlock? = nil
  # What a schema block declares: its own attributes, and node types.
  record SchemaBlock, attributes : Array(SchemaAttribute), node_types : Array(SchemaNodeType)
  # `class { ... }`
  record SchemaNodeType, name : String, position : Position, block : SchemaBlock
  # `note: string?;`: its type, `?` making it optional, and `*` a list,
  # `properties: property*`.
  record SchemaAttribute, name : String, position : Position, type : AttributeType, optional : Bool, list : Bool

  # An attribute's type, each kind a record of its own, so loading declares
  # each by an overload of its own.
  alias AttributeType = NamedType | LiteralType | MarkType | RefType
  # `string`, `property`: a primitive or a node type, which loading tells apart.
  record NamedType, name : String, position : Position
  # `"a"`, `true`, `3` alone: its default, typed as the literal.
  record LiteralType, primitive : String, default : JSON::Any, position : Position
  # `mark`, `mark(string)`, `mark(false)`: what it holds, `boolean` for
  # `mark` alone, and a literal's default, `true` for `mark` alone.
  record MarkType, held : String, default : JSON::Any?, position : Position
  # `ref(property)`: the node type it points at.
  record RefType, node_type : String, position : Position

  # `theme { index: after(main); }`, on the axis it's under.
  record LayerEntry, axis : String, name : String, position : Position, index : LayerIndex

  # Where an entry goes, each kind a record of its own, so `Layers` places
  # each by an overload of its own; no index is `LastIndex`.
  alias LayerIndex = FirstIndex | LastIndex | AfterIndex | BeforeIndex
  record FirstIndex
  record LastIndex
  # `after(main)`: the entry it follows, and where the sheet names it.
  record AfterIndex, target : String, position : Position
  record BeforeIndex, target : String, position : Position

  record OrderWord, text : String, position : Position
  record OrderSpec, global : Bool, words : Array(OrderWord), offset : Int32?, position : Position
end
