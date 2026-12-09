module Ctt::Exports
  class TreeExport
    @ids = {} of UInt64 => Trees::Id
    @ref_ids = {} of UInt64 => String
    @places = {} of UInt64 => Int32

    def initialize(@schema : Schemas::Schema)
    end

    def exported(node : Trees::Node) : Hash(String, JSON::Any)
      node_type = node.node_type
      node.values.each_with_object({} of String => JSON::Any) do |(attribute_key, held), exported|
        if !node.root? && node.id.generated? && attribute_key == node_type.id_key
          exported[attribute_key] = JSON::Any.new(id_of(node).text) if referred?(node)
          next
        end

        exported[attribute_key] = exported_value(node, attribute_key, node_type.attribute(attribute_key), held) || next
      end
    end

    private def exported_value(
      node : Trees::Node,
      attribute_key : String,
      attribute : Attributes::Attribute?,
      held : Trees::NodeValue,
    ) : JSON::Any?
      case held
      in Trees::Refs
        exported_value(node, attribute_key, attribute, node[attribute_key]? || return nil)
      in Trees::Value
        return json(held) unless attribute && !node.root? && attribute.attribute_type.ref?

        refs(node, attribute, held)
      in Trees::Node
        return JSON::Any.new(exported(held)) unless attribute.try(&.union)

        typed = {Schemas::Schema::TREE_TYPE => JSON::Any.new(held.node_type.name.naming.pascal)}
        JSON::Any.new(typed.merge(exported(held)))
      in Array(Trees::Node)
        return JSON::Any.new(keyed(held)) if attribute.try(&.collection.hash?)

        JSON::Any.new(held.map { |item| JSON::Any.new(exported(item)) })
      end
    end

    private def json(value : Trees::Value) : JSON::Any
      case raw = value.raw
      in Trees::None, Trees::Null     then JSON::Any.new(nil)
      in Bool, Int64, Float64, String then JSON::Any.new(raw)
      in Array(Trees::Value)          then JSON::Any.new(raw.map { |item| json(item) })
      in Hash(String, Trees::Value)   then JSON::Any.new(raw.transform_values { |item| json(item) })
      end
    end

    private def referred?(node : Trees::Node) : Bool
      node.links.referrers.each_value.any?(&.any? { |referrer| !referrer.removed? })
    end

    private def keyed(items : Array(Trees::Node)) : Hash(String, JSON::Any)
      items.each_with_object({} of String => JSON::Any) do |node, entries|
        exported = exported(node)
        node.node_type.id_attribute_key.try { |id| exported.delete(id) }
        entries[id_of(node).text] = JSON::Any.new(exported)
      end
    end

    private def refs(node : Trees::Node, attribute : Attributes::Attribute, value : Trees::Value) : JSON::Any
      ids = node.referenced(attribute.key).reject(&.removed?).map { |target| JSON::Any.new(ref_id_of(target)) }
      return ids.first? || json(value) if attribute.collection.single?

      JSON::Any.new(ids)
    end

    private def ref_id_of(node : Trees::Node) : String
      return "" if node.root?

      @ref_ids[node.object_id] ||= begin
        Trees::Id.joined(node.owner.try { |held| ref_id_of(held) }, id_of(node).quoted)
      end
    end

    private def id_of(node : Trees::Node) : Trees::Id
      return node.id unless node.id.generated?

      @ids[node.object_id] ||= begin
        place = "#{node.owner.try { |held| ref_id_of(held) }}/#{node.attribute}"
        position(node).try { |at| place += "/#{at}" }

        node.free_id(place)
      end
    end

    private def position(node : Trees::Node) : Int32?
      return nil unless node.item

      @places.fetch(node.object_id) do
        items = node.owner.try(&.items(node.attribute.not_nil!)) || return nil
        items.each_with_index { |item, at| @places[item.object_id] = at + Trees::Id::FIRST_NUMBER }

        @places[node.object_id]?
      end
    end
  end
end
