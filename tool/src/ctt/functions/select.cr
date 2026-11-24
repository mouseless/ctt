require "./function"

module Ctt::Functions
  struct Select < ReadingFunction
    NAME = "select"

    def arguments : Range(Int32, Int32)
      0..0
    end

    def check(call : Declarations::Value, checking : Checking) : Nil
      call.selectors.each { |selector| checking.selectors.check_selector(selector) }
    end

    def given(call : Syntax::Value, checking : Checking) : Given?
      endings = call.selectors.map { |selector| Ending.new(selector) }
      givens = endings.map(&.given(checking.selectors))
      values = givens.compact_map(&.values)
      node = givens.compact_map(&.node).first?
      shape = endings.all?(&.entries?) ? GivenShape::Entry : GivenShape::List

      Given.new(node, values.empty? ? nil : values.flatten.uniq, shape, givens.any?(&.either))
    end

    def evaluate(call : Syntax::Value, context : Context) : Result
      endings = call.selectors.map { |selector| Ending.new(selector) }
      return entries(endings, context) if endings.all?(&.entries?)

      values = [] of JSON::Any
      nodes = [] of Trees::Node
      endings.each(&.reach(context, values, nodes))

      Result.new(JSON::Any.new(values), nodes.uniq.sort_by!(&.index))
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
