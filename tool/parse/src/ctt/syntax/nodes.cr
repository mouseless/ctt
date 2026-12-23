module Ctt::Syntax
  alias Item = Rules | Require | ConfigBlock | ExportItem | LayerEntry | TreeInput
  alias ExportItem = Export | ExportRules | ExportSchema

  enum TreeName
    Source
    Target
  end

  enum FileKind
    Schema
    Tree
  end

  enum RulesKind
    Source
    Map
    Target
  end

  record Sheet, items : Array(Item), warnings : Array(Diagnostics::Diagnostic) = [] of Diagnostics::Diagnostic
  record Rules, kind : RulesKind, position : Position, order : OrderSpec?, rules : Array(Rule)

  record Require, path : String, position : Position

  record ConfigBlock, settings : Array(Setting), custom_attributes : Array(CustomAttribute) = [] of CustomAttribute
  record CustomAttribute, name : String, position : Position, values : Array(Value), default : Position? = nil
  record Setting, name : String, position : Position, value : SettingValue, default : Position? = nil
  record SettingValue, text : String, position : Position, literal : Bool = false, given : String? = nil

  record Export, tree : TreeName, path : SettingValue
  record ExportRules, tree : TreeName, position : Position, rules : Array(Rule)
  record ExportSchema,
    tree : TreeName,
    position : Position,
    path : SettingValue?,
    options : Array(Declaration) = [] of Declaration

  record TreeInput,
    tree : TreeName,
    kind : FileKind,
    position : Position,
    src : SettingValue?,
    json : SettingValue?,
    block : SchemaBlock? = nil,
    placement : Placement? = nil
  record Placement, places : Array(Place)
  record Place, name : String, position : Position, match : Match? = nil, placement : Placement? = nil
  record Match, text : String, index : Int32, position : Position
  record SchemaBlock, attributes : Array(SchemaAttribute), node_types : Array(SchemaNodeType)
  record SchemaNodeType,
    name : String,
    position : Position,
    block : SchemaBlock,
    exact : Bool = false,
    bare : Bool = false,
    key : String? = nil,
    family : Bool = false
  record SchemaAttribute,
    name : String,
    position : Position,
    type : AttributeType,
    optional : Bool,
    shape : Attributes::CollectionShape? = nil,
    marker : Position? = nil,
    exact : Bool = false,
    key : String? = nil,
    default : Trees::Value? = nil,
    required : Bool = false,
    default_at : Position? = nil

  alias AttributeType = NamedType | LiteralType | DefaultsType | MarkType | RefType | EnumType | UnionType
  alias UnionMember = NamedType | LiteralType | DefaultsType | MarkType | RefType | EnumType
  record UnionType, members : Array(UnionMember), text : String, position : Position
  record NamedType, name : String, position : Position, exact : Bool = false
  record EnumType, names : Array(NamedType), position : Position, written : String = EnumType::WRITTEN do
    WRITTEN = "enum()"
  end
  record LiteralType, primitive : String, default : Trees::Value, position : Position
  record DefaultEntry, key : LiteralType?, value : LiteralType

  record DefaultsType, entries : Array(DefaultEntry), position : Position do
    def primitive : String
      entries.first.value.primitive
    end

    def keyed? : Bool
      !entries.first.key.nil?
    end
  end

  record MarkType, held : String, default : Trees::Value?, position : Position, offset : Position,
    defaults : DefaultsType? = nil,
    names : EnumType? = nil
  record RefType, node_type : String, position : Position, offset : Position,
    relation : Bool = false,
    role : NamedType? = nil,
    opposite : NamedType? = nil,
    opposite_role : NamedType? = nil,
    exact : Bool = false

  record LayerEntry, axis : String, name : String, position : Position, index : LayerIndex

  alias LayerIndex = PlaceIndex | LastIndex | AfterIndex | BeforeIndex
  record PlaceIndex, place : Int32
  record LastIndex
  record AfterIndex, target : String, position : Position
  record BeforeIndex, target : String, position : Position

  record OrderWord, text : String, position : Position
  record Marker, text : String, position : Position
  record OrderSpec,
    global : Bool,
    words : Array(OrderWord),
    offset : Int32?,
    marker : Marker,
    anchor : String? = nil do
    def position : Position
      marker.position.copy_with(column: marker.position.column + 1)
    end
  end
end
