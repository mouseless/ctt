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
  end
end
