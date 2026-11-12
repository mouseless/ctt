require "./function"

module Bake::Functions
  # `select(child.marked)`: the nodes under the rule's node its selectors
  # match, in tree order, as `querySelectorAll` gives them.
  struct Select < NodeFunction
    NAME = "select"

    def calls : Enumerable(String)
      [] of String
    end

    # Its selectors, as a rule's.
    def check(call : Syntax::Value, selectors : Baking::SelectorChecker) : Nil
      call.selectors.each { |selector| selectors.check_selector(selector) }
    end

    def nodes(call : Syntax::Value, scope : Domain::Node) : Array(Domain::Node)
      scope.self_and_descendants[1..].select do |node|
        node.attached? && call.selectors.any?(&.matches?(node, scope))
      end
    end
  end
end
