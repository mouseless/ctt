module Ctt::Imports
  class FramedObject
    @given : Set(Int32)?

    getter node_type : Schemas::NodeType
    getter object : Hash(String, Trees::Value)
    getter children = [] of FramedObject
    getter id : Trees::Id { Trees::Id.new(given_id || return generated) }
    getter ref_id : String { owner.try { |held| Trees::Id.joined(held.ref_id, id.quoted) } || "" }

    protected getter owner : FramedObject?

    def initialize(
      @node_type : Schemas::NodeType,
      @object : Hash(String, Trees::Value),
      @owner : FramedObject? = nil,
      @attribute_key : String = "",
      @key : String? = nil,
      @item : Int32? = nil,
    )
    end

    def hold(node_type : Schemas::NodeType, item : Schemas::HeldItem, attribute_key : String) : FramedObject
      number = item.index.try(&.+ Trees::Id::FIRST_NUMBER)
      child = FramedObject.new(node_type, item.value.as_h, self, attribute_key, item.key, number)
      children << child

      child
    end

    protected def given_id : String?
      @key || node_type.given_id(object)
    end

    protected def given : Set(Int32)
      @given ||= children.compact_map(&.given_id.try(&.naming.id)).to_set
    end

    private def generated : Trees::Id
      Trees::Id.placed(owner.try(&.ref_id), @attribute_key, @item) do |id|
        owner.try(&.given.includes?(id.text.naming.id)) || false
      end
    end
  end
end
