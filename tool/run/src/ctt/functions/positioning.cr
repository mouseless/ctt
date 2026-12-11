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
