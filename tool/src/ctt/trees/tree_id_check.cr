module Ctt::Trees
  class TreeIdCheck
    record Duplicate, attribute : String, id : String, holder : String?
    record Keyless, node_type : String, key : String

    getter found = [] of Duplicate
    getter keyless = [] of Keyless

    def initialize(@schema : Schemas::Schema)
    end

    def check(json : JSON::Any) : Array(Duplicate)
      json.as_h?.try { |root| check(root, @schema.root) }

      found
    end

    private def check(object : Hash(String, JSON::Any), node_type : Schemas::NodeType) : Nil
      holders = nil
      object.each do |attribute_key, value|
        attribute = node_type.attribute(attribute_key) || next
        next unless attribute.attribute_type.node_type?

        child = @schema.node_type(attribute) || next
        keyed(attribute, value, child)
        held(attribute, value, child) do |_, id|
          id = id || next
          holders ||= {} of String => String
          if holder = holders[id]?
            found << Duplicate.new(
              attribute_key.naming.kebab,
              id,
              holder == attribute_key ? nil : holder.naming.kebab,
            )
          else
            holders[id] = attribute_key
          end
        end

        held(attribute, value, child) { |node, _| check(node, child) }
      end
    end

    private def keyed(attribute : Attributes::Attribute, value : JSON::Any, child : Schemas::NodeType) : Nil
      return if child.id_attribute_key || !attribute.collection.hash?

      value.as_h?.try &.each_key { |key| keyless << Keyless.new(child.name.naming.kebab, key) }
    end

    private def held(
      attribute : Attributes::Attribute,
      value : JSON::Any,
      child : Schemas::NodeType,
      & : Hash(String, JSON::Any), String? ->
    ) : Nil
      if attribute.collection.hash?
        value.as_h?.try &.each { |key, item| item.as_h?.try { |node| yield node, child.id_attribute_key && key } }
      elsif items = value.as_a?
        items.each { |item| item.as_h?.try { |node| yield node, child.given_id(node) } }
      else
        value.as_h?.try { |node| yield node, child.given_id(node) }
      end
    end
  end
end
