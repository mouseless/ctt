module Ctt::Transforming
  class Program
    DEFAULT_MAX_DEPTH = 1000

    alias Situation = {Int32, Trees::Attachment?, Int32, Int32, Hash(String, Trees::Value)}
    alias Ranked = Array({Declarations::Declaration, Int32})

    private class Walk
      @matching = Hash(Ranked, Hash(Int32, Ranked)).new.compare_by_identity

      getter path = Set(Situation).new
      getter reported = Set(Position | String).new
      property? stopped = false
      getter reached : Array(Set(Trees::Node)) { Array.new(declarations.size) { Set(Trees::Node).new } }

      getter automaton : Automaton
      getter declarations : Array(Declarations::Declaration)
      getter setting : Array({Declarations::Declaration, Int32})
      getter mapping : Array({Declarations::Declaration, Int32})
      getter building : Array({Declarations::Declaration, Int32})
      getter implied : Array({Declarations::Declaration, Int32})
      getter configuring : Array({Declarations::Declaration, Int32})
      getter state : RunState
      getter hits : Array(Array(Trees::Node))
      getter renewable : Set(Position)
      getter max_depth : Int32

      def initialize(
        @automaton : Automaton,
        @declarations : Array(Declarations::Declaration),
        @setting : Array({Declarations::Declaration, Int32}),
        @mapping : Array({Declarations::Declaration, Int32}),
        @building : Array({Declarations::Declaration, Int32}),
        @implied : Array({Declarations::Declaration, Int32}),
        @configuring : Array({Declarations::Declaration, Int32}),
        @state : RunState,
        @hits : Array(Array(Trees::Node)),
        @renewable : Set(Position),
        @max_depth : Int32,
      )
      end

      def matching(entered : Automaton::State, declarations : Ranked) : Ranked
        by_state = @matching[declarations] ||= {} of Int32 => Ranked

        by_state[entered.id] ||= declarations.select { |_, rank| automaton.matches?(entered, rank) }
      end
    end

    getter custom_attributes : Hash(String, Syntax::CustomAttribute)
    getter config : Hash(String, Trees::Value) do
      custom_attributes.transform_values { |custom| Syntax::Value.combined(custom.values) }
    end

    def run(
      trees : Trees::TreeContainer,
      traced : Bool = false,
      max_depth : Int32 = DEFAULT_MAX_DEPTH,
      exports : Array(Exports::Export) = [] of Exports::Export,
    ) : Result
      source = trees.source
      before = source.copy if traced
      history = History.new(rules, traced)
      rules_hit = Rules::Hits.new
      source_index = source.index
      requests = Requests.new
      missing = Functions::MissingItems.new
      source_errors = execute(
        source_declarations,
        source,
        source_index,
        history,
        requests,
        rules_hit,
        missing: missing,
        error_rules: source_error_rules,
      )
      target_errors, stopped = build_target(trees, source_index, history, requests, rules_hit, max_depth, missing)
      checks = RunChecks.new(
        trees,
        requests,
        source_errors + target_errors,
        rules_hit.misses,
        rules_hit.warnings + missing.warnings,
        stopped,
        sheets,
      )

      replay = before.try { |copy| Replay.new(self, copy) }

      Result.new(trees, history, checks, replay, custom_attributes, config, exports)
    end

    private def build_target(
      trees : Trees::TreeContainer,
      source_index : NodeIndex,
      history : History,
      requests : Requests,
      rules_hit : Rules::Hits,
      max_depth : Int32,
      missing : Functions::MissingItems,
    ) : {Array(Error), Bool}
      target = trees.target
      source_root = trees.source.root_node
      target.root_node.try(&.attachment = source_root.try { |root| Trees::Attachment.new(root) })
      target_index = target.index

      Selectors::HasSelector.frozen(source_index) do
        execute_by_node(
          target_declarations,
          target,
          target_index,
          history,
          requests,
          rules_hit,
          source_root,
          source_index,
          max_depth,
          missing,
        )
      end
    end

    private def execute_by_node(
      declarations : Array(Declarations::Declaration),
      tree : Trees::Tree,
      index : NodeIndex,
      history : History,
      requests : Requests,
      rules_hit : Rules::Hits,
      read_root : Trees::Node?,
      read_index : NodeIndex,
      max_depth : Int32,
      missing : Functions::MissingItems,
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
        missing,
      )
      declarations.each_with_index do |declaration, rank|
        history.reach(declaration, rank)
        history.snapshot(declaration, state)
      end
      ranked = declarations.each_with_index.to_a
      building, configuring = ranked.partition { |declaration, _| !declaration.phase.try(&.configure?) }
      positions = target_rule_positions
      implied, building = building.partition { |declaration, _| !read_root.nil? && declaration.implied?(positions) }
      hits = Array.new(declarations.size) { [] of Trees::Node }
      automaton = Automaton.new(declarations.map(&.rule))
      setting, building = building.partition { |declaration, _| declaration.sets_custom? }
      mapping, building = building.partition { |declaration, _| declaration.maps? }
      walk = Walk.new(
        automaton,
        declarations,
        setting,
        mapping,
        building,
        implied,
        configuring,
        state,
        hits,
        positions,
        max_depth,
      )
      tree.root_node.try { |root| visit(root, nil, walk, -1, 0, {} of String => Trees::Value) }
      declarations.each_with_index do |declaration, rank|
        reached = entries_reached(declaration, hits[rank], state, rank, walk.reached[rank])
        rules_hit.record(declaration, reached, tree.name)
        rules_hit.fit(declaration, reached)
      end

      tree.nodes.each(&.write_referenced_ids)
      declared_errors(target_error_rules, state)

      {state.errors, walk.stopped?}
    end

    private def visit(
      node : Trees::Node,
      parent : Automaton::State?,
      walk : Walk,
      renewed_at : Int32,
      depth : Int32,
      inherited : Hash(String, Trees::Value),
    ) : Nil
      return stop(node, walk) if node.built? && depth > walk.max_depth

      entered = walk.automaton.enter(node, parent)
      floor = {renewed_at, node.built_rank}.max
      situation = situation(node, entered, floor, inherited) if node.built?
      return circle(node, walk) if situation && !walk.path.add?(situation)

      run_on(node, entered, walk, walk.setting, floor)
      run_on(node, entered, walk, walk.mapping, floor)
      run_on(node, entered, walk, walk.building, floor)
      run_on(node, entered, walk, walk.implied, floor)
      build_required(node, walk.state)
      node.in_attachment_order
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
      inherited : Hash(String, Trees::Value),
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
      return walk.declarations[rank].syntax.position if rank >= 0

      owner = node.owner.not_nil!

      owner.node_type.attribute(node.attribute.not_nil!).not_nil!.required.not_nil!
    end

    private def target_rule_positions : Set(Position)
      rules.select(&.kind.target?).map(&.rule.position).to_set
    end

    private def build_required(node : Trees::Node, state : RunState) : Nil
      node.node_type.attributes.each_value do |attribute|
        next unless attribute.required? && attribute.collection.single? && attribute.union.nil?
        next if node.child(attribute.key) || node.detached?(attribute.key)

        children = state.tree.schema.held_types(attribute)
        next unless children.size == 1

        child_type = children.first
        mapped = node.attachments(attribute.key)
        attachment = (mapped ? mapped.last? : node.attachment) || next
        state.tree.build(child_type, node, attribute.key, filled: true, attachment: attachment)
      end
    end

    private def run_on(
      node : Trees::Node,
      entered : Automaton::State,
      walk : Walk,
      declarations : Array({Declarations::Declaration, Int32}),
      floor : Int32,
    ) : Nil
      state = walk.state
      walk.matching(entered, declarations).each do |declaration, rank|
        break if node.removed?
        next unless operands_hold?(declaration, node, state, rank)

        walk.hits[rank] << node
        next if rank < floor && walk.renewable.includes?(declaration.rule.position)

        state.earlier.clear
        state.history.reach(declaration, rank)
        state.tree.building_rank = rank
        walk.reached[rank] << node if filters?(declaration) && reaches?(declaration, node, state, rank)
        declaration.run(node, state)
        state.missing.settle(declaration, node)
        state.tree.building_rank = -1
      end
    end

    private def operands_hold?(
      declaration : Declarations::Declaration,
      node : Trees::Node,
      state : RunState,
      rank : Int32? = nil,
    ) : Bool
      return true unless declaration.rule.computed?

      context = state.context(declaration, node)
      declaration.rule.matches?(node, rank ? context.copy_with(rank: rank) : context)
    end

    private def execute(
      declarations : Array(Declarations::Declaration),
      tree : Trees::Tree,
      index : NodeIndex,
      history : History,
      requests : Requests,
      rules_hit : Rules::Hits? = nil,
      read_root : Trees::Node? = nil,
      read_index : NodeIndex? = nil,
      missing : Functions::MissingItems = Functions::MissingItems.new,
      error_rules : Array(Syntax::Rule) = [] of Syntax::Rule,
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
        missing,
      )
      running = nil
      tested = [] of Array(Trees::Node)
      declarations.each_with_index do |declaration, rank|
        rule = rule_of(declaration)
        unless rule == running
          state.earlier.clear
          tested = running_hits(declarations, rank, index, state)
        end
        running = rule
        history.reach(declaration, rank)
        history.snapshot(declaration, state)
        hits = tested.shift.reject(&.removed?)
        if rules_hit
          reached = entries_reached(declaration, hits, state, rank)
          rules_hit.record(declaration, reached, tree.name)
          rules_hit.fit(declaration, reached)
        end

        hits.each do |node|
          declaration.run(node, state)
          state.missing.settle(declaration, node)
        end
      end

      tree.nodes.each(&.write_referenced_ids)
      declared_errors(error_rules, state)

      state.errors
    end

    private def declared_errors(rules : Array(Syntax::Rule), state : RunState) : Nil
      failed = rules.flat_map do |rule|
        nodes = hits(rule, state.index) { |node| rule.matches?(node, state.context(rule, node)) }
        nodes = nodes.reject { |node| node.removed? || !rule.keeps?(node, state.context(rule, node)) }
        nodes.map { |node| {rule.error.not_nil!, node} }
      end

      failed.uniq.each { |error, node| state.errors << DeclaredError.new(error.position, node, error.message) }
    end

    private def running_hits(
      declarations : Array(Declarations::Declaration),
      first : Int32,
      index : NodeIndex,
      state : RunState,
    ) : Array(Array(Trees::Node))
      rule = rule_of(declarations[first])
      hits = [] of Array(Trees::Node)
      (first...declarations.size).each do |at|
        declaration = declarations[at]
        break unless rule_of(declaration) == rule

        hits << rule_hits(declaration, index, state)
      end

      hits
    end

    private def rule_of(declaration : Declarations::Declaration) : {Position, Int64}
      {declaration.rule.position, declaration.key}
    end

    private def rule_hits(
      declaration : Declarations::Declaration,
      index : NodeIndex,
      state : RunState,
    ) : Array(Trees::Node)
      hits(declaration.rule, index) { |node| operands_hold?(declaration, node, state) }
    end

    private def hits(rule : Syntax::Rule, index : NodeIndex, & : Trees::Node -> Bool) : Array(Trees::Node)
      return Selectors::Search.new(index).hits(rule) unless rule.computed?

      index.candidates(rule.selectors).select { |node| yield node }
    end

    private def entries_reached(
      declaration : Declarations::Declaration,
      hits : Array(Trees::Node),
      state : RunState,
      rank : Int32,
      before : Set(Trees::Node) = Set(Trees::Node).new,
    ) : Array(Trees::Node)
      return hits unless filters?(declaration)

      hits.select { |node| before.includes?(node) || reaches?(declaration, node, state, rank) }
    end

    private def filters?(declaration : Declarations::Declaration) : Bool
      place = declaration.syntax.place || return false

      !!(place.kept || place.entries && place.key)
    end

    private def reaches?(
      declaration : Declarations::Declaration,
      node : Trees::Node,
      state : RunState,
      rank : Int32,
    ) : Bool
      !!declaration.place_at(node, state, rank).try(&.reaches?(node))
    end
  end
end
