module Ctt::Transforming
  class Program
    getter steps : Array(Step)
    getter rules : Array(TracedRule)
    getter warnings : Array(Diagnostics::Diagnostic)

    getter customs : Hash(String, Syntax::CustomSetting)
    getter config : Hash(String, JSON::Any)

    def initialize(
      @steps : Array(Step),
      @rules : Array(TracedRule),
      @warnings : Array(Diagnostics::Diagnostic),
      @customs = {} of String => Syntax::CustomSetting,
    )
      @config = @customs.transform_values { |custom| CustomProperties.json(custom.values) }
    end

    def run(tree : Domain::Tree, traced : Bool = false) : Result
      before = tree.copy if traced
      trace = Trace.new(rules, traced)
      rules_hit = Hits.new
      requested, errors = execute(tree, trace, rules_hit)
      checks = RunChecks.new(tree, requested, errors, rules_hit.misses, rules_hit.warnings)

      Result.new(tree, trace, checks, before.try { |copy| Replay.new(self, copy) }, customs)
    end

    def replay(tree : Domain::Tree, indexes : Array(Int32)) : Trace
      trace = Trace.new(rules, false, indexes.compact_map { |index| tree.nodes[index]? })
      execute(tree, trace)

      trace
    end

    private def execute(
      tree : Domain::Tree,
      trace : Trace,
      rules_hit : Hits? = nil,
    ) : {Hash({Domain::Node, String}, Position), Array(Error)}
      index = NodeIndex.new(tree.nodes, tree.root_node)
      requested = {} of {Domain::Node, String} => Position
      state = RunState.new(tree, index, trace, requested, [] of Error, Functions::Earlier.new, config)
      running = nil
      steps.each_with_index do |step, rank|
        rule = {step.rule.position, step.key}
        state.earlier.clear unless rule == running
        running = rule
        trace.reach(step, rank)
        trace.snapshot(step)
        hits = index.candidates(step.rule).select { |node| step.rule.matches?(node) }
        if rules_hit
          rules_hit.record(step, hits)
          rules_hit.fit(step, hits)
        end

        hits.each do |node|
          if step.action.custom?
            CustomProperties.run(step, node, state)
          elsif step.action.child?
            ChildNodes.run(step, node, state)
          elsif step.action.ref?
            Refs.run(step, node, state)
          else
            was = node.given_id_key
            Fields.run(step, node, state)
            index.rename(node, was) if node.given_id_key != was
          end
        end
      end

      tree.nodes.each(&.write_referenced_ids)

      {state.requested, state.errors}
    end
  end
end
