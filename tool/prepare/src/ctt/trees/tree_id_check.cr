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

    def check(tree : Value) : Array(Duplicate)
      tree.as_h?.try { |root| check(root, @schema.root) }

      found
    end

    private def check(object : Hash(String, Value), node_type : Schemas::NodeType) : Nil
      holders = nil
      object.each_with_index do |(attribute_key, value), index|
        attribute = node_type.attribute(attribute_key) || next
        next unless @schema.held?(attribute)

        items = @schema.held_items(attribute, value)
        @at.push(index)
        keyed(attribute, items)
        items.each do |item|
          child = item.node_type || next
          id = attribute.collection.hash? ? child.id_attribute_key && item.key : child.given_id(item.value.as_h)
          id = id.presence || next
          holders ||= {} of String => String
          if holder = holders[id]?
            found << Duplicate.new(
              attribute_key.naming.kebab,
              id,
              holder == attribute_key ? nil : holder.naming.kebab,
              @at + [item.place],
            )
          else
            holders[id] = attribute_key
          end
        end

        items.each do |item|
          child = item.node_type || next
          @at.push(item.place)
          check(item.value.as_h, child)
          @at.pop
        end
        @at.pop
      end
    end

    private def keyed(attribute : Attributes::Attribute, items : Array(Schemas::HeldItem)) : Nil
      return unless attribute.collection.hash?

      items.each do |item|
        child = item.node_type || next
        key = item.key.not_nil!
        next keyless << Keyless.new(child.name.naming.kebab, key, @at + [item.place]) unless child.id_attribute_key

        id = child.given_id(item.value.as_h) || next

        mismatches << Mismatch.new(attribute.key.naming.kebab, key, id, @at + [item.place]) unless id == key
      end
    end
  end
end
