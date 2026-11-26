module Ctt::Trees
  class TreeIdCheck
    record Duplicate, attribute : String, id : String, holder : String?
    record Keyless, node_type : String, key : String
    record Mismatch, attribute : String, key : String, id : String

    getter found = [] of Duplicate
    getter keyless = [] of Keyless
    getter mismatches = [] of Mismatch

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
      return unless attribute.collection.hash?

      entries = value.as_h? || return
      unless child.id_attribute_key
        entries.each_key { |key| keyless << Keyless.new(child.name.naming.kebab, key) }

        return
      end

      entries.each do |key, item|
        id = item.as_h?.try { |node| child.given_id(node) } || next
        mismatches << Mismatch.new(attribute.key.naming.kebab, key, id) unless id == key
      end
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
