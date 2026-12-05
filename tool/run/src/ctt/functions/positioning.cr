module Ctt::Functions
  module Positioning
    def place(
      position : Declarations::Value,
      size : Int32,
      context : Context,
      moved : String,
      listed : Bool,
      & : Declarations::Value -> Int32 | Error | Nil
    ) : Int32 | Error
      return position.text == FIRST ? 0 : size if position.kind.name?

      if position.kind.call?
        neighbour = position.args.first
        found = yield(neighbour) || return lacking(neighbour, size, context, moved, listed)
        return found if found.is_a?(Error)

        return position.text == AFTER ? found + 1 : found
      end

      number = position.evaluate(context)
      number.error.try { |error| return error }

      ((number.value.try(&.as_i64?) || return size).to_i - 1).clamp(0, size)
    end

    private def lacking(
      neighbour : Declarations::Value,
      size : Int32,
      context : Context,
      moved : String,
      listed : Bool,
    ) : Int32
      context.missing.try(&.report(neighbour.position, neighbour.text, moved, listed))

      size
    end
  end
end
