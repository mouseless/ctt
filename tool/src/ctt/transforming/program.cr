module Ctt::Transforming
  class Program
    getter steps : Array(Declarations::Step)
    getter rules : Array(HistoryRule)
    getter warnings : Array(Diagnostics::Diagnostic)

    getter customs : Hash(String, Syntax::CustomAttribute)
    getter config : Hash(String, JSON::Any)

    def initialize(
      @steps : Array(Declarations::Step), @rules : Array(HistoryRule), @warnings : Array(Diagnostics::Diagnostic),
      @customs = {} of String => Syntax::CustomAttribute,
    )
      @config = @customs.transform_values { |custom| Syntax::Value.json(custom.values) }
    end

    def run(
      trees : Trees::TreeContainer,
      traced : Bool = false,
    ) : Result
      tree = trees.source
      before = tree.copy if traced
      history = History.new(rules, traced)
      rules_hit = Rules::Hits.new
      requested, errors = execute(tree, history, rules_hit)
      checks = RunChecks.new(trees, requested, errors, rules_hit.misses, rules_hit.warnings)

      Result.new(trees, history, checks, before.try { |copy| Replay.new(self, copy) }, customs)
    end

    def replay(tree : Trees::Tree, indexes : Array(Int32)) : History
      history = History.new(rules, false, indexes.compact_map { |index| tree.nodes[index]? })
      execute(tree, history)

      history
    end

    private def execute(
      tree : Trees::Tree, history : History,
      rules_hit : Rules::Hits? = nil,
    ) : {Hash({Trees::Node, String}, Position), Array(Error)}
      index = NodeIndex.new(tree.nodes, tree.root_node)
      requested = {} of {Trees::Node, String} => Position
      state = RunState.new(tree, index, history, requested, [] of Error, Functions::Earlier.new, config)
      running = nil
      steps.each_with_index do |step, rank|
        rule = {step.rule.position, step.key}
        state.earlier.clear unless rule == running
        running = rule
        history.reach(step, rank)
        history.snapshot(step)
        hits = index.candidates(step.rule).select { |node| step.rule.matches?(node) }
        if rules_hit
          reached = entries_reached(step, hits)
          rules_hit.record(step, reached)
          rules_hit.fit(step, reached)
        end

        hits.each { |node| step.run(node, state) }
      end

      tree.nodes.each(&.write_referenced_ids)

      {state.requested, state.errors}
    end

    private def entries_reached(step : Declarations::Step, hits : Array(Trees::Node)) : Array(Trees::Node)
      place = step.declaration.place || return hits
      return hits unless place.entries && place.key

      hits.select { |node| place.reaches?(node) }
    end
  end
end
