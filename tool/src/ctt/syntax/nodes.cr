module Ctt::Syntax
  alias Item = Target | Require | ConfigBlock | Export | LayerEntry | Source

  record Sheet, items : Array(Item),
    warnings : Array(Diagnostics::Diagnostic) = [] of Diagnostics::Diagnostic
  record Target, kind : String, position : Position, order : OrderSpec?, rules : Array(Rule)

  record Require, path : String, position : Position

  record ConfigBlock, settings : Array(Setting), customs : Array(CustomSetting) = [] of CustomSetting
  record CustomSetting, name : String, position : Position, values : Array(Value)
  record Setting, name : String, position : Position, value : SettingValue
  record SettingValue, text : String, position : Position, literal : Bool = false, given : String? = nil

  record Export, tree : String, path : SettingValue

  record Source, kind : String, position : Position, src : SettingValue?, json : SettingValue?,
    block : SchemaBlock? = nil, placement : Placement? = nil
  record Placement, places : Array(Place)
  record Place, name : String, position : Position, match : Match? = nil, placement : Placement? = nil
  record Match, text : String, index : Int32, position : Position
  record SchemaBlock, attributes : Array(SchemaAttribute), node_types : Array(SchemaNodeType)
  record SchemaNodeType, name : String, position : Position, block : SchemaBlock, exact : Bool = false,
    bare : Bool = false
  record SchemaAttribute, name : String, position : Position, type : AttributeType, optional : Bool, list : Bool,
    hash : Position? = nil, exact : Bool = false

  alias AttributeType = NamedType | LiteralType | MarkType | RefType
  record NamedType, name : String, position : Position, exact : Bool = false
  record LiteralType, primitive : String, default : JSON::Any, position : Position
  record MarkType, held : String, default : JSON::Any?, position : Position
  record RefType, node_type : String, position : Position

  record LayerEntry, axis : String, name : String, position : Position, index : LayerIndex

  alias LayerIndex = PlaceIndex | LastIndex | AfterIndex | BeforeIndex
  record PlaceIndex, place : Int32
  record LastIndex
  record AfterIndex, target : String, position : Position
  record BeforeIndex, target : String, position : Position

  record OrderWord, text : String, position : Position
  record OrderSpec, global : Bool, words : Array(OrderWord), offset : Int32?, position : Position,
    anchor : String? = nil
end
