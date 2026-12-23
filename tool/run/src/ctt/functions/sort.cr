module Ctt::Functions
  struct Sort
    UNORDERED = {"booleans", "nodes"}

    alias SortKey = {String?, Float64, String}

    def order(items : Array(Trees::Item), call : Declarations::Value, context : Context) : Array(Int32) | Error
      key = call.args.last
      keys = items.map do |item|
        given = key.item(call, context.copy_with(item: item))
        given.is_a?(Error) ? return given : sort_key(given.try(&.given))
      end

      kinds = keys.compact_map(&.[0]).uniq.sort
      return SortKeysError.new(call.position, call.to_s, kinds) if kinds.size > 1

      kinds.first?.try do |found|
        return UnorderedSortKeysError.new(call.position, call.to_s, found) if UNORDERED.includes?(found)
      end

      items.each_index.to_a.sort_by do |index|
        kind, number, text = keys[index]

        {kind ? 0 : 1, number, text, index}
      end
    end

    private def sort_key(given : Trees::Value | Trees::Node | Nil) : SortKey
      return {"nodes", 0.0, ""} if given.is_a?(Trees::Node)

      case raw = given.try(&.raw)
      when Int64, Float64 then {"numbers", raw.to_f, ""}
      when String         then {"texts", 0.0, raw}
      when Bool           then {"booleans", 0.0, ""}
      else                     {nil, 0.0, ""}
      end
    end
  end
end
