module Bake::Syntax
  # `warnings` are what parsing skipped: blocks bake doesn't build yet.
  alias Item = Target | Require | ConfigBlock | Export | LayerEntry | Source

  record Sheet, annotations : Array(AnnotationDefinition), items : Array(Item),
    warnings : Array(Diagnostics::Diagnostic) = [] of Diagnostics::Diagnostic
  record Target, kind : String, position : Position, order : OrderSpec?, rules : Array(Rule)
  # `@require "./base";`
  record Require, path : String, position : Position
  record ConfigBlock, settings : Array(Setting)
  # `@export source tree "source.json";`
  record Export, tree : String, path : SettingValue
  record Setting, name : String, position : Position, values : Array(SettingValue), settings : Array(Setting),
    optional : Bool = false
  record SettingValue, text : String, position : Position, optional : Bool = false, literal : Bool = false
  # A source schema or tree: from a file (`src`), as JSON (`json`), or, for
  # a schema, written as a block.
  record Source, kind : String, position : Position, src : SettingValue?, json : SettingValue?,
    block : SchemaBlock? = nil
  # What a schema block declares: its own attributes, and kinds.
  record SchemaBlock, attributes : Array(SchemaAttribute), kinds : Array(SchemaKind)
  # `note: string?;`; a literal alone, `visible: true;`, is its `default`.
  # A mark's `type` is what it holds, `boolean` for `mark` alone; `list` is
  # `*`, `properties: property*`.
  record SchemaAttribute, name : String, position : Position, type : String, type_position : Position, optional : Bool,
    default : JSON::Any? = nil, mark : Bool = false, list : Bool = false
  # `type { ... }`
  record SchemaKind, name : String, position : Position, block : SchemaBlock
  record AnnotationDefinition, name : String, position : Position, settings : Array(Setting)
  record Declaration, property : String, value : Value, position : Position, order : OrderSpec?,
    block : Array(Declaration)
  record LayerEntry, axis : String, name : String, position : Position, placement : String?, target : String?,
    target_position : Position?
  record OrderWord, text : String, position : Position
  record OrderSpec, global : Bool, words : Array(OrderWord), offset : Int32?, position : Position
end
