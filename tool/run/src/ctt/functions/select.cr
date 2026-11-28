module Ctt::Functions
  struct Select
    def evaluate(call : Declarations::Value, context : Context) : Result
      endings = call.selectors.map { |selector| Ending.new(selector) }
      return entries(endings, context) if endings.all?(&.entries?)

      values = [] of JSON::Any
      nodes = [] of Trees::Node
      endings.each(&.reach(context, values, nodes))

      Result.new(JSON::Any.new(values), nodes.uniq.sort_by!(&.index))
    end

    def attachments(call : Declarations::Value, context : Context) : Array(Trees::Attachment)
      attachments = [] of Trees::Attachment
      call.selectors.each { |selector| Ending.new(selector).each_attachment(context) { |found| attachments << found } }

      attachments.uniq
    end

    private def entries(endings : Array(Ending), context : Context) : Result
      pairs = [] of Entry
      nodes = [] of Trees::Node
      endings.each(&.reach_entries(context, pairs, nodes))
      nodes = nodes.uniq.sort_by!(&.index)
      keyed = pairs.to_h
      return Result.new(JSON::Any.new(pairs.map(&.[1])), nodes) if keyed.size < pairs.size

      Result.new(JSON::Any.new(keyed), nodes, entry: (pairs.first if pairs.size == 1))
    end
  end
end
