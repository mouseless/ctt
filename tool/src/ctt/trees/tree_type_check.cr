module Ctt::Trees
  class TreeTypeCheck
    ROOT_TYPE = "node"

    record Mismatch, attribute : String, types : Array(String), given : String

    getter found = [] of Mismatch

    def initialize(@schema : Schemas::Schema)
    end

    def check(json : JSON::Any) : Array(Mismatch)
      if root = json.as_h?
        check(root, @schema.root)
      else
        found << Mismatch.new(Schemas::Schema::ROOT_SHOWN, [ROOT_TYPE], shown(json, [Schemas::Schema::TYPE_HASH]))
      end

      found
    end

    def check_defaults : Array(Mismatch)
      ([@schema.root] + @schema.node_types.values).each do |node_type|
        defaults = node_type.attributes.each_value.compact_map do |attribute|
          default = attribute.default || next
          {attribute.key, default} unless attribute.attribute_type.node_type?
        end
        check(defaults.to_h, node_type)
      end

      found
    end

    private def check(object : Hash(String, JSON::Any), node_type : Schemas::NodeType) : Nil
      object.each do |attribute_key, value|
        next if value.raw.nil?

        attribute = node_type.attribute(attribute_key)
        child = attribute.try { |held| @schema.node_type(held) if held.attribute_type.node_type? }
        next check_held(attribute.not_nil!, value, child) if child

        types = attribute.try(&.type_names) || [] of String
        unless takes?(types, value)
          found << Mismatch.new(attribute_key.naming.kebab, types, shown(value, types))
        end
        next if attribute.nil? || attribute.collection.single?

        item_types = attribute.data_type_names
        next if item_types.empty?

        (value.as_a? || value.as_h?.try(&.values)).try &.each do |item|
          next if item_taken?(item_types, item)

          found << Mismatch.new(attribute_key.naming.kebab, item_types, shown(item, item_types))
        end
      end
    end

    private def check_held(attribute : Attributes::Attribute, value : JSON::Any, child : Schemas::NodeType) : Nil
      name = attribute.key.naming.kebab
      items = [value]
      unless attribute.collection.single?
        collection = attribute.collection.hash? ? Schemas::Schema::TYPE_HASH : Schemas::Schema::TYPE_LIST
        items = attribute.values_in(value)
        return found << Mismatch.new(name, [collection], shown(value, [collection])) unless items
      end

      items.each do |item|
        next check(item.as_h, child) if item.as_h?

        found << Mismatch.new(name, [child.keyword], shown(item, [child.keyword]))
      end
    end

    private def item_taken?(types : Array(String), item : JSON::Any) : Bool
      return types.includes?(Schemas::Schema::TYPE_NULL) if item.raw.nil?

      takes?(types, item)
    end

    private def takes?(types : Array(String), value : JSON::Any) : Bool
      given = json_type(value) || return true

      types.empty? || Attributes::DataType.takes?(types, value) || types.includes?(given)
    end

    private def shown(value : JSON::Any, types : Array(String)) : String
      given = json_type(value) || return Schemas::Schema::TYPE_NULL
      Attributes::DataType.shown_refused(types, value).try { |shown| return shown }

      (given == Schemas::Schema::TYPE_INTEGER ? Schemas::Schema::TYPE_NUMBER : given).naming.article
    end

    private def json_type(value : JSON::Any) : String?
      Attributes::DataType.of(value).try(&.name) || case value.raw
      when Array then Schemas::Schema::TYPE_LIST
      when Hash  then Schemas::Schema::TYPE_HASH
      end
    end
  end
end
