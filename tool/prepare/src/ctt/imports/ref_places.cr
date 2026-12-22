module Ctt::Imports
  class RefPlaces
    @frames : Array(RefFrame)?
    @by_ref_id : Hash(String, Trees::Node)?

    def initialize(
      @built : Array(RefFrame),
      @framings : Array(RefFrame::Framing),
      @schema : Schemas::Schema,
      by_object : Hash(UInt64, Trees::Node)?,
      @tree : Trees::Tree,
      @fallback : Position | String,
    )
      @by_object = by_object || {} of UInt64 => Trees::Node
    end

    def at(node : Trees::Node, attribute : Attributes::Attribute, value : String? = nil) : Position | String
      by_ref_id = @by_ref_id ||= @tree.nodes.index_by(&.ref_id)
      frames.reverse_each do |frame|
        frame.place(node, attribute.key, value, @by_object, by_ref_id).try { |found| return found }
      end

      @fallback
    end

    private def frames : Array(RefFrame)
      @frames ||= @built.empty? ? RefFrame.all(@framings, @schema) : @built
    end
  end
end
