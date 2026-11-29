module Ctt::Trees
  class TreeIdCheck
    record Duplicate, attribute : String, id : String, holder : String?, at : Array(Int32) = [] of Int32
    record Keyless, node_type : String, key : String, at : Array(Int32) = [] of Int32
    record Mismatch, attribute : String, key : String, id : String, at : Array(Int32) = [] of Int32

    @at = [] of Int32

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
      object.each_with_index do |(attribute_key, value), index|
        attribute = node_type.attribute(attribute_key) || next
        next unless attribute.attribute_type.node_type?

        child = @schema.node_type(attribute) || next
        @at.push(index)
        keyed(attribute, value, child)
        held(attribute, value, child) do |_, id, item|
          id = id.presence || next
          holders ||= {} of String => String
          if holder = holders[id]?
            found << Duplicate.new(
              attribute_key.naming.kebab,
              id,
              holder == attribute_key ? nil : holder.naming.kebab,
              @at + [item],
            )
          else
            holders[id] = attribute_key
          end
        end

        held(attribute, value, child) do |node, _, item|
          @at.push(item)
          check(node, child)
          @at.pop
        end
        @at.pop
      end
    end

    private def keyed(attribute : Attributes::Attribute, value : JSON::Any, child : Schemas::NodeType) : Nil
      return unless attribute.collection.hash?

      entries = value.as_h? || return
      unless child.id_attribute_key
        entries.each_key.with_index { |key, index| keyless << Keyless.new(child.name.naming.kebab, key, @at + [index]) }

        return
      end

      entries.each_with_index do |(key, item), index|
        id = item.as_h?.try { |node| child.given_id(node) } || next
        mismatches << Mismatch.new(attribute.key.naming.kebab, key, id, @at + [index]) unless id == key
      end
    end

    private def held(
      attribute : Attributes::Attribute,
      value : JSON::Any,
      child : Schemas::NodeType,
      & : Hash(String, JSON::Any), String?, Int32 ->
    ) : Nil
      if attribute.collection.hash?
        value.as_h?.try &.each_with_index do |(key, item), index|
          item.as_h?.try { |node| yield node, child.id_attribute_key && key, index }
        end
      elsif items = value.as_a?
        items.each_with_index { |item, index| item.as_h?.try { |node| yield node, child.given_id(node), index } }
      else
        value.as_h?.try { |node| yield node, child.given_id(node), 0 }
      end
    end
  end
end
