module Ctt::Transforming
  class Program
    private record Walk,
      automaton : Automaton,
      building : Array({Declarations::Step, Int32}),
      implied : Array({Declarations::Step, Int32}),
      configuring : Array({Declarations::Step, Int32}),
      state : RunState,
      hits : Array(Array(Trees::Node)),
      renewable : Set(Position)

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
      positions = target_rule_positions
      implied, building = building.partition { |step, _| !read_root.nil? && implied?(step, positions) }
      hits = Array.new(steps.size) { [] of Trees::Node }
      automaton = Automaton.new(steps.map(&.rule))
      walk = Walk.new(automaton, building, implied, configuring, state, hits, positions)
      tree.root_node.try { |root| visit(root, nil, walk, -1) }
      steps.each_with_index do |step, rank|
        reached = entries_reached(step, hits[rank])
        rules_hit.record(step, reached, tree.name)
        rules_hit.fit(step, reached)
      end

      tree.nodes.each(&.write_referenced_ids)

      state.errors
    end

    private def visit(node : Trees::Node, parent : Automaton::State?, walk : Walk, renewed_at : Int32) : Nil
      entered = walk.automaton.enter(node, parent)
      floor = {renewed_at, node.built_rank}.max
      run_on(node, entered, walk, walk.building, floor)
      run_on(node, entered, walk, walk.implied, floor)
      build_required(node, walk.state)
      node.children.dup.each do |child|
        visit(child, entered, walk, floor) unless child.removed?
      end
      run_on(node, entered, walk, walk.configuring, floor)
    end

    private def implied?(step : Declarations::Step, positions : Set(Position)) : Bool
      step.is_a?(Extensions::ChildNodeStep) && !positions.includes?(step.rule.position)
    end

    private def target_rule_positions : Set(Position)
      rules.select(&.kind.target?).map(&.rule.position).to_set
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
      walk : Walk,
      steps : Array({Declarations::Step, Int32}),
      floor : Int32,
    ) : Nil
      state = walk.state
      steps.each do |step, rank|
        break if node.removed?
        next unless walk.automaton.matches?(entered, step.rule, node)

        walk.hits[rank] << node
        next if rank < floor && walk.renewable.includes?(step.rule.position)

        state.earlier.clear
        state.history.reach(step, rank)
        state.tree.building_rank = rank
        step.run(node, state)
        state.tree.building_rank = -1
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
        hits = Selectors::Search.new(index).hits(step.rule)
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
      return hits unless place.kept || place.entries && place.key

      hits.select { |node| place.reaches?(node) }
    end
  end
end
