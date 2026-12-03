module Ctt::Transforming
  class MissSnapshots
    def initialize(@watched : Array(Trees::Node), rules : Array(HistoryRule))
      @changing = rules.select(&.changing).map(&.rule.position).to_set.as(Set(Position))
      @taken = Set(Position).new
      @misses = {} of {Position, Int32} => Array({Int32, Selectors::Miss})
    end

    def take(declaration : Declarations::Declaration, state : RunState) : Nil
      rule = declaration.rule
      at = rule.position
      return if @watched.empty? || !(@changing.includes?(at) || rule.computed?) || !@taken.add?(at)

      @watched.each { |node| @misses[{at, node.index}] = rule.misses(node, state.context(declaration, node)) }
    end

    def misses(rule : Syntax::Rule, node : Trees::Node) : Array({Int32, Selectors::Miss})?
      @misses[{rule.position, node.index}]?
    end
  end
end
