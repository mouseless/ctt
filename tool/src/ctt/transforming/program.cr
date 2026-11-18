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
      requested, errors = execute(tree, trace)

      Result.new(tree, trace, RunChecks.new(tree, requested, errors), before.try { |copy| Replay.new(self, copy) })
    end

    # The run again on `tree`, recording how changing rules found the
    # nodes at `indexes` when each ran.
    def replay(tree : Domain::Tree, indexes : Array(Int32)) : Trace
      trace = Trace.new(rules, false, indexes.compact_map { |index| tree.nodes[index]? })
      execute(tree, trace)

      trace
    end

    # What an `auto` asked for, and the rules' errors, for the run's checks.
    private def execute(tree : Domain::Tree, trace : Trace) : {Hash({Domain::Node, String}, Position), Array(Error)}
      index = NodeIndex.new(tree.nodes)
      requested = {} of {Domain::Node, String} => Position
      errors = [] of Error
      steps.each_with_index do |step, rank|
        trace.reach(step, rank)
        trace.snapshot(step)
        # Every node is tested before any is written, so a rule never sees
        # its own writes.
        hits = index.candidates(step.rule).select { |node| step.rule.matches?(node) }
        hits.each do |node|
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

      {requested, errors}
    end

    # The first change to a field the tree gave logs the tree's value under
    # it. A node whose node type doesn't declare the field is skipped: only a
    # rule naming no node type finds one, as one naming a node type is checked
    # when it compiles.
    private def edit_field(
      step : Step,
      node : Domain::Node,
      trace : Trace,
      requested : Hash({Domain::Node, String}, Position),
      errors : Array(Error),
    ) : Nil
      field = node.node_type.field(step.name) || return
      value = if step.auto
                auto(step, node, field, requested)
              elsif step.declaration.value.kind.empty?
                ValueChecker.empty(node.node_type, field, step.declaration)
              elsif ValueChecker.computed?(step.declaration)
                computed(step.declaration, node, field, errors) || return
              else
                step.value.not_nil!
              end
      return unchanged(step, node, trace) unless value

      if (values = value.as_a?) && !node.node_type.items.has_key?(field)
        return errors << TooManyValuesError.new(step.declaration.value.position, step.name, values.size, node)
      end
      if function = step.function
        held = node.json[field]?.try(&.as_a?)
        result = function.apply(held, value.as_a? || [value])
        # Taking out only values the list lacks, or from no list, changes nothing.
        return unchanged(step, node, trace, value) if result.nil? || result.as_a == held
      end

      given = result || replacing(node, field, value, step.declaration.value.kind.entry?)
      # Giving a list the values it holds already changes nothing.
      same = node.node_type.items.has_key?(field) && !result && !value.raw.nil? && !value.as_a?.try(&.empty?)
      return unchanged(step, node, trace, value) if same && node.json[field]? == given

      requested.delete({node, field}) if value.raw.nil?
      # A removal with nothing to remove changes nothing.
      return unchanged(step, node, trace, value) if value.raw.nil? && !node.json.has_key?(field)

      trace.start_field(node, step.name)
      node.edit_field(step.name, given)
      trace.record(node, step, verb(step, value, node.node_type.items.has_key?(field)), value.to_json)
    end

    # A list's last write wins: what a step gives replaces the values it holds;
    # a hash takes `{}` as it is, and its entries add their keys.
    private def replacing(node : Domain::Node, field : String, value : JSON::Any, entries : Bool) : JSON::Any
      return value unless node.node_type.items.has_key?(field) && !value.raw.nil?
      return adding(node, field, value) if entries
      return value if node.node_type.hash?(field)

      value.as_a? ? value : JSON::Any.new([value])
    end

    # What calls give on `node`, read as the step runs: none when a call
    # gives nothing, a hash's values where a list goes, and entries whose key
    # and value calls give; a key giving anything but text fails, nil then.
    private def computed(
      declaration : Syntax::Declaration,
      node : Domain::Node,
      field : String,
      errors : Array(Error),
    ) : JSON::Any?
      first = declaration.value
      unless first.kind.entry?
        given = Functions.value(first, node) || return JSON::Any.new(nil)
        hash = given.as_h?
        listed = node.node_type.items.has_key?(field) && !node.node_type.hash?(field)

        return hash && listed ? JSON::Any.new(hash.values) : given
      end

      entries = {} of String => JSON::Any
      declaration.values.each do |entry|
        key = key(entry.args.first, node)
        unless key
          errors << key_error(entry.args.first, node)
          return nil
        end

        entries[key] = Functions.value(entry.args.last, node) || next
      end

      JSON::Any.new(entries)
    end

    private def key(written : Syntax::Value, node : Domain::Node) : String?
      Functions.value(written, node).try(&.as_s?)
    end

    # None: the attribute `attr()` reads is missing; anything else names what
    # it gave.
    private def key_error(call : Syntax::Value, node : Domain::Node) : Error
      given = Functions.value(call, node)
      return Functions::NoKeyError.new(call.position, call.to_s, node, call.args.first.text) unless given

      Functions::KeyTypeError.new(call.position, call.to_s, shown(given))
    end

    private def shown(value : JSON::Any) : String
      case raw = value.raw
      when Int64, Float64 then "the number #{raw}"
      when Bool           then "the boolean #{raw}"
      when Array          then "a list"
      else                     "a hash"
      end
    end

    # An entry adds its key, or renews it where it stands; the hash keeps
    # every other.
    private def adding(node : Domain::Node, field : String, value : JSON::Any) : JSON::Any
      held = node.json[field]?.try(&.as_h?) || {} of String => JSON::Any

      JSON::Any.new(held.merge(value.as_h))
    end

    # A hit that changed nothing: an `auto` that gave nothing, `value` added
    # to a list already holding it, or `none` on what the node lacks.
    private def unchanged(step : Step, node : Domain::Node, trace : Trace, value : JSON::Any? = nil) : Nil
      trace.start_field(node, step.name)
      verb = value.try(&.raw.nil?) ? Output::Explainer::REMOVED : verb(step, nil)
      trace.record(node, step, verb, value.try(&.to_json), unchanged: true)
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

      node.node_type.defaults[field]?.try { |default| return JSON.parse(default.to_json) }
      requested[{node, field}] ||= step.declaration.position unless node.node_type.required.has_key?(field)

      nil
    end

    # A mark's `true` adds it, and `false` or `none` removes it; any other
    # value is an edit, as on a field. On a list of marks, values are an
    # edit, as on any list, and `empty` or `none` removes them. An `auto`
    # that changed nothing, a nil value, is an add on a mark or a child node.
    private def verb(step : Step, value : JSON::Any?, list : Bool = false) : String
      step.function.try { |function| return function.verb }
      return Output::Explainer::REMOVED if value.try(&.raw.nil?)
      return Trace::EDITED unless step.action.mark? || step.action.child?
      return Output::Explainer::ADDED unless value

      raw = value.raw
      if list
        emptied = raw.nil? || raw.as?(Array).try(&.empty?) || raw.as?(Hash).try(&.empty?)

        return emptied ? Output::Explainer::REMOVED : Trace::EDITED
      end

      case raw
      when true       then Output::Explainer::ADDED
      when false, nil then Output::Explainer::REMOVED
      else                 Trace::EDITED
      end
    end
  end
end
