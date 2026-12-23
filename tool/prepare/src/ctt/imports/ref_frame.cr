module Ctt::Imports
  class RefFrame
    alias Ref = {holder: Hash(String, Trees::Value), owner: String, key: String, values: Array(String), single: Bool}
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
      key = ref[:key]
      return node[key] = Trees::Value.new(kept.map { |id| Trees::Value.new(id) }) unless ref[:single]

      kept.first?.try { |id| return node[key] = Trees::Value.new(id) }

      node.delete(key)
    end

    @objects = {} of String => Hash(String, Trees::Value)
    @refs = [] of Ref

    def initialize(@framing : Framing, @schema : Schemas::Schema)
      walk(@framing.top, @framing.node_type, "")
    end

    def refs? : Bool
      !@refs.empty?
    end

    def rewrites(
      by_object : Hash(UInt64, Trees::Node),
      by_ref_id : Hash(String, Trees::Node),
      warnings : Array(Diagnostics::Diagnostic),
    ) : Array(Rewrite)
      frame = frame(by_object) || return [] of Rewrite
      @refs.compact_map do |ref|
        node = node(ref, frame, by_object, by_ref_id) || next
        kept = ref[:values].compact_map { |value| target(value, ref, frame, by_object, warnings) }

        {node: node, ref: ref, kept: kept}
      end
    end

    def place(
      node : Trees::Node,
      key : String,
      value : String?,
      by_object : Hash(UInt64, Trees::Node),
      by_ref_id : Hash(String, Trees::Node),
    ) : Position | String | Nil
      frame = frame(by_object) || return nil
      ref = @refs.find { |ref| ref[:key] == key && node(ref, frame, by_object, by_ref_id).same?(node) } || return nil

      place(ref, value)
    end

    private def place(ref : Ref, value : String?) : Position | String
      index = ref[:values].index(value) unless ref[:single]

      @framing.text.place(@framing.content, held_place(ref).within(index))
    end

    private def held_place(ref : Ref) : Trees::Place
      in_file = !ref[:holder].same?(@framing.top) || @framing.content.as_h?.same?(@framing.top)

      in_file ? Trees::Place.at(ref[:holder], ref[:key]) : Trees::Place.new
    end

    private def frame(by_object : Hash(UInt64, Trees::Node)) : String?
      holder = @framing.holder || return ""

      by_object[holder.object_id]?.try(&.ref_id)
    end

    private def node(
      ref : Ref, frame : String, by_object : Hash(UInt64, Trees::Node), by_ref_id : Hash(String, Trees::Node),
    ) : Trees::Node?
      owner = ref[:owner].empty? ? frame : Trees::Id.joined(frame, ref[:owner])

      by_object[ref[:holder].object_id]? || by_ref_id[owner]?
    end

    private def target(
      value : String,
      ref : Ref,
      frame : String,
      by_object : Hash(UInt64, Trees::Node),
      warnings : Array(Diagnostics::Diagnostic),
    ) : String?
      canonical = Trees::Id.canonical(value) || return value
      if object = @objects[canonical]?
        return by_object[object.object_id]?.try(&.ref_id) || Trees::Id.joined(frame, canonical)
      end
      return value unless Trees::Id.parts(canonical).any? { |part| Trees::Id.generated?(part) }

      warnings << CrossLinks::DanglingRefWarning.at(place(ref, value), ref[:key].naming.kebab, value)
      nil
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
          @objects[ref_id] = held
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
      @refs << {holder: object, owner: own, key: attribute.key, values: values, single: attribute.collection.single?}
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
