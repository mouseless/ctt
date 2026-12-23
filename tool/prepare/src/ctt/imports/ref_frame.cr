module Ctt::Imports
  class RefFrame
    record Ref,
      holder : Hash(String, Trees::Value),
      owner : String,
      attribute : Attributes::Attribute,
      values : Array(String) do
      delegate key, to: attribute

      def single? : Bool
        attribute.collection.single?
      end
    end

    alias Rewrite = {node: Trees::Node, ref: Ref, kept: Array(String)}
    record Framing,
      text : JsonText,
      content : Trees::Value,
      top : Hash(String, Trees::Value),
      node_type : Schemas::NodeType,
      holder : Hash(String, Trees::Value)? = nil

    def self.all(framings : Array(Framing), schema : Schemas::Schema) : Array(RefFrame)
      framings.map { |framing| new(framing, schema) }
    end

    def self.write(rewrite : Rewrite) : Nil
      node, ref, kept = rewrite[:node], rewrite[:ref], rewrite[:kept]
      key = ref.key
      return node[key] = Trees::Value.new(kept.map { |id| Trees::Value.new(id) }) unless ref.single?

      kept.first?.try { |id| return node[key] = Trees::Value.new(id) }

      node.delete(key)
    end

    @objects = {} of String => {Hash(String, Trees::Value), Schemas::NodeType}
    @refs = [] of Ref
    @by_object = {} of UInt64 => Trees::Node
    @by_ref_id = {} of String => Trees::Node
    @frame : String?

    def initialize(@framing : Framing, @schema : Schemas::Schema)
      walk(@framing.top, @framing.node_type, "")
    end

    def refs? : Bool
      !@refs.empty?
    end

    def reading(@by_object : Hash(UInt64, Trees::Node), @by_ref_id : Hash(String, Trees::Node)) : RefFrame
      holder = @framing.holder
      @frame = holder ? by_object[holder.object_id]?.try(&.ref_id) : ""

      self
    end

    def rewrites(warnings : Array(Diagnostics::Diagnostic)) : Array(Rewrite)
      @refs.compact_map do |ref|
        node = node(ref) || next

        {node: node, ref: ref, kept: ref.values.compact_map { |value| target(value, ref, warnings) }}
      end
    end

    def place(node : Trees::Node, key : String, value : String?) : Position | String | Nil
      ref = @refs.find { |ref| ref.key == key && node(ref).same?(node) } || return nil
      ids = ref.values.map do |written|
        Trees::Id.canonical(written).try { |canonical| held_id(canonical, ref) } || written
      end

      place(ref, ids.index(value) || ids.index { |id| Trees::Id.canonical(id) == value })
    end

    private def place(ref : Ref, index : Int32?) : Position | String
      @framing.text.place(@framing.content, held_place(ref).within(ref.single? ? nil : index))
    end

    private def held_place(ref : Ref) : Trees::Place
      in_file = !ref.holder.same?(@framing.top) || @framing.content.as_h?.same?(@framing.top)

      in_file ? Trees::Place.at(ref.holder, ref.key) : Trees::Place.new
    end

    private def node(ref : Ref) : Trees::Node?
      frame = @frame || return nil

      @by_object[ref.holder.object_id]? ||
        @by_ref_id[ref.owner.empty? ? frame : Trees::Id.joined(frame, ref.owner)]?
    end

    private def target(value : String, ref : Ref, warnings : Array(Diagnostics::Diagnostic)) : String?
      canonical = Trees::Id.canonical(value) || return value
      held_id(canonical, ref).try { |id| return id }
      return value unless Trees::Id.parts(canonical).any? { |part| Trees::Id.generated?(part) }

      at = place(ref, ref.values.index(value))
      warnings << CrossLinks::DanglingRefWarning.at(at, ref.key.naming.kebab, value)
      nil
    end

    private def held_id(canonical : String, ref : Ref) : String?
      object, node_type = @objects[canonical]? || return nil
      return nil if @by_ref_id.has_key?(canonical) && !@schema.pointed(ref.attribute).includes?(node_type)

      @by_object[object.object_id]?.try(&.ref_id) || @frame.try { |frame| Trees::Id.joined(frame, canonical) }
    end

    private def walk(object : Hash(String, Trees::Value), node_type : Schemas::NodeType, own : String) : Nil
      given = given_ids(object, node_type)
      node_type.attributes.each_value do |attribute|
        value = object[attribute.key]? || next
        next refer(object, own, attribute, value) if attribute.attribute_type.ref?

        @schema.held_items(attribute, value).each do |item|
          child = item.node_type || next
          held = item.value.as_h
          id = item.key || child.given_id(held) || generated(own, attribute.key, item.index, given)
          ref_id = Trees::Id.joined(own, Trees::Id.new(id).quoted)
          @objects[ref_id] = {held, child}
          walk(held, child, ref_id)
        end
      end
    end

    private def refer(
      object : Hash(String, Trees::Value),
      own : String,
      attribute : Attributes::Attribute,
      value : Trees::Value,
    ) : Nil
      values = value.as_a?.try(&.compact_map(&.as_s?)) || [value.as_s? || return]
      @refs << Ref.new(object, own, attribute, values)
    end

    private def given_ids(object : Hash(String, Trees::Value), node_type : Schemas::NodeType) : Set(Int32)
      node_type.attributes.each_value.select { |attribute| @schema.held?(attribute) }.flat_map do |attribute|
        value = object[attribute.key]? || next [] of Int32
        @schema.held_items(attribute, value).compact_map do |item|
          child = item.node_type || next
          (item.key || child.given_id(item.value.as_h)).try(&.naming.id)
        end
      end.to_set
    end

    private def generated(own : String, key : String, index : Int32?, given : Set(Int32)) : String
      place = "#{own}/#{key}"
      index.try { |at| place += "/#{at + Trees::Id::FIRST_NUMBER}" }

      Trees::Id.free(place) { |id| given.includes?(id.text.naming.id) }.text
    end
  end
end
