require "./function"

module Ctt::Functions
  # `select(child.marked)`: the nodes under the rule's node, in tree order,
  # as `querySelectorAll` gives them.
  struct Select < NodeFunction
    NAME = "select"

    def calls : Enumerable(String)
      [] of String
    end

    def check(call : Syntax::Value, selectors : Transforming::SelectorChecker) : Nil
      call.selectors.each { |selector| selectors.check_selector(selector) }
    end

    def nodes(call : Syntax::Value, scope : Domain::Node, ampersand : Domain::Node) : Array(Domain::Node)
      call.selectors.flat_map do |selector|
        from = selector.compounds.any?(&.ampersand) ? ampersand : scope
        from.self_and_descendants[1..].select { |node| node.attached? && selector.matches?(node, from) }
      end.uniq!.sort_by!(&.index)
    end
  end
end
