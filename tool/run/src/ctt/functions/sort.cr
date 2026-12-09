module Ctt::Functions
  struct Sort
    KEYED_FIRST = 0
    NONE_LAST   = 1

    NODES   = "nodes"
    NUMBERS = "numbers"
    TEXTS   = "texts"

    alias SortKey = {Int32, Float64, String, Int32}

    def order(items : Array(Listed), call : Declarations::Value, context : Context) : Array(Int32) | Error
      key = call.args.last
      keys = [] of Trees::Value?
      nodes = false
      items.each do |item|
        result = key.evaluate(context.copy_with(item: item))
        result.error.try { |error| return error }

        nodes ||= !result.nodes.empty?
        keys << Functions.bare_value(result)
      end

      numbers = keys.any? { |given| given.try(&.raw).is_a?(Int64 | Float64) }
      texts = keys.any? { |given| given.try(&.raw).is_a?(String) }
      mixed = {NODES => nodes, NUMBERS => numbers, TEXTS => texts}.select { |_, found| found }.keys
      return SortKeysError.new(call.position, call.to_s, mixed) if mixed.size > 1

      items.each_index.to_a.sort_by { |index| sort_key(keys[index], index) }
    end

    private def sort_key(given : Trees::Value?, index : Int32) : SortKey
      case raw = given.try(&.raw)
      when Int64, Float64 then {KEYED_FIRST, raw.to_f, "", index}
      when String         then {KEYED_FIRST, 0.0, raw, index}
      else                     {NONE_LAST, 0.0, "", index}
      end
    end
  end
end
