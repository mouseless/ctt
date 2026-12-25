module Ctt::Imports
  class RefFrames
    getter objects : Hash(UInt64, Trees::Node)?

    @frames : Array(RefFrame)?
    @read : Array(RefFrame)?
    @root : Trees::Node?

    def initialize(
      @framings : Array(RefFrame::Framing),
      @schema : Schemas::Schema,
      @fallback : Position | String,
      texts : Int32,
    )
      return if texts == 1 && @framings.all?(&.rooted?(@schema))

      @objects = {} of UInt64 => Trees::Node if frames.any?(&.refs?)
    end

    def link(root : Trees::Node, merge : Trees::Merge, warnings : Array(Diagnostics::Diagnostic)) : Nil
      @root = root
      merge.follow(@objects || return)
      read.each(&.rewrite(warnings))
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
        by_ref_id = Trees::RefIndex(Trees::Node).new(@root.not_nil!)

        frames.map(&.reading(@objects || {} of UInt64 => Trees::Node, by_ref_id))
      end
    end
  end
end
