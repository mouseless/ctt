module Ctt::Transforming
  # The sheets, checked and sorted: run on a tree, it needs nothing else.
  class Program
    getter steps : Array(Step)
    getter rules : Array(TracedRule)
    getter warnings : Array(Diagnostics::Diagnostic)

    def initialize(@steps : Array(Step), @rules : Array(TracedRule), @warnings : Array(Diagnostics::Diagnostic))
    end

    # Each step sees what earlier ones did. The trace is recorded only when
    # asked, for inspect, which then keeps a copy of the tree as it was, to
    # replay for misses.
    def run(tree : Domain::Tree, traced : Bool = false) : Result
      before = tree.copy if traced
      trace = Trace.new(rules, traced)
      rules_hit = Hits.new
      requested, errors = execute(tree, trace, rules_hit)
      checks = RunChecks.new(tree, requested, errors, rules_hit.misses)

      Result.new(tree, trace, checks, before.try { |copy| Replay.new(self, copy) })
    end

    # The run again on `tree`, recording how changing rules found the
    # nodes at `indexes` when each ran.
    def replay(tree : Domain::Tree, indexes : Array(Int32)) : Trace
      trace = Trace.new(rules, false, indexes.compact_map { |index| tree.nodes[index]? })
      execute(tree, trace, Hits.new)

      trace
    end

    # What an `auto` asked for, and the rules' errors, for the run's checks;
    # `rules_hit` records which rules hit.
    private def execute(
      tree : Domain::Tree,
      trace : Trace,
      rules_hit : Hits,
    ) : {Hash({Domain::Node, String}, Position), Array(Error)}
      index = NodeIndex.new(tree.nodes)
      requested = {} of {Domain::Node, String} => Position
      state = RunState.new(tree, index, trace, requested, [] of Error, Functions::Earlier.new)
      running = nil
      steps.each_with_index do |step, rank|
        # A rule's steps at one order run back to back.
        rule = {step.rule.position, step.key}
        state.earlier.clear unless rule == running
        running = rule
        trace.reach(step, rank)
        trace.snapshot(step)
        # Every node is tested before any is written, so a rule never sees
        # its own writes.
        hits = index.candidates(step.rule).select { |node| step.rule.matches?(node) }
        rules_hit.record(step.rule, hits.any?)
        hits.each do |node|
          if step.action.child?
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
