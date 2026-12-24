module Ctt::Imports
  class RefFrames
    getter objects : Hash(UInt64, Trees::Node)?

    @frames : Array(RefFrame)?
    @read : Array(RefFrame)?
    @tree : Trees::Tree?

    def initialize(
      @framings : Array(RefFrame::Framing),
      @schema : Schemas::Schema,
      @fallback : Position | String,
      texts : Int32,
    )
      return if texts == 1 && @framings.all?(&.node_type.same?(@schema.root))

      @objects = {} of UInt64 => Trees::Node if frames.any?(&.refs?)
    end

    def link(tree : Trees::Tree, merge : Trees::Merge, warnings : Array(Diagnostics::Diagnostic)) : Nil
      @tree = tree
      merge.follow(@objects || return)
      rewrites = read.flat_map(&.rewrites(warnings))
      return if rewrites.all? { |rewrite| rewrite[:kept] == rewrite[:ref].values }

      rewrites.each { |rewrite| RefFrame.write(rewrite) }
      tree.relink
    end

    def at(node : Trees::Node, attribute : Attributes::Attribute, value : String? = nil) : Position | String
      read.reverse_each { |frame| frame.place(node, attribute.key, value).try { |found| return found } }

      @fallback
    end

    private def frames : Array(RefFrame)
      @frames ||= @framings.map { |framing| RefFrame.new(framing, @schema) }
    end

    private def read : Array(RefFrame)
      @read ||= begin
        by_ref_id = @tree.not_nil!.nodes.index_by(&.ref_id)

        frames.map(&.reading(@objects || {} of UInt64 => Trees::Node, by_ref_id))
      end
    end
  end
end
