module Ctt::Trees
  struct Merge
    def initialize(@schema : Schemas::Schema)
    end

    def merge(base : Value, patch : Value) : Nil
      merge_into(base.as_h, patch.as_h, @schema.root)
    end

    private def merge_into(
      base : Hash(String, Value),
      patch : Hash(String, Value),
      node_type : Schemas::NodeType,
    ) : Nil
      patch.each do |attribute_key, value|
        attribute = node_type.attribute(attribute_key)
        next if value.none? && !attribute.try(&.takes_null?)

        base[attribute_key] = merged(attribute, base[attribute_key]?, value)
      end
    end

    private def merged(attribute : Attributes::Attribute?, base : Value?, patch : Value) : Value
      attribute || return patch
      return merge_hashes(attribute, base, patch) if attribute.collection.hash?
      return patch unless @schema.held?(attribute)
      return merged_node(attribute, base, @schema.held_items(attribute, patch).first) if attribute.collection.single?

      Value.new(merge_items(attribute, list_items(base), patch))
    end

    private def merge_items(attribute : Attributes::Attribute, base : Array(Value), patch : Value) : Array(Value)
      index = indexed(attribute, base)
      @schema.held_items(attribute, patch).each do |item|
        key = identity(item)
        same = key.try { |identity| index[identity]? }
        if same
          merge_into(same.as_h, item.value.as_h, item.node_type.not_nil!)
        else
          base << item.value
          key.try { |identity| index[identity] = item.value }
        end
      end

      base
    end

    private def indexed(attribute : Attributes::Attribute, base : Array(Value)) : Hash({String, String}, Value)
      @schema.held_items(attribute, Value.new(base)).each_with_object({} of {String, String} => Value) do |item, index|
        identity(item).try { |key| index[key] ||= item.value }
      end
    end

    private def identity(item : Schemas::HeldItem) : {String, String}?
      node_type = item.node_type || return nil
      own = node_type.given_id(item.value.as_h) || return nil

      {node_type.name, own}
    end

    private def merge_hashes(attribute : Attributes::Attribute, base : Value?, patch : Value) : Value
      held = @schema.held?(attribute)
      return Value.new(hash_items(base) + hash_items(patch)) if held && @schema.keyless?(attribute)

      merged = base.try(&.as_h?).try(&.dup) || {} of String => Value
      @schema.held_items(attribute, patch).each do |item|
        key = item.key || next
        merged[key] = merged_node(attribute, merged[key]?, item)
      end

      Value.new(merged)
    end

    private def merged_node(attribute : Attributes::Attribute, existing : Value?, item : Schemas::HeldItem) : Value
      node_type = item.node_type
      return item.value unless node_type && existing
      return item.value unless @schema.held_type(attribute, existing).try(&.name) == node_type.name

      merge_into(existing.as_h, item.value.as_h, node_type)
      existing
    end

    private def hash_items(value : Value?) : Array(Value)
      value.try { |held| held.as_a? || held.as_h?.try(&.values) } || [] of Value
    end

    private def list_items(value : Value?) : Array(Value)
      value.try(&.as_a?).try(&.dup) || [] of Value
    end
  end
end
