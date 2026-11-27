module Ctt::Functions
  abstract struct PickingFunction
    def check(call : Declarations::Value, checking : Checking) : Nil
      call.args.each { |argument| Functions.check(argument, checking) }
    end

    def given(call : Syntax::Value, checking : Checking) : Given?
      given = Functions.given(call.args.first, checking) || return nil
      return given unless given.only_values?

      default = call.args[1]?.try { |argument| Functions.given(argument, checking) unless argument.kind.null? }
      return default if default.try(&.reaches_nodes?)

      types = (given.values || [] of Attributes::DataType) + (default.try(&.values) || [] of Attributes::DataType)

      Given.values(types.uniq, given.shape.entry? ? GivenShape::Entry : GivenShape::Value)
    end

    def arguments : Range(Int32, Int32)
      1..2
    end
  end
end
