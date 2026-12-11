module Ctt::Functions
  struct Insert
    private def position_in(
      held : Trees::Items,
      values : Array(Trees::Value),
      call : Declarations::Value,
      context : Context,
    ) : Int32 | Error
      items = held.all
      place(call.args[POSITION], items.size, context, shown(values), listed: false) do |neighbour|
        found = neighbour.evaluate(context)
        found.error || indices(items, found.value)
      end
    end

    private def indices(items : Array(Trees::Item), near : Trees::Value?) : Array(Int32)
      named = near.try { |given| Functions.items(given).to_set } || return [] of Int32

      items.each_index.select do |index|
        items[index].as?(Trees::Entry).try { |entry| named.includes?(entry.value) }
      end.to_a
    end

    private def shown(values : Array(Trees::Value)) : String
      value = values.size == 1 ? values.first : Trees::Value.new(values)
      value.as_s? || value.to_json
    end
  end
end
