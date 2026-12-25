module Ctt::Imports
  class RefFrame
    record Ref, holder : FramedObject, attribute : Attributes::Attribute, value : Trees::Value do
      delegate key, to: attribute

      def values : Array(String)
        value.as_a?.try(&.compact_map(&.as_s?)) || [value.as_s?].compact
      end

      def single? : Bool
        attribute.collection.single?
      end
    end

    record Framing,
      text : JsonText,
      content : Trees::Value,
      top : Hash(String, Trees::Value),
      node_type : Schemas::NodeType,
      landing : Landing? = nil do
      def rooted?(schema : Schemas::Schema) : Bool
        node_type.same?(schema.root)
      end
    end

    @refs = [] of Ref
    @by_object = {} of UInt64 => Trees::Node
    @by_ref_id : Trees::RefIndex(Trees::Node)?
    @frame : String?

    def initialize(@framing : Framing, @schema : Schemas::Schema)
      top = FramedObject.new(@framing.node_type, @framing.top)
      @framed = Trees::RefIndex(FramedObject).new(top)
      walk(top)
    end

    def refs? : Bool
      !@refs.empty?
    end

    def reading(@by_object : Hash(UInt64, Trees::Node), @by_ref_id : Trees::RefIndex(Trees::Node)) : RefFrame
      @frame = @framing.rooted?(@schema) ? "" : by_object[@framing.top.object_id]?.try(&.ref_id)

      self
    end

    def rewrite(warnings : Array(Diagnostics::Diagnostic)) : Nil
      @refs.each do |ref|
        values = ref.values
        next if @framing.rooted?(@schema) && values.none? { |value| Trees::Id.generated_part?(value) }

        node = node(ref) || next
        kept = values.compact_map { |value| target(value, ref, warnings) }
        write(node, ref, kept) unless kept == values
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
      held = Trees::Place.at(ref.holder.object, ref.key).within(ref.single? ? nil : index)

      @framing.text.place(@framing.content, @framing.landing.try(&.in_file(held)) || held)
    end

    private def node(ref : Ref) : Trees::Node?
      frame = @frame || return nil

      @by_object[ref.holder.object.object_id]? || named(joined(frame, ref.holder.ref_id))
    end

    private def named(ref_id : String) : Trees::Node?
      @by_ref_id.try(&.[ref_id]?)
    end

    private def joined(frame : String, own : String) : String
      own.empty? ? frame : Trees::Id.joined(frame, own)
    end

    private def write(node : Trees::Node, ref : Ref, kept : Array(String)) : Nil
      key = ref.key
      return node[key] = Trees::Value.new(kept.map { |id| Trees::Value.new(id) }) unless ref.single?

      kept.first?.try { |id| return node[key] = Trees::Value.new(id) }

      node.delete(key)
    end

    private def target(value : String, ref : Ref, warnings : Array(Diagnostics::Diagnostic)) : String?
      canonical = Trees::Id.canonical(value) || return value
      held_id(canonical, ref).try { |id| return id }
      return value unless Trees::Id.generated_part?(canonical)

      at = place(ref, ref.values.index(value))
      warnings << CrossLinks::DanglingRefWarning.at(at, ref.key.naming.kebab, value)
      nil
    end

    private def held_id(canonical : String, ref : Ref) : String?
      framed = @framed[canonical]? || return nil
      return nil if !@schema.pointed(ref.attribute).includes?(framed.node_type) && named(canonical)

      @by_object[framed.object.object_id]?.try(&.ref_id) || @frame.try { |frame| Trees::Id.joined(frame, canonical) }
    end

    private def walk(framed : FramedObject) : Nil
      framed.object.each do |attribute_key, value|
        next if value.none?

        attribute = framed.node_type.attribute(attribute_key) || next
        next @refs << Ref.new(framed, attribute, value) if attribute.attribute_type.ref?

        @schema.each_held(attribute, value) do |item|
          item.node_type.try { |child| walk(framed.hold(child, item, attribute_key)) }
        end
      end
    end
  end
end
