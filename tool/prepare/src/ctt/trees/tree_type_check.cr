module Ctt::Trees
  class TreeTypeCheck
    ROOT_TYPE = "node"

    record Mismatch, attribute : String?, types : Attributes::Taken, given : String, at : Array(Int32) = [] of Int32,
      listed : Bool = false, tip : String? = nil, place : Place = Place.new do
      def error(at : Position | String) : Attributes::TypeMismatchError
        Attributes::TypeMismatchError.new(at, attribute, types, given, tip, listed: listed)
      end
    end

    @at = [] of Int32

    getter found = [] of Mismatch

    def initialize(@schema : Schemas::Schema)
    end

    def check(tree : Value) : Array(Mismatch)
      if root = tree.as_h?
        check(root, @schema.root)
      else
        found << Mismatch.new(nil, [ROOT_TYPE], shown(tree, [Schemas::Schema::TYPE_HASH]))
      end

      found
    end

    def check_default(node_type : Schemas::NodeType, attribute : Attributes::Attribute) : Array(Mismatch)
      default = attribute.default || return found
      return found if attribute.attribute_type.node_type? && !attribute.union

      check({attribute.key => default.plain}, node_type)
      found
    end

    private def check(object : Hash(String, Value), node_type : Schemas::NodeType) : Nil
      object.each_with_index do |(attribute_key, value), index|
        @at.push(index)
        shaped = shaped(object, attribute_key, value, node_type)
        check(object, attribute_key, shaped, node_type)
        @at.pop
      end
    end

    private def shaped(
      object : Hash(String, Value), attribute_key : String, value : Value, node_type : Schemas::NodeType,
    ) : Value
      attribute = node_type.attribute(attribute_key) || return value
      shape = attribute.shape || return value
      return value if value.none? && !attribute.takes_null?

      object[attribute_key] = shape.read(value)
    end

    private def check(
      object : Hash(String, Value), attribute_key : String, value : Value, node_type : Schemas::NodeType,
    ) : Nil
      return if value.none?

      attribute = node_type.attribute(attribute_key)
      held = attribute && @schema.held?(attribute)
      return if attribute && !held && attribute.collection.single? && attribute.data_type.try(&.takes_written?(value))

      place = Place.at(object, attribute_key)
      if attribute && held
        return check_union(attribute, value, place) if attribute.union && attribute.collection.single?

        return check_held(attribute, value, place)
      end

      types = attribute.try(&.types) || [] of String
      found << mismatch(attribute_key.naming.kebab, types, value, @at.dup, place) unless takes?(types, value)
      return if attribute.nil? || attribute.collection.single?

      item_types = attribute.data_types
      return if item_types.empty?

      (value.as_a? || value.as_h?.try(&.values)).try &.each_with_index do |item, index|
        next if item_taken?(item_types, item)

        found << mismatch(attribute_key.naming.kebab, item_types, item, @at + [index], place.within(index))
      end
    end

    private def mismatch(
      name : String, types : Attributes::Taken, value : Value, at : Array(Int32), place : Place,
    ) : Mismatch
      refused = Attributes::DataType.shown_refused(Attributes::DataType.data(types), value)

      Mismatch.new(name, types, shown(value, types), at, !refused.nil?, place: place)
    end

    private def check_held(attribute : Attributes::Attribute, value : Value, place : Place) : Nil
      name = attribute.key.naming.kebab
      unless attribute.collection.single? || attribute.values_in(value)
        return found << Mismatch.new(name, attribute.types, shown(value, attribute.types), @at.dup, place: place)
      end

      @schema.each_held(attribute, value) do |item|
        @at.push(item.place)
        held(attribute, item, name, place.within(item.index))
        @at.pop
      end
    end

    private def held(attribute : Attributes::Attribute, item : Schemas::HeldItem, name : String, place : Place) : Nil
      return check_union(attribute, item.value, place) if attribute.union

      child = item.node_type
      return check(item.value.as_h, child) if child

      keywords = attribute.held_keywords
      found << Mismatch.new(name, keywords, shown(item.value, keywords), @at.dup, place: place)
    end

    private def check_union(attribute : Attributes::Attribute, value : Value, place : Place) : Nil
      @schema.held_type(attribute, value).try { |child| return check(value.as_h, child) }
      return if takes?(attribute.data_types, value)

      name = attribute.key.naming.kebab
      typed = @schema.written_type(value)
      return found << mismatch(name, attribute.data_types, value, @at.dup, place) unless typed

      keyword = typed.naming.kebab
      if @schema.family?(keyword)
        return found << Mismatch.new(name, ["#{keyword}'s member"], "the family #{keyword}", @at.dup, place: place)
      end

      shown = keyword.naming.article
      tip = spelled(attribute, typed, shown)
      refused = tip ? %("#{Schemas::Schema::TREE_TYPE}": "#{typed}") : shown
      found << Mismatch.new(name, attribute.data_types, refused, @at.dup, tip: tip, place: place)
    end

    private def spelled(attribute : Attributes::Attribute, typed : String, shown : String) : String?
      keyword = attribute.held_keywords.find(&.==(typed.naming.kebab)) || return nil
      pascal = keyword.naming.pascal
      return nil if pascal == typed

      %("#{Schemas::Schema::TREE_TYPE}": "#{pascal}" gives it as #{shown})
    end

    private def item_taken?(types : Array(Attributes::DataType), item : Value) : Bool
      return Attributes::DataType.flat(types).any?(&.json?) if item.none?

      takes?(types, item)
    end

    private def takes?(types : Attributes::Taken, value : Value) : Bool
      given = json_type(value) || return true
      return true if types.empty?

      types.is_a?(Array(String)) ? types.includes?(given) : types.any?(&.takes_written?(value))
    end

    private def shown(value : Value, types : Attributes::Taken) : String
      given = json_type(value) || return Schemas::Schema::TYPE_NULL
      Attributes::DataType.shown_refused(Attributes::DataType.data(types), value).try { |shown| return shown }

      return given.wording.article if given == Schemas::Schema::TYPE_HASH

      (given == Schemas::Schema::TYPE_INTEGER ? Schemas::Schema::TYPE_NUMBER : given).naming.article
    end

    private def json_type(value : Value) : String?
      Attributes::DataType.of(value).try(&.name) || case value.raw
      when Array then Schemas::Schema::TYPE_LIST
      when Hash  then Schemas::Schema::TYPE_HASH
      end
    end
  end
end
