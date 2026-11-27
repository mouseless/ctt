module Ctt::Transforming
  class Program
    getter source_steps : Array(Declarations::Step)
    getter target_steps : Array(Declarations::Step)
    getter rules : Array(HistoryRule)
    getter warnings : Array(Diagnostics::Diagnostic)

    getter custom_attributes : Hash(String, Syntax::CustomAttribute)
    getter config : Hash(String, JSON::Any)

    def initialize(
      @source_steps : Array(Declarations::Step),
      @rules : Array(HistoryRule),
      @warnings : Array(Diagnostics::Diagnostic),
      @custom_attributes = {} of String => Syntax::CustomAttribute,
      @target_steps = [] of Declarations::Step,
    )
      @config = @custom_attributes.transform_values { |custom| Syntax::Value.json(custom.values) }
    end

    def run(
      trees : Trees::TreeContainer,
      traced : Bool = false,
    ) : Result
      source = trees.source
      before = source.copy if traced
      history = History.new(rules, traced)
      rules_hit = Rules::Hits.new
      source_index = NodeIndex.new(source.nodes, source.root_node)
      source_requested, source_errors = execute(source_steps, source, source_index, history, rules_hit)
      target_requested, target_errors = build_target(trees, source_index, history, rules_hit)
      requested = source_requested.merge(target_requested)
      checks = RunChecks.new(trees, requested, source_errors + target_errors, rules_hit.misses, rules_hit.warnings)

      Result.new(trees, history, checks, before.try { |copy| Replay.new(self, copy) }, custom_attributes)
    end

    def replay(source : Trees::Tree, indexes : Array(Int32)) : History
      history = History.new(rules, false, indexes.compact_map { |index| source.nodes[index]? })
      execute(source_steps, source, NodeIndex.new(source.nodes, source.root_node), history)

      history
    end

    private def build_target(
      trees : Trees::TreeContainer, source_index : NodeIndex, history : History, rules_hit : Rules::Hits,
    ) : {Hash({Trees::Node, String}, Position), Array(Error)}
      target = trees.target
      source_root = trees.source.root_node
      target.root_node.try(&.attached_source = source_root)
      target_index = NodeIndex.new(target.nodes, target.root_node)

      execute(target_steps, target, target_index, history, rules_hit, source_root, source_index)
    end

    private def execute(
      steps : Array(Declarations::Step), tree : Trees::Tree, index : NodeIndex, history : History,
      rules_hit : Rules::Hits? = nil,
      read_root : Trees::Node? = nil,
      read_index : NodeIndex? = nil,
    ) : {Hash({Trees::Node, String}, Position), Array(Error)}
      requested = {} of {Trees::Node, String} => Position
      errors = [] of Error
      state = RunState.new(
        tree,
        index,
        history,
        requested,
        errors,
        Functions::Earlier.new,
        config,
        read_root,
        read_index,
      )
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
