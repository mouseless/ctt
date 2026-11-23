require "./function"

module Ctt::Functions
  abstract struct PickingFunction < ReadingFunction
    def given(call : Syntax::Value, checking : Checking) : Given?
      given = Functions.given(call.args.first, checking) || return nil
      return given unless given.only_values?

      Given.values(given.values || Array(String).new)
    end

    protected def pick(given : JSON::Any?, & : Array(JSON::Any) -> JSON::Any?) : JSON::Any?
      given = given || return nil
      list = given.as_a? || given.as_h?.try(&.values) || return given

      yield list
    end
  end
end
