module Ctt::Functions
  struct Value
    def check(call : Declarations::Value, checking : Checking) : Nil
      argument = call.args.first
      shown = argument.describe unless argument.kind.call?
      raise ValueOfError.new(argument.position, shown) if shown

      Functions.check(argument, checking)
      given = argument.given(checking) || return
      return if given.shape.entry? || given.reaches_nodes?

      raise ValueOfError.new(argument.position, given.shown)
    end

    def given(call : Declarations::Value, checking : Checking) : Given?
      given = call.args.first.given(checking) || return nil
      return given if given.reaches_nodes?

      Given.values(given.values || [] of Attributes::DataType)
    end

    def arguments : Range(Int32, Int32)
      1..1
    end
  end
end
