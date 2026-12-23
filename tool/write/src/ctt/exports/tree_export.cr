module Ctt::Exports
  class TreeExport
    @ids = {} of UInt64 => Trees::Id
    @ref_ids = {} of UInt64 => String
    @places = {} of UInt64 => Int32
    @whole : TreeExport?
    @kept : Array(Trees::Item)?
    @kept_ids : Set(UInt64)?

    def initialize(
      @schema : Schemas::Schema,
      @root : Trees::Node? = nil,
      @part : String? = nil,
      @filter : Syntax::ContentPlace? = nil,
    )
    end

    def first_node : Trees::Node?
      kept.each { |item| return item if item.is_a?(Trees::Node) && !item.removed? }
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

    def written(node : Trees::Node) : Hash(String, JSON::Any)
      typed(node, attribute_holding(node))
    end

    private def attribute_holding(node : Trees::Node) : Attributes::Attribute?
      holder = node.owner.try(&.node_type) || @schema.root

      node.attribute.try { |attribute_key| holder.attribute(attribute_key) }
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
      held = filtered(held, attribute) || return nil if part?(node, attribute_key)

      case held
      in Trees::Refs
        exported_value(node, attribute_key, attribute, node[attribute_key]? || return nil)
      in Trees::Value
        return held.json_any unless attribute && !node.root? && attribute.attribute_type.ref?

        refs(node, attribute, held)
      in Trees::Node
        JSON::Any.new(typed(held, attribute))
      in Trees::Items
        return JSON::Any.new(keyed(held, attribute)) if attribute.try(&.collection.hash?)

        JSON::Any.new(held.all.map { |item| exported_item(item, attribute) })
      end
    end

    private def part?(owner : Trees::Node, attribute_key : String?) : Bool
      owner.same?(@root) && attribute_key == @part
    end

    private def filtered(held : Trees::NodeValue, attribute : Attributes::Attribute?) : Trees::NodeValue?
      return held if @filter.nil? || attribute.nil? || attribute.attribute_type.ref?
      return nil if kept.empty?

      attribute.collection.single? ? held : Trees::Items.new(kept)
    end

    private def kept : Array(Trees::Item)
      @kept ||= begin
        root, part = @root.not_nil!, @part.not_nil!
        items = root.values[part]?.as?(Trees::Node).try { |node| [node.as(Trees::Item)] } || root.held(part)

        filter(items, root, part)
      end
    end

    private def filter(items : Array(T), owner : Trees::Node, attribute_key : String) : Array(T) forall T
      filter = @filter || return items
      picked = filter.picked(items.map_with_index { |item, at| item.attached_as(owner, attribute_key, at) })

      items.each_with_index.select { |_, at| picked.includes?(at) }.map(&.[0]).to_a
    end

    private def typed(node : Trees::Node, attribute : Attributes::Attribute?) : Hash(String, JSON::Any)
      exported = exported(node)
      return exported unless attribute.try(&.union)

      {Schemas::Schema::TREE_TYPE => JSON::Any.new(node.node_type.name.naming.pascal)}.merge(exported)
    end

    private def referred?(node : Trees::Node) : Bool
      node.links.referrers.each_value.any?(&.any? { |referrer| !referrer.removed? })
    end

    private def exported_item(item : Trees::Item, attribute : Attributes::Attribute?) : JSON::Any
      case item
      in Trees::Node  then JSON::Any.new(typed(item, attribute))
      in Trees::Entry then item.value.json_any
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
          entries[item.key.to_s] = item.value.json_any
        end
      end
    end

    private def refs(node : Trees::Node, attribute : Attributes::Attribute, value : Trees::Value) : JSON::Any?
      targets = node.referenced(attribute.key).reject(&.removed?)
      if @filter && part?(node, attribute.key)
        targets = filter(targets, node, attribute.key)
        return nil if targets.empty?
      end
      return value.json_any if targets.empty? && attribute.collection.single?

      ids = targets.compact_map { |target| file_ref(target).presence.try { |id| JSON::Any.new(id) } }
      return ids.first? if attribute.collection.single?

      JSON::Any.new(ids)
    end

    private def file_ref(target : Trees::Node) : String
      in_file?(target) ? ref_id_of(target) : whole.ref_id_of(target)
    end

    private def in_file?(node : Trees::Node) : Bool
      part = @part || return true
      owner = node.owner || return false

      return in_file?(owner) unless owner.same?(@root)

      node.attribute == part && (@filter.nil? || kept_ids.includes?(node.object_id))
    end

    private def kept_ids : Set(UInt64)
      @kept_ids ||= kept.compact_map(&.as?(Trees::Node).try(&.object_id)).to_set
    end

    private def whole : TreeExport
      @whole ||= TreeExport.new(@schema)
    end

    protected def ref_id_of(node : Trees::Node) : String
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
        owner = node.owner || return nil
        attribute_key = node.attribute.not_nil!
        items = part?(owner, attribute_key) ? kept : owner.held(attribute_key)
        items = items.select(Trees::Node) if attribute_holding(node).try(&.collection.hash?)
        items.each_with_index do |item, at|
          @places[item.object_id] = at + Trees::Id::FIRST_NUMBER if item.is_a?(Trees::Node)
        end

        @places[node.object_id]?
      end
    end
  end
end
