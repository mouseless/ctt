module Ctt::Functions
  struct Select
    def evaluate(call : Declarations::Value, context : Context) : Result
      if context.loaded && !call.selectors.all?(&.compounds.first.root?)
        return Result.new(error: UnrootedSelectError.new(call.position, context.holder || context.node))
      end

      endings = started(call, context).map { |selector| Ending.new(selector) }
      return entries(endings, context) if endings.all?(&.entries?)

      values = [] of Trees::Value
      nodes = [] of Trees::Node
      endings.each(&.reach(context, values, nodes))

      Result.new(values, nodes.uniq.sort_by!(&.index))
    end

    def attachments(call : Declarations::Value, context : Context) : Array(Trees::Attachment)
      placed = [] of {Trees::Attachment, Ending::Place}
      started(call, context).each do |selector|
        Ending.new(selector).each_attachment(context) { |found, place| placed << {found, place} }
      end

      placed.uniq(&.[0]).sort_by!(&.[1]).map(&.[0])
    end

    private def started(call : Declarations::Value, context : Context) : Array(Syntax::Selector)
      selectors = call.selectors.map(&.bound(context.copy_with(selecting: true)))
      return selectors unless context.on_value

      selectors.select(&.compounds.first.root?)
    end

    private def entries(endings : Array(Ending), context : Context) : Result
      pairs = [] of Entry
      nodes = [] of Trees::Node
      endings.each(&.reach_entries(context, pairs, nodes))
      nodes = nodes.uniq.sort_by!(&.index)
      keyed = pairs.to_h
      return Result.new(pairs.map(&.[1]), nodes) if keyed.size < pairs.size

      Result.new(keyed, nodes, entry: (pairs.first if pairs.size == 1))
    end
  end
end
