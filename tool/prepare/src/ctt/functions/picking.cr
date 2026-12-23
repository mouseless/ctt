module Ctt::Functions
  abstract struct PickingFunction
    include ListItems

    def given(call : Declarations::Value, checking : Checking) : Given?
      given = call.args.first.given(checking)
      return given.item if given && !given.only_values?

      default = call.args[1]?.try { |argument| argument.given(checking) unless argument.kind.none? }
      return default if default.try(&.reaches_nodes?)

      given = given || return nil
      types = (given.values || [] of Attributes::DataType) + (default.try(&.values) || [] of Attributes::DataType)

      Given.values(types.uniq, given.shape.entry? ? GivenShape::Entry : GivenShape::Value)
    end

    def arguments : Range(Int32, Int32)
      1..2
    end
  end
end
