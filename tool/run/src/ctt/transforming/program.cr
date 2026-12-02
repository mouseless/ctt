module Ctt::Transforming
  class Program
    DEFAULT_MAX_DEPTH = 1000

    alias Situation = {Int32, Trees::Attachment?, Int32, Int32, Hash(String, JSON::Any)}

    private class Walk
      getter path = Set(Situation).new
      getter reported = Set(Position | String).new
      property? stopped = false

      getter automaton : Automaton
      getter steps : Array(Declarations::Step)
      getter building : Array({Declarations::Step, Int32})
      getter implied : Array({Declarations::Step, Int32})
      getter configuring : Array({Declarations::Step, Int32})
      getter state : RunState
      getter hits : Array(Array(Trees::Node))
      getter renewable : Set(Position)
      getter max_depth : Int32

      def initialize(
        @automaton : Automaton,
        @steps : Array(Declarations::Step),
        @building : Array({Declarations::Step, Int32}),
        @implied : Array({Declarations::Step, Int32}),
        @configuring : Array({Declarations::Step, Int32}),
        @state : RunState,
        @hits : Array(Array(Trees::Node)),
        @renewable : Set(Position),
        @max_depth : Int32,
      )
      end
    end

    getter custom_attributes : Hash(String, Syntax::CustomAttribute)
    getter config : Hash(String, JSON::Any) do
      custom_attributes.transform_values { |custom| Syntax::Value.json(custom.values) }
    end

    def run(
      trees : Trees::TreeContainer,
      traced : Bool = false,
      max_depth : Int32 = DEFAULT_MAX_DEPTH,
    ) : Result
      source = trees.source
      before = source.copy if traced
      history = History.new(rules, traced)
      rules_hit = Rules::Hits.new
      source_index = source.index
      requests = Requests.new
      source_errors = execute(source_steps, source, source_index, history, requests, rules_hit)
      target_errors, stopped = build_target(trees, source_index, history, requests, rules_hit, max_depth)
      checks = RunChecks.new(
        trees,
        requests,
        source_errors + target_errors,
        rules_hit.misses,
        rules_hit.warnings,
        stopped,
      )

      Result.new(trees, history, checks, before.try { |copy| Replay.new(self, copy) }, custom_attributes)
    end

    private def build_target(
      trees : Trees::TreeContainer,
      source_index : NodeIndex,
      history : History,
      requests : Requests,
      rules_hit : Rules::Hits,
      max_depth : Int32,
    ) : {Array(Error), Bool}
      target = trees.target
      source_root = trees.source.root_node
      target.root_node.try(&.attachment = source_root.try { |root| Trees::Attachment.new(root) })
      target_index = target.index

      execute_by_node(
        target_steps,
        target,
        target_index,
        history,
        requests,
        rules_hit,
        source_root,
        source_index,
        max_depth,
      )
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
      max_depth : Int32,
    ) : {Array(Error), Bool}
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
      walk = Walk.new(automaton, steps, building, implied, configuring, state, hits, positions, max_depth)
      tree.root_node.try { |root| visit(root, nil, walk, -1, 0, {} of String => JSON::Any) }
      steps.each_with_index do |step, rank|
        reached = entries_reached(step, hits[rank])
        rules_hit.record(step, reached, tree.name)
        rules_hit.fit(step, reached)
      end

      tree.nodes.each(&.write_referenced_ids)

      {state.errors, walk.stopped?}
    end

    private def visit(
      node : Trees::Node,
      parent : Automaton::State?,
      walk : Walk,
      renewed_at : Int32,
      depth : Int32,
      inherited : Hash(String, JSON::Any),
    ) : Nil
      return stop(node, walk) if node.built? && depth > walk.max_depth

      entered = walk.automaton.enter(node, parent)
      floor = {renewed_at, node.built_rank}.max
      situation = situation(node, entered, floor, inherited) if node.built?
      return circle(node, walk) if situation && !walk.path.add?(situation)

      run_on(node, entered, walk, walk.building, floor)
      run_on(node, entered, walk, walk.implied, floor)
      build_required(node, walk.state)
      below = node.custom.empty? ? inherited : inherited.merge(node.custom)
      children = node.children
      unless children.empty?
        children.dup.each do |child|
          visit(child, entered, walk, floor, depth + 1, below) unless child.removed? || walk.stopped?
        end
      end
      run_on(node, entered, walk, walk.configuring, floor) unless walk.stopped?
      walk.path.delete(situation) if situation
    end

    private def situation(
      node : Trees::Node,
      entered : Automaton::State,
      floor : Int32,
      inherited : Hash(String, JSON::Any),
    ) : Situation
      {node.keyword_id, node.attachment, entered.id, floor, inherited}
    end

    private def circle(node : Trees::Node, walk : Walk) : Nil
      node.halted = true
      at = builder(node, walk)
      return unless walk.reported.add?(at)

      attribute = (node.attribute || "").naming.kebab
      walk.state.errors << CircularRulesError.new(at, attribute, node.node_type.keyword)
    end

    private def stop(node : Trees::Node, walk : Walk) : Nil
      walk.stopped = true
      walk.state.errors << MaxDepthReachedError.new(builder(node, walk), walk.max_depth)
    end

    private def builder(node : Trees::Node, walk : Walk) : Position | String
      rank = node.built_by
      return walk.steps[rank].declaration.position if rank >= 0

      owner = node.owner.not_nil!

      owner.node_type.attribute(node.attribute.not_nil!).not_nil!.required.not_nil!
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
        attachment = (mapped ? mapped.last? : node.attachment) || next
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
        next unless walk.automaton.matches?(entered, rank)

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
