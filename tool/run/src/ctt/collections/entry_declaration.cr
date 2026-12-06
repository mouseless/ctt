module Ctt::Collections
  struct EntryDeclaration
    def run(node : Trees::Node, attribute : Attributes::Attribute, state : Transforming::RunState) : Nil
      attribute_key = attribute.key
      held = node.json[attribute_key]?.try(&.as_h?) || return
      place = syntax.place.not_nil!
      written = compiled
      context = state.context(self, node)
      rewritten = {} of String => Functions::Entry?
      found = place.key.try { |key| node.keys_by_source(attribute_key) { |source_key| key.key?(source_key) } if state.read_root }
      return if found.try(&.empty?)
      held.each do |key, value|
        next unless found ? found.includes?(key) : place.key.nil? || place.key.try(&.key?(key))
        next if written.auto?

        entry = written.kind.empty? ? emptied(key, attribute) : entry(written, syntax.property, context.copy_with(entry: {key, value}))
        return state.errors << entry if entry.is_a?(Error)

        at = written.kind.entry? ? written.args.last.position : written.position
        mismatch = entry.try do |(_, data)|
          attribute.mismatch(data, at, syntax)
        end
        return state.errors << mismatch if mismatch

        rewritten[key] = entry
      end

      shown = JSON::Any.new(rewritten.values.compact.to_h).to_json
      write(node, attribute_key, JSON::Any.new(merged(held, rewritten)), shown, state.history)
    end

    private def merged(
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

    private def emptied(key : String, attribute : Attributes::Attribute) : Functions::Entry | Error
      type = attribute.data_type || return {key, JSON::Any.new({} of String => JSON::Any)}
      empty = type.empty || return Attributes::NoEmptyValueError.new(syntax.value.position, syntax.property, type.name)

      {key, empty}
    end

    private def entry(
      written : Declarations::Value,
      attribute_key : String,
      context : Functions::Context,
    ) : Functions::Entry | Error | Nil
      result = written.evaluate(context)
      result.error.try { |error| return error }
      result.entry.try { |entry| return entry unless entry[1].raw.nil? }
      return nil if written.kind.entry?

      given = result.value
      return nil if given.nil? || given.raw.nil?

      given.as_h?.try { |pairs| return pairs.first if pairs.size == 1 }

      shown = Attributes::DataType.shown(given)
      EntriesExpectedError.new(written.position, attribute_key, shown)
    end

    private def write(
      node : Trees::Node,
      attribute_key : String,
      given : JSON::Any,
      shown : String,
      history : Transforming::History,
    ) : Nil
      history.start_attribute(node, name)
      return history.record(
        node,
        self,
        Transforming::Action::Edit,
        shown,
        unchanged: true,
      ) if node.json[attribute_key]? == given

      node.edit_attribute(name, given)
      history.record(node, self, Transforming::Action::Edit, shown)
    end
  end
end
