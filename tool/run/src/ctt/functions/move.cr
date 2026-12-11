module Ctt::Functions
  struct Move
    def self.id_selector(item : Declarations::Value) : Selectors::IdSelector?
      Move.id_name(item.syntax).try { |id| Selectors::IdSelector.new(id, item.position, item.syntax.exact) }
    end

    def order(items : Array(Listed), call : Declarations::Value, context : Context) : Array(Int32) | Error
      item, position = call.args
      found = named(items, item, context)
      return found if found.is_a?(Error)

      kept = items.each_index.to_a
      return lacking(item, kept, context) if found.empty?

      kept -= found
      at = place(position, kept.size, context, Positioning.shown(item), listed: false) do |neighbour|
        named(kept.map { |index| items[index] }, neighbour, context)
      end
      return at if at.is_a?(Error)

      kept[0, at] + found + kept[at..]
    end

    private def lacking(item : Declarations::Value, kept : Array(Int32), context : Context) : Array(Int32)
      context.missing.try(&.report(item.position, Positioning.shown(item), nil, listed: false))

      kept
    end

    private def named(items : Array(Listed), item : Declarations::Value, context : Context) : Array(Int32) | Error
      unless item.kind.call?
        return items.index { |listed| names?(listed, item, context) }.try { |index| [index] } || [] of Int32
      end

      result = item.evaluate(context)
      result.error.try { |error| return error }

      nodes = result.nodes.to_set
      values = result.value.try { |given| Functions.items(given).to_set } || Set(Trees::Value).new
      items.each_index.select { |index| gives?(result, nodes, values, items[index]) }.to_a
    end

    private def gives?(result : Result, nodes : Set(Trees::Node), values : Set(Trees::Value), listed : Listed) : Bool
      case listed
      in Trees::Node  then nodes.includes?(listed)
      in Entry        then result.value.try(&.as_h?).try(&.has_key?(listed[0])) || result.entry.try(&.[0]) == listed[0]
      in Trees::Value then values.includes?(listed)
      end
    end

    private def names?(listed : Listed, item : Declarations::Value, context : Context) : Bool
      id = Move.id_selector(item)
      case listed
      in Trees::Node  then id ? id.matches?(listed) : listed.id.text == item.text
      in Entry        then id ? id.key?(listed[0]) : listed[0] == item.text
      in Trees::Value then id.nil? && value_named?(listed, item, context)
      end
    end

    private def value_named?(listed : Trees::Value, item : Declarations::Value, context : Context) : Bool
      listed.as_s?.try { |text| return text == context.spelled(item.syntax) }

      listed == item.syntax.to_value
    end
  end
end
