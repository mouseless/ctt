module Ctt::Imports
  class RefFrame
    alias Item = {Hash(String, JSON::Any), Int32?, String?}
    alias Ref = {holder: Hash(String, JSON::Any), owner: String, key: String, values: Array(String), single: Bool}
    alias Rewrite = {node: Trees::Node, ref: Ref, kept: Array(String)}
    alias Framing = {JsonText, Hash(String, JSON::Any), Schemas::NodeType, Bool}

    def self.write(rewrite : Rewrite) : Nil
      node, ref, kept = rewrite[:node], rewrite[:ref], rewrite[:kept]
      key = ref[:key]
      return node.json[key] = JSON::Any.new(kept.map { |id| JSON::Any.new(id) }) unless ref[:single]

      kept.first?.try { |id| return node.json[key] = JSON::Any.new(id) }

      node.json.delete(key)
      node.link(key, [] of Trees::Node)
    end

    @objects = {} of String => Hash(String, JSON::Any)
    @refs = [] of Ref

    def initialize(
      @text : JsonText,
      @content : Hash(String, JSON::Any),
      node_type : Schemas::NodeType,
      @schema : Schemas::Schema,
      @placed : Bool,
    )
      walk(@content, node_type, "")
    end

    def refs? : Bool
      !@refs.empty?
    end

    def rewrites(
      by_object : Hash(UInt64, Trees::Node),
      by_ref_id : Hash(String, Trees::Node),
      warnings : Array(Diagnostics::Diagnostic),
    ) : Array(Rewrite)
      frame = @placed ? by_object[@content.object_id]?.try(&.ref_id) || return [] of Rewrite : ""
      @refs.compact_map do |ref|
        node = by_object[ref[:holder].object_id]? || by_ref_id[Trees::Id.joined(frame, ref[:owner])]? || next
        kept = ref[:values].compact_map { |value| target(value, ref[:key], frame, by_object, warnings) }

        {node: node, ref: ref, kept: kept}
      end
    end

    private def target(
      value : String,
      key : String,
      frame : String,
      by_object : Hash(UInt64, Trees::Node),
      warnings : Array(Diagnostics::Diagnostic),
    ) : String?
      canonical = Trees::Id.canonical(value) || return value
      if object = @objects[canonical]?
        return by_object[object.object_id]?.try(&.ref_id) || Trees::Id.joined(frame, canonical)
      end
      return value unless Trees::Id.parts(canonical).any? { |part| Trees::Id.generated?(part) }

      warnings << CrossLinks::DanglingRefWarning.at(@text.origin || @text.shown, key.naming.kebab, value)
      nil
    end

    private def walk(object : Hash(String, JSON::Any), node_type : Schemas::NodeType, own : String) : Nil
      given = given_ids(object, node_type)
      node_type.attributes.each_value do |attribute|
        value = object[attribute.key]? || next
        next refer(object, own, attribute, value) if attribute.attribute_type.ref?
        next unless attribute.attribute_type.node_type?

        child = @schema.node_type(attribute) || next
        items(value, attribute).each do |item, index, key|
          id = key || child.given_id(item) || generated(own, attribute.key, index, given)
          ref_id = Trees::Id.joined(own, Trees::Id.new(id).quoted)
          @objects[ref_id] = item
          walk(item, child, ref_id)
        end
      end
    end

    private def refer(
      object : Hash(String, JSON::Any),
      own : String,
      attribute : Attributes::Attribute,
      value : JSON::Any,
    ) : Nil
      values = value.as_a?.try(&.compact_map(&.as_s?)) || [value.as_s? || return]
      @refs << {holder: object, owner: own, key: attribute.key, values: values, single: attribute.collection.single?}
    end

    private def items(value : JSON::Any, attribute : Attributes::Attribute) : Array(Item)
      found = [] of Item
      if entries = value.as_h?
        return found << {entries, nil, nil} if attribute.collection.single?

        entries.each_with_index { |(key, entry), index| entry.as_h?.try { |item| found << {item, index, key} } }
      else
        value.as_a?.try &.each_with_index { |entry, index| entry.as_h?.try { |item| found << {item, index, nil} } }
      end

      found
    end

    private def given_ids(object : Hash(String, JSON::Any), node_type : Schemas::NodeType) : Set(Int32)
      node_type.attributes.each_value.select(&.attribute_type.node_type?).flat_map do |attribute|
        child = @schema.node_type(attribute) || next [] of Int32
        value = object[attribute.key]? || next [] of Int32
        items(value, attribute).compact_map { |item, _, key| (key || child.given_id(item)).try(&.naming.id) }
      end.to_set
    end

    private def generated(own : String, key : String, index : Int32?, given : Set(Int32)) : String
      place = "#{own}/#{key}"
      index.try { |at| place += "/#{at + Trees::Id::FIRST_NUMBER}" }

      Trees::Id.free(place) { |id| given.includes?(id.text.naming.id) }.text
    end
  end
end
