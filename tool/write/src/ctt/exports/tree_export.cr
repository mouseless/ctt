module Ctt::Exports
  class TreeExport
    @ids = {} of UInt64 => Trees::Id
    @ref_ids = {} of UInt64 => String
    @places = {} of UInt64 => Int32

    def initialize(@schema : Schemas::Schema, @root : Trees::Node? = nil)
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
      exported = held_json(node, attribute_key, attribute, held) || return nil
      return exported if held.is_a?(Trees::Refs)

      attribute.try(&.shape).try(&.written(exported)) || exported
    end

    private def held_json(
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
        JSON::Any.new(typed(held, attribute))
      in Trees::Items
        return JSON::Any.new(keyed(held, attribute)) if attribute.try(&.collection.hash?)

        JSON::Any.new(held.all.map { |item| exported_item(item, attribute) })
      end
    end

    private def typed(node : Trees::Node, attribute : Attributes::Attribute?) : Hash(String, JSON::Any)
      exported = exported(node)
      return exported unless attribute.try(&.union)

      {Schemas::Schema::TREE_TYPE => JSON::Any.new(node.node_type.name.naming.pascal)}.merge(exported)
    end

    private def json(value : Trees::Value) : JSON::Any
      case raw = value.raw
      in Trees::None                  then JSON::Any.new(nil)
      in Trees::Json                  then raw.value
      in Bool, Int64, Float64, String then JSON::Any.new(raw)
      in Array(Trees::Value)          then JSON::Any.new(raw.map { |item| json(item) })
      in Hash(String, Trees::Value)   then JSON::Any.new(raw.transform_values { |item| json(item) })
      end
    end

    private def referred?(node : Trees::Node) : Bool
      node.links.referrers.each_value.any?(&.any? { |referrer| !referrer.removed? })
    end

    private def exported_item(item : Trees::Item, attribute : Attributes::Attribute?) : JSON::Any
      case item
      in Trees::Node  then JSON::Any.new(typed(item, attribute))
      in Trees::Entry then json(item.value)
      end
    end

    private def keyed(items : Trees::Items, attribute : Attributes::Attribute?) : Hash(String, JSON::Any)
      items.all.each_with_object({} of String => JSON::Any) do |item, entries|
        case item
        in Trees::Node
          exported = typed(item, attribute)
          item.node_type.id_attribute_key.try { |id| exported.delete(id) }
          entries[id_of(item).text] = JSON::Any.new(exported)
        in Trees::Entry
          entries[item.key.to_s] = json(item.value)
        end
      end
    end

    private def refs(node : Trees::Node, attribute : Attributes::Attribute, value : Trees::Value) : JSON::Any
      ids = node.referenced(attribute.key).reject(&.removed?).map { |target| JSON::Any.new(ref_id_of(target)) }
      return ids.first? || json(value) if attribute.collection.single?

      JSON::Any.new(ids)
    end

    private def ref_id_of(node : Trees::Node) : String
      return "" if node.root? || node.same?(@root)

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
