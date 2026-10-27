module Bake
  record Sheet, annotations : Array(AnnotationDefinition), targets : Array(Target)
  record Target, kind : String, position : Position, rules : Array(Rule)
  record AnnotationDefinition, name : String, position : Position, properties : Hash(String, Array(String))
  record Declaration, property : String, value : String, position : Position, value_position : Position
end
