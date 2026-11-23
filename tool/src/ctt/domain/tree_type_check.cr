module Ctt::Domain
  class TreeTypeCheck
    record Mismatch, field : String, types : Array(String), given : String

    getter found = [] of Mismatch

    def initialize(@schema : Schema)
    end

    def check(json : JSON::Any) : Array(Mismatch)
      if root = json.as_h?
        check(root, @schema.root)
      else
        found << Mismatch.new(Schema::ROOT_SHOWN, [Schema::TYPE_HASH], shown(json, [Schema::TYPE_HASH]))
      end

      found
    end

    private def check(object : Hash(String, JSON::Any), node_type : NodeType) : Nil
      object.each do |field, value|
        next if value.raw.nil?
        child = @schema.held(node_type, field)
        next check_held(node_type, field, value, child) if child

        types = (node_type.types[field]? || [] of String) - [Schema::TYPE_NULL]
        found << Mismatch.new(Naming.kebab(field), types, shown(value, types)) unless takes?(types, value)
        node_type.items[field]?.try do |item_types|
          (value.as_a? || value.as_h?.try(&.values)).try &.each do |item|
            next if item_taken?(item_types, item)

            found << Mismatch.new(Naming.kebab(field), item_types, shown(item, item_types))
          end
        end
      end
    end

    private def check_held(node_type : NodeType, field : String, value : JSON::Any, child : NodeType) : Nil
      items = [value]
      if node_type.list?(field)
        collection = node_type.hash?(field) ? Schema::TYPE_HASH : Schema::TYPE_LIST
        items = node_type.values_in(field, value)
        return found << Mismatch.new(Naming.kebab(field), [collection], shown(value, [collection])) unless items
      end

      items.each do |item|
        next check(item.as_h, child) if item.as_h?

        found << Mismatch.new(Naming.kebab(field), [child.keyword], shown(item, [child.keyword]))
      end
    end

    private def item_taken?(types : Array(String), item : JSON::Any) : Bool
      return types.includes?(Schema::TYPE_NULL) if item.raw.nil?

      takes?(types, item)
    end

    private def takes?(types : Array(String), value : JSON::Any) : Bool
      given = json_type(value) || return true

      types.empty? || types.includes?(given) || (given == Schema::TYPE_INTEGER && types.includes?(Schema::TYPE_NUMBER))
    end

    private def shown(value : JSON::Any, types : Array(String)) : String
      given = json_type(value) || return Schema::TYPE_NULL
      return value.to_s if given == Schema::TYPE_NUMBER && types.includes?(Schema::TYPE_INTEGER)

      Naming.article(given == Schema::TYPE_INTEGER ? Schema::TYPE_NUMBER : given)
    end

    private def json_type(value : JSON::Any) : String?
      case raw = value.raw
      when Nil    then nil
      when Bool   then Schema::TYPE_BOOLEAN
      when Int    then Schema::TYPE_INTEGER
      when Float  then raw == raw.trunc ? Schema::TYPE_INTEGER : Schema::TYPE_NUMBER
      when String then Schema::TYPE_STRING
      when Array  then Schema::TYPE_LIST
      else             Schema::TYPE_HASH
      end
    end
  end
end
