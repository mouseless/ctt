module Ctt::Syntax
  struct Declaration
    def names_key?(key : String, node : Trees::Node) : Bool
      held = place
      return values.any?(&.names_key?(key)) unless held && held.entries

      placed_on?(held, key, node) || value.written_key.try(&.gives_key?(key)) || false
    end

    private def placed_on?(place : ContentPlace, key : String, node : Trees::Node) : Bool
      id = place.key || return true
      return true if id.key?(key)

      attribute_key = node.node_type.attribute_key(place.attribute) || return false
      node.keys_by_source(attribute_key) { |source_key| id.key?(source_key) }.includes?(key)
    end
  end
end
