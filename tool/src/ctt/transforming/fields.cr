module Ctt::Transforming
  # A field step, a node's own field or a mark, as the program runs it:
  # `auto`, `empty`, a value as written or what calls give, a list
  # function's edit, and its trace.
  module Fields
    # The first change to a field the tree gave logs the tree's value under
    # it. A node whose node type doesn't declare the field is skipped: only a
    # rule naming no node type finds one, as one naming a node type is checked
    # when it compiles.
    def self.run(step : Step, node : Domain::Node, state : RunState) : Nil
      trace, errors = state.trace, state.errors
      field = node.node_type.field(step.name) || return
      value = if step.auto
                auto(step, node, field, state.requested)
              elsif step.declaration.value.kind.empty?
                ValueChecker.empty(node.node_type, field, step.declaration)
              elsif ValueChecker.computed?(step.declaration)
                computed(step.declaration, node, field, state) || return
              else
                step.value.not_nil!
              end
      return unchanged(step, node, trace) unless value

      if (values = value.as_a?) && !node.node_type.items.has_key?(field)
        return unchanged(step, node, trace) if values.empty?
        if values.size > 1
          return errors << TooManyValuesError.new(step.declaration.value.position, step.name, values.size, node)
        end

        value = values.first
      end

      if function = step.function
        held = node.json[field]?.try(&.as_a?)
        result = function.apply(held, value.as_a? || [value])
        # Taking out only values the list lacks, or from no list, changes nothing.
        return unchanged(step, node, trace, value) if result.nil? || result.as_a == held
      end

      adds = step.declaration.value.kind.entry? || ValueChecker.computed?(step.declaration)
      given = result || replacing(node, field, value, adds)
      # Giving a list the values it holds already changes nothing.
      same = node.node_type.items.has_key?(field) && !result && !value.raw.nil? && !value.as_a?.try(&.empty?)
      return unchanged(step, node, trace, value) if same && node.json[field]? == given

      state.requested.delete({node, field}) if value.raw.nil?
      # A removal with nothing to remove changes nothing.
      return unchanged(step, node, trace, value) if value.raw.nil? && !node.json.has_key?(field)

      trace.start_field(node, step.name)
      state.earlier.put_if_absent({node, field}) { node.json[field]? }
      node.edit_field(step.name, given)
      trace.record(node, step, verb(step, value, node.node_type.items.has_key?(field)), value.to_json)
    end

    # A list's last write wins: what a step gives replaces the values it holds;
    # a hash takes `{}` as it is, and its entries add their keys.
    private def self.replacing(node : Domain::Node, field : String, value : JSON::Any, adds : Bool) : JSON::Any
      return value unless node.node_type.items.has_key?(field) && !value.raw.nil?
      return adding(node, field, value) if adds && value.as_h?
      return value if node.node_type.hash?(field)

      value.as_a? ? value : JSON::Any.new([value])
    end

    # What calls give on `node`, read as the step runs: none when a call
    # gives nothing, a hash's values where a list goes, and entries whose key
    # and value calls give; a key giving anything but text fails, nil then.
    private def self.computed(
      declaration : Syntax::Declaration,
      node : Domain::Node,
      field : String,
      state : RunState,
    ) : JSON::Any?
      errors, earlier = state.errors, state.earlier
      first = declaration.value
      unless first.kind.entry?
        given = Functions.value(first, node, earlier) || return JSON::Any.new(nil)
        hash = given.as_h?
        listed = node.node_type.items.has_key?(field) && !node.node_type.hash?(field)

        return hash && listed ? JSON::Any.new(hash.values) : given
      end

      entries = {} of String => JSON::Any
      declaration.values.each do |entry|
        key = Functions.key(entry.args.first, node, earlier)
        unless key
          errors << Functions.key_error(entry.args.first, node, earlier)

          return nil
        end

        entries[key] = Functions.value(entry.args.last, node, earlier) || next
      end

      JSON::Any.new(entries)
    end

    # An entry adds its key, or renews it where it stands; the hash keeps
    # every other.
    private def self.adding(node : Domain::Node, field : String, value : JSON::Any) : JSON::Any
      held = node.json[field]?.try(&.as_h?) || {} of String => JSON::Any

      JSON::Any.new(held.merge(value.as_h))
    end

    # A hit that changed nothing: an `auto` that gave nothing, `value` added
    # to a list already holding it, or `none` on what the node lacks.
    private def self.unchanged(step : Step, node : Domain::Node, trace : Trace, value : JSON::Any? = nil) : Nil
      trace.start_field(node, step.name)
      verb = value.try(&.raw.nil?) ? Output::Explainer::REMOVED : verb(step, nil)
      trace.record(node, step, verb, value.try(&.to_json), unchanged: true)
    end

    # `auto` gives a value only to a node lacking one: its default, or none,
    # asking a later rule for one, so an optional attribute is required unless
    # a `none` follows; a required one already is.
    private def self.auto(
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
    private def self.verb(step : Step, value : JSON::Any?, list : Bool = false) : String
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
