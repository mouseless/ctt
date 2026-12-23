module Ctt::Functions
  module Positioning
    def self.shown(value : Declarations::Value) : String
      value.kind.call? ? value.syntax.to_s : value.text
    end

    def place(
      position : Declarations::Value,
      size : Int32,
      context : Context,
      moved : String,
      listed : Bool,
      & : Declarations::Value -> Array(Int32) | Error
    ) : Int32 | Error
      return position.text == FIRST ? 0 : size if position.kind.name?

      if position.kind.call?
        neighbour = position.args.first
        found = yield neighbour
        return found if found.is_a?(Error)

        at = (position.text == AFTER ? found.max?.try(&.+(1)) : found.min?)

        return at || lacking(neighbour, size, context, moved, listed)
      end

      number = position.evaluate(context)
      number.error.try { |error| return error }

      ((number.value.try(&.as_i?) || return size).to_i - 1).clamp(0, size)
    end

    private def lacking(
      neighbour : Declarations::Value,
      size : Int32,
      context : Context,
      moved : String,
      listed : Bool,
    ) : Int32
      context.missing.try(&.report(neighbour.position, Positioning.shown(neighbour), moved, listed))

      size
    end

    private def named(items : Array(Trees::Item), item : Declarations::Value, context : Context) : Array(Int32) | Error
      unless item.kind.call?
        return items.each_index.select { |index| names?(items[index], item, context) }.to_a
      end

      result = item.evaluate(context)
      result.error.try { |error| return error }

      listed = result.listed
      keys = listed.compact_map { |given| given.as?(Trees::Entry).try(&.key) }.to_set
      held = listed.map(&.given).to_set
      items.each_index.select { |index| gives?(keys, held, items[index]) }.to_a
    end

    private def gives?(keys : Set(String), held : Set(Trees::Value | Trees::Node), item : Trees::Item) : Bool
      item.as?(Trees::Entry).try(&.key).try { |key| return keys.includes?(key) }

      held.includes?(item.given)
    end

    private def names?(listed : Trees::Item, item : Declarations::Value, context : Context) : Bool
      id = Move.id_selector(item.syntax)
      return id ? id.matches?(listed) : listed.id.text == item.text if listed.is_a?(Trees::Node)

      listed.key.try { |key| return id ? id.key?(key) : key == item.text }
      id.nil? && value_named?(listed.value, item, context)
    end

    private def value_named?(listed : Trees::Value, item : Declarations::Value, context : Context) : Bool
      listed.as_s?.try { |text| return text == context.spelled(item.syntax) }

      listed == item.syntax.to_value
    end
  end
end
