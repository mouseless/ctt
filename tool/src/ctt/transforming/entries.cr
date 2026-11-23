module Ctt::Transforming
  module Entries
    def self.run(step : Step, node : Domain::Node, field : String, state : RunState) : Nil
      held = node.json[field]?.try(&.as_h?) || return
      place = step.declaration.place.not_nil!
      written = step.declaration.value
      context = state.context(node, step.rule.ampersand(node))
      given = {} of String => JSON::Any
      held.each do |key, value|
        next given[key] = value unless place.key.nil? || place.key.try(&.key?(key))

        entry = entry(written, context.copy_with(entry: {key, value}))
        return state.errors << entry if entry.is_a?(Error)

        entry.try { |(named, held_value)| given[named] = held_value }
      end

      write(step, node, field, JSON::Any.new(given), state.trace)
    end

    private def self.entry(written : Syntax::Value, context : Functions::Context) : Functions::Entry | Error | Nil
      unless written.kind.entry?
        result = Functions.evaluate(written, context)

        return result.error || result.entry
      end

      key = Functions.key(written.args.first, context)
      return key if key.is_a?(Error)

      result = Functions.evaluate(written.args.last, context)
      result.error || result.value.try { |value| {key, value} }
    end

    private def self.write(step : Step, node : Domain::Node, field : String, given : JSON::Any, trace : Trace) : Nil
      trace.start_field(node, step.name)
      return trace.record(node, step, Trace::EDITED, given.to_json, unchanged: true) if node.json[field]? == given

      node.edit_field(step.name, given)
      trace.record(node, step, Trace::EDITED, given.to_json)
    end
  end
end
