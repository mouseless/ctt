require "./function"

module Ctt::Functions
  struct Select < ReadingFunction
    NAME = "select"

    def arguments : Range(Int32, Int32)
      0..0
    end

    def calls : Enumerable(String)
      [] of String
    end

    def check(call : Syntax::Value, checking : Checking) : Nil
      call.selectors.each { |selector| checking.selectors.check_selector(selector) }
    end

    def given(call : Syntax::Value, checking : Checking) : Given?
      givens = call.selectors.map { |selector| Ending.new(selector).given(checking.selectors) }
      values = givens.compact_map(&.values)
      node = givens.compact_map(&.node).first?

      Given.new(node, values.empty? ? nil : values.flatten.uniq, GivenShape::List, givens.any?(&.either))
    end

    def evaluate(call : Syntax::Value, context : Context) : Result
      values = [] of JSON::Any
      nodes = [] of Domain::Node
      call.selectors.each { |selector| Ending.new(selector).reach(context, values, nodes) }

      Result.new(JSON::Any.new(values), nodes.uniq.sort_by!(&.index))
    end
  end
end
