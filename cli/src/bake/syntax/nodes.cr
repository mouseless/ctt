module Bake::Syntax
  record Sheet, annotations : Array(AnnotationDefinition), items : Array(Target | Import | ConfigBlock | LayerEntry)
  record Target, kind : String, position : Position, order : OrderSpec?, rules : Array(Rule)
  record Import, path : String, position : Position
  record ConfigBlock, settings : Array(Setting)
  record Setting, name : String, position : Position, values : Array(SettingValue), settings : Array(Setting)
  record SettingValue, text : String, position : Position
  record AnnotationDefinition, name : String, position : Position, properties : Hash(String, Array(String))
  record Declaration, property : String, value : String, position : Position, value_position : Position, order : OrderSpec?
  record LayerEntry, axis : String, name : String, position : Position, placement : String?, target : String?, target_position : Position?
  record OrderWord, text : String, position : Position
  record OrderSpec, global : Bool, words : Array(OrderWord), offset : Int32?, position : Position
end
