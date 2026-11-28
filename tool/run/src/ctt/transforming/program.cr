module Ctt::Transforming
  class Program
    def run(
      trees : Trees::TreeContainer,
      traced : Bool = false,
    ) : Result
      source = trees.source
      before = source.copy if traced
      history = History.new(rules, traced)
      rules_hit = Rules::Hits.new
      source_index = source.index
      requests = Requests.new
      source_errors = execute(source_steps, source, source_index, history, requests, rules_hit)
      target_errors = build_target(trees, source_index, history, requests, rules_hit)
      checks = RunChecks.new(trees, requests, source_errors + target_errors, rules_hit.misses, rules_hit.warnings)

      Result.new(trees, history, checks, before.try { |copy| Replay.new(self, copy) }, custom_attributes)
    end

    private def build_target(
      trees : Trees::TreeContainer,
      source_index : NodeIndex,
      history : History,
      requests : Requests,
      rules_hit : Rules::Hits,
    ) : Array(Error)
      target = trees.target
      source_root = trees.source.root_node
      target.root_node.try(&.attachment = source_root.try { |root| Trees::Attachment.new(root) })
      target_index = target.index

      execute_by_node(target_steps, target, target_index, history, requests, rules_hit, source_root, source_index)
    end

    private def execute_by_node(
      steps : Array(Declarations::Step),
      tree : Trees::Tree,
      index : NodeIndex,
      history : History,
      requests : Requests,
      rules_hit : Rules::Hits,
      read_root : Trees::Node?,
      read_index : NodeIndex,
    ) : Array(Error)
      state = RunState.new(
        tree,
        index,
        history,
        requests,
        [] of Error,
        Functions::Earlier.new,
        config,
        read_root,
        read_index,
      )
      steps.each_with_index do |step, rank|
        history.reach(step, rank)
        history.snapshot(step)
      end
      ranked = steps.each_with_index.to_a
      building, configuring = ranked.partition { |step, _| !step.phase.try(&.configure?) }
      hits = Array.new(steps.size) { [] of Trees::Node }
      automaton = Automaton.new(steps.map(&.rule))
      tree.root_node.try { |root| visit(root, nil, automaton, building, configuring, state, hits) }
      steps.each_with_index do |step, rank|
        reached = entries_reached(step, hits[rank])
        rules_hit.record(step, reached, tree.name)
        rules_hit.fit(step, reached)
      end

      tree.nodes.each(&.write_referenced_ids)

      state.errors
    end

    private def visit(
      node : Trees::Node,
      parent : Automaton::State?,
      automaton : Automaton,
      building : Array({Declarations::Step, Int32}),
      configuring : Array({Declarations::Step, Int32}),
      state : RunState,
      hits : Array(Array(Trees::Node)),
    ) : Nil
      entered = automaton.enter(node, parent)
      run_on(node, entered, automaton, building, state, hits)
      build_required(node, state)
      node.children.dup.each do |child|
        visit(child, entered, automaton, building, configuring, state, hits) unless child.removed?
      end
      run_on(node, entered, automaton, configuring, state, hits)
    end

    private def build_required(node : Trees::Node, state : RunState) : Nil
      node.node_type.attributes.each_value do |attribute|
        next unless attribute.required? && attribute.collection.single?
        next if node.child(attribute.key) || node.detached?(attribute.key)

        child_type = state.tree.schema.node_type(attribute) || next
        mapped = node.attachments(attribute.key)
        attachment = mapped ? mapped.last? : node.attachment
        state.tree.build(child_type, node, attribute.key, filled: true, attachment: attachment)
      end
    end

    private def run_on(
      node : Trees::Node,
      entered : Automaton::State,
      automaton : Automaton,
      steps : Array({Declarations::Step, Int32}),
      state : RunState,
      hits : Array(Array(Trees::Node)),
    ) : Nil
      steps.each do |step, rank|
        break if node.removed?
        next unless automaton.matches?(entered, step.rule, node)

        state.earlier.clear
        state.history.reach(step, rank)
        hits[rank] << node
        step.run(node, state)
      end
    end

    private def execute(
      steps : Array(Declarations::Step),
      tree : Trees::Tree,
      index : NodeIndex,
      history : History,
      requests : Requests,
      rules_hit : Rules::Hits? = nil,
      read_root : Trees::Node? = nil,
      read_index : NodeIndex? = nil,
    ) : Array(Error)
      errors = [] of Error
      state = RunState.new(
        tree,
        index,
        history,
        requests,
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
          rules_hit.record(step, reached, tree.name)
          rules_hit.fit(step, reached)
        end

        hits.each { |node| step.run(node, state) }
      end

      tree.nodes.each(&.write_referenced_ids)

      state.errors
    end

    private def entries_reached(step : Declarations::Step, hits : Array(Trees::Node)) : Array(Trees::Node)
      place = step.declaration.place || return hits
      return hits unless place.entries && place.key

      hits.select { |node| place.reaches?(node) }
    end
  end
end
