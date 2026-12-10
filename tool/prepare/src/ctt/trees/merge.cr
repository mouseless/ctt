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
      return patch if attribute.collection.single? || !@schema.held?(attribute)

      Value.new(merge_items(attribute, list_items(base), patch))
    end

    private def merge_items(attribute : Attributes::Attribute, base : Array(Value), patch : Value) : Array(Value)
      @schema.held_items(attribute, patch).each do |item|
        same = same_item(attribute, base, item)
        next base << item.value unless same

        merge_into(same.as_h, item.value.as_h, item.node_type.not_nil!)
      end

      base
    end

    private def same_item(attribute : Attributes::Attribute, base : Array(Value), item : Schemas::HeldItem) : Value?
      node_type = item.node_type || return nil
      own = node_type.given_id(item.value.as_h) || return nil

      @schema.held_items(attribute, Value.new(base)).find do |existing|
        existing.node_type.try(&.name) == node_type.name && node_type.given_id(existing.value.as_h) == own
      end.try(&.value)
    end

    private def merge_hashes(attribute : Attributes::Attribute, base : Value?, patch : Value) : Value
      held = @schema.held?(attribute)
      return Value.new(hash_items(base) + hash_items(patch)) if held && @schema.keyless?(attribute)

      merged = base.try(&.as_h?).try(&.dup) || {} of String => Value
      @schema.held_items(attribute, patch).each do |item|
        key = item.key || next
        existing = merged[key]?
        node_type = item.node_type if held
        if node_type && existing && @schema.held_type(attribute, existing).try(&.name) == node_type.name
          merge_into(existing.as_h, item.value.as_h, node_type)
        else
          merged[key] = item.value
        end
      end

      Value.new(merged)
    end

    private def hash_items(value : Value?) : Array(Value)
      value.try { |held| held.as_a? || held.as_h?.try(&.values) } || [] of Value
    end

    private def list_items(value : Value?) : Array(Value)
      value.try(&.as_a?).try(&.dup) || [] of Value
    end
  end
end
