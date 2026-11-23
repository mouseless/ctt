module Ctt::Transforming
  module Fields
    def self.run(step : Step, node : Domain::Node, state : RunState) : Nil
      trace, errors = state.trace, state.errors
      field = node.node_type.field(step.name) || return
      place = step.declaration.place
      return Entries.run(step, node, field, state) if place && place.entries

      value = if step.auto
                auto(step, node, field, state.requested)
              elsif step.declaration.value.kind.empty?
                ValueChecker.empty(node.node_type, field, step.declaration)
              elsif ValueChecker.computed?(step.declaration)
                context = state.context(node, step.rule.ampersand(node)).copy_with(place: place.try(&.attribute))
                computed(step.declaration, node, field, state.errors, context) || return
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
        return unchanged(step, node, trace, value) if result.nil? || result.as_a == held
      end

      adds = step.declaration.value.kind.entry? || ValueChecker.computed?(step.declaration)
      given = result || replacing(node, field, value, adds)
      same = node.node_type.items.has_key?(field) && !result && !value.raw.nil? && !value.as_a?.try(&.empty?)
      return unchanged(step, node, trace, value) if same && node.json[field]? == given

      state.requested.delete({node, field}) if value.raw.nil?
      return unchanged(step, node, trace, value) if value.raw.nil? && !node.json.has_key?(field)

      trace.start_field(node, step.name)
      state.earlier.put_if_absent({node, field}) { node.json[field]? }
      node.edit_field(step.name, given)
      trace.record(node, step, verb(step, value, node.node_type.items.has_key?(field)), value.to_json)
    end

    private def self.replacing(node : Domain::Node, field : String, value : JSON::Any, adds : Bool) : JSON::Any
      return value unless node.node_type.items.has_key?(field) && !value.raw.nil?
      return adding(node, field, value) if adds && value.as_h?
      return value if node.node_type.hash?(field)

      value.as_a? ? value : JSON::Any.new([value])
    end

    private def self.computed(
      declaration : Syntax::Declaration,
      node : Domain::Node,
      field : String,
      errors : Array(Error),
      context : Functions::Context,
    ) : JSON::Any?
      first = declaration.value
      unless first.kind.entry?
        result = Functions.evaluate(first, context)
        failure = result.error || Takes.data(result, declaration, node, field)
        if failure ||= var_type(result, declaration, node, field)
          errors << failure

          return nil
        end

        given = result.value || return JSON::Any.new(nil)
        hash = given.as_h?
        listed = node.node_type.items.has_key?(field) && !node.node_type.hash?(field)

        return hash && listed ? JSON::Any.new(hash.values) : given
      end

      entries = {} of String => JSON::Any
      declaration.values.each do |entry|
        key = Functions.key(entry.args.first, context)
        result = Functions.evaluate(entry.args.last, context) unless key.is_a?(Error)
        if failure = key.as?(Error) || result.try(&.error)
          errors << failure

          return nil
        end

        entries[key.as(String)] = result.try(&.value) || next
      end

      JSON::Any.new(entries)
    end

    private def self.var_type(
      result : Functions::Result,
      declaration : Syntax::Declaration,
      node : Domain::Node,
      field : String,
    ) : Error?
      return nil unless declaration.value.text == Functions::Var::NAME && declaration.value.kind.call?

      result.value.try { |value| Takes.data_value(value, declaration, node, field) }
    end

    private def self.adding(node : Domain::Node, field : String, value : JSON::Any) : JSON::Any
      held = node.json[field]?.try(&.as_h?) || {} of String => JSON::Any

      JSON::Any.new(held.merge(value.as_h))
    end

    private def self.unchanged(step : Step, node : Domain::Node, trace : Trace, value : JSON::Any? = nil) : Nil
      trace.start_field(node, step.name)
      verb = value.try(&.raw.nil?) ? Output::Explainer::VERB_REMOVED : verb(step, nil)
      trace.record(node, step, verb, value.try(&.to_json), unchanged: true)
    end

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

    private def self.verb(step : Step, value : JSON::Any?, list : Bool = false) : String
      step.function.try { |function| return function.verb }
      return Output::Explainer::VERB_REMOVED if value.try(&.raw.nil?)
      return Trace::EDITED unless step.action.mark? || step.action.child?
      return Output::Explainer::VERB_ADDED unless value

      raw = value.raw
      if list
        emptied = raw.nil? || raw.as?(Array).try(&.empty?) || raw.as?(Hash).try(&.empty?)

        return emptied ? Output::Explainer::VERB_REMOVED : Trace::EDITED
      end

      case raw
      when true       then Output::Explainer::VERB_ADDED
      when false, nil then Output::Explainer::VERB_REMOVED
      else                 Trace::EDITED
      end
    end
  end
end
