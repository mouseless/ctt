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
          reached = entries_reached(step, hits)
          rules_hit.record(step, reached)
          rules_hit.fit(step, reached)
        end

        hits.each { |node| apply(step, node, state) }
      end

      tree.nodes.each(&.write_referenced_ids)

      {state.requested, state.errors}
    end

    private def apply(step : Step, node : Domain::Node, state : RunState) : Nil
      case step.action
      in .custom?                    then CustomProperties.run(step, node, state)
      in .child?                     then ChildNodes.run(step, node, state)
      in .ref?                       then Refs.run(step, node, state)
      in .field?, .mark?, .function? then edit_field(step, node, state)
      end
    end

    private def edit_field(step : Step, node : Domain::Node, state : RunState) : Nil
      was = node.given_id_key
      Fields.run(step, node, state)
      state.index.rename(node, was) if node.given_id_key != was
    end

    private def entries_reached(step : Step, hits : Array(Domain::Node)) : Array(Domain::Node)
      place = step.declaration.place || return hits
      key = place.key
      return hits unless place.entries && key

      hits.select do |node|
        field = node.node_type.field(place.attribute) || next false
        node.json[field]?.try(&.as_h?).try(&.keys.any? { |found| key.key?(found) }) || false
      end
    end
  end
end
