module Ctt::Transforming
  module Entries
    def self.run(step : Step, node : Domain::Node, field : String, state : RunState) : Nil
      held = node.json[field]?.try(&.as_h?) || return
      place = step.declaration.place.not_nil!
      written = step.declaration.value
      context = state.context(step, node)
      rewritten = {} of String => Functions::Entry?
      held.each do |key, value|
        next unless place.key.nil? || place.key.try(&.key?(key))

        entry = entry(written, step.declaration.property, context.copy_with(entry: {key, value}))
        return state.errors << entry if entry.is_a?(Error)

        at = written.kind.entry? ? written.args.last.position : written.position
        mismatch = entry.try { |(_, data)| Takes.data_item(data, at, step.declaration, node, field) }
        return state.errors << mismatch if mismatch

        rewritten[key] = entry
      end

      write(step, node, field, JSON::Any.new(merged(held, rewritten)), state.trace)
    end

    private def self.merged(
      held : Hash(String, JSON::Any),
      rewritten : Hash(String, Functions::Entry?),
    ) : Hash(String, JSON::Any)
      renamed = rewritten.values.compact.to_h
      kept = held.keys.reject { |key| rewritten.has_key?(key) }.to_set
      given = {} of String => JSON::Any
      held.each do |key, value|
        if rewritten.has_key?(key)
          named, held_value = rewritten[key] || next
          given[named] = held_value unless kept.includes?(named)
        else
          given[key] = renamed.fetch(key, value)
        end
      end

      given
    end

    private def self.entry(
      written : Syntax::Value,
      field : String,
      context : Functions::Context,
    ) : Functions::Entry | Error | Nil
      unless written.kind.entry?
        result = Functions.evaluate(written, context)
        result.error.try { |error| return error }
        result.entry.try { |entry| return entry }
        given = result.value
        return nil if given.nil? || given.raw.nil?

        given.as_h?.try { |pairs| return pairs.first if pairs.size == 1 }

        return EntriesExpectedError.new(written.position, field, Takes.shown(given))
      end

      key = Functions.key(written.args.first, context)
      return key if key.is_a?(Error)

      result = Functions.evaluate(written.args.last, context)
      result.error || result.value.try { |value| {key, value} }
    end

    private def self.write(step : Step, node : Domain::Node, field : String, given : JSON::Any, trace : Trace) : Nil
      trace.start_field(node, step.name)
      return trace.record(node, step, Change::Edit, given.to_json, unchanged: true) if node.json[field]? == given

      node.edit_field(step.name, given)
      trace.record(node, step, Change::Edit, given.to_json)
    end
  end
end
