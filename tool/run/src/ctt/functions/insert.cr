module Ctt::Functions
  struct Insert
    private def position_in(
      held : Trees::Items,
      values : Array(Trees::Value),
      call : Declarations::Value,
      context : Context,
    ) : Int32 | Error
      items = held.all.map { |item| Functions.listed(item) }
      place(call.args[POSITION], items.size, context, shown(values), listed: false) do |neighbour|
        named(items, neighbour, context)
      end
    end

    private def shown(values : Array(Trees::Value)) : String
      value = values.size == 1 ? values.first : Trees::Value.new(values)
      value.as_s? || value.to_json
    end
  end
end
