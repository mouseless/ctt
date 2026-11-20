module Ctt::Domain
  # The child nodes of a JSON tree holding an ID another child node of their
  # node holds, as a ref ID names one node: each by its attribute, the ID,
  # and the attribute holding the first, nil in the same list. `keyless`:
  # each hash key on a node type declaring no ID, by the node type.
  class TreeIdCheck
    getter found = [] of {String, String, String?}
    getter keyless = [] of {String, String}

    def initialize(@schema : Schema)
    end

    def check(json : JSON::Any) : Array({String, String, String?})
      json.as_h?.try { |root| check(root, @schema.root) }

      found
    end

    private def check(object : Hash(String, JSON::Any), node_type : NodeType) : Nil
      holders = {} of String => String
      object.each do |field, value|
        held = held(node_type, field, value)
        held.each do |_, _, id|
          id = id || next
          if holder = holders[id]?
            found << {Naming.kebab(field), id, holder == field ? nil : Naming.kebab(holder)}
          else
            holders[id] = field
          end
        end
        held.each { |child, node, _| check(node, child) }
      end
    end

    # Each child node with its ID: a hash's key, on a node type declaring
    # one, or the ID the node holds.
    private def held(node_type : NodeType, field : String, value : JSON::Any) : Array(Held)
      child = @schema.held(node_type, field) || return [] of Held
      if node_type.hash?(field)
        hash = value.as_h? || return [] of Held

        keyless.concat(hash.keys.map { |key| {Naming.kebab(child.name), key} }) unless child.id_field

        return hash.compact_map { |key, item| item.as_h?.try { |node| {child, node, child.id_field && key} } }
      end

      (node_type.values_in(field, value) || [value]).compact_map do |item|
        item.as_h?.try { |node| {child, node, child.given_id(node)} }
      end
    end

    alias Held = {NodeType, Hash(String, JSON::Any), String?}
  end
end
