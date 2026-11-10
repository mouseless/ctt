module Bake::Baking
  enum Action
    # A node's own field, `name` here the field's.
    Field
    # A mark, a field given in the build phase.
    Mark
    # A child node in a single attribute, built, renewed or cleared.
    Child
  end

  # One declaration of one rule, placed by its order: `name` is the
  # attribute it gives, `key` what steps sort by. An `auto` step has no
  # value: it's resolved per node when it runs. `via` is the child node a
  # block's declaration edits, by its attribute on the rule's node.
  record Step, rule : Syntax::Rule, declaration : Syntax::Declaration, action : Action, name : String, name_id : Int32,
    value : JSON::Any?, key : Int64, order : String, tier : String?, sequence : Int32, auto : Bool = false,
    via : String? = nil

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
      execute(tree, trace)

      Result.new(tree, trace, before.try { |copy| Replay.new(self, copy) })
    end

    # The run again on `tree`, recording how changing rules found the
    # nodes at `indexes` when each ran.
    def replay(tree : Domain::Tree, indexes : Array(Int32)) : Trace
      trace = Trace.new(rules, false, indexes.compact_map { |index| tree.nodes[index]? })
      execute(tree, trace)

      trace
    end

    private def execute(tree : Domain::Tree, trace : Trace) : Nil
      index = NodeIndex.new(tree.nodes)
      requested = {} of {Domain::Node, String} => Position
      errors = [] of Error
      steps.each_with_index do |step, rank|
        trace.reach(step, rank)
        trace.snapshot(step)
        index.candidates(step.rule).each do |node|
          next unless step.rule.matches?(node)

          if step.action.child?
            build_child(step, node, tree, index, trace)
          else
            target = step.via.try { |attribute| node.child(attribute) || next } || node
            was = target.given_id_key
            edit_field(step, target, trace, requested, errors, node)
            index.rename(target, was) if target.given_id_key != was
          end
        end
      end

      check_required(tree, requested, errors)
    end

    # Every required attribute has a value by the end, and every one an
    # `auto` asked for, each missing one reported where it's declared or
    # asked for, all at once; a missing ID is generated, never missing.
    private def check_required(
      tree : Domain::Tree,
      requested : Hash({Domain::Node, String}, Position),
      errors : Array(Error),
    ) : Nil
      tree.nodes.each do |node|
        next unless node.attached?

        node.kind.required.each do |field, at|
          next if field == Domain::Node::ID_ATTRIBUTE

          errors << RequiredMissingError.new(at, node, Domain::Naming.kebab(field)) unless node.field(field)
        end
      end

      requested.each do |(node, field), at|
        next unless node.attached?

        errors << RequiredMissingError.new(at, node, Domain::Naming.kebab(field)) unless node.field(field)
      end

      Errors.fail(errors)
    end

    # A node's own field; `none` sets it to null. The first change to a
    # field the tree gave logs the tree's value under it. A node whose kind
    # doesn't declare the field is skipped: only a rule naming no kind finds
    # one, as one naming a kind is checked when it compiles.
    private def edit_field(
      step : Step,
      node : Domain::Node,
      trace : Trace,
      requested : Hash({Domain::Node, String}, Position),
      errors : Array(Error),
      matched : Domain::Node = node,
    ) : Nil
      field = node.kind.field(step.name) || return
      value = step.auto ? auto(step, node, field, requested) : step.value.not_nil!
      return unchanged(step, node, trace, matched) unless value

      if (values = value.as_a?) && !node.kind.items.has_key?(field)
        return errors << TooManyValuesError.new(step.declaration.value.position, step.name, values.size, node)
      end

      requested.delete({node, field}) if value.raw.nil?
      if trace.recording?
        before = node.field(step.name)
        trace.start_field(node, step.name, before) if before
      end

      node.edit_field(step.name, added(node, field, value))
      return unless trace.recording?

      trace.log(
        node,
        TraceEntry.new(verb(step, value), step.name, step.rule, step.order, paths(step, matched), value.to_json),
      )
    end

    # A list is a set: what a step gives joins the values it holds, in
    # order, each kept once; `empty` empties it, and `none` removes it.
    private def added(node : Domain::Node, field : String, value : JSON::Any) : JSON::Any
      return value unless node.kind.items.has_key?(field) && !value.raw.nil?
      return value if value.as_a?.try(&.empty?)
      held = node.json[field]?.try(&.as_a?) || [] of JSON::Any

      JSON::Any.new(held | (value.as_a? || [value]))
    end

    # An `auto` that gave nothing: a hit that changed nothing.
    private def unchanged(step : Step, node : Domain::Node, trace : Trace, matched : Domain::Node = node) : Nil
      return unless trace.recording?

      entry = TraceEntry.new(
        verb(step, nil),
        step.name,
        step.rule,
        step.order,
        paths(step, matched),
        nil,
        unchanged: true,
      )
      trace.log(node, entry)
    end

    # A child node in a single attribute: `auto` builds it unless it's
    # there, a block renews it, a fresh node its declarations then
    # configure, and `none` clears it.
    private def build_child(
      step : Step,
      node : Domain::Node,
      tree : Domain::Tree,
      index : NodeIndex,
      trace : Trace,
    ) : Nil
      field = node.kind.field(step.name) || return
      kind = tree.schema.try(&.kinds[node.kind.nodes[field]? || return]?) || return
      existing = node.child(step.name)
      return unchanged(step, node, trace) if step.auto && existing
      return unchanged(step, node, trace) if step.value.try(&.raw.nil?) && !existing

      if existing
        tree.detach(existing)
        index.remove(existing)
      end

      built = tree.build(kind, node, field) unless step.value.try(&.raw.nil?)
      built.try { |child| index.add(child) }
      return unless trace.recording?

      verb = built ? Output::Explainer::ADDED : Output::Explainer::REMOVED
      trace.log(node, TraceEntry.new(verb, step.name, step.rule, step.order, paths(step, node), nil))
    end

    # `auto` gives a value only to a node lacking one: its default, or none,
    # asking a later rule for one, so an optional attribute is required unless
    # a `none` follows; a required one already is.
    private def auto(
      step : Step,
      node : Domain::Node,
      field : String,
      requested : Hash({Domain::Node, String}, Position),
    ) : JSON::Any?
      return nil if node.field(step.name)

      node.kind.defaults[field]?.try { |default| return JSON.parse(default.to_json) }
      requested[{node, field}] ||= step.declaration.position unless node.kind.required.has_key?(field)

      nil
    end

    # A mark's `true` adds it, and `false` or `none` removes it; any other
    # value is an edit, as on a field. An `auto` that changed nothing, a
    # nil value, is an add on a mark or a child node.
    private def verb(step : Step, value : JSON::Any?) : String
      return Trace::EDITED unless step.action.mark? || step.action.child?
      return Output::Explainer::ADDED unless value

      case value.raw
      when true       then Output::Explainer::ADDED
      when false, nil then Output::Explainer::REMOVED
      else                 Trace::EDITED
      end
    end

    private def paths(step : Step, node : Domain::Node) : Array(Int32)
      step.rule.selectors.each_index.select { |at| step.rule.selectors[at].matches?(node) }.to_a
    end
  end
end
