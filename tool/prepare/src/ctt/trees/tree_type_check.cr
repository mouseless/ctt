module Ctt::Trees
  class TreeTypeCheck
    ROOT_TYPE = "node"

    record Mismatch, attribute : String?, types : Attributes::Taken, given : String, at : Array(Int32) = [] of Int32,
      listed : Bool = false do
      def error(at : Position | String) : Attributes::TypeMismatchError
        Attributes::TypeMismatchError.new(at, attribute, types, given, listed: listed)
      end
    end

    @at = [] of Int32

    getter found = [] of Mismatch

    def initialize(@schema : Schemas::Schema)
    end

    def check(json : JSON::Any) : Array(Mismatch)
      if root = json.as_h?
        check(root, @schema.root)
      else
        found << Mismatch.new(nil, [ROOT_TYPE], shown(json, [Schemas::Schema::TYPE_HASH]))
      end

      found
    end

    def check_defaults : Array(Mismatch)
      ([@schema.root] + @schema.node_types.values).each do |node_type|
        defaults = node_type.attributes.each_value.compact_map do |attribute|
          default = attribute.default || next
          {attribute.key, JSON.parse(default.to_json)} unless attribute.attribute_type.node_type?
        end
        check(defaults.to_h, node_type)
      end

      found
    end

    private def check(object : Hash(String, JSON::Any), node_type : Schemas::NodeType) : Nil
      object.each_with_index do |(attribute_key, value), index|
        @at.push(index)
        check(attribute_key, value, node_type)
        @at.pop
      end
    end

    private def check(attribute_key : String, value : JSON::Any, node_type : Schemas::NodeType) : Nil
      return if value.raw.nil?

      attribute = node_type.attribute(attribute_key)
      child = attribute.try { |held| @schema.node_type(held) if held.attribute_type.node_type? }
      return check_held(attribute.not_nil!, value, child) if child

      types = attribute.try(&.types) || [] of String
      found << mismatch(attribute_key.naming.kebab, types, value, @at.dup) unless takes?(types, value)
      return if attribute.nil? || attribute.collection.single?

      item_types = attribute.data_types
      return if item_types.empty?

      (value.as_a? || value.as_h?.try(&.values)).try &.each_with_index do |item, index|
        next if item_taken?(item_types, item)

        found << mismatch(attribute_key.naming.kebab, item_types, item, @at + [index])
      end
    end

    private def mismatch(name : String, types : Attributes::Taken, value : JSON::Any, at : Array(Int32)) : Mismatch
      refused = Attributes::DataType.shown_refused(Attributes::DataType.data(types), value.to_value)

      Mismatch.new(name, types, shown(value, types), at, !refused.nil?)
    end

    private def check_held(attribute : Attributes::Attribute, value : JSON::Any, child : Schemas::NodeType) : Nil
      name = attribute.key.naming.kebab
      items = [value]
      unless attribute.collection.single?
        collection = attribute.collection.hash? ? Schemas::Schema::TYPE_HASH : Schemas::Schema::TYPE_LIST
        items = attribute.values_in(value)
        return found << Mismatch.new(name, [collection], shown(value, [collection]), @at.dup) unless items
      end

      items.each_with_index do |item, index|
        @at.push(index)
        if node = item.as_h?
          check(node, child)
        else
          found << Mismatch.new(name, [child.keyword], shown(item, [child.keyword]), @at.dup)
        end
        @at.pop
      end
    end

    private def item_taken?(types : Array(Attributes::DataType), item : JSON::Any) : Bool
      return types.any?(&.json?) if item.raw.nil?

      takes?(types, item)
    end

    private def takes?(types : Attributes::Taken, value : JSON::Any) : Bool
      given = json_type(value) || return true
      return true if types.empty?

      types.is_a?(Array(String)) ? types.includes?(given) : Attributes::DataType.takes?(types, value.to_value)
    end

    private def shown(value : JSON::Any, types : Attributes::Taken) : String
      given = json_type(value) || return Schemas::Schema::TYPE_NULL
      Attributes::DataType.shown_refused(Attributes::DataType.data(types), value.to_value).try { |shown| return shown }

      (given == Schemas::Schema::TYPE_INTEGER ? Schemas::Schema::TYPE_NUMBER : given).naming.article
    end

    private def json_type(value : JSON::Any) : String?
      Attributes::DataType.of(value.to_value).try(&.name) || case value.raw
      when Array then Schemas::Schema::TYPE_LIST
      when Hash  then Schemas::Schema::TYPE_HASH
      end
    end
  end
end
