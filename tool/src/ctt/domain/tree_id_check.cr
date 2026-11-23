module Ctt::Domain
  class TreeIdCheck
    record Duplicate, field : String, id : String, holder : String?
    record Keyless, node_type : String, key : String

    getter found = [] of Duplicate
    getter keyless = [] of Keyless

    def initialize(@schema : Schema)
    end

    def check(json : JSON::Any) : Array(Duplicate)
      json.as_h?.try { |root| check(root, @schema.root) }

      found
    end

    private def check(object : Hash(String, JSON::Any), node_type : NodeType) : Nil
      holders = nil
      object.each do |field, value|
        child = @schema.held(node_type, field) || next
        keyed(node_type, field, value, child)
        held(node_type, field, value, child) do |_, id|
          id = id || next
          holders ||= {} of String => String
          if holder = holders[id]?
            found << Duplicate.new(Naming.kebab(field), id, holder == field ? nil : Naming.kebab(holder))
          else
            holders[id] = field
          end
        end

        held(node_type, field, value, child) { |node, _| check(node, child) }
      end
    end

    private def keyed(node_type : NodeType, field : String, value : JSON::Any, child : NodeType) : Nil
      return if child.id_field || !node_type.hash?(field)

      value.as_h?.try &.each_key { |key| keyless << Keyless.new(Naming.kebab(child.name), key) }
    end

    private def held(
      node_type : NodeType,
      field : String,
      value : JSON::Any,
      child : NodeType,
      & : Hash(String, JSON::Any), String? ->
    ) : Nil
      if node_type.hash?(field)
        value.as_h?.try &.each { |key, item| item.as_h?.try { |node| yield node, child.id_field && key } }
      elsif items = value.as_a?
        items.each { |item| item.as_h?.try { |node| yield node, child.given_id(node) } }
      else
        value.as_h?.try { |node| yield node, child.given_id(node) }
      end
    end
  end
end
