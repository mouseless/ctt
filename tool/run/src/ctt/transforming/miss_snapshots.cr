module Ctt::Transforming
  class MissSnapshots
    alias PlacedRule = {Position, Syntax::ContentPlace?}

    def initialize(@watched : Array(Trees::Node), rules : Array(HistoryRule))
      @changing = rules.select(&.changing).map { |traced| placed(traced.rule) }.to_set.as(Set(PlacedRule))
      @taken = Set(PlacedRule).new
      @misses = {} of {PlacedRule, Int32} => Array({Int32, Selectors::Miss})
    end

    def take(declaration : Declarations::Declaration, state : RunState) : Nil
      rule = declaration.rule
      at = placed(rule)
      return if @watched.empty? || !(@changing.includes?(at) || rule.computed?) || !@taken.add?(at)

      @watched.each { |node| @misses[{at, node.index}] = rule.misses(node, state.context(declaration, node)) }
    end

    def misses(rule : Syntax::Rule, node : Trees::Node) : Array({Int32, Selectors::Miss})?
      @misses[{placed(rule), node.index}]?
    end

    private def placed(rule : Syntax::Rule) : PlacedRule
      {rule.position, rule.place}
    end
  end
end
