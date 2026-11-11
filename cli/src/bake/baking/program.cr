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
            ChildNodes.run(step, node, tree, index, trace, errors)
          elsif step.action.ref?
            Refs.run(step, node, trace, errors)
          else
            was = node.given_id_key
            edit_field(step, node, trace, requested, errors)
            index.rename(node, was) if node.given_id_key != was
          end
        end
      end

      tree.nodes.each(&.write_referenced_ids)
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

        errors << RequiredMissingError.new(at, node, Domain::Naming.kebab(field), by_rule: true) unless node.field(field)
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
      # A function works on the list as the node holds it.
      if function = step.function
        held = node.json[field]?.try(&.as_a?)
        result = function.apply(held, value.as_a? || [value]) || return unchanged(step, node, trace)
      end
      if field == Domain::Node::ID_ATTRIBUTE && (id = value.as_s?) && node.id_taken?(id)
        return errors << DuplicateIdError.new(step.rule.position, Domain::Naming.kebab(node.attribute.to_s), id)
      end

      given = result || added(node, field, value)
      # Adding only values a list already holds changes nothing.
      adding = node.kind.items.has_key?(field) && !result && !value.raw.nil? && !value.as_a?.try(&.empty?)
      return unchanged(step, node, trace, value) if adding && node.json[field]? == given

      requested.delete({node, field}) if value.raw.nil?
      if trace.recording?
        before = node.field(step.name)
        trace.start_field(node, step.name, before) if before
      end

      node.edit_field(step.name, given)
      trace.record(node, step, verb(step, value, node.kind.items.has_key?(field)), value.to_json)
    end

    # A list is a set: what a step gives joins the values it holds, in
    # order, each kept once; `empty` empties it, and `none` removes it.
    private def added(node : Domain::Node, field : String, value : JSON::Any) : JSON::Any
      return value unless node.kind.items.has_key?(field) && !value.raw.nil?
      return value if value.as_a?.try(&.empty?)

      held = node.json[field]?.try(&.as_a?) || [] of JSON::Any

      JSON::Any.new(held | (value.as_a? || [value]))
    end

    # A hit that changed nothing: an `auto` that gave nothing, or `value`
    # added to a list already holding it.
    private def unchanged(step : Step, node : Domain::Node, trace : Trace, value : JSON::Any? = nil) : Nil
      trace.record(node, step, verb(step, nil), value.try(&.to_json), unchanged: true)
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
      step.function.try { |function| return function.verb }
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
  end
end
