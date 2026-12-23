module Ctt::Functions
  struct Insert
    private def position_in(
      held : Trees::Items,
      values : Array(Trees::Value),
      call : Declarations::Value,
      context : Context,
    ) : Int32 | Error
      place(call.args[POSITION], held.all.size, context, shown(values), listed: false) do |neighbour|
        named(held.all, neighbour, context)
      end
    end

    private def shown(values : Array(Trees::Value)) : String
      value = values.size == 1 ? values.first : Trees::Value.new(values)
      value.as_s? || value.to_json
    end
  end
end
