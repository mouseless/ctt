module Ctt::Functions
  struct Key
    def check(call : Declarations::Value, checking : Checking) : Nil
      argument = call.args.first
      shown = argument.describe unless argument.kind.call?
      raise KeyOfError.new(argument.position, shown) if shown

      Functions.check(argument, checking)
      given = Functions.given(argument.syntax, checking) || return
      return if given.shape.entry? || given.reaches_nodes?

      raise KeyOfError.new(argument.position, given.shown)
    end

    def given(call : Syntax::Value, checking : Checking) : Given?
      Given.text
    end

    def arguments : Range(Int32, Int32)
      1..1
    end
  end
end
