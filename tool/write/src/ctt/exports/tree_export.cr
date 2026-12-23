module Ctt::Exports
  record Exported, export : TreeExport, held : Held, attribute : Attributes::Attribute? do
    alias Held = Trees::Value | Trees::Node | Trees::Items

    def node? : Bool
      held.is_a?(Trees::Node)
    end

    def to_json(json : JSON::Builder) : Nil
      export.write(held, attribute, json)
    end
  end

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

    def written(node : Trees::Node) : Exported
      Exported.new(self, node, attribute_holding(node))
    end

    def written(node : Trees::Node, attribute : Attributes::Attribute) : Exported?
      held = node.values[attribute.key]? || return nil

      value(node, attribute.key, held).try { |found| Exported.new(self, found, attribute) }
    end

    private def attribute_holding(node : Trees::Node) : Attributes::Attribute?
      return nil if node.root?

      holder = node.owner.try(&.node_type) || @schema.root
      node.attribute.try { |attribute_key| holder.attribute(attribute_key) }
    end

    private def value(node : Trees::Node, attribute_key : String, held : Trees::NodeValue) : Exported::Held?
      if !node.root? && attribute_key == node.node_type.id_key && node.id.generated?
        return referred?(node) ? Trees::Value.new(id_of(node).text) : nil
      end

      attribute = node.node_type.attribute(attribute_key)
      held = filtered(held, attribute) || return nil if part?(node, attribute_key)
      held = node[attribute_key]? || return nil if held.is_a?(Trees::Refs)
      if held.is_a?(Trees::Value) && attribute && !node.root? && attribute.attribute_type.ref?
        held = refs(node, attribute, held) || return nil
      end

      attribute.try(&.shape).try(&.written(held)) || held
    end

    def write(held : Exported::Held, attribute : Attributes::Attribute?, json : JSON::Builder) : Nil
      case held
      in Trees::Value then held.to_json(json)
      in Trees::Node  then write(held, attribute, json, nil)
      in Trees::Items
        return keyed(held, attribute, json) if attribute.try(&.collection.hash?)

        json.array { held.all.each { |item| write(item.given, attribute, json) } }
      end
    end

    private def write(
      node : Trees::Node, attribute : Attributes::Attribute?, json : JSON::Builder, left_out : String?,
    ) : Nil
      json.object do
        json.field(Schemas::Schema::TREE_TYPE, node.node_type.name.naming.pascal) if attribute.try(&.union)
        node.values.each do |attribute_key, held|
          next if attribute_key == left_out

          value = value(node, attribute_key, held) || next
          json.field(attribute_key) { write(value, node.node_type.attribute(attribute_key), json) }
        end
      end
    end

    private def keyed(items : Trees::Items, attribute : Attributes::Attribute?, json : JSON::Builder) : Nil
      json.object do
        items.all.each do |item|
          case item
          in Trees::Entry then json.field(item.key.to_s, item.value)
          in Trees::Node
            json.field(id_of(item).text) { write(item, attribute, json, item.node_type.id_attribute_key) }
          end
        end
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

    private def referred?(node : Trees::Node) : Bool
      node.links.referrers.each_value.any?(&.any? { |referrer| !referrer.removed? })
    end

    private def refs(node : Trees::Node, attribute : Attributes::Attribute, value : Trees::Value) : Trees::Value?
      targets = node.referenced(attribute.key).reject(&.removed?)
      if @filter && part?(node, attribute.key)
        targets = filter(targets, node, attribute.key)
        return nil if targets.empty?
      end
      return value if targets.empty? && attribute.collection.single?

      ids = targets.compact_map { |target| file_ref(target).presence.try { |id| Trees::Value.new(id) } }
      return ids.first? if attribute.collection.single?

      Trees::Value.new(ids)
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
