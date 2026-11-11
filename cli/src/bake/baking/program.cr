module Bake::Baking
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
            was = node.given_id_key
            edit_field(step, node, trace, requested, errors)
            index.rename(node, was) if node.given_id_key != was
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
      tree.schema.try do |schema|
        schema.root.required.each do |field, at|
          next if tree.json[field]?.try { |value| !value.raw.nil? }

          errors << RequiredMissingError.new(at, nil, Domain::Naming.kebab(field))
        end
      end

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

      Errors.fail(in_order(errors))
    end

    # As errors come: a file's, with no line, first, then each sheet's by
    # line, sheets as they first come.
    private def in_order(errors : Array(Error)) : Array(Error)
      files = {} of String => Int32
      errors.each_with_index.to_a.sort_by! do |error, index|
        at = error.diagnostic
        {at.line ? 1 : 0, files[at.file] ||= files.size, at.line || 0, at.column || 0, index}
      end.map(&.[0])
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
    ) : Nil
      field = node.kind.field(step.name) || return
      value = if step.auto
                auto(step, node, field, requested)
              elsif step.declaration.value.kind.empty?
                ValueChecker.empty(node.kind, field, step.declaration)
              else
                step.value.not_nil!
              end
      return unchanged(step, node, trace) unless value

      if (values = value.as_a?) && !node.kind.items.has_key?(field)
        return errors << TooManyValuesError.new(step.declaration.value.position, step.name, values.size, node)
      end
      # `exclude()` on a node lacking the list leaves it lacking.
      return unchanged(step, node, trace) if step.function == Step::EXCLUDE && node.json[field]?.nil?

      requested.delete({node, field}) if value.raw.nil?
      if trace.recording?
        before = node.field(step.name)
        trace.start_field(node, step.name, before) if before
      end

      node.edit_field(step.name, added(step, node, field, value))
      return unless trace.recording?

      trace.log(
        node,
        TraceEntry.new(
          verb(step, value, node.kind.items.has_key?(field)),
          step.name,
          step.rule,
          step.order,
          paths(step, node),
          value.to_json,
        ),
      )
    end

    # A list is a set: what a step gives joins the values it holds, in
    # order, each kept once, and `exclude()` takes values out; `empty`
    # empties it, and `none` removes it.
    private def added(step : Step, node : Domain::Node, field : String, value : JSON::Any) : JSON::Any
      return value unless node.kind.items.has_key?(field) && !value.raw.nil?
      return value if value.as_a?.try(&.empty?)
      held = node.json[field]?.try(&.as_a?) || [] of JSON::Any
      values = value.as_a? || [value]
      return JSON::Any.new(held - values) if step.function == Step::EXCLUDE

      JSON::Any.new(held | values)
    end

    # An `auto` that gave nothing: a hit that changed nothing.
    private def unchanged(step : Step, node : Domain::Node, trace : Trace) : Nil
      return unless trace.recording?

      entry = TraceEntry.new(
        verb(step, nil),
        step.name,
        step.rule,
        step.order,
        paths(step, node),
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
      # A renewed node keeps its ID, unless its block gives one later.
      if (child = built) && (old = existing) && !old.given_id.empty?
        child.edit_field(Domain::Node::ID_ATTRIBUTE, JSON::Any.new(old.given_id))
      end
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
    # value is an edit, as on a field. On a list of marks, values are added,
    # and `empty` or `none` removes them. An `auto` that changed nothing, a
    # nil value, is an add on a mark or a child node.
    private def verb(step : Step, value : JSON::Any?, list : Bool = false) : String
      return Output::Explainer::REMOVED if step.function == Step::EXCLUDE
      return Trace::EDITED unless step.action.mark? || step.action.child?
      return Output::Explainer::ADDED unless value

      raw = value.raw
      if list
        emptied = raw.nil? || raw.as?(Array).try(&.empty?)

        return emptied ? Output::Explainer::REMOVED : Output::Explainer::ADDED
      end

      case raw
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
