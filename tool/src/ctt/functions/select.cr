require "./function"

module Ctt::Functions
  # `select(child.marked)`: the nodes under the rule's node, in tree order,
  # as `querySelectorAll` gives them.
  struct Select < NodeFunction
    NAME          = "select"
    GIVING_VALUES = "select() giving values"

    # Its selectors aren't arguments.
    def arguments : Range(Int32, Int32)
      0..0
    end

    def calls : Enumerable(String)
      [] of String
    end

    def check(call : Syntax::Value, selectors : Transforming::SelectorChecker) : Nil
      call.selectors.each do |selector|
        selectors.check_selector(selector)
        raise Diagnostics::NotSupportedError.new(call.position, GIVING_VALUES) if selectors.gives_values?(selector)
      end
    end

    def nodes(call : Syntax::Value, scope : Domain::Node, ampersand : Domain::Node) : Array(Domain::Node)
      call.selectors.flat_map do |selector|
        from = selector.compounds.any?(&.ampersand) ? ampersand : scope
        found = [] of Domain::Node
        from.each_descendant { |node| found << node if node.attached? && selector.matches?(node, from) }

        found
      end.uniq!.sort_by!(&.index)
    end
  end
end
