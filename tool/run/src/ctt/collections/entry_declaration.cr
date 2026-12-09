module Ctt::Collections
  struct EntryDeclaration
    def run(node : Trees::Node, attribute : Attributes::Attribute, state : Transforming::RunState) : Nil
      attribute_key = attribute.key
      items = node.values[attribute_key]?.as?(Trees::Items)
      held = items.try { |found| keyed_values(found) } || node[attribute_key]?.try(&.as_h?) || return
      rewritten = rewritten(node, attribute, held, state) || return
      shown = rewritten.values.compact.to_h.to_json
      return write_items(node, items, outcomes(held, rewritten), shown, state.history) if items

      given = outcomes(held, rewritten).compact.to_h
      write(node, attribute_key, Trees::Value.new(given), shown, state.history)
    end

    private def keyed_values(items : Trees::Items) : Hash(String, Trees::Value)
      items.all.compact_map do |item|
        entry = item.as?(Trees::Entry) || next

        entry.key.try { |key| {key, entry.value} }
      end.to_h
    end

    private def failed(state : Transforming::RunState, error : Error) : Nil
      state.errors << error

      nil
    end

    private def rewritten(
      node : Trees::Node,
      attribute : Attributes::Attribute,
      held : Hash(String, Trees::Value),
      state : Transforming::RunState,
    ) : Hash(String, Functions::Entry?)?
      attribute_key = attribute.key
      place = syntax.place.not_nil!
      written = compiled
      context = state.context(self, node)
      rewritten = {} of String => Functions::Entry?
      found = place.key.try do |key|
        node.keys_by_source(attribute_key) { |source_key| key.key?(source_key) } if state.read_root
      end
      return if found.try(&.empty?)
      held.each do |key, value|
        next unless found ? found.includes?(key) : place.key.nil? || place.key.try(&.key?(key))
        next if written.auto?

        entry = if written.kind.empty?
                  emptied(key, attribute)
                else
                  entry(written, syntax.property, context.copy_with(entry: {key, value}))
                end
        return failed(state, entry) if entry.is_a?(Error)

        at = written.kind.entry? ? written.args.last.position : written.position
        mismatch = entry.try do |(_, data)|
          attribute.mismatch(data, at, syntax)
        end
        return failed(state, mismatch) if mismatch

        rewritten[key] = entry
      end

      rewritten
    end

    private def outcomes(
      held : Hash(String, Trees::Value),
      rewritten : Hash(String, Functions::Entry?),
    ) : Array(Functions::Entry?)
      renamed = rewritten.values.compact.to_h
      kept = held.keys.reject { |key| rewritten.has_key?(key) }.to_set
      held.map do |key, value|
        next {key, renamed.fetch(key, value)} unless rewritten.has_key?(key)

        named, held_value = rewritten[key] || next
        {named, held_value} unless kept.includes?(named)
      end
    end

    private def write_items(
      node : Trees::Node,
      items : Trees::Items,
      outcomes : Array(Functions::Entry?),
      shown : String,
      history : Transforming::History,
    ) : Nil
      before = items.all.dup
      upcoming = outcomes.each
      items.substitute do |item|
        entry = item.as?(Trees::Entry)
        next nil unless entry && entry.key

        outcome = upcoming.next
        next nil if outcome.is_a?(Iterator::Stop)

        given = outcome.try { |(key, value)| [entry.copy_with(key: key, value: value).as(Trees::Item)] }
        given || [] of Trees::Item
      end
      history.start_attribute(node, name)
      history.record(node, self, Transforming::Action::Edit, shown, unchanged: items.all == before)
    end

    private def emptied(key : String, attribute : Attributes::Attribute) : Functions::Entry | Error
      type = attribute.data_type || return {key, Trees::Value.new({} of String => Trees::Value)}
      empty = type.empty || return Attributes::NoEmptyValueError.new(syntax.value.position, syntax.property, type.shown)

      {key, empty}
    end

    private def entry(
      written : Declarations::Value,
      attribute_key : String,
      context : Functions::Context,
    ) : Functions::Entry | Error | Nil
      result = written.evaluate(context)
      result.error.try { |error| return error }
      result.entry.try { |entry| return entry unless entry[1].none? }
      return nil if written.kind.entry?

      given = result.value
      return nil if given.nil? || given.none?

      given.as_h?.try { |pairs| return pairs.first if pairs.size == 1 }

      shown = Attributes::DataType.shown(given)
      EntriesExpectedError.new(written.position, attribute_key, shown)
    end

    private def write(
      node : Trees::Node,
      attribute_key : String,
      given : Trees::Value,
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
      ) if node[attribute_key]? == given

      node.edit_attribute(name, given)
      history.record(node, self, Transforming::Action::Edit, shown)
    end
  end
end
