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
        next if @schema.node_types(attribute).empty?

        @at.push(index)
        keyed(attribute, value)
        held(attribute, value) do |_, _, id, item|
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

        held(attribute, value) do |node, child, _, item|
          @at.push(item)
          check(node, child)
          @at.pop
        end
        @at.pop
      end
    end

    private def keyed(attribute : Attributes::Attribute, value : JSON::Any) : Nil
      return unless attribute.collection.hash?

      value.as_h?.try &.each_with_index do |(key, item), index|
        child = @schema.held_type(attribute, item) || next
        next keyless << Keyless.new(child.name.naming.kebab, key, @at + [index]) unless child.id_attribute_key

        id = child.given_id(item.as_h) || next

        mismatches << Mismatch.new(attribute.key.naming.kebab, key, id, @at + [index]) unless id == key
      end
    end

    private def held(
      attribute : Attributes::Attribute,
      value : JSON::Any,
      & : Hash(String, JSON::Any), Schemas::NodeType, String?, Int32 ->
    ) : Nil
      if attribute.collection.hash?
        value.as_h?.try &.each_with_index do |(key, item), index|
          child = @schema.held_type(attribute, item) || next

          yield item.as_h, child, child.id_attribute_key && key, index
        end
      else
        items = attribute.collection.list? ? value.as_a? || [] of JSON::Any : [value]
        items.each_with_index do |item, index|
          child = @schema.held_type(attribute, item) || next

          yield item.as_h, child, child.given_id(item.as_h), index
        end
      end
    end
  end
end
