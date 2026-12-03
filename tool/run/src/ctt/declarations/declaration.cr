module Ctt::Declarations
  abstract struct Declaration
    abstract def run(node : Trees::Node, state : Transforming::RunState) : Nil

    def paths(node : Trees::Node) : Array(Int32)
      rule.selectors.each_index.select { |at| rule.selectors[at].structural.matches?(node) }.to_a
    end
  end
end
