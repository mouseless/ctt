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
      children = attribute.try { |held| @schema.node_types(held) } || [] of Schemas::NodeType
      if attribute && !children.empty?
        return check_union(attribute, value) if attribute.union && attribute.collection.single?

        return check_held(attribute, value, children)
      end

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

    private def check_held(
      attribute : Attributes::Attribute, value : JSON::Any,
      children : Array(Schemas::NodeType),
    ) : Nil
      name = attribute.key.naming.kebab
      items = [value]
      unless attribute.collection.single?
        collection = attribute.collection.hash? ? Schemas::Schema::TYPE_HASH : Schemas::Schema::TYPE_LIST
        items = attribute.values_in(value)
        return found << Mismatch.new(name, [collection], shown(value, [collection]), @at.dup) unless items
      end

      items.each_with_index do |item, index|
        @at.push(index)
        keywords = children.map(&.keyword)
        if attribute.union
          check_union(attribute, item)
        elsif node = item.as_h?
          check(node, children.first)
        else
          found << Mismatch.new(name, keywords, shown(item, keywords), @at.dup)
        end
        @at.pop
      end
    end

    private def check_union(attribute : Attributes::Attribute, value : JSON::Any) : Nil
      @schema.held_type(attribute, value).try { |child| return check(value.as_h, child) }
      return if takes?(attribute.data_types, value)

      name = attribute.key.naming.kebab
      typed = value.as_h?.try(&.[Schemas::Schema::TREE_TYPE]?).try(&.as_s?)
      return found << mismatch(name, attribute.data_types, value, @at.dup) unless typed

      found << Mismatch.new(name, attribute.data_types, typed.naming.kebab.naming.article, @at.dup)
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
