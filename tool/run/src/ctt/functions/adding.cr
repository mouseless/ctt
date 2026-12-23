module Ctt::Functions
  abstract struct AddingFunction
    def evaluate(call : Declarations::Value, context : Context) : Result
      result = Functions.listed(call.args[added_from..], context)
      result.node_error(call.position, call).try { |error| return Result.new(error: error) }

      result
    end

    def edit(
      items : Trees::Items?,
      values : Array(Trees::Value),
      call : Declarations::Value,
      context : Context,
    ) : Trees::Items? | Error
      held = items || Trees::Items.new
      at = position_in(held, values, call, context)
      return at if at.is_a?(Error)

      held.insert(at, values.map { |value| Trees::Entry.new(value).as(Trees::Item) })
      held
    end

    def action : Transforming::Action
      Transforming::Action::Add
    end

    private def position_in(
      held : Trees::Items,
      values : Array(Trees::Value),
      call : Declarations::Value,
      context : Context,
    ) : Int32 | Error
      held.all.size
    end
  end
end
