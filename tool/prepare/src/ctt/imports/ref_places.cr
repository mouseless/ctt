module Ctt::Imports
  class RefPlaces
    @frames : Array(RefFrame)?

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
      frames.reverse_each { |frame| frame.place(node, attribute.key, value).try { |found| return found } }

      @fallback
    end

    private def frames : Array(RefFrame)
      @frames ||= begin
        by_ref_id = @tree.nodes.index_by(&.ref_id)
        frames = @built.empty? ? RefFrame.all(@framings, @schema) : @built

        frames.map(&.reading(@by_object, by_ref_id))
      end
    end
  end
end
