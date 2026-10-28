module Bake
  record Sheet, annotations : Array(AnnotationDefinition), items : Array(Target | Import | ConfigBlock)
  record Target, kind : String, position : Position, rules : Array(Rule)
  record Import, path : String, position : Position
  record ConfigBlock, settings : Array(Setting)
  record Setting, name : String, position : Position, values : Array(SettingValue)
  record SettingValue, text : String, position : Position
  record AnnotationDefinition, name : String, position : Position, properties : Hash(String, Array(String))
  record Declaration, property : String, value : String, position : Position, value_position : Position
end
