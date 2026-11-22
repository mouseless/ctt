module Ctt::Domain
  class TreeTypeCheck
    record Mismatch, field : String, types : Array(String), given : String

    getter found = [] of Mismatch

    def initialize(@schema : Schema)
    end

    # The root is an object, as `:root` names it.
    def check(json : JSON::Any) : Array(Mismatch)
      if root = json.as_h?
        check(root, @schema.root)
      else
        found << Mismatch.new(Schema::ROOT_SHOWN, [Schema::HASH_TYPE], shown(json, [Schema::HASH_TYPE]))
      end

      found
    end

    private def check(object : Hash(String, JSON::Any), node_type : NodeType) : Nil
      object.each do |field, value|
        next if value.raw.nil?
        child = @schema.held(node_type, field)
        next check_held(node_type, field, value, child) if child

        types = (node_type.types[field]? || [] of String) - [Schema::NULL_TYPE]
        found << Mismatch.new(Naming.kebab(field), types, shown(value, types)) unless takes?(types, value)
        node_type.items[field]?.try do |item_types|
          (value.as_a? || value.as_h?.try(&.values)).try &.each do |item|
            next if item_taken?(item_types, item)

            found << Mismatch.new(Naming.kebab(field), item_types, shown(item, item_types))
          end
        end
      end
    end

    # A child node is an object, a list of them an array and a hash of them
    # an object; each node is checked in turn, and a `null` among them is
    # no node.
    private def check_held(node_type : NodeType, field : String, value : JSON::Any, child : NodeType) : Nil
      items = [value]
      if node_type.list?(field)
        collection = node_type.hash?(field) ? Schema::HASH_TYPE : Schema::LIST_TYPE
        items = node_type.values_in(field, value)
        return found << Mismatch.new(Naming.kebab(field), [collection], shown(value, [collection])) unless items
      end

      items.each do |item|
        next check(item.as_h, child) if item.as_h?

        found << Mismatch.new(Naming.kebab(field), [child.keyword], shown(item, [child.keyword]))
      end
    end

    private def item_taken?(types : Array(String), item : JSON::Any) : Bool
      return types.includes?(Schema::NULL_TYPE) if item.raw.nil?

      takes?(types, item)
    end

    # An integer is a number; no types take anything.
    private def takes?(types : Array(String), value : JSON::Any) : Bool
      given = json_type(value) || return true

      types.empty? || types.includes?(given) || (given == Schema::INTEGER_TYPE && types.includes?(Schema::NUMBER_TYPE))
    end

    # A value as a message names it, as a sheet's is: a whole number a
    # number, a fraction given an integer itself, and `null` as written.
    private def shown(value : JSON::Any, types : Array(String)) : String
      given = json_type(value) || return Schema::NULL_TYPE
      return value.to_s if given == Schema::NUMBER_TYPE && types.includes?(Schema::INTEGER_TYPE)

      Naming.article(given == Schema::INTEGER_TYPE ? Schema::NUMBER_TYPE : given)
    end

    private def json_type(value : JSON::Any) : String?
      case value.raw
      when Nil    then nil
      when Bool   then Schema::BOOLEAN_TYPE
      when Int    then Schema::INTEGER_TYPE
      when Float  then Schema::NUMBER_TYPE
      when String then Schema::STRING_TYPE
      when Array  then Schema::LIST_TYPE
      else             Schema::HASH_TYPE
      end
    end
  end
end
