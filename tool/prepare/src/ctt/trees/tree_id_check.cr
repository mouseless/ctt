module Ctt::Trees
  class TreeIdCheck
    record Duplicate, attribute : String, id : String, holder : String?, at : Array(Int32) = [] of Int32,
      place : Place = Place.new do
      def error(at : Position | String) : Error
        DuplicateIdError.new(at, attribute, id, holder)
      end
    end
    record Keyless, node_type : String, key : String, at : Array(Int32) = [] of Int32, place : Place = Place.new do
      def error(at : Position | String) : Error
        GeneratedIdError.new(at, node_type, key)
      end
    end
    record Mismatch, attribute : String, key : String, id : String, at : Array(Int32) = [] of Int32,
      place : Place = Place.new do
      def error(at : Position | String) : Error
        IdMismatchError.new(at, attribute, key, id)
      end
    end

    alias Finding = Duplicate | Keyless | Mismatch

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
        keyed(object, attribute, items)
        items.each do |item|
          child = item.node_type || next
          hashed = attribute.collection.hash?
          id = hashed ? child.id_attribute_key && item.key : child.given_id(item.value.as_h)
          id = id.presence || next
          holders ||= {} of String => String
          if holder = holders[id]?
            found << Duplicate.new(
              attribute_key.naming.kebab,
              id,
              holder == attribute_key ? nil : holder.naming.kebab,
              @at + [item.place],
              hashed ? key_place(object, attribute, item) : Place.at(item.value.as_h, child.id_key),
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

    private def keyed(
      object : Hash(String, Value), attribute : Attributes::Attribute, items : Array(Schemas::HeldItem),
    ) : Nil
      return unless attribute.collection.hash?

      items.each do |item|
        child = item.node_type || next
        key = item.key.not_nil!
        at = @at + [item.place]
        id_key = child.id_attribute_key
        next keyless << Keyless.new(child.name.naming.kebab, key, at, key_place(object, attribute, item)) unless id_key

        id = child.given_id(item.value.as_h) || next

        next if id == key

        mismatches << Mismatch.new(attribute.key.naming.kebab, key, id, at, Place.at(item.value.as_h, id_key))
      end
    end

    private def key_place(
      object : Hash(String, Value), attribute : Attributes::Attribute, item : Schemas::HeldItem,
    ) : Place
      Place.at(object, attribute.key, item.key.not_nil!, on_key: true)
    end
  end
end
