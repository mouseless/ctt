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
  record Setting, name : String, position : Position, values : Array(SettingValue), settings : Array(Setting), optional : Bool = false
  record SettingValue, text : String, position : Position, optional : Bool = false, literal : Bool = false
  record Source, kind : String, position : Position, src : SettingValue?, json : SettingValue?
  record AnnotationDefinition, name : String, position : Position, settings : Array(Setting)
  record Declaration, property : String, value : Value, position : Position, order : OrderSpec?, block : Array(Declaration)
  record LayerEntry, axis : String, name : String, position : Position, placement : String?, target : String?, target_position : Position?
  record OrderWord, text : String, position : Position
  record OrderSpec, global : Bool, words : Array(OrderWord), offset : Int32?, position : Position
end
